(* The legacy-URL redirects of [Middleware.language_manual_version] match on the
   path only and carry the query string over to the new location. *)

module Web = Ocamlorg_web

let latest = Ocamlorg.Url.minor Data.Release.latest.version
let lts = Ocamlorg.Url.minor Data.Release.lts.version

(* [None] if the request reaches the handler, else the redirect's location. *)
let location target =
  let handler _ = Dream.empty `OK in
  let response =
    Dream.test
      (Web.middleware_chain handler)
      (Dream.request ~method_:`GET ~target "")
  in
  Dream.header response "Location"

let queries = [ ""; "?utm_source=example"; "?a=b/c&d=e.html"; "?next=/docs" ]

let check_redirect (path, expected) =
  List.iter
    (fun query ->
      Alcotest.(check (option string))
        (path ^ query)
        (Some (expected ^ query))
        (location (path ^ query)))
    queries

let check_no_redirect path =
  List.iter
    (fun query ->
      Alcotest.(check (option string))
        (path ^ query) None
        (location (path ^ query)))
    queries

let test_manual () =
  List.iter check_redirect
    [
      ("/manual", "/manual/" ^ latest ^ "/index.html");
      ("/manual/5.2", "/manual/5.2/index.html");
      ("/manual/lts", "/manual/" ^ lts ^ "/index.html");
      ("/manual/effects.html", "/manual/" ^ latest ^ "/effects.html");
      ("/htmlman/effects.html", "/manual/" ^ latest ^ "/effects.html");
    ]

let test_api () =
  List.iter check_redirect
    [
      ("/api", "/manual/" ^ latest ^ "/api/index.html");
      ("/api/5.2", "/manual/5.2/api/index.html");
      ("/api/List.html", "/manual/" ^ latest ^ "/api/List.html");
    ]

let test_releases () =
  List.iter check_redirect
    [
      ("/releases/index.html", "/releases");
      ("/releases/5.2/index.html", "/releases/5.2");
      ("/releases/5.2.0.html", "/releases/5.2.0");
      ("/releases/5.2/manual", "/manual/5.2/index.html");
      ("/releases/5.2/api", "/manual/5.2/api/index.html");
      ("/releases/5.2/notes/Changes", "/manual/5.2/notes/Changes");
      ("/releases/5.2/refman.html", "/manual/5.2/refman.html");
    ]

let test_no_redirect () =
  List.iter check_no_redirect
    [ "/manual/5.2/index.html"; "/manual/5.2/api/List.html"; "/releases/5.2" ]

let () =
  Alcotest.run "manual_redirect"
    [
      ( "query string",
        [
          Alcotest.test_case "manual" `Quick test_manual;
          Alcotest.test_case "api" `Quick test_api;
          Alcotest.test_case "releases" `Quick test_releases;
          Alcotest.test_case "no redirect" `Quick test_no_redirect;
        ] );
    ]
