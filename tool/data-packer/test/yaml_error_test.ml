(* YAML syntax errors in data/: no zeroed position, and a hint instead. *)

module U = Data_packer.Utils

let contains = Data_packer.Import.String.contains_s
let has name msg sub = Alcotest.(check bool) name true (contains msg sub)

let error = function
  | Ok _ -> Alcotest.fail "expected a YAML syntax error"
  | Error (`Msg msg) -> msg

(* The reproduction from issue #3865: an unclosed flow sequence. *)
let unclosed = "a: [1, 2\nb: 3\n"

let yaml_file () =
  let msg = error (U.yaml_of_string unclosed) in
  has "hint" msg U.yaml_hint;
  Alcotest.(check bool)
    "zeroed position dropped" false
    (contains msg "character 0 position 0")

(* A control character is a reader error, not a syntax error: its position is
   real, and the only clue to where the character is. *)
let control_character () =
  let msg = error (U.yaml_of_string "a: b\x07c\n") in
  has "position kept" msg "position";
  has "hint" msg U.yaml_hint

let front_matter () =
  let msg =
    error (U.extract_metadata_body "x.md" ("---\n" ^ unclosed ^ "---\nBody\n"))
  in
  has "hint" msg U.yaml_hint;
  match U.where "news/x.md" (`Msg msg) with
  | `Msg msg -> has "path" msg "data/news/x.md"

let valid () =
  match U.extract_metadata_body "x.md" "---\na: [1, 2]\n---\nBody\n" with
  | Ok (_, body) -> Alcotest.(check string) "body" "Body\n" body
  | Error (`Msg msg) -> Alcotest.fail msg

let () =
  Alcotest.run "yaml_error"
    [
      ( "yaml errors",
        [
          Alcotest.test_case "YAML file" `Quick yaml_file;
          Alcotest.test_case "control character" `Quick control_character;
          Alcotest.test_case "front matter" `Quick front_matter;
          Alcotest.test_case "valid front matter" `Quick valid;
        ] );
    ]
