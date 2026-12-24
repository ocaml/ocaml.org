(lang dune 3.15)

(name ocamlorg)

(documentation "https://ocaml.github.io/ocaml.org/")

(source
 (github ocaml/ocaml.org))

(license ISC)

(authors
 "Thibaut Mattio"
 "Lucas Pluvinage"
 "Patrick Ferris"
 "Ashish Agarwal"
 "Kanishka Azimi"
 "Richard Davison"
 "Jiae Kam")

(maintainers "Thibaut Mattio" "Patrick Ferris")

(generate_opam_files true)

(using mdx 0.2)

(package
  (name tailwindcss) (allow_empty))

(package
 (name ocamlorg)
 (synopsis "Official OCaml website")
 (description
  "This repository contains the server that serves the official OCaml website at https://ocaml.org.")
 (depends
  (ocaml
   (>= 5.2.0))
  cohttp
  cohttp-lwt
  cohttp-lwt-unix
  bos
  crunch
  (dream
   (>= 1.0.0~alpha8))
  dream-accept
  dream-encoding
  (graphql
   (>= 0.14.0))
  fpath
  fmt
  logs
  (cmarkit
   (>= 0.2.0))
  (uucp
   (>= 15.0.0))
  opam-format
  (timedesc
   (>= 2.0.0))
  yojson
  ; Upper bound until ocsigen/lwt#1172 is fixed: see UPSTREAM.md.
  (lwt
   (< 6.1.3))
  (hilite
   (>= 0.6.0))
  (river
   (>= 0.6))
  syndic
  (alcotest :with-test)
  (mdx
   (and
    :with-test
    (>= 1.10.0)))
  (sexplib :with-test)
  (ppx_deriving :with-test)
  ; tools/data-packer
  ppx_deriving_yaml
  yaml
  ppx_import
  ezjsonm
  markup
  ptime
  ppx_deriving_yojson
  repr
  ppx_repr
  (cmdliner
   (>= 1.1.0))
  xmlm
  uri
  ; tools/data-packer (experimental)
  re))

(dialect
 (name eml)
 (implementation
  (extension eml)
  (preprocess
   (run
    %{bin:dream_eml}
    %{input-file}
    --workspace %{workspace_root}
    --stdout))))
