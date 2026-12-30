---
title: Tracking lots of repository activity with Ruminant and Thicket
description: Thicket.dev now covers multiple communities across GitHub and Tangled,
  with self-hosted LLM summaries, Atom and Markdown versions of every page, and AI
  disclosure tags.
url: https://anil.recoil.org/notes/thicket
date: 2026-12-29T00:00:00-00:00
preview_image: https://anil.recoil.org/images/thicket-ss.640.webp
authors:
- Anil Madhavapeddy
source:
ignore:
keywords:
- activity
- mirageos
- monthly
- multicore
- oxcaml
- pos
- ruminant
- summaries
- tangled
- thicket
---

<p>I've <a href="https://anil.recoil.org/notes/2026w13">wrote</a> a code forge summariser called <a href="https://thicket.dev">Thicket.dev</a> to keep track of repository activity earlier this year. The first rough-around-the-edges version has a surprising number of users (who ping me when it goes down). Given how much more code is being published these days, I need more robust monthly summaries across lots of repositories, and to monitor new code hosting systems such as <a href="https://tangled.org">Tangled</a>.</p>
<p>Therefore, I've pushed out an update to Thicket that adds support for multiple communities, uses a Cambridge vLLM setup so it's entirely self-hosted, and increases the quality of the metadata summaries via newer models and an iterative reviewer. This release also adds support for agentic monorepos, which typically have tens of thousands of commits and are better digested by using LLMs to read patches and group them into threads of work.</p>
<p><a href="https://crank.recoil.org/videos/watch/09d5113c-bc80-4f6d-b50d-86bbd31a3296">Thicket.dev preview</a></p>
<p>The new Thicket frontend has some nice features:</p>
<ul>
<li>The new UI has year, month and week columns that are linked and independently scrollable. Clicking a citation in a monthly opens the connected week.</li>
<li>Has Atom feeds for a community or temporal resolution (monthly/weekly). Just append <code>.xml</code> to a URL to get the relevant feed, or grab the <a href="https://thicket.dev/c/ocaml/feeds.opml">OPML file</a> for all feeds in a community.</li>
<li>Agents can also append <code>.md</code> to any URL and get a Markdown version, and there's an <a href="https://thicket.dev/llms.txt">llms.txt</a> to help them find their way around.</li>
<li>It's hella faster than before as the frontend doesn't load in zillions of bits of JSON.</li>
<li>It outputs <a href="https://www.w3.org/community/reports/ai-content-disclosure/CG-FINAL-ai-content-disclosure-20261009/">W3C AI disclosure tags</a> so that search engines don't pick up the auto-generated summaries as ground truth.</li>
</ul>
<p>Repositories are grouped into communities, each with its own weekly, monthly and yearly summaries. Sample a few:</p>
<ul>
<li><a href="https://thicket.dev/c/ocaml/">OCaml</a>, with subcommunities for the <a href="https://thicket.dev/c/ocaml/core">core compiler</a>, <a href="https://thicket.dev/c/ocaml/ecosystem">ecosystem</a>, <a href="https://thicket.dev/c/ocaml/tools">tools</a>, <a href="https://thicket.dev/c/ocaml/multicore">multicore</a>, <a href="https://thicket.dev/c/ocaml/oxcaml">OxCaml</a>, <a href="https://thicket.dev/c/ocaml/mirage">MirageOS</a> and <a href="https://thicket.dev/c/ocaml/numerical">numerical</a> libraries like Raven.</li>
<li><a href="https://thicket.dev/c/cambridge/">Cambridge</a>, for projects from my colleagues such as <a href="https://thicket.dev/c/cambridge/life">LIFE</a>, <a href="https://thicket.dev/c/cambridge/geocaml">Geocaml</a> and <a href="https://thicket.dev/c/cambridge/forester">Forester</a>.</li>
<li><a href="https://thicket.dev/c/tessera/">Tessera</a>, for the <a href="https://anil.recoil.org/projects/tessera">geospatial foundation model</a>, libraries and tools around it.</li>
<li><a href="https://thicket.dev/c/blacksun/">Blacksun</a> is <a href="https://gazagnaire.org">Thomas Gazagnaire</a> and my agentic bleeding edge monorepos, with selected libraries that are extracted and published.</li>
</ul>
<h2><a href="https://anil.recoil.org/news.xml#working-across-github-and-tangled" class="anchor" aria-hidden="true"></a>Working across GitHub and Tangled</h2>
<p>Thicket is just the frontend, and the summaries themselves come from a companion tool called <a href="https://tangled.org/anil.recoil.org/ox/tree/main/u/recoil/ruminant">Ruminant</a> that chews through the activity in each repository. I find it useful to summarise busy GitHub repositories with lots of PRs like <a href="https://thicket.dev/c/ocaml/oxcaml">OxCaml</a>, but also projects hosted elsewhere like the <a href="https://thicket.dev/c/cambridge/repos/tangled/tangled.org/core">Tangled core repository</a>.</p>
<p>These two forges are very different to query. The centralised GitHub is a pain to work with, as querying metadata regularly returns HTTP 500 errors and needs retry loops (even with an access token). The semi-decentralised Tangled, which <a href="https://anil.recoil.org/notes/disentangling-git-with-bluesky">runs over</a> the <a href="https://atproto.com">AT Protocol</a>, is easily available via multiple indices and Git mirrors. Ruminant hides these differences by converting both into the same records, so the rest of the pipeline doesn't care where a project is hosted.</p>
<h2><a href="https://anil.recoil.org/news.xml#summarising-with-a-local-llm" class="anchor" aria-hidden="true"></a>Summarising with a local LLM</h2>
<p>Once the activity is gathered, Ruminant invokes an LLM to write a weekly summary for each repository, and then builds these up into the monthly and yearly ones. The monthly and yearly drafts are also reviewed against the original activity traces in separate requests, and rewritten if there are mistakes.</p>
<p>A week of ~1,000 commits into a monorepo needs 200-300 LLM requests, and we also want to handle private repositories, so this is where having a local model really helps! Our vLLM instance is hosted by <a href="https://toao.com">Sadiq Jaffer</a> and <a href="https://www.tunbury.org/">Mark Elvers</a> in the Computer Lab and runs a fast Qwen4. The results are committed to a <a href="https://tangled.org/anil.recoil.org/ruminant-data">Git archive</a>, which Thicket then indexes and serves:</p>
<p><img src="https://anil.recoil.org/images/ruminant-arch.svg" alt="%c" title="Ruminant gathers and summarises the activity from GitHub and Tangled, and Thicket serves up the results"></p>
<h2><a href="https://anil.recoil.org/news.xml#dogfooding-oxcaml-use" class="anchor" aria-hidden="true"></a>Dogfooding OxCaml use</h2>
<p>Both Ruminant and Thicket are written in <a href="https://anil.recoil.org/projects/oxcaml">OxCaml</a>, and the site is a nice workout for it as it's driven via an in-process DuckDB binding to my <a href="https://anil.recoil.org/notes/oxcaml-httpz">httpz webserver</a>. The aim is to minimise allocation so the garbage collector has as little to do as possible when hosting queries, using two language extensions:</p>
<ul>
<li><a href="https://oxcaml.org/documentation/unboxed-types/intro/">Unboxed types</a> are passed around directly in registers. A tuple or an <code>int64</code> in OCaml is usually a <a href="https://dev.realworldocaml.org/runtime-memory-layout.html">pointer into a heap block</a>, whereas the unboxed <code>#(...)</code> and <code>int64#</code> versions below are direct values.</li>
<li><a href="https://oxcaml.org/documentation/stack-allocation/intro/">Local values</a> are annotated <code>@ local</code> below, and are compiler-checked that they don't escape their scope. They can therefore be stack-allocated, and destructed when the function that invoked them returns or raises an exception.</li>
</ul>
<p>For example, nullable integers come out of DuckDB as unboxed tuples and are read from a <code>local</code> row:</p>
<pre><code class="language-ocaml">val int64_or_null : binder -&gt; string -&gt; (row @ local -&gt; #(bool * int64_u))

match f row with #(true, n) -&gt; I64.to_int n | #(false, _) -&gt; 0
</code></pre>
<p>Similarly, the web handlers for serving Thicket have type <code>Req.t @ local -&gt; Resp.respond @ local -&gt; unit</code>, so every HTTP request is stack-allocated. Over in Ruminant, which has to scan through all those patches, the compiler also <a href="https://oxcaml.org/documentation/miscellaneous-extensions/zero_alloc_check/">checks</a> that inner loops like this one don't allocate on the heap:</p>
<pre><code class="language-ocaml">let[@zero_alloc] rec line_end s pos =
  if pos = String.length s || s.[pos] = '\n' then pos
  else line_end s (pos + 1)
</code></pre>
<p>It's nice, therefore, that Thicket <a href="https://thicket.dev/c/ocaml/oxcaml/2026/summary">summarises the year in OxCaml</a> using OxCaml!</p>
<h2><a href="https://anil.recoil.org/news.xml#whats-next" class="anchor" aria-hidden="true"></a>What's next</h2>
<p>I'll add more repositories and communities like Rocq and Lean soon, as well as Zulip integration to post the summaries to topics that our local users can subscribe to. One feature I'd <em>really</em> like in these chat systems is a way to tag such autogenerated messages so that they can be (e.g.) excluded from searches (to avoid polluting the human messages) and also simply to allow users to avoid being spammed by them if they don't want them. Perhaps it's enough to post them from a bot account that users can mute.</p><h1>References</h1><ul><li>Madhavapeddy (2026). .plan-26-13: Oxidised, standardised, and syndicated. <a href="https://doi.org/10.59350/ddx61-wd948" target="_blank"><i>10.59350/ddx61-wd948</i></a></li>
<li>Madhavapeddy (2025). Socially self-hosting source code with Tangled on Bluesky. <a href="https://doi.org/10.59350/r80vb-7b441" target="_blank"><i>10.59350/r80vb-7b441</i></a></li>
<li>Madhavapeddy (2026). My (very) fast zero-allocation webserver using OxCaml. <a href="https://doi.org/10.59350/9c6bz-kb659" target="_blank"><i>10.59350/9c6bz-kb659</i></a></li></ul>
