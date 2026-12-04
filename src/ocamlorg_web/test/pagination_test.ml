(* Pagination links: page 1 has a single URL, without [p] (issue #4092). *)

module P = Ocamlorg_frontend.Pagination

let rec index_from s i sub =
  if i + String.length sub > String.length s then None
  else if String.sub s i (String.length sub) = sub then Some i
  else index_from s (i + 1) sub

let contains s sub = Option.is_some (index_from s 0 sub)

let rec unescape_amp s =
  match index_from s 0 "&amp;" with
  | None -> s
  | Some i ->
      String.sub s 0 i ^ "&"
      ^ unescape_amp (String.sub s (i + 5) (String.length s - i - 5))

(* The [href] values of the rendered HTML, with [&amp;] decoded. *)
let hrefs html =
  let marker = "href=\"" in
  let rec go i acc =
    match index_from html i marker with
    | None -> List.rev acc
    | Some j ->
        let start = j + String.length marker in
        let stop = String.index_from html start '"' in
        let href = unescape_amp (String.sub html start (stop - start)) in
        go (stop + 1) (href :: acc)
  in
  go 0 []

let test_paginated_href () =
  let check msg expected ~base_url ~page ~queries =
    Alcotest.(check string)
      msg expected
      (P.paginated_href ~base_url ~page ~queries)
  in
  check "page 1" "/news" ~base_url:"/news" ~page:1 ~queries:[];
  check "page 2" "/news?p=2" ~base_url:"/news" ~page:2 ~queries:[];
  check "page 1 with a query" "/ocaml-planet?keyword=eio"
    ~base_url:"/ocaml-planet" ~page:1
    ~queries:[ ("keyword", "eio") ];
  check "page 3 with queries" "/ocaml-planet?p=3&keyword=eio&category=Video"
    ~base_url:"/ocaml-planet" ~page:3
    ~queries:[ ("keyword", "eio"); ("category", "Video") ]

let check_links ~base_url ~queries ~first_page page_number =
  let html =
    P.render { P.total_page_count = 3; page_number; base_url; queries }
  in
  let links = hrefs html in
  let msg what = Printf.sprintf "%s, page %d: %s" base_url page_number what in
  Alcotest.(check bool) (msg "has links") true (links <> []);
  List.iter
    (fun href ->
      let absent sub =
        Alcotest.(check bool)
          (msg (Printf.sprintf "no %S in %S" sub href))
          false (contains href sub)
      in
      absent "p=1";
      absent "/?";
      absent (base_url ^ "&"))
    links;
  (* Every page other than the first links back to the first page. *)
  if page_number <> 1 then
    Alcotest.(check bool)
      (msg "links to page 1") true
      (List.mem first_page links)

let test_render () =
  List.iter
    (check_links ~base_url:"/news" ~queries:[] ~first_page:"/news")
    [ 1; 2; 3 ];
  List.iter
    (check_links ~base_url:"/ocaml-planet"
       ~queries:[ ("keyword", "eio") ]
       ~first_page:"/ocaml-planet?keyword=eio")
    [ 1; 2; 3 ]

(* Query values are percent-encoded, so reserved characters keep their meaning
   when the user follows a page link (issue #4094). *)
let test_query_encoding () =
  let value = "a&b+c#d \xc3\xa9" in
  let html =
    P.render
      {
        P.total_page_count = 3;
        page_number = 2;
        base_url = "/packages/search";
        queries = [ ("q", value) ];
      }
  in
  List.iter
    (fun href ->
      match index_from href 0 "q=" with
      | None -> Alcotest.fail ("no q= in " ^ href)
      | Some i ->
          let encoded = String.sub href (i + 2) (String.length href - i - 2) in
          Alcotest.(check bool)
            ("no reserved character in " ^ href)
            false
            (String.exists (fun c -> String.contains "&+# " c) encoded);
          Alcotest.(check string)
            ("decodes back from " ^ href)
            value
            (Dream.from_percent_encoded encoded))
    (hrefs html)

let () =
  Alcotest.run "pagination"
    [
      ( "pagination",
        [
          Alcotest.test_case "paginated_href" `Quick test_paginated_href;
          Alcotest.test_case "render" `Quick test_render;
          Alcotest.test_case "query encoding" `Quick test_query_encoding;
        ] );
    ]
