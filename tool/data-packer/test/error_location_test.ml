(* Toplevel error locations rendered as underlines. The sessions are what mdx
   records with OCaml 5.5, except for the locations mdx could not record
   (outside the phrase, past the line, empty, in column 0, after two phrases on
   one line) and the continuation line indented by a tab, which mdx rewrites
   with two spaces. mdx records columns one higher than the toplevel prints them
   (realworldocaml/mdx#492). *)

let render md =
  Data_packer.Markdown.Content.(
    of_string md |> render ~syntax_highlighting:true)

(* The text of [html]: tags removed, character references decoded. *)
let text html =
  let html =
    Re.replace_string
      (Re.compile
         (Re.seq
            [ Re.char '<'; Re.rep (Re.compl [ Re.char '>' ]); Re.char '>' ]))
      ~by:"" html
  in
  List.fold_left
    (fun s (entity, c) ->
      Re.replace_string (Re.compile (Re.str entity)) ~by:c s)
    html
    [ ("&lt;", "<"); ("&gt;", ">"); ("&quot;", "\""); ("&amp;", "&") ]

(* The underlined text of [html], one string per run of adjacent underlined
   characters, whatever highlighting spans they are in. A newline is never
   underlined, so it ends a run. *)
let underlined html =
  let opening = "<span class='ocaml-error-location'>" in
  let n = String.length html in
  let runs = ref [] and run = Buffer.create 16 in
  let end_run () =
    if Buffer.length run > 0 then (
      runs := text (Buffer.contents run) :: !runs;
      Buffer.clear run)
  in
  let rec loop i inside =
    if i < n then
      if html.[i] = '<' then
        let j = String.index_from html i '>' + 1 in
        let tag = String.sub html i (j - i) in
        if tag = opening then loop j true
        else if inside && tag = "</span>" then loop j false
        else loop j inside
      else (
        if inside then Buffer.add_char run html.[i] else end_run ();
        loop (i + 1) inside)
  in
  loop 0 false;
  end_run ();
  List.rev !runs

(* [html] without the text hidden for screen readers. *)
let visible html =
  Re.replace_string
    (Re.compile
       (Re.seq
          [
            Re.str "<span class='sr-only'>";
            Re.rep (Re.compl [ Re.char '<' ]);
            Re.str "</span>";
          ]))
    ~by:"" html

let block lines = "```ocaml\n" ^ String.concat "\n" lines ^ "\n```\n"

(* The block of [lines] renders with [underlines] underlined, the lines of
   [hidden] hidden, and the lines of [corrected] corrected. Each [(line, text)]
   of [hidden] or [corrected] is a line of [lines], with mdx's columns, and the
   text that replaces it, with the toplevel's: a screen reader reads it in place
   of a hidden line, and everyone sees it in place of a corrected one. Hilite
   ends the last line with a newline, and Cmarkit adds one after the block. *)
let check ?(corrected = []) name ~hidden ~underlines lines =
  let html = render (block lines) in
  Alcotest.(check (list string))
    (name ^ ": underlined") underlines (underlined html);
  let replace pairs l = Option.value ~default:l (List.assoc_opt l pairs) in
  let kept = List.filter (fun l -> not (List.mem_assoc l hidden)) lines in
  Alcotest.(check string)
    (name ^ ": visible text")
    (String.concat "\n" (List.map (replace corrected) kept) ^ "\n\n")
    (text (visible html));
  Alcotest.(check string)
    (name ^ ": text read")
    (String.concat "\n"
       (List.map (fun l -> replace corrected (replace hidden l)) lines)
    ^ "\n\n")
    (text html)

let unchanged name lines = check name ~hidden:[] ~underlines:[] lines

let one_line () =
  check "type error"
    ~hidden:[ ("Line 1, characters 5-8:", "Line 1, characters 4-7:") ]
    ~underlines:[ "\"a\"" ]
    [
      "# 1 + \"a\";;";
      "Line 1, characters 5-8:";
      "Error: This constant has type string but an expression was expected of \
       type";
      "         int";
    ];
  check "warning, then a value"
    ~hidden:[ ("Line 1, characters 9-10:", "Line 1, characters 8-9:") ]
    ~underlines:[ "x" ]
    [
      "# let g ?(x = 0) = x;;";
      "Line 1, characters 9-10:";
      "Warning 16 [unerasable-optional-argument]: this optional argument \
       cannot be erased.";
      "";
      "val g : ?x:int -> int = <fun>";
    ];
  check "columns count bytes"
    ~hidden:[ ("Line 1, characters 5-9:", "Line 1, characters 4-8:") ]
    ~underlines:[ "\"é\"" ]
    [
      "# 1 + \"é\";;";
      "Line 1, characters 5-9:";
      "Error: This constant has type string but an expression was expected of \
       type";
      "         int";
    ]

let continued () =
  check "location on a continuation line"
    ~hidden:[ ("Line 4, characters 3-7:", "Line 4, characters 2-6:") ]
    ~underlines:[ "else" ]
    [
      "# if true then";
      "    print_endline \"A\";";
      "    print_endline \"C\"";
      "  else";
      "    print_endline \"B\";;";
      "Line 4, characters 3-7:";
      "Error: Syntax error";
    ];
  check "range over several lines"
    ~hidden:[ ("Lines 2-3, characters 3-6:", "Lines 2-3, characters 2-5:") ]
    ~underlines:[ "\"a\" ^"; "  \"b\"" ]
    [
      "# let x : int =";
      "  \"a\" ^";
      "  \"b\";;";
      "Lines 2-3, characters 3-6:";
      "Error: This expression has type string but an expression was expected \
       of type";
      "         int";
    ]

let several_phrases () =
  check "lines removed before a later phrase"
    ~hidden:
      [
        ("Line 1, characters 1-2:", "Line 1, characters 0-1:");
        ("Line 1, characters 9-10:", "Line 1, characters 8-9:");
      ]
    ~underlines:[ "y"; "y" ]
    [
      "# y;;";
      "Line 1, characters 1-2:";
      "Error: Unbound value y";
      "";
      "# let z = y;;";
      "Line 1, characters 9-10:";
      "Error: Unbound value y";
    ]

(* Location lines that stay as text, with the toplevel's columns. *)
let left_as_text () =
  let shown name ~corrected lines =
    check name ~hidden:[] ~underlines:[] ~corrected lines
  in
  shown "two locations in a phrase"
    ~corrected:
      [
        ("Line 1, characters 18-19:", "Line 1, characters 17-18:");
        ("Line 1, characters 9-10:", "Line 1, characters 8-9:");
      ]
    [
      "# let f ?(x = 0) ?(y = 0) = print_int (x + y);;";
      "Line 1, characters 18-19:";
      "Warning 16 [unerasable-optional-argument]: this optional argument \
       cannot be erased.";
      "";
      "Line 1, characters 9-10:";
      "Warning 16 [unerasable-optional-argument]: this optional argument \
       cannot be erased.";
      "";
      "val f : ?x:int -> ?y:int -> unit = <fun>";
    ];
  shown "line outside the phrase"
    ~corrected:[ ("Line 2, characters 1-2:", "Line 2, characters 0-1:") ]
    [ "# y;;"; "Line 2, characters 1-2:"; "Error: Unbound value y" ];
  shown "columns past the line"
    ~corrected:[ ("Line 1, characters 1-10:", "Line 1, characters 0-9:") ]
    [ "# y;;"; "Line 1, characters 1-10:"; "Error: Unbound value y" ];
  shown "empty range"
    ~corrected:[ ("Line 1, characters 2-2:", "Line 1, characters 1-1:") ]
    [ "# y;;"; "Line 1, characters 2-2:"; "Error: Unbound value y" ];
  shown "continuation line indented by a tab"
    ~corrected:[ ("Line 2, characters 7-10:", "Line 2, characters 6-9:") ]
    [
      "# let f x =";
      "\tx + \"a\";;";
      "Line 2, characters 7-10:";
      "Error: This constant has type string but an expression was expected of \
       type";
      "         int";
    ];
  shown "two phrases on one line"
    ~corrected:[ ("Line 1, characters 1-2:", "Line 1, characters 0-1:") ]
    [ "# let a = 1;; y;;"; "Line 1, characters 1-2:"; "Error: Unbound value y" ];
  shown "location of a secondary message"
    ~corrected:
      [
        ("Line 1, characters 38-64:", "Line 1, characters 37-63:");
        ("Line 1, characters 20-31:", "Line 1, characters 19-30:");
      ]
    [
      "# module rec M : sig val x : int end = struct let x = M.x + 1 end;;";
      "Line 1, characters 38-64:";
      "Error: Cannot safely evaluate the definition of the following cycle";
      "       of recursively-defined modules: M -> M.";
      "       There are no safe modules in this cycle (see manual section \
       12.2).";
      "Line 1, characters 20-31:";
      "  Module M defines an unsafe value, x .";
    ];
  unchanged "column 0, which mdx never records"
    [ "# y;;"; "Line 1, characters 0-1:"; "Error: Unbound value y" ];
  unchanged "not followed by a message"
    [
      "# print_endline \"Line 1, characters 1-2:\";;";
      "Line 1, characters 1-2:";
      "- : unit = ()";
    ];
  unchanged "not a toplevel session"
    [ "let x = y"; "Line 1, characters 9-10:"; "Error: Unbound value y" ]

(* Exceptions raised in the toplevel carry a position, whose column mdx records
   one higher too. *)
let exceptions () =
  check "Assert_failure" ~hidden:[] ~underlines:[]
    ~corrected:
      [
        ( "Exception: Assert_failure (\"//toplevel//\", 1, 1).",
          "Exception: Assert_failure (\"//toplevel//\", 1, 0)." );
      ]
    [
      "# assert false;;"; "Exception: Assert_failure (\"//toplevel//\", 1, 1).";
    ];
  check "Match_failure, after a location"
    ~hidden:[ ("Line 1, characters 9-24:", "Line 1, characters 8-23:") ]
    ~underlines:[ "function 0 -> 1" ]
    ~corrected:
      [
        ( "Exception: Match_failure (\"//toplevel//\", 1, 9).",
          "Exception: Match_failure (\"//toplevel//\", 1, 8)." );
      ]
    [
      "# let f = function 0 -> 1 in f 1;;";
      "Line 1, characters 9-24:";
      "Warning 8 [partial-match]: this pattern-matching is not exhaustive.";
      "  Here is an example of a case that is not matched: 1";
      "";
      "Exception: Match_failure (\"//toplevel//\", 1, 9).";
    ];
  check "Undefined_recursive_module" ~hidden:[] ~underlines:[]
    ~corrected:
      [
        ( "Exception: Undefined_recursive_module (\"//toplevel//\", 1, 46).",
          "Exception: Undefined_recursive_module (\"//toplevel//\", 1, 45)." );
      ]
    [
      "# module rec M : sig val f : unit -> int end = struct let g = M.f () \
       let f () = 1 end;;";
      "Exception: Undefined_recursive_module (\"//toplevel//\", 1, 46).";
    ];
  unchanged "not a toplevel session"
    [ "assert false"; "Exception: Assert_failure (\"//toplevel//\", 1, 1)." ]

let () =
  Alcotest.run "Error_location"
    [
      ( "underline",
        [
          Alcotest.test_case "one line" `Quick one_line;
          Alcotest.test_case "continued phrase" `Quick continued;
          Alcotest.test_case "several phrases" `Quick several_phrases;
          Alcotest.test_case "left as text" `Quick left_as_text;
          Alcotest.test_case "exceptions" `Quick exceptions;
        ] );
    ]
