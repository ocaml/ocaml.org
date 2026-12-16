(* Loads the libraries of the tutorial step in examples/functors/10-scan-left-utop into
   the mdx environment functors-scan-left, as `dune utop` does for a reader.
   mdx evaluates every prelude before the first block of every file, so this
   only acts when testing 1ms_01_functors.md, and no shell block may run in
   that step's directory. *)
#directory "+compiler-libs";;

let () =
  let step = "examples/functors/10-scan-left-utop" in
  if
    Array.exists (fun a -> Filename.basename a = "1ms_01_functors.md") Sys.argv
    && not
         (Toploop.use_output Format.err_formatter
            ("dune ocaml top --root " ^ step))
  then failwith ("dune ocaml top failed in " ^ step)
