(* Protocol-level tests for the MCP dispatch (Ocamlorg_mcp.handle). These
   exercise the JSON-RPC handshake and error handling without a running
   server. *)

(* [Ocamlorg_mcp.handle] is now [Lwt]-returning (Block B's docs tools fetch
   asynchronously); these protocol tests drive it synchronously with
   [Lwt_main.run]. *)
let handle body =
  match Lwt_main.run (Ocamlorg_mcp.handle body) with
  | Some s -> Yojson.Safe.from_string s
  | None -> `Null

let member k = function `Assoc l -> List.assoc_opt k l | _ -> None
let member_exn k j = match member k j with Some v -> v | None -> `Null

let req ?id method_ params =
  let fields =
    [ ("jsonrpc", `String "2.0"); ("method", `String method_) ]
    @ (match id with Some i -> [ ("id", `Int i) ] | None -> [])
    @ match params with Some p -> [ ("params", p) ] | None -> []
  in
  Yojson.Safe.to_string (`Assoc fields)

let check_string = Alcotest.(check string)

let test_initialize () =
  let resp = handle (req ~id:1 "initialize" None) in
  let result = member_exn "result" resp in
  check_string "protocolVersion" "2025-06-18"
    (match member_exn "protocolVersion" result with
    | `String s -> s
    | _ -> "<none>");
  check_string "serverInfo.name" "ocaml.org"
    (match member_exn "serverInfo" result |> member_exn "name" with
    | `String s -> s
    | _ -> "<none>")

let initialize_protocol_version params =
  let resp = handle (req ~id:1 "initialize" (Some params)) in
  match member_exn "result" resp |> member_exn "protocolVersion" with
  | `String s -> s
  | _ -> "<none>"

let test_initialize_echoes_supported_version () =
  (* A client requesting an older supported revision gets it back, not the
     latest. *)
  check_string "echoed version" "2025-03-26"
    (initialize_protocol_version
       (`Assoc [ ("protocolVersion", `String "2025-03-26") ]))

let test_initialize_falls_back_on_unsupported_version () =
  (* An unsupported (or malformed) requested version falls back to the
     latest. *)
  check_string "fallback version" "2025-06-18"
    (initialize_protocol_version
       (`Assoc [ ("protocolVersion", `String "1999-01-01") ]))

let test_tools_list () =
  let resp = handle (req ~id:2 "tools/list" None) in
  let tools =
    match member_exn "result" resp |> member_exn "tools" with
    | `List l -> l
    | _ -> []
  in
  (* No built-in tool: without injected tools the registry is empty. *)
  Alcotest.(check int) "no tools" 0 (List.length tools)

let test_jsonrpc_ping () =
  (* The protocol-level [ping] method stays, independent of any tool. *)
  match handle (req ~id:3 "ping" None) |> member_exn "result" with
  | `Assoc [] -> ()
  | _ -> Alcotest.fail "ping should return an empty result"

let test_unknown_tool () =
  (* An unknown tool name is a protocol error (JSON-RPC invalid params), not an
     in-band tool-execution error. *)
  let params = `Assoc [ ("name", `String "nope") ] in
  let code =
    match
      handle (req ~id:4 "tools/call" (Some params))
      |> member_exn "error" |> member_exn "code"
    with
    | `Int c -> c
    | _ -> 0
  in
  Alcotest.(check int) "invalid params" (-32602) code

let test_unknown_method () =
  let code =
    match
      handle (req ~id:5 "bogus" None) |> member_exn "error" |> member_exn "code"
    with
    | `Int c -> c
    | _ -> 0
  in
  Alcotest.(check int) "method not found" (-32601) code

