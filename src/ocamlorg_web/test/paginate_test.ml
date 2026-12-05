(* Paginated pages answer 404 when [p] names no page (issue #4093). *)

module H = Ocamlorg_web.Handler

let status handler target =
  let response = Dream.test handler (Dream.request ~method_:`GET ~target "") in
  Dream.status_to_int (Dream.status response)

let check handler target expected =
  Alcotest.(check int) target expected (status handler target)

(* The number of pages of [items], [n] per page. A list with no items still has
   a page 1. *)
let last_page ~n items = max 1 ((List.length items + n - 1) / n)

(* [path] has pages 1 to [last] and no other. *)
let check_pages handler path last () =
  check handler path 200;
  check handler (path ^ "?p=1") 200;
  check handler (path ^ "?p=" ^ string_of_int last) 200;
  check handler (path ^ "?p=" ^ string_of_int (last + 1)) 404;
  (* Leading zeros would give crawlers another URL for the same page. *)
  check handler (path ^ "?p=01") 404;
  List.iter
    (fun p -> check handler (path ^ "?p=" ^ p) 404)
    [ "0"; "-1"; "abc"; "1000000" ];
  check handler (path ^ "?p=1&p=1") 404

(* The mockup state has no package, so the search lists none, on page 1. *)
let packages_search = H.packages_search (Ocamlorg_package.mockup_state [])

let () =
  Alcotest.run "paginate"
    [
      ( "p names a page",
        [
          Alcotest.test_case "news" `Quick
            (check_pages H.news "/news" (last_page ~n:10 Data.News.all));
          Alcotest.test_case "changelog" `Quick
            (check_pages H.changelog "/changelog"
               (last_page ~n:50 Data.Changelog.all));
          Alcotest.test_case "backstage" `Quick
            (check_pages H.backstage "/backstage"
               (last_page ~n:50 Data.Backstage.all));
          Alcotest.test_case "academic institutions" `Quick
            (check_pages H.academic_institutions "/academic-institutions"
               (last_page ~n:10 Data.Academic_institution.all));
          Alcotest.test_case "OCaml Planet" `Quick
            (check_pages H.ocaml_planet "/ocaml-planet"
               (last_page ~n:10 (Data.Planet.of_kind `All)));
          Alcotest.test_case "tutorial search" `Quick
            (check_pages H.learn_documents_search "/docs/search"
               (last_page ~n:50 (Data.Tutorial.search_documents "")));
          Alcotest.test_case "package search" `Quick
            (check_pages packages_search "/packages/search" 1);
        ] );
    ]
