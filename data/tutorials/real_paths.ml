(* mdx runs its toplevel with -short-paths, so it prints types and #show
   output with the shortest path in scope (`'a t`, `dalet`) where the `ocaml`
   and `utop` toplevels print the real one (`'a option`, `Exeter.dalet`).
   Restore the toplevels' default, so the output in the tutorials is what a
   reader sees. The setting is global to the process: it covers every mdx
   environment of a file. *)
#directory "+compiler-libs";;
let () = Clflags.real_paths := true
