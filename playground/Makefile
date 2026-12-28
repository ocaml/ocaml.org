# The OCaml version the playground runs. This is the only place it is set:
# the CI workflow reads it from here, and the opam solver checks that the
# playground's dependencies (js_of_ocaml-toplevel, merlin-lib) support it.
COMPILER=5.5.2

# The playground has its own local switch, separate from the server's. Name it
# explicitly: an OPAMSWITCH inherited from the environment would otherwise
# select another switch.
SWITCH ?= --switch=$(CURDIR)

.PHONY: create_switch
create_switch: pin_repo ## Create switch
	opam switch create . $(COMPILER) --no-install --repos pin

# deps stops unless the switch selects pin, as in the root Makefile.
.PHONY: deps
deps: ## Install the development dependencies, or update them to the pin
	@opam repo list $(SWITCH) --short | grep -qx pin \
	  || { echo "make deps: no switch here selects the pin repository; run make switch" >&2; exit 1; }
	$(MAKE) pin_repo
	opam install $(SWITCH) . --deps-only -y
	$(MAKE) toplevel-client

# The switch selects the server's repository named pin (see pin_repo in the
# root Makefile).
.PHONY: pin_repo
pin_repo:
	$(MAKE) -C .. pin_repo

# js_of_ocaml-toplevel builds its worker_lwt_client library only if lwt and
# js_of_ocaml-ppx are installed first, but it does not depend on js_of_ocaml-ppx,
# so opam may build the two in parallel and silently skip the library.
# Reinstall js_of_ocaml-toplevel when that happened. CI, which uses the
# setup-ocaml switch, runs this with SWITCH= (the current switch).
.PHONY: toplevel-client
toplevel-client:
	opam exec $(SWITCH) -- ocamlfind query js_of_ocaml-toplevel.worker_lwt_client >/dev/null 2>&1 \
	  || opam reinstall $(SWITCH) -y js_of_ocaml-toplevel

.PHONY: switch
switch: create_switch ## Create an opam switch and install development dependencies
	$(MAKE) deps

.PHONY: build
build:
	opam exec $(SWITCH) -- dune build --root . --profile=release

# npm ci runs only when the lockfile changed: it deletes node_modules, which
# restarts a server running under `make watch`.
.PHONY: smoke
smoke: ## Run the headless-browser smoke test against asset/
	cd test && { test node_modules/.package-lock.json -nt package-lock.json \
	  || npm ci --no-audit --no-fund; } && node smoke.mjs

.PHONY: fmt
fmt: ## Format the codebase with ocamlformat
	opam exec $(SWITCH) -- dune build --root . --auto-promote @fmt
