(* Loads the libraries of the tutorial step in examples/modules/3-exeter-utop into
   the mdx environment modules-exeter, as `dune utop` does for a reader.
   mdx evaluates every prelude before the first block of every file, so this
   only acts when testing 1ms_00_modules.md, and no shell block may run in
   that step's directory. *)
#directory "+compiler-libs";;

let () =
  let step = "examples/modules/3-exeter-utop" in
  if
    Array.exists (fun a -> Filename.basename a = "1ms_00_modules.md") Sys.argv
    && not
         (Toploop.use_output Format.err_formatter
            ("dune ocaml top --root " ^ step))
  then failwith ("dune ocaml top failed in " ^ step)
