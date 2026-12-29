(* A package overview cuts the "Used by" list to a prefix unless the request
   asks for all of it, and links the cut list to the whole one. *)

module H = Ocamlorg_web.Handler

let truncate ~show_all n =
  H.truncate_rev_deps ~max:3 ~show_all (List.init n Fun.id)

let result = Alcotest.(pair (list int) bool)

let test_short () =
  Alcotest.check result "fewer than max"
    ([ 0; 1 ], false)
    (truncate ~show_all:false 2);
  Alcotest.check result "exactly max"
    ([ 0; 1; 2 ], false)
    (truncate ~show_all:false 3)

let test_long () =
  Alcotest.check result "more than max"
    ([ 0; 1; 2 ], true)
    (truncate ~show_all:false 5)

let test_show_all () =
  Alcotest.check result "more than max, show all"
    ([ 0; 1; 2; 3; 4 ], false)
    (truncate ~show_all:true 5)

let test_url () =
  Alcotest.(check string)
    "package" "/p/ocaml/latest?used-by=all#used-by"
    (H.used_by_all_url ~version:"latest" "ocaml");
  Alcotest.(check string)
    "universe" "/u/0123abcd/ocaml/5.2.0?used-by=all#used-by"
    (H.used_by_all_url ~hash:"0123abcd" ~version:"5.2.0" "ocaml")

let () =
  Alcotest.run "used_by"
    [
      ( "truncate_rev_deps",
        [
          Alcotest.test_case "short list" `Quick test_short;
          Alcotest.test_case "long list" `Quick test_long;
          Alcotest.test_case "show all" `Quick test_show_all;
        ] );
      ("used_by_all_url", [ Alcotest.test_case "url" `Quick test_url ]);
    ]
