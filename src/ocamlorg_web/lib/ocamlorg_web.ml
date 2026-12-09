module Handler = Handler
(** Entrypoint to OCaml.org' web library. *)

module Graphql = Graphql

(* Exposed for tests: the Block B doc-HTML sanitiser / reference extractor
   (issue #3775). *)
module Mcp_doc_html = Mcp_doc_html

(* Exposed for tests: the MCP tool assembly (issue #3775), so the red-team
   transport test can drive the production sanitisation projections
   ([sanitized_doc_fields] / [sanitized_overview_fields]) end to end through the
   JSON-RPC transport. *)
module Mcp_tools = Mcp_tools

(* Exposed for tests: the docs-ci accessors of the MCP tools that read docs-ci
   beyond one page, which tests replace with a stand-in. *)
module Mcp_docs = Mcp_docs

(* Exposed for tests: ocaml_module_find. *)
module Mcp_find_module = Mcp_find_module

(* Exposed for tests: ocaml_package_versions and ocaml_package_changelog. *)
module Mcp_version_tools = Mcp_version_tools

(* Exposed for tests: ocaml_module_changes. *)
module Mcp_api_changes = Mcp_api_changes

(* Exposed for tests: build results from check.ci.ocaml.org (#3847). *)
module Package_health = Package_health

(* Exposed for tests: the sitemap lists only the tool pages the site serves
   (#4041). *)
module Sitemap = Sitemap

(* Exposed for tests: the /conferences/ocaml/** route and the middleware chain
   in front of it. *)
let v2_assets_route = Router.v2_assets_route
let middleware_chain = Middleware.chain

(* Set up basic logging for logs that would happen before Dream is set up. *)
let () =
  Logs.set_reporter (Logs.format_reporter ());
  Logs.set_level (Some Info)

(* Exposed for tests: unhandled exceptions get the internal error page instead
   of an empty 500 (issue #1178). Dream also calls the error handler for the 4xx
   and 5xx responses of the application, such as the 404 page and the JSON 429
   of the MCP rate limiter, which go through unchanged. *)
let error_handler =
  Dream.error_template (fun error _debug_dump response ->
      match (error.Dream.condition, error.Dream.caused_by) with
      | (`Exn _ | `String _), `Server ->
          Dream.set_header response "Content-Type" Dream.text_html;
          Dream.set_body response (Ocamlorg_frontend.internal_error ());
          Lwt.return response
      | _ -> Lwt.return response)

let run () =
  Mirage_crypto_rng_unix.use_default ();
  let state = Ocamlorg_package.init () in
  try
    Dream.run ~interface:"0.0.0.0" ~port:Config.http_port ~error_handler
    @@ Dream.logger @@ Middleware.chain @@ Router.router state
  with
  | Unix.Unix_error (err, fn, _) ->
      Format.eprintf "%S failed: %s@." fn (Unix.error_message err);
      (match err with
      | EADDRINUSE ->
          Format.eprintf
            "Hint: Try changing the value of the environment variable \
             OCAMLORG_HTTP_PORT@."
      | _ -> ());
      exit 2
  | exn ->
      Format.eprintf "%s" (Printexc.to_string exn);
      exit 2
