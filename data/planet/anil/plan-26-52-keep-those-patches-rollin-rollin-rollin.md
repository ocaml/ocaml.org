---
title: '.plan-26-52: Keep those patches rollin'' rollin'' rollin'''
description: Releasing cohttp 7.0 after a Christmas of security hardening, property
  testing HTTP with Hegel, tracking Santa with Tessera v2, and chilling.
url: https://anil.recoil.org/notes/2026w52
date: 2026-12-27T00:00:00-00:00
preview_image: https://anil.recoil.org/images/26w52-wordcloud-2.640.webp
authors:
- Anil Madhavapeddy
source:
ignore:
keywords:
- MirageOS
- async
- christmas
- cohttp
- eio
- functional programming
- hegel
- lwt
- santa
- tessera
---

<p>I made it through a full year of weeknotes after promising <a href="https://mynameismwd.org">Michael Dales</a> for several years that I would! I've finally gotten into the habit; the trick was to write them constantly rather than try to catch up at the end of the week. I maintain these public notes and also my own private writings in a single directory, and then promote them in about an hour or so into a post.</p>
<p>The one casualty of this new process has been not keeping my beloved <a href="https://www.leuchtturm1917.co.uk">Leuchtturm1917 bullet journal</a> updated.
My tradition for some years has been to read my physical journals at every
year-end and have a ponder while relaxing over the break. Since my notes are
digital for once, I generated a wordcloud of the year's writings.</p>
<p><img src="https://anil.recoil.org/images/26w52-wordcloud-2.webp" alt="%c" title="My 2026 in words. So many words."></p>
<p>As expected, the breakthrough project this year was <a href="https://anil.recoil.org/projects/tessera">Tessera</a> which I went on about
quite a lot in my writing, along with a very
healthy amount of functional programming! 'Security' barely appeared at the start of the year,
and by the middle part of the year I was spending almost every weekend frantically fixing
some critical issue somewhere!</p>
<p>But plenty of fun was had too, of course...</p>
<p><img src="https://anil.recoil.org/images/26w52-collage.webp" alt="%c"></p>
<p><em>(From top left: <a href="https://anil.recoil.org/notes/2026w1">temple</a>, <a href="https://anil.recoil.org/notes/2026w5">mill</a>, <a href="https://anil.recoil.org/notes/2026w6">viva</a>, <a href="https://anil.recoil.org/notes/2026w7">lego</a>, <a href="https://anil.recoil.org/notes/2026w8">delhi</a>, <a href="https://anil.recoil.org/notes/fpl-launch">giant-ron</a>, <a href="https://anil.recoil.org/notes/2026w16">docker</a>, <a href="https://anil.recoil.org/notes/2026w17">team-ox</a>, <a href="https://anil.recoil.org/notes/2026w19">cci</a>, <a href="https://anil.recoil.org/notes/2026w24">crowcroft</a>, <a href="https://anil.recoil.org/notes/ten-years-of-cci">sir-David</a>, <a href="https://anil.recoil.org/notes/2026w37">cows</a>, <a href="https://anil.recoil.org/notes/2026w42">loo-of-the-year</a>, <a href="https://anil.recoil.org/notes/openuk-tessera-award">house-of-commons</a>, <a href="https://anil.recoil.org/notes/2026w49">patrick-'tache</a> and <a href="https://anil.recoil.org/notes/2026w51">pembroke</a>)</em></p>
<h2><a href="https://anil.recoil.org/news.xml#tessera-v2-and-santa" class="anchor" aria-hidden="true"></a>Tessera v2 and Santa</h2>
<p><a href="https://anil.recoil.org/papers/2026-tessera-v2">Tessera v2</a> had a festive outing on Christmas Eve by <a href="https://anil.recoil.org/notes/santessera">helping to track Santa</a> via <a href="https://tessanta.exe.xyz">live v2 embeddings</a> as he did his rounds. The global embeddings for 2019-2025 will be released properly in January courtesy of <a href="https://www.dclimate.net/">dClimate</a>, and I have a <a href="https://github.com/ucam-eo/geotessera/pull/486">GeoTessera PR</a> open to read them directly from Icechunk. More on that in the new year after the break!</p>
<p><a href="https://crank.recoil.org/videos/watch/e8701500-fdb0-4b72-bd43-9b0c608a918f">Santa delivers Tessera v2 embeddings</a></p>
<h2><a href="https://anil.recoil.org/news.xml#a-bit-of-festive-hacking" class="anchor" aria-hidden="true"></a>A bit of festive hacking</h2>
<h3><a href="https://anil.recoil.org/news.xml#a-very-cohttp-christmas" class="anchor" aria-hidden="true"></a>A very cohttp Christmas</h3>
<p>Since I was getting totally snowed under by random people suddenly reporting bugs in <a href="https://github.com/mirage/ocaml-cohttp">ocaml-cohttp</a>, I deployed fixing all of them as the best defence.
<a href="https://anil.recoil.org/notes/2026w51">Last week</a> I opened a rollup of 19 <a href="https://github.com/mirage/ocaml-cohttp">cohttp</a> fixes from running Scrutineer in patch mode. I kept going to churn through them all and after 65 merged PRs across six rollups (<a href="https://github.com/mirage/ocaml-cohttp/pull/1187">1</a>, <a href="https://github.com/mirage/ocaml-cohttp/pull/1196">2</a>, <a href="https://github.com/mirage/ocaml-cohttp/pull/1203">3</a>, <a href="https://github.com/mirage/ocaml-cohttp/pull/1212">4</a>, <a href="https://github.com/mirage/ocaml-cohttp/pull/1225">5</a>, <a href="https://github.com/mirage/ocaml-cohttp/pull/1238">6</a>), I released <a href="https://github.com/mirage/ocaml-cohttp/releases/tag/v7.0.0">cohttp 7.0.0</a>!</p>
<p>Cohttp is more complicated than the average HTTP client as it is abstracted over multiple Lwt, Async, Eio, curl, Mirage and JavaScript backends, and many of the bugs came from these behaving slightly differently from each other.</p>
<h3><a href="https://anil.recoil.org/news.xml#property-testing-http-with-hegel" class="anchor" aria-hidden="true"></a>Property testing HTTP with Hegel</h3>
<p>Rather than just depend on LLM scanning, I also added <a href="https://github.com/mirage/ocaml-cohttp/pull/1214">property tests</a> using <a href="https://hegel.dev">Hegel</a>, which is a family of property-based testing libraries from the <a href="https://hypothesis.works">Hypothesis</a> developers at <a href="https://antithesis.com">Antithesis</a>. It has an <a href="https://opam.ocaml.org/packages/hegel/">OCaml frontend in opam</a>.</p>
<p>The tests now have a model of HTTP/1.1 messages that generates both requests and responses, and then splits the bytes at arbitrary points to find errors in the parsers and serialisers. The model drives the Lwt, Async and Eio clients and servers, and so it's quite good at finding the places where they differ observably. This turned up a bunch more bugs that I fixed in a release as well.</p>
<p>Each property draws values from a test case and then checks what comes back. For example, this snippet checks that (up to) four pipelined requests all roundtrip parsing successfully, irrespective of where the input is split:</p>
<pre><code class="language-ocaml">let pipelined_requests tc =
  let rs = draw tc ~label:"requests" (lists Gen.request ~max_size:4 ()) in
  let ic = IO.input (Gen.cut tc (Wire.concat Wire.render_request rs)) in
  List.iter (check_request tc ic) rs;
  require tc ~msg:"Eof after the last request" (Request.read ic = `Eof);
  same tc "rest" "" (IO.rest ic)
</code></pre>
<p>Hegel helpfully shrinks failures to a minimal set of requests like AFL does.
It's a nice complement to <a href="https://gazagnaire.org">Thomas Gazagnaire</a>'s
<a href="https://github.com/samoht/alcobar">Alcobar</a> which also bridges its input to
<a href="https://github.com/AFLplusplus/AFLplusplus">AFL</a>. Hegel doesn't need compiler
instrumentation though, and seems to run <em>really</em> quickly without long fuzzing.</p>
<h3><a href="https://anil.recoil.org/news.xml#eio-and-uring-fixes" class="anchor" aria-hidden="true"></a>Eio and uring fixes</h3>
<p>Some of the cohttp fixes showed up potential improvements in <a href="https://github.com/ocaml-multicore/eio">Eio</a>, like making the <a href="https://github.com/ocaml-multicore/eio/pull/1027">buffer limit in <code>Buf_read</code> mutable</a>.</p>
<p>I also returned to the <a href="https://anil.recoil.org/notes/2026w48">NUL bytes in paths</a> from a few weeks ago, as this is another edge case that LLMs seem to love reporting on. The uring bindings now <a href="https://github.com/ocaml-multicore/ocaml-uring/pull/185">consistently fail with <code>ENOENT</code></a>, and a <a href="https://github.com/ocaml-multicore/eio/pull/1028">companion Eio PR</a> stops those exceptions from terminating the event loop (and often the whole program).</p>
<h2><a href="https://anil.recoil.org/news.xml#fun-links" class="anchor" aria-hidden="true"></a>Fun links</h2>
<p>I met up with <a href="https://profiles.imperial.ac.uk/joshua.millar22">Josh Millar</a> in Belfast at the <a href="https://anil.recoil.org/notes/2026w49">now-traditional</a> <a href="https://sinnamoncoffee.co.uk">Sinnamon</a> coffee near Queen's! He gave me a bunch of great ideas of how to mess around with bigraphs for our Recoil collective, which I've now been doing.</p>
<p><img src="https://anil.recoil.org/images/26w52-1.webp" alt="%c" title="Josh and me hanging at Queen's University"></p>
<p>I also jotted down my <a href="https://anil.recoil.org/notes/sandersonfest">spoiler-free reading order</a> for Brandon Sanderson's <a href="https://en.wikipedia.org/wiki/Cosmere">Cosmere</a>, following a Christmas request from Sara. It's 24 books long, so that's 2027 sorted for a re-read...</p>
<p>Elsewhere from my feeds this week:</p>
<ul>
<li><a href="https://nesbitt.io">Andrew Nesbitt</a>'s <a href="https://nesbitt.io/2026/12/26/this-week-in-package-management">package management roundup</a> covers the audacious <a href="https://www.openwall.com/lists/oss-security/2026/12/24/12">backdoor in Debian's anacron</a>. This got as far as Ubuntu 26.10, and Debian released a fix on Christmas Eve.</li>
<li><a href="https://patrick.sirref.org">Patrick Ferris</a> can now <a href="https://patrick.sirref.org/void-process-mgr/">wrap an Eio process manager</a> with his increasingly cool 'void' library, so that everything it spawns is sandboxed. See previous bullet point for why :-)</li>
<li><a href="https://loosemore.com/">Tom Loosemore</a> digs into an interesting US-centric Google study showing that people are <a href="http://loosemore.com/?p=672">using AI to battle with public services</a>. I'd really like to see more geographically specific information on this, like from gov.uk.</li>
<li><a href="https://www.tunbury.org/">Mark Elvers</a>' <a href="https://www.tunbury.org/2026/12/21/week-51">FPGA ZINC machine</a> from <a href="https://anil.recoil.org/notes/2026w50">a few weeks ago</a> now has a screen, keyboard and Ethernet. Blimey.</li>
</ul>
<p>Next week, onto my 2026 recap post and what I'm looking forward to in 2027! Happy new year everyone!</p><h1>References</h1><ul><li>Madhavapeddy (2026). .plan-26-08: At AI summit, Shriram's PL opinions, Zarr hacking. <a href="https://doi.org/10.59350/wvx71-0na91" target="_blank"><i>10.59350/wvx71-0na91</i></a></li>
<li>Madhavapeddy (2026). The FP Launchpad takes off at IIT Madras. <a href="https://doi.org/10.59350/4bsr3-h6735" target="_blank"><i>10.59350/4bsr3-h6735</i></a></li>
<li>Madhavapeddy (2026). Sir David Attenborough joins us to celebrate the Cambridge Conservation Initiative. <a href="https://doi.org/10.59350/x6p6q-85p79" target="_blank"><i>10.59350/x6p6q-85p79</i></a></li>
<li>Feng et al (2026). TESSERA v2: Scaling Pixel-wise Earth Foundation Models. arXiv. <a href="https://doi.org/10.48550/arXiv.2607.03949" target="_blank"><i>10.48550/arXiv.2607.03949</i></a></li></ul>
