(* Loads the libraries of the tutorial step in examples/first-program/3-en
   into the mdx environment first-program-en, as `dune utop` does for a
   reader. mdx evaluates every prelude before the first block of every file,
   so this only acts when testing 1_02_your_first_ocaml_program.md, and the
   step is already built when that file's shell blocks run in it. *)
#directory "+compiler-libs";;

let () =
  let step = "examples/first-program/3-en" in
  if
    Array.exists
      (fun a -> Filename.basename a = "1_02_your_first_ocaml_program.md")
      Sys.argv
    && not
         (Toploop.use_output Format.err_formatter
            ("dune ocaml top --root " ^ step))
  then failwith ("dune ocaml top failed in " ^ step)