let test_notification_no_reply () =
  Alcotest.(check bool)
    "no reply" true
    (Lwt_main.run
       (Ocamlorg_mcp.handle
          (Yojson.Safe.to_string
             (`Assoc
                [
                  ("jsonrpc", `String "2.0");
                  ("method", `String "notifications/initialized");
                ])))
    = None)

let test_invalid_json () =
  let code =
    match handle "not json" |> member_exn "error" |> member_exn "code" with
    | `Int c -> c
    | _ -> 0
  in
  Alcotest.(check int) "parse error" (-32700) code

(* --- Rate limiter (Phase 2): fixed-window per-IP, time injected. --- *)

module Rl = Ocamlorg_mcp.Rate_limiter

let is_ok = function `Ok -> true | `Limited _ -> false

let test_rate_limit_window () =
  let t = Rl.create ~max_requests:3 ~window_seconds:60. () in
  (* Three requests in the window pass, the fourth is limited. *)
  List.iter
    (fun i ->
      Alcotest.(check bool)
        (Printf.sprintf "req %d ok" i)
        true
        (is_ok (Rl.check t ~now:0. ~ip:"1.2.3.4")))
    [ 1; 2; 3 ];
  (match Rl.check t ~now:0. ~ip:"1.2.3.4" with
  | `Limited retry ->
      Alcotest.(check bool) "retry_after positive" true (retry > 0.)
  | `Ok -> Alcotest.fail "fourth request should be limited");
  (* A different IP has its own budget. *)
  Alcotest.(check bool)
    "other ip ok" true
    (is_ok (Rl.check t ~now:0. ~ip:"5.6.7.8"))

let test_rate_limit_strip_port () =
  (* The IP key must drop the source port, else a fresh port per connection
     defeats the limiter. *)
  Alcotest.(check string)
    "ipv4:port" "127.0.0.1"
    (Rl.strip_port "127.0.0.1:55732");
  Alcotest.(check string) "bracketed v6" "::1" (Rl.strip_port "[::1]:443");
  Alcotest.(check string)
    "bare v6 kept" "2001:db8::1"
    (Rl.strip_port "2001:db8::1");
  Alcotest.(check string) "bare ipv4 kept" "10.0.0.1" (Rl.strip_port "10.0.0.1")

let test_rate_limit_reset () =
  let t = Rl.create ~max_requests:1 ~window_seconds:60. () in
  Alcotest.(check bool) "first ok" true (is_ok (Rl.check t ~now:0. ~ip:"a"));
  Alcotest.(check bool)
    "second limited within window" false
    (is_ok (Rl.check t ~now:30. ~ip:"a"));
  (* After the window elapses, the counter resets. *)
  Alcotest.(check bool)
    "ok after window" true
    (is_ok (Rl.check t ~now:61. ~ip:"a"))

let test_rate_limit_bounded () =
  (* With a tiny [max_entries], expired windows are swept so the table stays
     bounded under IP churn. *)
  let t = Rl.create ~max_entries:2 ~max_requests:1 ~window_seconds:10. () in
  ignore (Rl.check t ~now:0. ~ip:"a");
  ignore (Rl.check t ~now:0. ~ip:"b");
  (* At now=100 both prior windows have expired; inserting a third IP triggers a
     sweep instead of unbounded growth. *)
  ignore (Rl.check t ~now:100. ~ip:"c");
  Alcotest.(check bool) "table bounded" true (Rl.entries t <= 2)

let test_rate_limit_hard_cap () =
  (* Distinct keys all within one fresh window: the sweep frees nothing, so the
     cap must still hold by evicting — [max_entries] is a hard bound, not a soft
     one (issue #3885). *)
  let t = Rl.create ~max_entries:4 ~max_requests:1 ~window_seconds:60. () in
  for i = 0 to 99 do
    ignore (Rl.check t ~now:1. ~ip:(Printf.sprintf "ip-%d" i))
  done;
  Alcotest.(check bool) "table never exceeds cap" true (Rl.entries t <= 4)

(* Run [f], and return its result and the messages it logged as warnings, oldest
   first. *)
let warnings f =
  let messages = ref [] in
  let report _ level ~over k msgf =
    msgf (fun ?header:_ ?tags:_ fmt ->
        Format.kasprintf
          (fun s ->
            if level = Logs.Warning then messages := s :: !messages;
            over ();
            k ())
          fmt)
  in
  let old_reporter = Logs.reporter () and old_level = Logs.level () in
  let restore () =
    Logs.set_reporter old_reporter;
    Logs.set_level old_level
  in
  Logs.set_reporter { Logs.report };
  Logs.set_level (Some Logs.Warning);
  let result = Fun.protect ~finally:restore f in
  (result, List.rev !messages)

(* The warning logged by a limiter of 1 request per 60 s. *)
let rate_limit_warning ip ~retry ~rejected =
  Printf.sprintf
    "MCP rate limit: %s exceeded 1 requests / 60 s; rejecting until the window \
     resets in %d s; %d requests rejected since startup, all clients"
    ip retry rejected

(* A bucket logs its first rejection in a window, and no other, so that a client
   over its limit cannot flood the log. Every rejection is counted. *)
let test_rate_limit_warning () =
  let t = Rl.create ~max_requests:1 ~window_seconds:60. () in
  let request now ip = ignore (Rl.check t ~now ~ip) in
  let (), logged =
    warnings (fun () ->
        request 0. "a";
        request 1. "a";
        request 2. "a";
        request 2. "b";
        request 10. "b";
        request 61. "a";
        request 62.5 "a")
  in
  let expected =
    [
      rate_limit_warning "a" ~retry:59 ~rejected:1;
      rate_limit_warning "b" ~retry:52 ~rejected:3;
      rate_limit_warning "a" ~retry:59 ~rejected:4;
    ]
  in
  Alcotest.(check (list string)) "once per bucket and window" expected logged;
  Alcotest.(check int) "every rejection counted" 4 (Rl.rejected t);
  Alcotest.(check int) "buckets over limit" 1 (Rl.over_limit t ~now:62.5)

(* Over the limit, the middleware answers 429 with [Retry-After] rounded up and
   a JSON-RPC error, and the warning names the client: the rightmost
   [X-Forwarded-For] entry when the limiter trusts it, not the proxy. *)
let test_rate_limit_response () =
  let clock = ref 0. in
  let t = Rl.create ~trust_xff:true ~max_requests:1 ~window_seconds:60. () in
  let handler =
    Rl.middleware ~now:(fun () -> !clock) t (fun _ -> Dream.respond "ok")
  in
  let headers = [ ("X-Forwarded-For", "10.0.0.1, 203.0.113.7") ] in
  let post () = Dream.test handler (Dream.request ~method_:`POST ~headers "") in
  let (first, second, third), logged =
    warnings (fun () ->
        let first = post () in
        clock := 29.5;
        let second = post () in
        (first, second, post ()))
  in
  let status response = Dream.status_to_int (Dream.status response) in
  Alcotest.(check int) "first passes" 200 (status first);
  Alcotest.(check int) "second limited" 429 (status second);
  Alcotest.(check int) "third limited" 429 (status third);
  let header name = Option.value ~default:"" (Dream.header second name) in
  check_string "Retry-After, rounded up" "31" (header "Retry-After");
  check_string "Content-Type" "application/json" (header "Content-Type");
  let body = Yojson.Safe.from_string (Lwt_main.run (Dream.body second)) in
  let field path = List.fold_left (fun j k -> member_exn k j) body path in
  let json path = Yojson.Safe.to_string (field path) in
  check_string "jsonrpc" {|"2.0"|} (json [ "jsonrpc" ]);
  Alcotest.(check bool) "null id" true (member "id" body = Some `Null);
  check_string "code" "-32000" (json [ "error"; "code" ]);
  let message = {|"Rate limit exceeded: retry after 31 seconds"|} in
  check_string "message" message (json [ "error"; "message" ]);
  check_string "retry_after" "31" (json [ "error"; "data"; "retry_after" ]);
  Alcotest.(check int) "rejections counted" 2 (Rl.rejected t);
  Alcotest.(check int) "buckets over limit" 1 (Rl.over_limit t ~now:29.5);
  let expected = [ rate_limit_warning "203.0.113.7" ~retry:31 ~rejected:1 ] in
  Alcotest.(check (list string)) "one warning" expected logged

(* --- Cache (Phase 2): bounded FIFO + TTL, time injected. --- *)

module C = Ocamlorg_mcp.Cache

let test_cache_hit_miss () =
  let t = C.create ~max_entries:8 ~max_bytes:max_int ~ttl:60. in
  let calls = ref 0 in
  let compute () =
    incr calls;
    `String "v"
  in
  let _ = C.find_or_compute t ~now:0. ~key:"k" compute in
  let _ = C.find_or_compute t ~now:1. ~key:"k" compute in
  Alcotest.(check int) "computed once" 1 !calls

let test_cache_expiry () =
  let t = C.create ~max_entries:8 ~max_bytes:max_int ~ttl:10. in
  let calls = ref 0 in
  let compute () =
    incr calls;
    `Int !calls
  in
  let _ = C.find_or_compute t ~now:0. ~key:"k" compute in
  (* Past the TTL: recompute. *)
  let _ = C.find_or_compute t ~now:11. ~key:"k" compute in
  Alcotest.(check int) "recomputed after ttl" 2 !calls

let test_cache_eviction () =
  let t = C.create ~max_entries:2 ~max_bytes:max_int ~ttl:1000. in
  let stored k = C.find_or_compute t ~now:0. ~key:k (fun () -> `String k) in
  let _ = stored "a" in
  let _ = stored "b" in
  let _ = stored "c" in
  (* "a" (oldest) evicted when "c" pushed the table over the cap; recomputing
     "a" bumps the call count, proving it was dropped. *)
  let recomputed = ref false in
  let _ =
    C.find_or_compute t ~now:0. ~key:"a" (fun () ->
        recomputed := true;
        `String "a")
  in
  Alcotest.(check bool) "oldest evicted" true !recomputed

(* --- Tool injection (Phase 3): the registry is the tools injected by the web
   layer. Here we inject a dummy tool directly, without pulling package data
   into this isolated library's tests. --- *)

let handle_tools ?cache tools body =
  match Lwt_main.run (Ocamlorg_mcp.handle ?cache ~tools body) with
  | Some s -> Yojson.Safe.from_string s
  | None -> `Null

let dummy_tool : Ocamlorg_mcp.Tool.t =
  {
    name = "echo";
    description = "test tool";
    input_schema =
      `Assoc [ ("type", `String "object"); ("properties", `Assoc []) ];
    handler =
      (fun _ -> Lwt.return (Ok [ Ocamlorg_mcp.Tool.text_content "hello" ]));
    cacheable = false;
    annotations = None;
  }

let tool_names tools =
  List.filter_map
    (fun t -> match member_exn "name" t with `String s -> Some s | _ -> None)
    tools

let test_injected_tools_list () =
  let resp = handle_tools [ dummy_tool ] (req ~id:10 "tools/list" None) in
  let tools =
    match member_exn "result" resp |> member_exn "tools" with
    | `List l -> l
    | _ -> []
  in
  Alcotest.(check (list string)) "injected only" [ "echo" ] (tool_names tools)

let test_injected_tool_call () =
  let params = `Assoc [ ("name", `String "echo"); ("arguments", `Assoc []) ] in
  let result =
    handle_tools [ dummy_tool ] (req ~id:11 "tools/call" (Some params))
    |> member_exn "result"
  in
  (match member_exn "isError" result with
  | `Bool b -> Alcotest.(check bool) "not error" false b
  | _ -> Alcotest.fail "missing isError");
  let text =
    match member_exn "content" result with
    | `List (block :: _) -> (
        match member_exn "text" block with `String s -> s | _ -> "")
    | _ -> ""
  in
  check_string "echo text" "hello" text

(* --- Async handlers + cache-only-on-success (Block B). A cacheable tool's
   handler may be asynchronous and may fail transiently; a successful result is
   served from the cache on the next identical call, but an in-band error is
   never cached. --- *)

let is_error result =
  match member_exn "isError" result with `Bool b -> b | _ -> false

(* A cacheable tool whose async handler fails the first time then succeeds,
   counting its invocations so the test can prove errors are not cached. *)
let flaky_tool calls : Ocamlorg_mcp.Tool.t =
  {
    name = "flaky";
    description = "fails once, then succeeds";
    input_schema =
      `Assoc [ ("type", `String "object"); ("properties", `Assoc []) ];
    handler =
      (fun _ ->
        incr calls;
        Lwt.return
          (if !calls = 1 then Error "transient"
           else Ok [ Ocamlorg_mcp.Tool.text_content "ok" ]));
    cacheable = true;
    annotations = None;
  }

let call_flaky ?cache calls =
  let params = `Assoc [ ("name", `String "flaky"); ("arguments", `Assoc []) ] in
  handle_tools ?cache
    [ flaky_tool calls ]
    (req ~id:20 "tools/call" (Some params))
  |> member_exn "result"

let test_async_error_not_cached () =
  let cache = C.create ~max_entries:8 ~max_bytes:max_int ~ttl:1000. in
  let calls = ref 0 in
  let first = call_flaky ~cache calls in
  Alcotest.(check bool) "first call errors" true (is_error first);
  let second = call_flaky ~cache calls in
  (* The error was not cached, so the handler ran again and now succeeds. *)
  Alcotest.(check bool) "second call recomputed" false (is_error second);
  Alcotest.(check int) "handler ran twice" 2 !calls

let test_async_success_cached () =
  let cache = C.create ~max_entries:8 ~max_bytes:max_int ~ttl:1000. in
  let calls = ref 0 in
  let _ = call_flaky ~cache calls in
  (* calls = 1 (error). Succeed and cache on the second call... *)
  let _ = call_flaky ~cache calls in
  (* calls = 2 (success, cached). A third identical call is served from
     cache. *)
  let _ = call_flaky ~cache calls in
  Alcotest.(check int) "success served from cache" 2 !calls

(* A cacheable tool that always succeeds, counting invocations. Used to prove
   the cache key is canonical: arguments differing only in key order must hit
   the same entry rather than recompute. *)
let counting_tool calls : Ocamlorg_mcp.Tool.t =
  {
    name = "count";
    description = "always succeeds";
    input_schema =
      `Assoc [ ("type", `String "object"); ("properties", `Assoc []) ];
    handler =
      (fun _ ->
        incr calls;
        Lwt.return (Ok [ Ocamlorg_mcp.Tool.text_content "ok" ]));
    cacheable = true;
    annotations = None;
  }

let call_count ?cache calls arguments =
  let params = `Assoc [ ("name", `String "count"); ("arguments", arguments) ] in
  handle_tools ?cache
    [ counting_tool calls ]
    (req ~id:21 "tools/call" (Some params))
  |> member_exn "result"

let test_cache_key_canonical () =
  let cache = C.create ~max_entries:8 ~max_bytes:max_int ~ttl:1000. in
  let calls = ref 0 in
  let a = `Assoc [ ("x", `Int 1); ("y", `Assoc [ ("p", `Int 3) ]) ] in
  (* Same arguments, top-level and nested keys reordered. *)
  let b = `Assoc [ ("y", `Assoc [ ("p", `Int 3) ]); ("x", `Int 1) ] in
  let _ = call_count ~cache calls a in
  let _ = call_count ~cache calls b in
  Alcotest.(check int) "reordered keys share a cache entry" 1 !calls

