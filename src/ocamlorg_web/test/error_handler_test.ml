(* Unhandled exceptions get the internal error page instead of an empty 500,
   while the 4xx and 5xx responses of the application go through unchanged
   (issue #1178). *)

(* [Dream.test] does not call the error handler: [Dream.catch] puts it in front
   of the handler, as [Dream.run] does. *)
let error_handler error = Lwt.map Option.get (Ocamlorg_web.error_handler error)
let request () = Dream.request ~method_:`GET ~target:"/" ""

let serve handler =
  let response = Dream.test (Dream.catch error_handler handler) (request ()) in
  ( Dream.status_to_int (Dream.status response),
    Option.value ~default:"" (Dream.header response "Content-Type"),
    Lwt_main.run (Dream.body response) )

let contains ~sub s = Ocamlorg.Import.String.contains_s s sub

let test_exception () =
  let code, content_type, body = serve (fun _ -> failwith "boom") in
  Alcotest.(check int) "status" 500 code;
  Alcotest.(check string) "content type" Dream.text_html content_type;
  Alcotest.(check bool)
    "error page" true
    (contains ~sub:"Internal server error" body);
  Alcotest.(check bool) "no exception text" false (contains ~sub:"boom" body)

let test_rejection () =
  let code, _, body = serve (fun _ -> Lwt.fail_with "boom") in
  Alcotest.(check int) "status" 500 code;
  Alcotest.(check bool)
    "error page" true
    (contains ~sub:"Internal server error" body)

let test_json_error () =
  let json = {|{"error":"Too many requests"}|} in
  let code, content_type, body = serve (fun _ -> Dream.json ~code:429 json) in
  Alcotest.(check int) "status" 429 code;
  Alcotest.(check string) "content type" "application/json" content_type;
  Alcotest.(check string) "body" json body

let test_not_found () =
  let page = Ocamlorg_frontend.not_found () in
  let code, _, body = serve (fun _ -> Dream.html ~code:404 page) in
  Alcotest.(check int) "status" 404 code;
  Alcotest.(check string) "body" page body

let test_client_error () =
  let error =
    {
      Dream.condition = `String "Bad request";
      layer = `HTTP;
      caused_by = `Client;
      request = None;
      response = None;
      client = None;
      severity = `Warning;
      will_send_response = true;
    }
  in
  match Lwt_main.run (Ocamlorg_web.error_handler error) with
  | None -> Alcotest.fail "no response"
  | Some response ->
      Alcotest.(check int)
        "status" 400
        (Dream.status_to_int (Dream.status response));
      Alcotest.(check string) "body" "" (Lwt_main.run (Dream.body response))

let () =
  Alcotest.run "error_handler"
    [
      ( "server errors",
        [
          Alcotest.test_case "exception" `Quick test_exception;
          Alcotest.test_case "rejected promise" `Quick test_rejection;
        ] );
      ( "responses go through",
        [
          Alcotest.test_case "JSON 429" `Quick test_json_error;
          Alcotest.test_case "404 page" `Quick test_not_found;
          Alcotest.test_case "client error" `Quick test_client_error;
        ] );
    ]
