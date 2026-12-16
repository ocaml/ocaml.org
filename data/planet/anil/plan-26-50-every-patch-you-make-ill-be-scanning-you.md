---
title: '.plan-26-50: Every patch you make, I''ll be scanning you'
description: Remembering Ken Moody, uploading the Tessera HPC lessons paper on arXiv,
  mulling AI ethics feedback, NCSC active scanning now on for Recoil.
url: https://anil.recoil.org/notes/2026w50
date: 2026-12-13T00:00:00-00:00
preview_image: https://anil.recoil.org/images/papers/2026-tessera-hpc.640.webp
authors:
- Anil Madhavapeddy
source:
ignore:
keywords:
- arxiv
- cambridge
- conservation
- dclimate
- eio
- hpc
- ken
- madhavapeddy
- tessera
- university
---

<p>I signed up to the <a href="https://hopeful.technology">Society for Hopeful Technologists</a> over the weekend!  Lots of <a href="https://hopeful.technology/about/">backers</a> there I respect from the UK scene, so looking forward to helping this develop next year.</p>
<h2><a href="https://anil.recoil.org/news.xml#ken-moody-1940-2026" class="anchor" aria-hidden="true"></a>Ken Moody (1940-2026)</h2>
<p>I was very sad to hear of the <a href="https://www.kings.cam.ac.uk/news/ken-moody-1940-2026">passing of Ken Moody</a>.
He was a professor in the <a href="https://www.cst.cam.ac.uk/research/srg">Systems Research Group</a> in the Computer Lab
<a href="https://sms.cam.ac.uk/media/1126746">for many years</a> when I started my PhD,
and was unfailingly kind. He was also one of the 'OG self-hosters' in Cambridge with
his <a href="https://wwwe.lib.cam.ac.uk/earls_colne/intro/project.htm">Earls Colne historical records</a> project!</p>
<p>When I started my PhD back in 2003, one of the very first meetings I had
was in his tutorial office in King's that my supervisor Ian Pratt (of <a href="https://anil.recoil.org/projects/xen">Xen</a> fame) shared with Ken. Ian organised a wine-and-cheese get-together
for his students, and I was (as you might imagine) quite intimidated by the grandeur of King's!
When I got to the office, the first thing I noticed was that the shelves were <em>full</em> of incredible sci-fi books, many
of which were early original editions. Ken happened to drop by, and we geeked out for a couple of hours
leafing through the collection. He even had a copy of my favourite author of that era, <a href="https://en.wikipedia.org/wiki/Julian_May">Julian May</a>,
and we bonded out over the <a href="https://en.wikipedia.org/wiki/Galactic_Milieu_Series">Galactic Milieu</a> saga!</p>
<p>Ken was also a keen environmentalist and birder, and in his later years regularly attended
our <a href="https://www.cst.cam.ac.uk/research/eeg">Energy &amp; Environment Group</a> seminars in the Lab. I took him through some of our work
on <a href="https://anil.recoil.org/papers/2023-pact-tmf">counterfactual mapping</a> in some detail, and he had lots of insights as to how rewilding efforts
in the UK could be made more productive (by avoiding <a href="https://anil.recoil.org/papers/2026-forest-leakage">leakage</a> effects,
although neither he nor I was entirely aware of that term back when we chatted!)</p>
<p>I'm sure I had a bunch of photos with Ken from the early 2000s, but I can't
immediately find them in my archives as they only start around 2007! Will dig
properly later in the week to share with <a href="https://www.cl.cam.ac.uk/~jmb25/">Jean Bacon</a>.</p>
<h2><a href="https://anil.recoil.org/news.xml#the-tessera-lessons-learnt-paper-on-arxiv" class="anchor" aria-hidden="true"></a>The Tessera lessons-learnt paper on arXiv</h2>
<p>After a <a href="https://anil.recoil.org/notes/2026w39">couple of years of hustling GPU time</a> for <a href="https://anil.recoil.org/projects/tessera">Tessera</a> across providers
(Vultr, AMD, AWS, Azure) and university HPC infra (Dawn, Zenith, Isambard),
I decided back in September there were enough
<a href="https://www.linkedin.com/posts/anilmadhavapeddy_operational-hpc-lessons-learnt-training-the-ugcPost-7508121176582352896-oEBk/">interesting</a>
lessons learnt to write up some recommendations for our colleagues who are
building and maintaining them.
The writeup "<a href="https://anil.recoil.org/papers/2026-tessera-hpc">Operational HPC lessons learnt training the Tessera geospatial foundation model series</a>" is now available on
<a href="https://arxiv.org/abs/2612.17421">arXiv</a>, after being 'on hold' since I submitted it in September.</p>
<p>In short, we recommend that HPC providers:</p>
<ul>
<li>package end-to-end tested ML containers combining hardware+software modules</li>
<li>give compute nodes routable networking for ingest needs</li>
<li>offer multi-day reservations for large checkpointed training runs</li>
<li>couple any GPU awards with durable storage and public hosting for disseminating results</li>
<li>publish tested coding-agent skills</li>
<li>expose per-job energy and carbon data.</li>
</ul>
<p><a href="https://arxiv.org/abs/2612.17421"> <img src="https://anil.recoil.org/papers/2026-tessera-hpc" alt="%c"> </a></p>
<p>Along with the GPU capabilities in new installations like Zenith and Isambard, Cambridge's <a href="https://anil.recoil.org/notes/2026w48">local LLM inference service</a> also suggests things are heading in the right direction for us here. Many thanks to the teams for their hard work here to give us the facilities we need for our research.</p>
<p>Another update to this paper I'd like to do next year is to fold in the optimisation learnings that our community friends at dClimate made when <a href="https://blog.dclimate.net/how-we-re-engineered-the-tessera-embeddings-inference-pipeline-into-a-faster-cheaper-cloud-native-open-source-library/">re-engineering the Tessera pipeline</a> for their <a href="https://anil.recoil.org/notes/2026w38">wall-to-wall embeddings</a> inference.
They parallelised into independent chunks that ordinary cloud instances could pick up, and thereby dropped the resources needed for a year of embeddings by an order of magnitude! Robert Banick from dClimate <a href="https://spatialthoughts.com/2026/10/16/cng-forum-2026/">presented this work</a> at the Cloud-Native Geospatial Forum in the USA in October (I would have loved to have been there, but teaching called in Cambridge). University HPC clusters typically don't have spot reservations, and dClimate's work shows that carefully designed batch inference can save a huge amount of compute (particularly important with the worldwide shortage of GPUs).</p>
<h2><a href="https://anil.recoil.org/news.xml#mulling-over-ai-ethics" class="anchor" aria-hidden="true"></a>Mulling over AI ethics</h2>
<p>I've been mulling over the very useful feedback to my post about <a href="https://anil.recoil.org/notes/2026w49">reasoning about when to use AI responsibly</a>. Some notes in no particular order:</p>
<ul>
<li><a href="https://patrick.sirref.org">Patrick Ferris</a> has helpfully <a href="https://patrick.sirref.org/dumfries-responsible-ai/">broken down</a> some of the more problematic aspects of the Dumfries House principles. There's an obvious tension here between the UK need to balance <a href="https://www.gov.uk/government/news/prime-minister-plan-for-britain-will-treat-ai-as-foundational-to-the-economy">economic growth</a> with <a href="https://www.bbc.co.uk/news/articles/cmx28pdqp3r3o">common sense for humanity</a> and <a href="https://thorntonandlowe.com/buying-british-pledge/">sovereignty</a>. I'm also looking at the <a href="https://oecd.ai/en/ai-principles">OECD AI principles</a>, which seem more oriented towards policymakers.</li>
<li><a href="https://jonmsterling.com">Jon Sterling</a> also <a href="https://www.jonmsterling.com/0LYN/">makes the case</a> that teaching really needs to remain a safe place for learning, especially in a residential University like Cambridge. I'm in no doubt on this one after talking to many students about their anxiety and nervousness over the current pace of change.</li>
<li>In security, Eugene Spafford made a case for <a href="https://spaf.cerias.purdue.edu/pers/Spafford-DontBlameTheAuditor-preprint.pdf">not blaming the auditor</a> and that the only responsible course of action is to rapidly patch the <a href="https://anil.recoil.org/notes/internet-immune-system">flood of vulnerabilities</a> since they represent 40 years of collective wilful technical debt. <a href="https://mynameismwd.org">Michael Dales</a> also <a href="https://digitalflapjack.com/weeknotes/2026-11-23/">similarly noted</a> that <em>"[...] we build software beyond the limits of our capabilities to understand/manage, and we have done so willingly in the seek of other forms of success beyond correctness"</em>.</li>
<li>The <a href="https://www.conservation.cam.ac.uk">CCI</a> will be running a workshop on the costs and benefits of <a href="https://anil.recoil.org/notes/ai-should-unite-conservation">AI for conservation</a> in March next year, thanks to a partner fund application by <a href="https://samreynolds.org">Sam Reynolds</a>. Patrick and I are keen to participate to help break down what 'monolithic' AI looks like. An important aspect of this is to break down the 'AI monolith' into constituent technologies, and to ascribe realistic 'business as usual' baselines to ensure we're not just treating AI use as a fait accompli without critical review.</li>
</ul>
<p>For my Christmas reading, I'm queuing up the basics (re-reading Ostrom's <a href="https://doi.org/10.1017/CBO9780511807763">Governing the Commons</a>)
and also dusting off an old copy of <a href="https://en.wikipedia.org/wiki/After_Virtue">After Virtue</a> that I picked up in 2006
and never got around to actually reading myself!</p>
<p>While not quite directly related, I've also spent some time this week writing
down my thoughts on the impact of the <a href="https://www.gov.uk/government/news/childhood-first-government-raises-social-media-age-to-16-from-may-2027">social media ban for under-16s</a> on
our University comms. I sit on various committees in the University and
Pembroke for whom this is relevant, so I'll publish it next week after more
review.</p>
<h2><a href="https://anil.recoil.org/news.xml#on-matters-of-hacking-and-cybersecurity" class="anchor" aria-hidden="true"></a>On matters of hacking and cybersecurity</h2>
<h3><a href="https://anil.recoil.org/news.xml#signed-up-to-the-national-cyber-security-centre-scanners" class="anchor" aria-hidden="true"></a>Signed up to the National Cyber Security Centre scanners</h3>
<p>Following my <a href="https://anil.recoil.org/notes/self-hosters-whois">PSA about the NCSC's vulnerability scans</a>,
our voluntary cooperative <a href="https://anil.recoil.org/notes/recoil-self-hosting-2026">Recoil Dot Org</a> has
now been approved as an organisation on the NCSC's early warning service!!
<a href="https://nick.recoil.org">Nick Ludlam</a> and I can now register Recoil's domains and IP blocks directly
for vulnerability monitoring.</p>
<p>I'll keep you tuned on anything interesting that
happens on our little IPv4 block...</p>
<p><img src="https://anil.recoil.org/images/ncsc-ss-2.webp" alt="%c" title="The automated DNS scan has already found a bunch of stuff that I'd entirely forgotten about"></p>
<h3><a href="https://anil.recoil.org/news.xml#ocaml-hacking" class="anchor" aria-hidden="true"></a>OCaml hacking</h3>
<p>Most of my <a href="https://github.com/ocaml-multicore/eio">Eio</a> hacking this week has gone towards making the Windows backend more complete for edge cases. We merged fixes to retry unconnected UDP receives after an ICMP reset (<a href="https://github.com/ocaml-multicore/eio/pull/1014">#1014</a>), share one sink when stdout/stderr are the same (<a href="https://github.com/ocaml-multicore/eio/pull/1015">#1015</a>), stop leaking process handles on allocation failures (<a href="https://github.com/ocaml-multicore/eio/pull/1016">#1016</a>), allow OS allocation of ports for network tests (<a href="https://github.com/ocaml-multicore/eio/pull/1020">#1020</a>) and load DLLs correctly in bytecode (<a href="https://github.com/ocaml-multicore/eio/pull/1017">#1017</a>). I'm still working on PRs to expose the local address of a datagram socket (<a href="https://github.com/ocaml-multicore/eio/pull/1021">#1021</a>), separate open access rights from different Win32 APIs (<a href="https://github.com/ocaml-multicore/eio/pull/1022">#1022</a>) and allow renaming open files and subtrees (<a href="https://github.com/ocaml-multicore/eio/pull/1005">#1005</a>). I'm also reviewing new temporary directory helpers (<a href="https://github.com/ocaml-multicore/eio/pull/1019">#1019</a>) that <a href="https://patrick.sirref.org">Patrick Ferris</a> has <a href="https://patrick.sirref.org/weekly-2026-w50/">started off</a>.</p>
<p>In the dependency cone, <a href="https://github.com/ocaml-multicore/ocaml-uring">ocaml-uring</a> now has flags for <code>readv_fixed</code>/<code>writev_fixed</code> (<a href="https://github.com/ocaml-multicore/ocaml-uring/pull/183">#183</a>). I'm using this to test out strategies for direct I/O to bypass buffer caches, as some of our ZFS copying is painfully slow right now in the backend Tessera and <a href="https://anil.recoil.org/papers/2025-evidence-tap">Evidence TAP</a> infrastructure.</p>
<h3><a href="https://anil.recoil.org/news.xml#fpga-and-webassembly-operating-systems" class="anchor" aria-hidden="true"></a>FPGA and webassembly operating systems</h3>
<p>AI assistance is leading to some remarkable projects in the world of systems
engineering. <a href="https://www.tunbury.org/">Mark Elvers</a> built an <a href="https://www.tunbury.org/2026/12/02/zinc-fpga/">FPGA version of the ZINC
bytecode</a> that drives OCaml
using HardCaml. I also have <a href="https://anil.recoil.org/notes/fpgas-hardcaml">one of these</a> sitting on my desk at Cambridge, so I
intend to bring this up when I get back after the vacation period.</p>
<p>Another project that I'm really impressed by is
<a href="https://unkernel.dev">unkernel</a>. This one builds a <em>custom CPU</em> interpreter
(!) that's optimised for running in a wasm environment. It boots up incredibly
quickly and is easy to add 'device drivers' for in the WASI environment. I
played around with it quickly and only had to fix <a href="https://github.com/pithings/unkernel/pull/316">one limitation</a> to get OCaml 5.5.2
compiling there in native code!</p>
<p>These projects do go beyond 'just vibe coding' in my mind, as they required
quite insightful choices in the architecture before the system snapped into place.</p><h1>References</h1><ul><li>Balmford et al (2024). PACT Tropical Moist Forest Accreditation Methodology v2.1. Cambridge Open Engage. <a href="https://doi.org/10.33774/coe-2024-gvslq" target="_blank"><i>10.33774/coe-2024-gvslq</i></a></li>
<li>d'Albertas et al (2026). Estimating the carbon impacts of leakage from forest restoration and the costs of reducing them. Research Square. <a href="https://doi.org/10.21203/rs.3.rs-9440067/v1" target="_blank"><i>10.21203/rs.3.rs-9440067/v1</i></a></li>
<li>Madhavapeddy (2026). .plan-26-39: End of my sabbatical, and I feeeel fine!. <a href="https://doi.org/10.59350/veb7j-vh038" target="_blank"><i>10.59350/veb7j-vh038</i></a></li>
<li>Feng et al (2026). Operational HPC lessons learnt training the Tessera geospatial foundation model series. arXiv. <a href="https://doi.org/10.48550/arXiv.2612.17421" target="_blank"><i>10.48550/arXiv.2612.17421</i></a></li>
<li>Madhavapeddy (2026). The Internet needs an antibotty immune system, stat. <a href="https://doi.org/10.59350/snnnf-asc02" target="_blank"><i>10.59350/snnnf-asc02</i></a></li>
<li>Madhavapeddy (2025). Technology needs to unite conservation, not divide it. <a href="https://doi.org/10.59350/vwrvd-3sg08" target="_blank"><i>10.59350/vwrvd-3sg08</i></a></li>
<li>Madhavapeddy (2026). Self-hosting email the hard way from your own routable IPv4 block up. <a href="https://doi.org/10.59350/gj8re-sca95" target="_blank"><i>10.59350/gj8re-sca95</i></a></li>
<li>Jaffer et al (2025). AI-assisted Living Evidence Databases for Conservation Science. Cambridge Open Engage. <a href="https://doi.org/10.33774/coe-2025-rmsqf" target="_blank"><i>10.33774/coe-2025-rmsqf</i></a></li>
<li>Madhavapeddy (2025). Programming FPGAs using OCaml. <a href="https://doi.org/10.59350/bxnyj-v6f40" target="_blank"><i>10.59350/bxnyj-v6f40</i></a></li>
<li>Ostrom (1990). Governing the Commons: The Evolution of Institutions for Collective Action. Cambridge University Press. <a href="https://doi.org/10.1017/CBO9780511807763" target="_blank"><i>10.1017/CBO9780511807763</i></a></li></ul>
