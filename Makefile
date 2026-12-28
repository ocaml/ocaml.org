.DEFAULT_GOAL := all

# The opam-repository commit the dependencies come from, here and in the
# playground. Every place that pins it changes with it (see "Managing
# Dependencies" in HACKING.md).
OPAM_REPO = git+https://github.com/ocaml/opam-repository\#8741c42d861c325d590cd12444fea554e253721d

# Pinned on its own (see "Before Submitting a PR" in HACKING.md).
OCAMLFORMAT = 0.29.0

# deps names the local switch explicitly: an OPAMSWITCH inherited from the
# environment would otherwise select another switch. The build targets leave
# the choice to opam, since CI runs them on its own switch.
SWITCH ?= --switch=$(CURDIR)

.PHONY: help
help: ## Show this help message (list common targets)
	@awk 'BEGIN {FS = ":.*## "; printf "Run a target with: make <target>\n\nCommon targets:\n"} /^[a-zA-Z_-]+:.*## / {printf "  \033[36m%-16s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

.PHONY: all
all: playground-fetch ## Build the project (default target)
	opam exec -- dune build --root .

# deps stops unless the switch selects pin, before pin_repo moves that global
# repository. Otherwise, it would install from the switch's own repositories,
# or, with no switch, clone opam-repository and then fail.
.PHONY: deps
deps: ## Install the development dependencies, or update them to the pin
	@opam repo list $(SWITCH) --short | grep -qx pin \
	  || { echo "make deps: no switch here selects the pin repository; run make switch" >&2; exit 1; }
	$(MAKE) pin_repo
	opam pin add $(SWITCH) -yn ocamlformat $(OCAMLFORMAT)
	opam pin add $(SWITCH) -yn ocamlformat-lib $(OCAMLFORMAT)
	opam install $(SWITCH) -y merlin ocamlformat ocaml-lsp-server utop
	opam install $(SWITCH) -y --deps-only --with-test .

# release-playground.yml reads the compiler version from the opam switch
# create line below.
.PHONY: create_switch
create_switch: pin_repo ## Create switch and pinned opam repo
	opam switch create . 5.5.2 --no-install --repos pin

.PHONY: switch
switch: create_switch ## Create an opam switch and install development dependencies
	$(MAKE) deps

# opam keeps OPAM_REPO as a global repository named pin, which the
# playground's switch selects too. Add pin, or point it at OPAM_REPO when it
# points elsewhere: opam then refuses to create a switch with --repos pin=<url>.
.PHONY: pin_repo
pin_repo:
	url=$$(opam repo list --all | awk '$$1 == "pin" { print $$2 }'); \
	if [ -z "$$url" ]; then opam repo add --dont-select pin '$(OPAM_REPO)'; \
	elif [ "$$url" != '$(OPAM_REPO)' ]; then opam repo set-url pin '$(OPAM_REPO)'; fi

.PHONY: lock
lock: ## Generate a lock file
	opam lock -y .

.PHONY: build
build: playground-fetch ## Build the project, including non installable libraries and executables
	opam exec -- dune build --root .

.PHONY: playground
playground: ## Build the OCaml Playground
	rm -f playground/.asset-release
	make build -C playground

# The server build reads playground/asset/. It is not in git: this downloads the
# release pinned in playground/release, unless playground/asset/ already holds
# it or a local build. FORCE=1 replaces a local build.
.PHONY: playground-fetch
playground-fetch: ## Download the prebuilt playground assets
	playground/fetch.sh $(if $(FORCE),--force)

.PHONY: install
install: all ## Install the packages on the system
	opam exec -- dune install --root .

.PHONY: start
start: all ## Run the produced executable
	opam exec -- dune exec src/ocamlorg_web/bin/main.exe

.PHONY: test
test: playground-fetch ## Run the unit tests
	opam exec -- dune build --root . @runtest

.PHONY: test_code_examples
test_code_examples: ## Checks exercices and tutorials code blocks
	opam exec -- dune runtest data

.PHONY: mdx-coverage
mdx-coverage: ## Report which tutorial and exercise code blocks mdx tests
	sh tool/check-mdx-coverage.sh --report data/tutorials/dune data/exercises/dune

.PHONY: clean
clean: ## Clean build artifacts and other generated files
	opam exec -- dune clean --root .

.PHONY: fmt
fmt: ## Format the codebase with ocamlformat
	opam exec -- dune build --root . --auto-promote @fmt

.PHONY: watch
watch: playground-fetch ## Watch for the filesystem and rebuild on every change
	opam exec -- dune build @run -w --force --no-buffer

.PHONY: utop
utop: ## Run a REPL and link with the project's libraries
	opam exec -- dune utop --root . . -- -implicit-bindings

SCRAPE ?= opam exec -- dune exec --root . tool/data-scrape/bin/scrape.exe --

.PHONY: scrape_ocaml_planet
scrape_ocaml_planet:
	$(SCRAPE) planet --with-videos \
	  $(if $(COMMIT_FILE),--commit-file $(COMMIT_FILE)) \
	  $(if $(REPORT_FILE),--report-file $(REPORT_FILE))

.PHONY: scrape_platform_releases
scrape_platform_releases:
	$(SCRAPE) platform_releases $(if $(COMMIT_FILE),--commit-file $(COMMIT_FILE)) \
	                            $(if $(REPORT_FILE),--report-file $(REPORT_FILE))

.PHONY: scrape_opam_health
scrape_opam_health: ## Scrape check.ci.ocaml.org build results into data/opam_health.yml
	$(SCRAPE) opam_health $(if $(COMMIT_FILE),--commit-file $(COMMIT_FILE)) \
	                      $(if $(REPORT_FILE),--report-file $(REPORT_FILE))

ATTRIBUTION ?= opam exec -- dune exec --root . tool/attribution/bin/main.exe --

# Seeding stamps every record at HEAD, which must be a commit of main: a squash
# merge would discard a branch commit and leave the records unreachable.
.PHONY: attribution-seed
attribution-seed: ## Re-seed every record from full history (on an up-to-date main checkout)
	git fetch --quiet origin main
	@git merge-base --is-ancestor HEAD origin/main || { \
	  echo "attribution-seed: HEAD is not on origin/main; run it from e.g. \`git switch --detach origin/main\`" >&2; exit 1; }
	$(ATTRIBUTION) seed

.PHONY: attribution-check
attribution-check: ## Local full-history check: fail if the committed store is stale
	$(ATTRIBUTION) check

.PHONY: docker
docker: ## Generate docker container
	docker build -f Dockerfile . -t ocamlorg:latest