(* --- Partial results (a docs-ci fetch failed or the deadline was reached):
   served, marked in the result's [_meta], never cached. --- *)

(* A cacheable tool whose result is partial the first time and complete
   afterwards. *)
let partial_tool calls : Ocamlorg_mcp.Tool.t =
  {
    name = "partial";
    description = "partial once, then complete";
    input_schema =
      `Assoc [ ("type", `String "object"); ("properties", `Assoc []) ];
    handler =
      (fun _ ->
        incr calls;
        let block = Ocamlorg_mcp.Tool.text_content "data" in
        Lwt.return
          (Ok
             [ (if !calls = 1 then Ocamlorg_mcp.Tool.partial block else block) ]));
    cacheable = true;
    annotations = None;
  }

let call_partial ?cache calls =
  let params =
    `Assoc [ ("name", `String "partial"); ("arguments", `Assoc []) ]
  in
  handle_tools ?cache
    [ partial_tool calls ]
    (req ~id:22 "tools/call" (Some params))
  |> member_exn "result"

let partial_meta result =
  match member "_meta" result with
  | Some meta -> member Ocamlorg_mcp.Tool.partial_key meta
  | None -> None

let test_partial_not_cached () =
  let cache = C.create ~max_entries:8 ~max_bytes:max_int ~ttl:1000. in
  let calls = ref 0 in
  let first = call_partial ~cache calls in
  Alcotest.(check bool) "partial is not an error" false (is_error first);
  Alcotest.(check bool)
    "marked on the result" true
    (partial_meta first = Some (`Bool true));
  (match member_exn "content" first with
  | `List [ block ] ->
      Alcotest.(check bool)
        "mark removed from the content block" true
        (member "_meta" block = None);
      Alcotest.(check bool)
        "text kept" true
        (member "text" block = Some (`String "data"))
  | _ -> Alcotest.fail "expected one content block");
  let second = call_partial ~cache calls in
  Alcotest.(check int) "partial result recomputed" 2 !calls;
  Alcotest.(check bool) "complete now" true (partial_meta second = None);
  let _ = call_partial ~cache calls in
  Alcotest.(check int) "complete result cached" 2 !calls

(* Marking a block twice leaves one mark, which [take_partial] removes. *)
let test_partial_twice () =
  let block = Ocamlorg_mcp.Tool.text_content "data" in
  let twice = Ocamlorg_mcp.Tool.(partial (partial block)) in
  Alcotest.(check bool) "one mark" true (Ocamlorg_mcp.Tool.partial block = twice);
  Alcotest.(check bool)
    "removed" true
    (Ocamlorg_mcp.Tool.take_partial twice = Some block)

(* --- Fanout: bounded concurrency, errors per item, deadline. --- *)

module F = Ocamlorg_mcp.Fanout

let outcome_string = function
  | F.Done v -> string_of_int v
  | F.Failed e -> "failed: " ^ Printexc.to_string e
  | F.Skipped -> "skipped"

let test_fanout_order_and_errors () =
  let f x =
    let open Lwt.Syntax in
    let* () = Lwt.pause () in
    if x = 3 then failwith "boom"
    else if x = 4 then raise Not_found
    else Lwt.return (x * 10)
  in
  let outcomes = Lwt_main.run (F.map ~concurrency:2 f [ 1; 2; 3; 4; 5 ]) in
  Alcotest.(check (list string))
    "results in input order, failures per item"
    [ "10"; "20"; "failed: Failure(\"boom\")"; "failed: Not_found"; "50" ]
    (List.map outcome_string outcomes);
  Alcotest.(check bool) "incomplete" true (F.incomplete outcomes);
  Alcotest.(check bool) "no deadline" false (F.deadline_reached outcomes)

let test_fanout_concurrency () =
  let running = ref 0 and peak = ref 0 in
  let f x =
    let open Lwt.Syntax in
    incr running;
    peak := max !peak !running;
    let* () = Lwt.pause () in
    let* () = Lwt.pause () in
    decr running;
    Lwt.return x
  in
  let outcomes = Lwt_main.run (F.map ~concurrency:3 f (List.init 10 Fun.id)) in
  Alcotest.(check int) "at most 3 at once" 3 !peak;
  Alcotest.(check bool) "complete" false (F.incomplete outcomes)

let test_fanout_deadline () =
  (* A fake clock: each item takes 4 "seconds"; the deadline is 10. Items 0, 1
     and 2 start at 0, 4 and 8; the rest would start at 12 or later. *)
  let clock = ref 0. in
  let f x =
    clock := !clock +. 4.;
    Lwt.return x
  in
  let outcomes =
    Lwt_main.run
      (F.map ~concurrency:1 ~deadline:10.
         ~now:(fun () -> !clock)
         f [ 0; 1; 2; 3; 4 ])
  in
  Alcotest.(check (list string))
    "items not started by the deadline are skipped"
    [ "0"; "1"; "2"; "skipped"; "skipped" ]
    (List.map outcome_string outcomes);
  Alcotest.(check bool) "deadline reached" true (F.deadline_reached outcomes)

(* An item that stalls (docs-ci accepts the connection, then says nothing) is
   cancelled at the deadline, and reported like an item not started: the call
   does not wait for it. *)
let test_fanout_stalled_item () =
  let stalled, _ = Lwt.task () in
  let f x = if x = 1 then stalled else Lwt.return x in
  let started = Unix.gettimeofday () in
  let outcomes =
    Lwt_main.run (F.map ~concurrency:2 ~deadline:0.05 f [ 0; 1; 2 ])
  in
  Alcotest.(check (list string))
    "the stalled item is skipped, the others done" [ "0"; "skipped"; "2" ]
    (List.map outcome_string outcomes);
  Alcotest.(check bool)
    "at the deadline" true
    (Unix.gettimeofday () -. started < 1.);
  Alcotest.(check bool)
    "and cancelled" true
    (Lwt.state stalled = Lwt.Fail Lwt.Canceled);
  Alcotest.(check bool) "deadline reached" true (F.deadline_reached outcomes)

(* A map cancelled from outside fails with [Lwt.Canceled], and does not start
   the next item, whichever of the item and its timer Lwt cancels first. *)
let test_fanout_cancelled () =
  let stalled, _ = Lwt.task () in
  let started = ref [] in
  let f x =
    started := x :: !started;
    if x = 0 then stalled else Lwt.return x
  in
  let p = F.map ~concurrency:1 ~deadline:10. f [ 0; 1 ] in
  Lwt.cancel p;
  Alcotest.(check bool) "cancelled" true (Lwt.state p = Lwt.Fail Lwt.Canceled);
  Alcotest.(check (list int)) "the next item not started" [ 0 ] !started

let () =
  Alcotest.run "ocamlorg_mcp"
    [
      ( "dispatch",
        [
          Alcotest.test_case "initialize" `Quick test_initialize;
          Alcotest.test_case "initialize echoes supported version" `Quick
            test_initialize_echoes_supported_version;
          Alcotest.test_case "initialize falls back on unsupported version"
            `Quick test_initialize_falls_back_on_unsupported_version;
          Alcotest.test_case "tools/list" `Quick test_tools_list;
          Alcotest.test_case "ping method" `Quick test_jsonrpc_ping;
          Alcotest.test_case "unknown tool" `Quick test_unknown_tool;
          Alcotest.test_case "unknown method" `Quick test_unknown_method;
          Alcotest.test_case "notification" `Quick test_notification_no_reply;
          Alcotest.test_case "invalid json" `Quick test_invalid_json;
        ] );
      ( "rate_limiter",
        [
          Alcotest.test_case "window" `Quick test_rate_limit_window;
          Alcotest.test_case "strip_port" `Quick test_rate_limit_strip_port;
          Alcotest.test_case "reset" `Quick test_rate_limit_reset;
          Alcotest.test_case "bounded" `Quick test_rate_limit_bounded;
          Alcotest.test_case "hard cap" `Quick test_rate_limit_hard_cap;
          Alcotest.test_case "warning" `Quick test_rate_limit_warning;
          Alcotest.test_case "429 response" `Quick test_rate_limit_response;
        ] );
      ( "cache",
        [
          Alcotest.test_case "hit/miss" `Quick test_cache_hit_miss;
          Alcotest.test_case "expiry" `Quick test_cache_expiry;
          Alcotest.test_case "eviction" `Quick test_cache_eviction;
        ] );
      ( "injection",
        [
          Alcotest.test_case "tools/list includes injected" `Quick
            test_injected_tools_list;
          Alcotest.test_case "tools/call dispatches to injected" `Quick
            test_injected_tool_call;
        ] );
      ( "async",
        [
          Alcotest.test_case "in-band error is not cached" `Quick
            test_async_error_not_cached;
          Alcotest.test_case "successful result is cached" `Quick
            test_async_success_cached;
          Alcotest.test_case "cache key is canonical" `Quick
            test_cache_key_canonical;
          Alcotest.test_case "partial result is not cached" `Quick
            test_partial_not_cached;
          Alcotest.test_case "partial marked twice" `Quick test_partial_twice;
        ] );
      ( "fanout",
        [
          Alcotest.test_case "order and errors" `Quick
            test_fanout_order_and_errors;
          Alcotest.test_case "bounded concurrency" `Quick
            test_fanout_concurrency;
          Alcotest.test_case "deadline" `Quick test_fanout_deadline;
          Alcotest.test_case "stalled item" `Quick test_fanout_stalled_item;
          Alcotest.test_case "cancelled from outside" `Quick
            test_fanout_cancelled;
        ] );
    ]
