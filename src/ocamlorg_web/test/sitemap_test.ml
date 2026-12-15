(* The sitemap lists exactly the tool pages the site serves: the docs-mcp page
   only when the MCP endpoint is enabled (issue #4041). *)

module S = Ocamlorg.Import.String

let sitemap () =
  let b = Buffer.create 65536 in
  Lwt_main.run
    (Lwt_seq.iter_s
       (fun s -> Lwt.return (Buffer.add_string b s))
       Ocamlorg_web.Sitemap.data);
  Buffer.contents b

let listed sitemap slug =
  S.contains_s sitemap
    ("<loc>https://ocaml.org" ^ Ocamlorg.Url.tool_page slug ^ "</loc>")

let test_docs_mcp_page_exists () =
  Alcotest.(check bool)
    "docs-mcp tool page" true
    (Option.is_some (Data.Tool_page.get_by_slug "docs-mcp"))

(* Read as Config reads it, so the test holds whether or not CI sets it. *)
let mcp_enabled =
  match Sys.getenv_opt "OCAMLORG_MCP_ENABLED" with
  | Some s -> List.mem (String.lowercase_ascii s) [ "true"; "1" ]
  | None -> false

let test_docs_mcp_listed () =
  Alcotest.(check bool)
    "docs-mcp listed iff MCP enabled" mcp_enabled
    (listed (sitemap ()) "docs-mcp")

let test_tool_pages () =
  let sitemap = sitemap () in
  let visible = Ocamlorg_web.Handler.visible_tool_pages () in
  List.iter
    (fun (p : Data.Tool_page.t) ->
      let served =
        List.exists (fun (v : Data.Tool_page.t) -> v.slug = p.slug) visible
      in
      Alcotest.(check bool) p.slug served (listed sitemap p.slug))
    Data.Tool_page.all

let () =
  Alcotest.run "sitemap"
    [
      ( "tool pages",
        [
          Alcotest.test_case "docs-mcp page exists" `Quick
            test_docs_mcp_page_exists;
          Alcotest.test_case "docs-mcp listed iff MCP enabled" `Quick
            test_docs_mcp_listed;
          Alcotest.test_case "listed iff served" `Quick test_tool_pages;
        ] );
    ]
