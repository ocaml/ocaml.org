(* Toplevel error locations rendered as underlines. The sessions are what OCaml
   5.5 prints, in mdx's format. *)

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

(* The block of [lines] renders with [underlines] underlined, and the location
   lines [removed] hidden: its visible text is [lines] without them, and its
   text with them, as a screen reader reads it, is [lines]. Hilite ends the last
   line with a newline, and Cmarkit adds one after the block. *)
let check name ~removed ~underlines lines =
  let html = render (block lines) in
  Alcotest.(check (list string))
    (name ^ ": underlined") underlines (underlined html);
  let kept = List.filter (fun l -> not (List.mem l removed)) lines in
  Alcotest.(check string)
    (name ^ ": visible text")
    (String.concat "\n" kept ^ "\n\n")
    (text (visible html));
  Alcotest.(check string)
    (name ^ ": text read")
    (String.concat "\n" lines ^ "\n\n")
    (text html)

let unchanged name lines = check name ~removed:[] ~underlines:[] lines

let one_line () =
  check "type error"
    ~removed:[ "Line 1, characters 4-7:" ]
    ~underlines:[ "\"a\"" ]
    [
      "# 1 + \"a\";;";
      "Line 1, characters 4-7:";
      "Error: This constant has type string but an expression was expected of \
       type";
      "         int";
    ];
  check "warning, then a value"
    ~removed:[ "Line 1, characters 8-9:" ]
    ~underlines:[ "x" ]
    [
      "# let g ?(x = 0) = x;;";
      "Line 1, characters 8-9:";
      "Warning 16 [unerasable-optional-argument]: this optional argument \
       cannot be erased.";
      "";
      "val g : ?x:int -> int = <fun>";
    ];
  check "columns count bytes"
    ~removed:[ "Line 1, characters 4-8:" ]
    ~underlines:[ "\"é\"" ]
    [
      "# 1 + \"é\";;";
      "Line 1, characters 4-8:";
      "Error: This constant has type string but an expression was expected of \
       type";
      "         int";
    ]

let continued () =
  check "location on a continuation line"
    ~removed:[ "Line 4, characters 2-6:" ]
    ~underlines:[ "else" ]
    [
      "# if true then";
      "    print_endline \"A\";";
      "    print_endline \"C\"";
      "  else";
      "    print_endline \"B\";;";
      "Line 4, characters 2-6:";
      "Error: Syntax error";
    ];
  check "range over several lines"
    ~removed:[ "Lines 2-3, characters 2-5:" ]
    ~underlines:[ "\"a\" ^"; "  \"b\"" ]
    [
      "# let x : int =";
      "  \"a\" ^";
      "  \"b\";;";
      "Lines 2-3, characters 2-5:";
      "Error: This expression has type string but an expression was expected \
       of type";
      "         int";
    ]

let several_phrases () =
  check "lines removed before a later phrase"
    ~removed:[ "Line 1, characters 0-1:"; "Line 1, characters 8-9:" ]
    ~underlines:[ "y"; "y" ]
    [
      "# y;;";
      "Line 1, characters 0-1:";
      "Error: Unbound value y";
      "";
      "# let z = y;;";
      "Line 1, characters 8-9:";
      "Error: Unbound value y";
    ]

let left_as_text () =
  unchanged "two locations in a phrase"
    [
      "# let f ?(x = 0) ?(y = 0) = print_int (x + y);;";
      "Line 1, characters 17-18:";
      "Warning 16 [unerasable-optional-argument]: this optional argument \
       cannot be erased.";
      "";
      "Line 1, characters 8-9:";
      "Warning 16 [unerasable-optional-argument]: this optional argument \
       cannot be erased.";
      "";
      "val f : ?x:int -> ?y:int -> unit = <fun>";
    ];
  unchanged "line outside the phrase"
    [ "# y;;"; "Line 2, characters 0-1:"; "Error: Unbound value y" ];
  unchanged "columns past the line"
    [ "# y;;"; "Line 1, characters 0-9:"; "Error: Unbound value y" ];
  unchanged "empty range"
    [ "# y;;"; "Line 1, characters 1-1:"; "Error: Unbound value y" ];
  unchanged "not followed by a message"
    [
      "# print_endline \"Line 1, characters 0-1:\";;";
      "Line 1, characters 0-1:";
      "- : unit = ()";
    ];
  unchanged "continuation line indented by a tab"
    [
      "# let f x =";
      "\tx + \"a\";;";
      "Line 2, characters 6-9:";
      "Error: This constant has type string but an expression was expected of \
       type";
      "         int";
    ];
  unchanged "two phrases on one line"
    [ "# let a = 1;; y;;"; "Line 1, characters 0-1:"; "Error: Unbound value y" ];
  unchanged "not a toplevel session"
    [ "let x = y"; "Line 1, characters 8-9:"; "Error: Unbound value y" ]

let () =
  Alcotest.run "Error_location"
    [
      ( "underline",
        [
          Alcotest.test_case "one line" `Quick one_line;
          Alcotest.test_case "continued phrase" `Quick continued;
          Alcotest.test_case "several phrases" `Quick several_phrases;
          Alcotest.test_case "left as text" `Quick left_as_text;
        ] );
    ]
