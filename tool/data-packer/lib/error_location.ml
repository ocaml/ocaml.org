(* Locations of toplevel errors and warnings, shown as underlines.

   In a toplevel session tested by mdx, the location of an error or a warning is
   a line of its own, such as [Line 1, characters 4-7:], counted from the start
   of the phrase. Run in a terminal, the toplevel underlines the located text in
   the phrase instead, and so does [underline]: it hides the location line and
   wraps the located text in an [ocaml-error-location] span. The hidden line is
   still there for screen readers, which do not see the underline: it is in an
   [sr-only] span, before the message it locates.

   mdx records columns one higher than the toplevel prints them
   (realworldocaml/mdx#492), in location lines and in the positions that
   [Assert_failure], [Match_failure] and [Undefined_recursive_module] carry.
   [underline] takes this into account: the underline is where the toplevel puts
   it, and location lines, hidden or not, and exceptions show the toplevel's
   numbers.

   A location line stays as text when its phrase has another one (an underline
   could not tell which message it belongs to), when the next line is not an
   error, a warning or an alert, when [;;] occurs in the phrase before its end
   (the check does not lex strings or comments), when the location is not inside
   the phrase, or when a continuation line of the phrase starts with a tab (mdx
   turns it into two spaces, so its columns do not match the block). *)

open Cmarkit

(* A range of a code block: lines from 0, columns in bytes, the end excluded. *)
type range = {
  first_line : int;
  first_col : int;
  last_line : int;
  last_col : int;
}

let location_line =
  let open Re in
  let number = group (rep1 digit) in
  compile
    (whole_string
       (seq
          [
            alt
              [
                seq [ str "Line "; number ];
                seq [ str "Lines "; number; char '-'; number ];
              ];
            str ", characters ";
            number;
            char '-';
            number;
            char ':';
          ]))

(* [Some (first_line, last_line, first_col, last_col)] if [line] is a location,
   its lines counted from 1. *)
let location line =
  match Re.exec_opt location_line line with
  | None -> None
  | Some g -> (
      let int i = int_of_string_opt (Re.Group.get g i) in
      let lines =
        if Re.Group.test g 1 then (int 1, int 1) else (int 2, int 3)
      in
      match (lines, int 4, int 5) with
      | (Some l1, Some l2), Some c1, Some c2 -> Some (l1, l2, c1, c2)
      | _ -> None)

let is_command line = String.starts_with ~prefix:"# " line

let is_continuation line =
  String.starts_with ~prefix:"  " line || String.starts_with ~prefix:"\t" line

let is_message line =
  List.exists
    (fun prefix -> String.starts_with ~prefix line)
    [ "Error"; "Warning"; "Alert" ]

(* The last line of the phrase that starts at line [i], as mdx reads it
   (lib/lexer_top.mll): a line that ends with [;;] ends the phrase; otherwise
   the next line indented by two spaces or a tab continues it, even after blank
   lines. *)
let rec phrase_end lines i =
  let n = Array.length lines in
  if String.ends_with ~suffix:";;" lines.(i) then i
  else
    let rec skip_blank j =
      if j < n && lines.(j) = "" then skip_blank (j + 1) else j
    in
    let j = skip_blank (i + 1) in
    if j < n && is_continuation lines.(j) then phrase_end lines j else i

(* The line after the output of the phrase that ends at line [i]. *)
let output_end lines i =
  let n = Array.length lines in
  let rec loop j =
    if j < n && not (is_command lines.(j)) then loop (j + 1) else j
  in
  loop (i + 1)

(* Whether [;;] appears in the phrase on lines [first] to [last] at most once,
   at its end. *)
let single_phrase lines ~first ~last =
  let text =
    String.concat "\n"
      (Array.to_list (Array.sub lines first (last - first + 1)))
  in
  let n = String.length text in
  let rec semisemi i =
    if i + 1 >= n then None
    else if text.[i] = ';' && text.[i + 1] = ';' then Some i
    else semisemi (i + 1)
  in
  match semisemi 0 with None -> true | Some i -> i = n - 2

(* The range of the block for location [(l1, l2, c1, c2)] of the phrase on lines
   [first] to [last], as mdx records it. The toplevel's columns are one lower.
   mdx gives the toplevel the first line without its "# " prompt and the others
   as they are in the block, except that a tab starting one becomes two spaces:
   columns on such a line do not match, so a phrase with one is left alone. *)
let range lines ~first ~last (l1, l2, c1, c2) =
  let first_line = first + l1 - 1 and last_line = first + l2 - 1 in
  let col l c = if l = 1 then c + 1 else c - 1 in
  let tab_between =
    List.exists
      (fun i -> String.starts_with ~prefix:"\t" lines.(i))
      (List.init (last - first) (fun i -> first + 1 + i))
  in
  if l1 < 1 || l1 > l2 || c1 < 1 || c2 < 1 || last_line > last || tab_between
  then None
  else
    let first_col = col l1 c1 and last_col = col l2 c2 in
    if
      first_col > String.length lines.(first_line)
      || last_col > String.length lines.(last_line)
      || (first_line = last_line && first_col >= last_col)
    then None
    else Some { first_line; first_col; last_line; last_col }

(* Location [(l1, l2, c1, c2)], as mdx records it, written as the toplevel
   prints it. *)
let toplevel_location (l1, l2, c1, c2) =
  if l1 = l2 then
    Printf.sprintf "Line %d, characters %d-%d:" l1 (c1 - 1) (c2 - 1)
  else Printf.sprintf "Lines %d-%d, characters %d-%d:" l1 l2 (c1 - 1) (c2 - 1)

(* The location line of the phrase on lines [first] to [last], whose output ends
   before line [stop], the range it locates, and the line as the toplevel prints
   it. *)
let phrase_location lines ~first ~last ~stop =
  let outputs = List.init (stop - last - 1) (fun i -> last + 1 + i) in
  match
    List.filter_map
      (fun i -> Option.map (fun l -> (i, l)) (location lines.(i)))
      outputs
  with
  | [ (i, l) ]
    when i + 1 < stop
         && is_message lines.(i + 1)
         && single_phrase lines ~first ~last ->
      Option.map
        (fun r -> (i, r, toplevel_location l))
        (range lines ~first ~last l)
  | _ -> None

(* The lines of the toplevel block [lines] without the location lines to hide,
   the ranges to underline in them, and the text of each hidden line, as the
   toplevel prints it, with the line it comes before; [None] if there are
   none. *)
let plan lines =
  let lines = Array.of_list lines in
  let n = Array.length lines in
  let rec phrases i acc =
    if i >= n then List.rev acc
    else if not (is_command lines.(i)) then phrases (i + 1) acc
    else
      let last = phrase_end lines i in
      let stop = output_end lines last in
      let acc =
        match phrase_location lines ~first:i ~last ~stop with
        | None -> acc
        | Some x -> x :: acc
      in
      phrases stop acc
  in
  match phrases 0 [] with
  | [] -> None
  | located ->
      let removed = List.map (fun (i, _, _) -> i) located in
      (* Removed lines come after the ranges of their own phrase. *)
      let shift line = line - List.length (List.filter (( > ) line) removed) in
      let kept =
        List.filteri (fun i _ -> not (List.mem i removed)) (Array.to_list lines)
      in
      let ranges =
        List.map
          (fun (_, r, _) ->
            {
              r with
              first_line = shift r.first_line;
              last_line = shift r.last_line;
            })
          located
      in
      let hidden = List.map (fun (i, _, text) -> (shift i, text)) located in
      Some (kept, ranges, hidden)

let exception_position =
  let open Re in
  compile
    (seq
       [
         bos;
         str "Exception: ";
         alt
           [
             str "Assert_failure";
             str "Match_failure";
             str "Undefined_recursive_module";
           ];
         str " (\"//toplevel//\", ";
         rep1 digit;
         str ", ";
         group (rep1 digit);
         char ')';
       ])

(* [line], with the column of the position an exception carries one lower if it
   is an exception raised in the toplevel, such as [Exception: Assert_failure
   ("//toplevel//", 1, 1).] *)
let toplevel_exception line =
  match Re.exec_opt exception_position line with
  | None -> line
  | Some g -> (
      match int_of_string_opt (Re.Group.get g 1) with
      | Some c when c >= 1 ->
          let start, stop = Re.Group.offset g 1 in
          String.sub line 0 start
          ^ string_of_int (c - 1)
          ^ String.sub line stop (String.length line - stop)
      | _ -> line)

(* [lines] with the toplevel's columns in its exceptions and in its location
   lines, a location line being one followed by an error, a warning, an alert,
   or the indented line of a secondary message, such as a hint. *)
let toplevel_columns lines =
  let lines = Array.of_list lines in
  let n = Array.length lines in
  List.init n (fun i ->
      match location lines.(i) with
      | Some ((_, _, c1, c2) as l)
        when i + 1 < n
             && (is_message lines.(i + 1)
                || String.starts_with ~prefix:"  " lines.(i + 1))
             && c1 >= 1 && c2 >= 1 ->
          toplevel_location l
      | _ -> toplevel_exception lines.(i))

let before (l1, c1) (l2, c2) = l1 < l2 || (l1 = l2 && c1 < c2)

let inside ranges pos =
  List.exists
    (fun r ->
      (not (before pos (r.first_line, r.first_col)))
      && before pos (r.last_line, r.last_col))
    ranges

(* Wraps the characters of [html] that are in [ranges] in an
   [ocaml-error-location] span, and puts each [(line, text)] of [hidden] at the
   start of [line] in an [sr-only] span. [html] is a highlighted code block:
   tags, text whose ['&'] start character references, and newlines between
   lines. A span is closed before every tag and newline, so it nests inside the
   highlighting spans. [text] is a location line, which needs no escaping. *)
let underline_html ~ranges ~hidden html =
  let b = Buffer.create (String.length html + 128) in
  let opened = ref false in
  let close () =
    if !opened then (
      Buffer.add_string b "</span>";
      opened := false)
  in
  let n = String.length html in
  let rec loop i line col =
    if i < n then
      match html.[i] with
      | '<' ->
          close ();
          let j = String.index_from html i '>' + 1 in
          Buffer.add_substring b html i (j - i);
          loop j line col
      | '\n' ->
          close ();
          Buffer.add_char b '\n';
          let line = line + 1 in
          List.iter
            (fun (l, text) ->
              if l = line then
                Buffer.add_string b
                  ("<span class='sr-only'>" ^ text ^ "\n</span>"))
            hidden;
          loop (i + 1) line 0
      | c ->
          let j = if c = '&' then String.index_from html i ';' + 1 else i + 1 in
          if inside ranges (line, col) then (
            if not !opened then (
              Buffer.add_string b "<span class='ocaml-error-location'>";
              opened := true))
          else close ();
          Buffer.add_substring b html i (j - i);
          loop j line (col + 1)
  in
  loop 0 0 0;
  close ();
  Buffer.contents b

let is_toplevel code_block lines =
  let language =
    Option.bind (Block.Code_block.info_string code_block) (fun (info, _) ->
        Block.Code_block.language_of_info_string info)
  in
  match (language, lines) with
  | Some (lang, _), first :: _ ->
      String.lowercase_ascii lang = "ocaml" && is_command first
  | _ -> false

let underline ~highlight doc =
  let block _ = function
    | Block.Code_block (code_block, meta) -> (
        let lines =
          List.map Block_line.to_string (Block.Code_block.code code_block)
        in
        if not (is_toplevel code_block lines) then Mapper.default
        else
          let with_lines lines =
            Block.Code_block.make
              ~layout:(Block.Code_block.layout code_block)
              ?info_string:(Block.Code_block.info_string code_block)
              (List.map (fun l -> (l, Meta.none)) lines)
          in
          match plan lines with
          | None ->
              let shown = toplevel_columns lines in
              if shown = lines then Mapper.default
              else Mapper.ret (Block.Code_block (with_lines shown, meta))
          | Some (kept, ranges, hidden) -> (
              let shown = toplevel_columns kept in
              let highlighted =
                highlight (Doc.make (Block.Code_block (with_lines shown, meta)))
              in
              match Doc.block highlighted with
              | Block.Html_block (html, meta) ->
                  let html =
                    List.map Block_line.to_string html
                    |> String.concat "\n"
                    |> underline_html ~ranges ~hidden
                  in
                  Mapper.ret
                    (Block.Html_block (Block_line.list_of_string html, meta))
              | _ -> Mapper.default))
    | _ -> Mapper.default
  in
  Mapper.map_doc (Mapper.make ~block ()) doc
