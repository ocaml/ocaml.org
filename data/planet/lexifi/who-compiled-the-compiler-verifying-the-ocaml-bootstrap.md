---
title: Who compiled the compiler? Verifying the OCaml bootstrap
description: "The OCaml compiler is written in OCaml. To build it, you need an OCaml
  compiler, which presents a chicken-and-egg problem. To sidestep this difficulty,
  the repository contains a binary version of the OCaml compiler, boot/ocamlc, the
  \u201Cbootstrap compiler\u201D. This binary compiler is used to build the current
  compiler from its source code."
url: https://www.lexifi.com/blog/ocaml/ocaml-bootstrap-check/
date: 2026-12-08T00:00:00-00:00
preview_image:
authors:
- LexiFi
source:
ignore:
keywords:
- bootstrap
- compiler
- constructors
- disambiguation
- double-compiling
- gib
- interpreter
- marshalling
- stage
- type checker
---

<p>The OCaml compiler is written in OCaml. To build it, you need an OCaml compiler,
which presents a chicken-and-egg problem. To sidestep this difficulty, the
repository contains a binary version of the OCaml compiler, <code>boot/ocamlc</code>, the
“bootstrap compiler”. This binary compiler is used to build the current compiler
from its source code. The bootstrap compiler typically lags behind the current
compiler. The only requirement is that it should understand the subset of the
language used by the current compiler source code. It does not need to
understand the full language accepted by the current compiler.</p>
