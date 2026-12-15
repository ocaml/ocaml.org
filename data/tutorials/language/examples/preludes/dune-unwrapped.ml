(* Loads the libraries of the tutorial step in examples/dune/8-unwrapped-utop into
   the mdx environment dune-unwrapped, as `dune utop` does for a reader.
   mdx evaluates every prelude before the first block of every file, so this
   only acts when testing 1ms_03_dune.md, and no shell block may run in
   that step's directory. *)
#directory "+compiler-libs";;

let () =
  let step = "examples/dune/8-unwrapped-utop" in
  if
    Array.exists (fun a -> Filename.basename a = "1ms_03_dune.md") Sys.argv
    && not
         (Toploop.use_output Format.err_formatter
            ("dune ocaml top --root " ^ step))
  then failwith ("dune ocaml top failed in " ^ step)
