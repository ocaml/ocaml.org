(* Syntax highlighting does not depend on the case of a code block's
   language. *)

let render md =
  Data_packer.Markdown.Content.(
    of_string md |> render ~syntax_highlighting:true)

let block lang lines =
  "```" ^ lang ^ "\n" ^ String.concat "\n" lines ^ "\n```\n"

let same_as_lowercase name lang lines =
  Alcotest.(check string)
    name
    (render (block (String.lowercase_ascii lang) lines))
    (render (block lang lines))

let language_case () =
  (* hilite 0.6.0 raises Invalid_argument "OCaml MDX mode" on this one. *)
  same_as_lowercase "toplevel session" "OCaml"
    [ "# let x = \"a\" ^"; "  \"b\";;"; "val x : string = \"ab\"" ];
  same_as_lowercase "error location" "OCaml"
    [
      "# 1 + \"a\";;";
      "Line 1, characters 4-7:";
      "Error: This constant has type string but an expression was expected of \
       type";
      "         int";
    ];
  same_as_lowercase "with attributes" "OCaml env=main"
    [ "# 1;;"; "- : int = 1" ];
  same_as_lowercase "not a toplevel session" "OCaml" [ "let x = 1" ];
  same_as_lowercase "another language" "Dune" [ "(library (name foo))" ]

let () =
  Alcotest.run "Highlight"
    [
      ( "language",
        [ Alcotest.test_case "case of the language" `Quick language_case ] );
    ]
