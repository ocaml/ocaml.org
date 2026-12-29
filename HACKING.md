# Hacking on OCaml.org

## Setup and Development

### Setting Up the Project

Before starting to hack, you need a properly configured development environment. Linux and macOS are supported and used daily by the core team. System dependencies include:

* Libev: <http://software.schmorp.de/pkg/libev.html>
* Oniguruma: <https://github.com/kkos/oniguruma>
* OpenSSL: <https://www.openssl.org/>
* GNU Multiple Precision: <https://gmplib.org/>

On most Linux distributions and on macOS with Homebrew, opam (2.1 or later) installs these for you when it installs the project dependencies (see below), since they are declared as external dependencies of the `conf-*` packages. The list is given for other environments.

The project [`Dockerfile`](./Dockerfile) contains up-to-date system configuration instructions, as used to ship into production. It is written for the Debian distribution, but it is meant to be adapted to other environments such as Ubuntu, macOS+Homebrew, or others. Since OCaml.org is mostly written in OCaml, a properly configured OCaml development environment is also required, but is not detailed here. Although Docker is used to ship, it is not a requirement to begin hacking. It is possible to run workflow files in `.github/workflows` using the [`nektos/act`](https://github.com/nektos/act) tool. For instance, the following command runs the CI checks through GitHub on each pull request (where `ghghgh` is replace by an _ad-hoc_ GitHub token, see: <https://github.com/nektos/act#github_token>)

```bash
act -s GITHUB_TOKEN=ghghgh .github/workflows/ci.yml -j build
```

The Makefile contains many commands that can get you up and running. A typical workflow is to clone the repository after forking it.

```bash
git clone https://github.com/<username>/ocaml.org.git
cd ocaml.org
```

Ensure you have `opam` installed. Opam will manage the OCaml compiler along with all of the OCaml packages needed to build and run the project. By this point, we should all be using some Unix-like system (Linux, macOS, WSL2), so you should [run the opam install script](https://opam.ocaml.org/doc/Install.html#Binary-distribution). There are also manual instructions for people that don't want to run a script from the internet. We assume you are using `opam.2.1.0` or later, which provides a cleaner, friendlier experience when installing system dependencies.

With opam installed, you can now initialise opam with `opam init`. Note that in containers or WSL2, you will have to run `opam init --disable-sandboxing`. Opam might complain about some missing system dependencies like `unzip`, `cc` (a C compiler like `gcc`), etc. Make sure to install these before `opam init`.

Finally, from the root of the project, set up a [local opam switch](https://opam.ocaml.org/doc/Manual.html#Switches) and install the dependencies into it. This is the recommended setup: the switch lives in `_opam/`, uses the OCaml version and the opam-repository commit pinned in the `Makefile`, and opam selects it automatically for commands run inside the project. There is a single `make` target to do just that.

```bash
make switch
```

Opam will likely ask questions about installing system dependencies. For the project to work, you will have to answer yes to installing these.

`make switch` creates the switch with the opam-repository commit pinned in the `Makefile`, as a Git repository that names no archive mirror, so opam downloads every package source from its upstream host. If that host is down, opam stops with `Bad checksum` or a download error. The following command makes opam try the opam.ocaml.org archive cache first, as CI and the Docker builds do. It is a global opam setting, so it applies to all your switches:

```bash
opam option --global 'archive-mirrors+="https://opam.ocaml.org/cache"'
```

Run `make help` to list the other common `make` targets.

### Devcontainer and Cloud Sessions

[`.devcontainer/Dockerfile`](.devcontainer/Dockerfile) describes a ready-to-use development environment: Debian 13 with OCaml 5.5, the pinned opam-repository, the system libraries, every dependency of `ocamlorg.opam`, and the dev tools (OCamlFormat 0.29.0, `ocaml-lsp-server`, Merlin, `utop`). The [`devcontainer.yml`](.github/workflows/devcontainer.yml) workflow publishes it as `ghcr.io/ocaml/ocaml.org-dev`. Each image is tagged by [`.devcontainer/tag.sh`](.devcontainer/tag.sh), a hash of `.devcontainer/Dockerfile` and `ocamlorg.opam`, and the latest build from `main` is also tagged `main`.

Tools that support devcontainers (VS Code, GitHub Codespaces, DevPod, and others) build it from `.devcontainer/devcontainer.json`, reusing the published layers, and add Node.js and the GitHub CLI. It asks for 4 CPUs, 16 GB of memory, and 32 GB of storage. The base image is pinned by digest, so the published layers stay reusable; Dependabot proposes digest updates monthly.

[Claude Code cloud sessions](https://code.claude.com/docs/en/claude-code-on-the-web) (claude.ai/code) use the same image. The cloud VM runs Ubuntu without OCaml, so a `SessionStart` hook in [`.claude/settings.json`](.claude/settings.json) starts the image as a container named `ocamlorg-dev`, with the repository mounted at the same path. Build, test, and format commands run inside it through [`.devcontainer/run`](.devcontainer/run):

```bash
.devcontainer/run make build
.devcontainer/run make test
.devcontainer/run make fmt
```

The hook does nothing outside cloud sessions. Markdown lint (`npx markdownlint-cli2`) runs directly on the VM, which has Node.js. To work on OCaml.org from claude.ai/code, each person sets up the following once:

1. Connect GitHub to claude.ai/code, so that sessions can clone `ocaml/ocaml.org` and push branches.
2. Create a cloud environment with the default **Trusted** network access, which already allows `ghcr.io`.
3. Paste [`.devcontainer/cloud-setup.sh`](.devcontainer/cloud-setup.sh) as the environment's setup script. It pulls the image once, and the environment cache keeps it for later sessions.

The hook also gives the server a clone of the image's opam-repository, at its default `OCAMLORG_REPO_PATH`, because cloud sessions can't clone it from GitHub. Package pages therefore show opam-repository as of the pin.

`.devcontainer/run` gives commands no terminal and no standard input, and doesn't pass the host's environment variables: set them with `env`, e.g. `.devcontainer/run env OCAMLORG_MCP_ENABLED=true make watch`.

A branch that changes `ocamlorg.opam` or `.devcontainer/Dockerfile` has a new tag. Branches of `ocaml/ocaml.org` get their own image, built from the branch head, as soon as their pull request is open (Dependabot's excepted). Until then, the hook falls back to the `main` image and says so. When a resumed session's tag has changed, for instance after editing `ocamlorg.opam` or merging `main`, the hook replaces the container, which stops anything running in it, such as a server. Note that cloud sessions can't fetch source archives from GitHub repositories other than `ocaml/ocaml.org`, and the GitHub CLI's `gh pr` and `gh issue` commands don't work there (open pull requests from the web interface, or use `gh api`).

### Running the Server

After building the project, you can run the server with:

```bash
make start
```

To start the server in watch mode, you can run:

```bash
make watch
```

This will restart the server on filesystem changes.

### Before Submitting a PR

Formatting and linting failures are the most common cause of CI failures. Before pushing, always run:

```bash
make fmt
```

This formats OCaml code with ocamlformat and auto-promotes the changes. Commit any files it modifies. OCamlFormat is pinned to 0.29.0 (in `.ocamlformat`, `Makefile`, `.devcontainer/Dockerfile`, `.github/workflows/ci.yml`, and `.github/workflows/debug-ci.yml`); with any other version installed, `make fmt` aborts with a version-mismatch error instead of reformatting, so install the pinned version from the project root with `opam install ocamlformat.0.29.0`, and pin it (see [Updating the Local Switch](#updating-the-local-switch)).

If your PR touches Markdown files, also lint them:

```bash
npx markdownlint-cli2 '**/*.md'
```

Markdown lint rules are configured in [`.markdownlint-cli2.jsonc`](./.markdownlint-cli2.jsonc). The CI excludes `data/planet/` and `data/changelog/` from Markdown lint.

### Running Tests

#### Unit tests

You can run the unit test suite with:

```bash
make test
```

#### Load tests

See the readme's for running load tests via [k6](./test/load-test/k6/README.md)
or [locust](./test/load-test/locust/README.md).

### Building the Playground

The OCaml Playground at `/play` runs in the browser. Its toplevel is the worker from [`js_of_ocaml-toplevel`](https://github.com/ocsigen/js_of_ocaml/tree/master/toplevel), and its editor uses [`merlin-js`](https://github.com/voodoos/merlin-js) for types, errors, and completion. It is compiled separately from the rest of the server, with its own opam switch in `playground/_opam`, into JavaScript and `.cmi` files in `playground/asset/`.

The server build reads `playground/asset/`, which is not in Git. `make` (and `make build`, `make test`, `make watch`) downloads the prebuilt assets pinned in [`playground/release`](./playground/release), a release of this repository, unless `playground/asset/` already holds them or a local build. The Docker image and CI get them the same way. To download them explicitly, or to replace a local build:

```bash
make playground-fetch          # FORCE=1 to replace a local build
```

#### Changing the Playground

You only need to build the playground to change it. Install its dependencies first. It builds `merlin-js` from source, in a Git submodule:

```bash
git submodule update --init playground/vendor/merlin-js
make deps -C playground
```

Then build the assets into `playground/asset/`, where the server picks them up:

```bash
make playground
```

To check them in headless Chrome (needs Node and Google Chrome; set `CHROME` to use another binary, or `SMOKE_URL=http://localhost:8080/play` to test a running server):

```bash
make smoke -C playground
```

The [Playground workflow](.github/workflows/playground.yml) builds the playground from source and runs this smoke test on pull requests that change it.

Open a pull request with the source changes only. Once it is merged, the [Release playground workflow](.github/workflows/release-playground.yml) builds the assets, publishes them as a release tagged `playground-<compiler>-<commit>`, builds and tests the server with them, and opens a pull request titled `playground: assets <tag>` that updates `playground/release`. Merging it deploys the new playground.

#### Bumping the Playground Compiler

The playground's OCaml version is set in one place, `COMPILER` in [`playground/Makefile`](./playground/Makefile). To move to a new compiler release:

1. Change `COMPILER`. If the new version is outside the `ocaml` constraint in `playground/dune-project`, widen it and regenerate `ocamlorg-playground.opam`.
2. Recreate the switch: `rm -rf playground/_opam && make deps -C playground`. If the opam solver finds no solution, a dependency does not support the new compiler yet. This is usually `merlin-lib`, whose releases each support a single compiler minor version, or `js_of_ocaml-toplevel`. The opam-repository pin may also need bumping to include them (see [Managing Dependencies](#managing-dependencies)).
3. Rebuild with `make playground` and run `make smoke -C playground`.
4. Open a pull request with the change. The release and the pin follow as above.

### Deploying

Commits added on some branches are automatically deployed:

* `main` on <https://ocaml.org/>
* `staging` on <https://staging.ocaml.org/>

The deployment pipeline is managed in <https://github.com/ocurrent/ocurrent-deployer>, which listens to the `main` and `staging` branches and builds the site using the `Dockerfile` at the project's root. You can monitor the state of each deployment on [`deploy.ci.ocaml.org`](https://deploy.ci.ocaml.org/?repo=ocaml/ocaml.org).

In that repository, the OCaml.org deployments are declared in the `Ocaml_org` module of [`src/pipeline.ml`](https://github.com/ocurrent/ocurrent-deployer/blob/master/src/pipeline.ml):

* `main` is built into the `ocurrent/v3.ocaml.org-server:live` image and deployed as the `infra_www1` and `infra_www2` services on the `v3b.ocaml.org` host, which serves <https://ocaml.org/>.
* `staging` is built into the `ocurrent/v3.ocaml.org-server:staging` image and deployed as the `infra_www` service on the `v3c.ocaml.org` host, which serves <https://staging.ocaml.org/>.

The deployer behind `deploy.ci.ocaml.org` runs from the `live-ocaml-org` branch of `ocurrent-deployer`, not from its default branch, so a change to the pipeline only takes effect once it reaches `live-ocaml-org`.

The server side of the deployment is documented in the [OCaml infrastructure wiki](https://infra.ocaml.org/) ([`ocaml/infrastructure`](https://github.com/ocaml/infrastructure)), and the stacks that actually run on each host are defined in [`mtelvers/ansible`](https://github.com/mtelvers/ansible). Both hosts run Docker in swarm mode, so that the deployer can update the services with `docker service update`, and an Ansible playbook creates the `infra` stack, which is where the `infra_` prefix of the service names comes from. The front ends differ:

* Production (`v3b.ocaml.org`, [`www.ocaml.org.yml`](https://github.com/mtelvers/ansible/blob/master/www.ocaml.org.yml)): Hitch terminates TLS and forwards over the PROXY protocol to Varnish, which caches responses and balances requests between `www1` and `www2`. The Varnish configuration and the services' environment variables live in that file, so changing them takes a playbook run, not a merge here.
* Staging (`v3c.ocaml.org`, [`staging.ocaml.org.yml`](https://github.com/mtelvers/ansible/blob/master/staging.ocaml.org.yml)): Caddy terminates TLS, caches responses, and proxies to a single `www` service. Edge-caching behaviour therefore can't be checked on staging.

The wiki's [OCaml.org Deployment](https://infra.ocaml.org/www-ocaml-org.html) page predates this setup and still describes Caddy in production. The deployer itself runs on the `ci5.ocamllabs.io` host.

[`doc/DEPLOYMENT.md`](doc/DEPLOYMENT.md) gives the whole picture: each step from a push to running containers, what a request goes through in production and on staging, which repository controls which layer, every GitHub Actions workflow and external service, where other documentation is wrong, and where a change tends to get stuck.

To test the deployment locally, run the following commands:

```bash
docker build -t ocamlorg .
docker run -p 8080:8080  ocamlorg
```

This will build the Docker image and run a Docker container with the port `8080` mapped to the HTTP server.

With the Docker container running, visit the site at <http://localhost:8080/>.

To watch how a build behaves over many opam-repository updates, with realistic traffic and memory, CPU, GC, and latency recorded, see the server simulation in [`tool/sim/`](tool/sim/README.md).

The Docker images automatically build from the `main` and `staging` branches. They are then pushed to Docker Hub: <https://hub.docker.com/r/ocurrent/v3.ocaml.org-server>.

### Environment Variables

The following environment variables configure the server. They are defined in [`src/ocamlorg_web/lib/config.ml`](src/ocamlorg_web/lib/config.ml) and [`src/ocamlorg_package/lib/config.ml`](src/ocamlorg_package/lib/config.ml), where comments explain the reasoning behind each default.

The ones you typically override when running locally:

| Variable | Default | Description |
| -------- | ------- | ----------- |
| `OCAMLORG_HTTP_PORT` | `8080` | HTTP server port |
| `OCAMLORG_DOC_URL` | `https://dill.caelum.ci.dev/profiles/full/docs/` | Package documentation server URL (see [External Services](#external-services)) |
| `OCAMLORG_DOC_STATUS_URL` | `https://dill.caelum.ci.dev/profiles/full/` | Documentation build status server URL (see [External Services](#external-services)) |
| `OCAMLORG_REPO_PATH` | `~/.cache/ocamlorg/opam-repository` | Path to local opam-repository clone |
| `OCAMLORG_PKG_STATE_PATH` | `~/.cache/ocamlorg/package.state` | Path to package state cache file |
| `OCAMLORG_MANUAL_PATH` | `html-compiler-manuals` | Path to the OCaml compiler manual HTML files, a clone of [`ocaml-web/html-compiler-manuals`](https://github.com/ocaml-web/html-compiler-manuals) (relative to the working directory) |
| `OCAMLORG_MCP_ENABLED` | `false` | Enable the `/mcp` endpoint (the hosted MCP server) |

Tuning knobs, rarely changed in development:

| Variable | Default | Description |
| -------- | ------- | ----------- |
| `OCAMLORG_V2_PATH` | `data/v2` | Path to v2 data files |
| `OCAMLORG_OPAM_POLLING` | `3600` | Interval in seconds between runs of the package-state builder |
| `OCAMLORG_PACKAGE_BUILDER` | `ocamlorg-package-builder` | Package-state builder the server runs, looked up on `PATH` |
| `OCAMLORG_PACKAGE_BUILDER_NICE` | `19` | Niceness the builder runs at |
| `OCAMLORG_PACKAGE_BUILDER_TIMEOUT` | `1800` | Seconds after which a running builder is killed |
| `OCAMLORG_PACKAGE_BUILDER_OOM_SCORE_ADJ` | `1000` | `oom_score_adj` the builder raises itself to, so that the kernel kills it before the server if memory runs out |
| `OCAMLORG_PACKAGE_CACHES_TTL` | `3600` | Package cache time-to-live in seconds |
| `OCAMLORG_DOC_CACHE_MAX` | `1000` | Maximum entries in each documentation cache |
| `OCAMLORG_DOC_CACHE_MAX_BYTES` | `134217728` (128 MB) | Byte budget for each documentation cache |
| `OCAMLORG_DOC_NEGATIVE_TTL` | `60` | Time-to-live in seconds of cached "documentation missing" outcomes (a missing or unparseable sidebar or page) and of a `status.json` that could not be fetched or parsed; a missing `status.json` (404) is cached for `OCAMLORG_PACKAGE_CACHES_TTL` |
| `OCAMLORG_LATEST_DOC_VERSION_DEPTH` | `25` | How many versions to probe, newest first, when looking for the latest documented one |
| `OCAMLORG_MAX_DOC_FETCH_BYTES` | `52428800` (50 MB) | Maximum size of a single response from the documentation server |
| `OCAMLORG_DOC_FETCH_TIMEOUT` | `30` | Timeout in seconds of a single fetch from the documentation server |
| `OCAMLORG_MCP_RATE_LIMIT` | `300` | Per-IP request limit on `/mcp`, per window |
| `OCAMLORG_MCP_RATE_WINDOW` | `60` | Length in seconds of the `/mcp` rate-limit window |
| `OCAMLORG_MCP_TRUST_XFF` | `false` | Key the `/mcp` rate limit on `X-Forwarded-For`; enable only behind a proxy that sets it |
| `OCAMLORG_MCP_CACHE_TTL` | `300` | Time-to-live in seconds of cached `/mcp` responses |
| `OCAMLORG_MCP_CACHE_MAX` | `1024` | Maximum entries in the `/mcp` response cache |
| `OCAMLORG_MCP_CACHE_MAX_BYTES` | `33554432` (32 MB) | Byte budget of the `/mcp` response cache |
| `OCAMLORG_MCP_MAX_BODY` | `1048576` (1 MB) | Maximum `/mcp` request body size in bytes |
| `OCAMLORG_MCP_DOCS_CONCURRENCY` | `12` | Maximum docs-ci fetches at once for `/mcp`, over all calls; a value below 1 counts as 1 |

### Package Metadata and State

The server does not build an opam switch for the packages it displays, and it never runs `opam install` or compiles any package. All package information comes from a local git clone of [opam-repository](https://github.com/ocaml/opam-repository) at `OCAMLORG_REPO_PATH`, kept current by a periodic `git pull` (interval `OCAMLORG_OPAM_POLLING`).

A separate command, `ocamlorg-package-builder`, parses the opam files in that clone and computes the derived metadata — synopsis, authors, licence, dependencies, reverse dependencies, publication dates — entirely in memory. Reverse dependencies, for instance, come from inverting the parsed dependency graph, not from querying opam.

The result is serialised to the state file at `OCAMLORG_PKG_STATE_PATH` (`package.state`). The file is stamped with an internal version number; a file with another version is rebuilt from scratch.

`ocamlorg-package-builder STATE_PATH` (in `src/ocamlorg_package/builder/`) is one-shot: it brings the clone at `OCAMLORG_REPO_PATH` up to date, cloning it if it is missing, rebuilds the state saved at `STATE_PATH` if the clone has moved (re-reading only what changed where it can), writes it by renaming a new file over it, and exits with a non-zero status on failure. It links only the `ocamlorg_package_state` library, not the web server. The `Dockerfile` uses it to build the state shipped in the image.

The server never pulls opam-repository nor computes the state. At startup it loads the state file, then runs the builder (`OCAMLORG_PACKAGE_BUILDER`, at niceness `OCAMLORG_PACKAGE_BUILDER_NICE`) at once and every `OCAMLORG_OPAM_POLLING` seconds, one run at a time, and loads each new version of the file. The server passes the builder the opam-repository commit of the state it holds (`--commit`): when a poll finds the clone still at that commit, the builder exits without reading the state, which is most of what such a poll would otherwise cost. Once the clone is pulled, the builder raises its `oom_score_adj` (`OCAMLORG_PACKAGE_BUILDER_OOM_SCORE_ADJ`), so that if memory runs out the kernel kills the builder, not the server. If the builder fails, crashes or exceeds `OCAMLORG_PACKAGE_BUILDER_TIMEOUT`, the server keeps the state it has and tries again at the next poll.
So it does when a new version of the file can't be read; it then runs the builder without `--commit`, so that the builder reads the file and rebuilds it if needed, and loads the result. The log counts failures in a row and names the commit still served.

Code outside `src/ocamlorg_package/` reads a package only through the accessors of `Ocamlorg_package` (`synopsis`, `rev_deps`, …), one field at a time, never as a whole `Info.t` record, and lists of packages (`all_latest`, `search`) are cheap handles until a field is read. This keeps the state's in-memory layout private to the library, so it can move out of the OCaml heap ([#3901](https://github.com/ocaml/ocaml.org/issues/3901)) without changing its callers.

The only package artefacts that come from elsewhere are the rendered documentation pages, which are fetched from an external server — see [External Services](#external-services) below.

### External Services

#### Package Documentation

The package documentation pages displayed under `/p/<package>/<version>/doc/` are not generated by the OCaml.org server itself. Instead, they are fetched from an external documentation server.

This documentation is generated by [ocaml-docs-ci](https://github.com/ocurrent/ocaml-docs-ci), an OCurrent pipeline that builds documentation for all opam packages using [odoc](https://github.com/ocaml/odoc). The pipeline runs on a server called "dill" and the generated documentation is served at `https://dill.caelum.ci.dev/profiles/full/docs/`.

The same server also reports the documentation build status of each package version at `https://dill.caelum.ci.dev/profiles/full/`. The OCaml.org server links to these status pages when documentation is missing or failed to build.

Both URLs can be configured via the `OCAMLORG_DOC_URL` and `OCAMLORG_DOC_STATUS_URL` environment variables if you need to point to a different documentation server (e.g., for testing or staging).

### Staging Pull Requests

We [aim to keep the `staging` branch as close as possible to the `main`
branch](doc/FOR_MAINTAINERS.md#how-we-maintain-the-staging-branch), with only a few PRs added on top of it.

The maintainers will add your pull request to `staging` if it is worthwhile
to do so. For example, documentation PRs or new features where we need testing
and feedback from the community will generally be live on `staging` for a while
before they get merged.

How maintainers add pull requests to `staging`, remove them, and push to contributors' forks is described in [`doc/FOR_MAINTAINERS.md`](doc/FOR_MAINTAINERS.md). Staging deploys currently fail, see [Staging Outage](doc/DEPLOYMENT.md#staging-outage).

### Managing Dependencies

OCaml.org is using an opam switch that is local and bound to a pinned commit in `opam-repository`. This is intended to protect the build from upstream regressions. The opam repository commit is specified in the following files:

```text
Makefile
playground/Makefile
Dockerfile
.devcontainer/Dockerfile
dune-workspace
.github/workflows/ci.yml
.github/workflows/debug-ci.yml
.github/workflows/playground.yml
.github/workflows/release-playground.yml
.github/workflows/release-scraper.yml
.github/workflows/sync-attribution.yml
```

When bringing up OCaml.org to a newer pin, the commit hash found in those files must be changed all at once. Check with `git grep <old-commit-hash>` that none is left.

The other pins (forks, unreleased commits, base images, tool versions) and the upstream issues that hold them in place are listed in [`UPSTREAM.md`](UPSTREAM.md).

#### Choosing the Pin Commit

`Dockerfile` and `.devcontainer/Dockerfile` both derive from an `ocaml/opam` base image (see their `FROM` lines), which bundles a full clone of opam-repository frozen at some tip. They select the pin with `git reset --hard <sha>` **without** a `git fetch`, so the commit must already be present in that bundled clone:

* **At or below the base image's tip**, the commit is in local history, and the reset works without any network fetch. This is the fast path, and it matters because these images are rebuilt frequently.
* **Beyond the base image's tip**, the reset fails with `Could not parse object`. This only surfaces in the `deployability` check, not in GitHub Actions, where `setup-ocaml` fetches the commit directly. Recovering requires prepending `git fetch origin <sha> &&` to the reset, which costs a full opam-repository download on every build.

So the default is to pin to the base image's current opam-repository tip. Find it with the following commands, substituting the images named in the two `FROM` lines (`.devcontainer/Dockerfile` pins its base image by digest, so a digest update must also keep the pin at or below the new image's tip):

```bash
docker run --rm ocaml/opam:debian-13-ocaml-5.5 sh -c 'cd ~/opam-repository && git rev-parse HEAD'    # Dockerfile
docker run --rm ocaml/opam:debian-13-ocaml-5.5@sha256:<digest> sh -c 'cd ~/opam-repository && git rev-parse HEAD'    # .devcontainer/Dockerfile
```

Take `<digest>` from the `FROM` line of `.devcontainer/Dockerfile`: running the tag alone reports the tip of the newest image, not of the pinned one. Both files use the same image name, but the devcontainer's digest is frozen while the production tag moves weekly, so the two base images can sit at different tips: pick a commit at or below the **older** of the two. To move the pin past the devcontainer's tip, bump its digest in the same change. Only pin beyond the tip (and add the `git fetch`) if you need a package version newer than the base image snapshot.

#### Updating the Local Switch

Once the opam repo pin is updated, the local switch must be updated using the following command:

```sh
opam repo set-url pin git+https://github.com/ocaml/opam-repository#<commit-hash>
```

Where `<commit-hash>` is the pinned hash specified in the files mentioned above.

`set-url` fetches the new commit. Then install what it requires:

```sh
opam install --deps-only --with-test .
```

Do not run `opam upgrade`. The switch holds the dependencies of `ocamlorg`, not `ocamlorg` itself, so `opam upgrade` does not see the bounds in `ocamlorg.opam`, such as `"lwt" {< "6.1.3"}`, and upgrades past them. `opam install --deps-only` follows the bounds, but keeps every installed version that still satisfies them. CI, the production image, and the devcontainer resolve the dependencies afresh at the pin, so they get the newest versions the bounds allow. To match them, recreate the switch: `rm -rf _opam && make switch`.

The playground's switch, `playground/_opam`, uses the same `pin` repository. Refresh it too, with `opam install --deps-only --switch=./playground ./playground`, or recreate it as in [Bumping the Playground Compiler](#bumping-the-playground-compiler).

OCamlFormat is pinned independently: if you upgrade it, update its version together in `.ocamlformat`, `Makefile`, `.devcontainer/Dockerfile`, `.github/workflows/ci.yml`, and `.github/workflows/debug-ci.yml`. Pin it in the switch, as the devcontainer does, so that no other change replaces it: `opam pin add -yn ocamlformat 0.29.0 && opam pin add -yn ocamlformat-lib 0.29.0`.

### Handling the Tailwind CSS

The site uses the Tailwind CSS framework. The Tailwind binary is pulled from its GitHub [repo](https://github.com/tailwindlabs/tailwindcss). Download is performed by Dune during the build. When working on a local switch for hacking, you don't want `dune clean` to delete this binary. Just do `dune install tailwind` to have it installed in the local switch.

## Architecture

OCaml.org is a [Dream](https://github.com/camlworks/dream) web application. It separates data (YAML and Markdown), code generation, and rendering. The stack is based on Lwt, since Dream only supports Lwt: please don't introduce Eio dependencies.

### Data Flow

1. **Content** lives in `data/` as YAML and Markdown files (tutorials, books, jobs, events, etc.).
2. **The data packer** (`tool/data-packer/`) packs the YAML and Markdown into a binary blob, `data.bin`, at build time. Its design is described in [`tool/data-packer/DESIGN.md`](tool/data-packer/DESIGN.md).
3. The blob is embedded in the server executable with an `.incbin` assembly directive. [`src/ocamlorg_data/data.ml`](src/ocamlorg_data/data.ml) deserialises it with `Marshal`, once, when the module is loaded, and exposes hand-written accessor modules (`Book`, `Changelog`, …). The types are defined in [`src/ocamlorg_data/data_intf.ml`](src/ocamlorg_data/data_intf.ml).
4. **The frontend** (`src/ocamlorg_frontend/`) renders pages from `.eml` templates.
5. **The web server** (`src/ocamlorg_web/`) handles routing and serves the site.
6. **The data scraper** (`tool/data-scrape/`) fetches external content: OCaml Planet feeds, videos, platform releases, and opam build results.

### EML Templates

Pages are written as `.eml` files in `src/ocamlorg_frontend/pages/`, preprocessed by Dream's [templating preprocessor](https://camlworks.github.io/dream/#templates). They mix OCaml and HTML: `<%s expr %>` inserts an escaped string, and `<% code %>` embeds OCaml code.

### Working With `data/`

The data packer enforces the structure of `data/` through the types in `src/ocamlorg_data/data_intf.ml`, so a malformed file fails the build. A few checks run when the server loads the data instead: every tutorial section has a tutorial, a latest and an LTS release are marked, and the books and exercises featured on `/docs` exist (`Data.Learn` in `src/ocamlorg_data/data.ml`). A mistake there passes `make build` but stops the server at startup and fails `make test`. After editing, `make build` repacks `data.bin`. In addition:

* **Files in `data/` must be UTF-8 without a byte-order mark.** The packer fails the build otherwise, and the scrapers replace invalid UTF-8 in remote text with U+FFFD before writing.
* **Code blocks in `data/tutorials/` and `data/exercises/` are tests.** mdx runs the `ocaml`, `sh` and `bash` fences of the files listed in `data/tutorials/dune` and of every exercise; `make test_code_examples` runs them, `opam exec -- dune promote` accepts changed output after you have reviewed the diff, and `make mdx-coverage` shows what is covered. The authoring rules (only column-0 fences count, `shell` blocks are not run, toplevel continuation lines need two spaces of indentation, fenced blocks inside HTML comments still execute, a skip needs a reason in the comment above it) are in [Tutorials and Exercises](CONTRIBUTING.md#content-tutorial). A listed file must keep at least one live block or `tool/check-mdx-coverage.sh` fails the build.
* **YAML syntax errors name the file, not the line.** The YAML parser reports no position ([avsm/ocaml-yaml#36](https://github.com/avsm/ocaml-yaml/issues/36)). To find the line, run [yamllint](https://github.com/adrienverge/yamllint) with its style rules turned off: `yamllint -d '{rules: {}}' data/<file>.yml` for a YAML file, or `sed -n '1,/^---$/p' data/<file>.md | yamllint -d '{rules: {}}' -` for the front matter of a Markdown file (the line numbers are the file's).
* **Don't hand-edit scraped content.** `data/planet/` (except `data/planet/-individual_external_links/`), `data/video-watch.yml`, `data/video-youtube.yml`, `data/platform_releases/`, and `data/opam_health.yml` are machine-managed: the scrape workflows open pull requests against them, and manual edits get overwritten.
* **Don't touch `data/attribution.jsonl` in pull requests.** It is updated after merging, see [`tool/attribution`](tool/attribution/README.md).
* **When you rename or remove content, update [`asset/llms.txt`](asset/llms.txt) too.** It hardcodes `ocaml.org` links whose slugs derive from each page's `title:` or `id:` (not its filename), and CI doesn't check them.

### CI Workflows

Two workflows gate every pull request:

* [`ci.yml`](.github/workflows/ci.yml) builds and tests the project on Ubuntu and macOS, and checks `make fmt`.
* [`markdown-lint.yml`](.github/workflows/markdown-lint.yml) lints the changed Markdown files.

The others are automation. `scrape-planet.yml`, `scrape-platform-releases.yml`, and `scrape-opam-health.yml` (build results from check.ci.ocaml.org) run daily, and `sync-attribution.yml` runs after each merge that touches a tutorial or tool page. Each keeps a single rolling pull request open on a `bot/<area>` branch (`bot/planet`, `bot/platform`, `bot/opam-health`, `bot/attribution`). Its commit subject, which is also the pull request title, reads `<area>: <what changed>`, for instance `planet: 4 posts (effects, eio, …), 2 videos`. `release-scraper.yml` rebuilds the scraper binary when `tool/`, `src/`, or build files change on `main`. `devcontainer.yml` publishes the [development image](#devcontainer-and-cloud-sessions) when `.devcontainer/` or `ocamlorg.opam` change.

## Repository Structure

The following snippet describes the repository structure:

```text
.
├── asset/
|   The static assets served by the site.
│
├── data/
|   Data used by OCaml.org in Yaml and Markdown format.
│
├── playground/
│   The source of the OCaml Playground (its built assets are downloaded, see playground/release)
│
├── src
│   ├── global
│   │   Project wide definitions
│   │
│   ├── ocamlorg_data
│   │   Accessor layer over the packed `data/` blob (`data.bin`); types defined in `data_intf.ml`.
│   │
│   ├── ocamlorg_frontend
│   │   All of the front-end code primarily using .eml files (OCaml + HTML).
│   │
│   ├── ocamlorg_package
│   │   Package data for the web layer: the package state (`state/`, which reads the local opam-repository clone and computes package metadata such as stats, dependencies and rev deps, cached to `package.state`), the `ocamlorg-package-builder` command that rebuilds it (`builder/`), and documentation lookups (`lib/`). No packages are built or installed.
│   │
│   ├── ocamlorg_static
│   │   Static file serving.
│   │
│   └── ocamlorg_web
│       The main entry-point of the server.
│
├── test/
│   Load tests.
│
├── tool/
│   ├── attribution
│   │   Maintains the "Authors and history" records of tutorials and tool pages.
│   │
│   ├── data-packer
│   │   Packs YAML/Markdown data from `data/` into the `data.bin` binary blob.
│   │
│   ├── data-scrape
│   │   Scraper for external content (planet feeds, videos, platform releases,
│   │   opam build results from check.ci.ocaml.org).
│   │
│   ├── sim
│   │   Accelerated, instrumented simulation of the server: replays opam-repository
│   │   history and traffic into the Docker image (see `tool/sim/README.md`).
│   │
│   ├── static-file-digest
│   │   Static file digest utility.
│   │
│   ├── tailwind
│   │   Tailwind CSS binary download and integration.
│   │
│   └── voodoo_serialize
│       Serialization tool for package documentation.
│
├── dune
├── dune-project
│   Dune file used to mark the root of the project and define project-wide parameters.
│   For the documentation of the syntax, see https://dune.readthedocs.io/en/stable/dune-files.html#dune-project.
│
├── ocamlorg.opam
├── ocamlorg.opam.template
│   opam package definitions.
│
├── CONTRIBUTING.md
│
├── Dockerfile
│   Dockerfile used to build and deploy the site in production.
│
├── LICENSE
├── LICENSE-3RD-PARTY
│   Licenses of the source code, data and vendored third-party projects.
│
├── Makefile
│   `Makefile` containing common development commands.
│
├── README.md
│
├── HACKING.md
│
├── doc/
│   Maintainer documentation.
│
└── tailwind.config.js
    Configuration used by TailwindCSS to generate the CSS file for the site.
```
