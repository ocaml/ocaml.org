---
title: Notes from week 49
description: "Most of this week was day10 again, checking results that differed from
  OBuilder\u2019s for reasons unrelated to the package. The ocaml.org crawler fix
  was merged and deployed, OCaml 4.14.5 reached the macOS playbooks, and the 32-bit
  OCaml nightly failed because upstream tests failed."
url: https://www.tunbury.org/2026/12/07/week-49/
date: 2026-12-07T09:00:00-00:00
preview_image: https://www.tunbury.org/images/day10-stale-bases.png
authors:
- Mark Elvers
source:
ignore:
keywords:
- bases
- catalogue
- day10
- failed
- obuilder
- ocaml-ci
- ocurrent
- opam
- pins
- riscv64
---

<p>Most of this week was <code class="language-plaintext highlighter-rouge">day10</code> again, checking results that differed from OBuilder’s for reasons unrelated to the package. The ocaml.org crawler fix was merged and deployed, OCaml 4.14.5 reached the macOS playbooks, and the 32-bit OCaml nightly failed because upstream tests failed.</p>

<h1><code class="language-plaintext highlighter-rouge">day10</code></h1>

<h2>Stale base images</h2>

<p>On <a href="https://github.com/ocaml/opam-repository/pull/31362">owebview.0.2.0</a>, there were a wide variety of errors: 72 <code class="language-plaintext highlighter-rouge">day10</code> jobs failed against OBuilder’s 27. Some were genuine problems with the package, such as <code class="language-plaintext highlighter-rouge">Sys.mkdir</code> needing OCaml 4.12, <code class="language-plaintext highlighter-rouge">conf-gtk3-webkit</code> not providing <code class="language-plaintext highlighter-rouge">webkit2gtk-4.1</code> on CentOS, openSUSE and FreeBSD, and nothing installing the WebView2 SDK on Windows. The rest were <code class="language-plaintext highlighter-rouge">day10</code> only, and they were all 404s from the system package manager:</p>

<div class="language-plaintext highlighter-rouge"><div class="highlight"><pre class="highlight"><code>E: Failed to fetch http://deb.debian.org/debian/pool/main/m/mesa/mesa-libgallium_26.1.6-1_amd64.deb  404  Not Found
</code></pre></div></div>

<p>The depext step installs using whatever package index the base was built with, and many of the bases had indexes from 21 November. Even a one-day-old index on Debian testing failed, as testing moves quickly. Last week’s <code class="language-plaintext highlighter-rouge">--no-cache</code> fix hadn’t helped because those bases had been rebuilt just before it was deployed, and with a seven-day rebase period, they wouldn’t be rebuilt again until 6 December. So I rebuilt the stale bases on five workers. Once the jobs had rerun, all of the stale-index failures had gone, and what was left failed in the same way as on OBuilder.</p>

<p><img src="https://www.tunbury.org/images/day10-stale-bases.png" alt="owebview failures before and after rebuilding the bases"></p>

<p><em>Failed jobs on owebview.0.2.0 before and after rebuilding the <code class="language-plaintext highlighter-rouge">day10</code> bases; OBuilder for comparison</em></p>

<p>The same thing happened again on Friday with <code class="language-plaintext highlighter-rouge">libssl-dev</code>, where an OpenSSL security update removed the version in the Ubuntu bases. FreeBSD has the equivalent problem with its frozen package catalogue, and this week it gave a false <em>pass</em>: <code class="language-plaintext highlighter-rouge">conf-libmongoc</code> installed <code class="language-plaintext highlighter-rouge">mongo-c-driver</code> from the 30 November catalogue, while OBuilder, with a fresh catalogue, found that the package had been broken upstream.</p>

<p>The obvious answer is to refresh the index before installing depexts, but updating the base every time breaks the stacked layers. The frozen base was the fix for that, potentially combined with pulling every package needed by any depext in opam-repository into the base when it is built, to prevent drift. <code class="language-plaintext highlighter-rouge">day10</code> already has that as <code class="language-plaintext highlighter-rouge">--prefetch-base</code>, but it’s off everywhere, as it costs a few gigabytes per base.</p>

<h2>Windows container starts</h2>

<p>On navajo, I’ve seen <code class="language-plaintext highlighter-rouge">ctr: failed to create shim task: hcs::CreateComputeSystem temp-15c7b2: Incorrect function</code> a few times now, along with <code class="language-plaintext highlighter-rouge">hcs::System::Start ... The driver was not loaded because it failed its initialization call</code>. The worst bit is that it gets cached as the layer’s result, so a rerun just replays the failure. Searching the logs since 20 November found three of these, all in the first burst of concurrent container starts after the guest boots. <code class="language-plaintext highlighter-rouge">day10</code> now treats them as transient and retries the start, <a href="https://github.com/mtelvers/day10/commit/f282351">f282351</a>, and it’s deployed on navajo.</p>

<h2>Archive pin-depends</h2>

<p>ocaml-ci pins <code class="language-plaintext highlighter-rouge">tailwindcss</code> to a GitHub tarball, and <code class="language-plaintext highlighter-rouge">day10</code> only understood git pins. Archive pins are now downloaded into the host’s download cache, unpacked, and given the archive’s URL and checksum. <code class="language-plaintext highlighter-rouge">day10</code> also now follows only the pins of the packages being built, rather than of every <code class="language-plaintext highlighter-rouge">.opam</code> file in the project. This was tested across macOS, FreeBSD and Windows, and on Windows, it was the first pinned package ever built.</p>

<h1>ocaml.org</h1>

<p><a href="https://github.com/ocaml/ocaml.org/pull/4077">ocaml.org#4077</a> had a thorough review, which found that looking up the canonical spelling of each keyword made the unfiltered planet page 17-19 times slower to render, something my <code class="language-plaintext highlighter-rouge">curl</code> timings had completely missed. Choosing the canonical spelling based on post count could also cause a redirect loop if the counts were swapped. The review reads a little oddly, as it also attacked the very premise of the original feature, where I was only patching it to address the slow performance under crawler load. I trimmed the PR to a stopgap: no lookup and no redirects, plus <code class="language-plaintext highlighter-rouge">robots.txt</code> rules for the filtered pages and an HTML 400 page for too many filters. It was merged on Friday and deployed.</p>

<p>The Varnish rule which returns 429 for four or more filters is still what’s holding the site up. It’s blunt, as a real user combining a search with a few filters could easily hit the limit. The plan is to loosen it today during working hours so I can monitor the load once filtered requests reach the backends again.</p>

<h1>Other smaller items</h1>

<h2>OCaml 4.14.5 on macOS</h2>

<p>The changes to the playbooks for 5.5.2 and 4.14.5 had never been committed. These were rolled into <a href="https://github.com/ocurrent/macos-infra/pull/67">ocurrent/macos-infra#67</a>.</p>

<h2>OpenBSD VM leak</h2>

<p>The OpenBSD worker had a QEMU VM with 10 GB of RAM and no job. A build’s <code class="language-plaintext highlighter-rouge">doas fsck</code> step over ssh had failed, and OBuilder removed the build’s directory without shutting the VM down. Restarting the worker resolved it, but the real fix is in OBuilder’s QEMU sandbox.</p>

<h2>10G links</h2>

<p>Jobs on toxis were failing with <code class="language-plaintext highlighter-rouge">Switch turned off</code>, which turned out to be due to the NIC’s link dropping for about five seconds. This happened 56 times since 2 December, and each time ocluster treats this as a job cancellation. It’s paused until the cabling is checked.</p>

<h2>cvc5 on riscv64</h2>

<p>cvc5 on riscv64 was timing out at four hours. There are no prebuilt libraries for riscv64, so it compiles everything, and two of those builds ran at once on the same four-core worker.</p>

<h2>watch.ocaml.org</h2>

<p>The NCSC forwarded a Netcraft report that the PeerTube server’s nginx was vulnerable to the HTTP/2 CVE. The nginx was inside the PeerTube webserver container rather than an Ubuntu package, so apt would never have fixed it. Upstream had republished the image that morning with nginx 1.31.10, so I updated the service.</p>

<h2>Cambridge machines</h2>

<p>okavango’s faulted 30 TB disk was replaced on Wednesday. It’s a dRAID pool, so all 36 members take part in the rebuild, and the first estimate was 13 days 17 hours. The pool kept double parity throughout.</p>

<h1>32-bit OCaml</h1>

<p>On 2 December, all four VMs failed a new upstream test, <code class="language-plaintext highlighter-rouge">sockopt_timeout</code>, with <code class="language-plaintext highlighter-rouge">SO_RCVTIMEO 0.25</code> returning <code class="language-plaintext highlighter-rouge">0.252</code>. Linux stores socket timeouts in jiffies, and the VM kernels run at HZ=250, so 0.25 s rounds up to 63 jiffies. Before I’d decided what to do, Sébastien Hinderer had fixed the test upstream (<a href="https://github.com/ocaml/ocaml/pull/15455">ocaml/ocaml#15455</a>), and the nightly test now passes.</p>

<h1>ZINC</h1>

<p>The <a href="https://www.tunbury.org/2026/12/02/zinc-fpga/">ZINC post</a> went up on Wednesday, and the code is on GitHub at <a href="https://github.com/mtelvers/zinc-fpga">mtelvers/zinc-fpga</a>. Since then, the conformance score has gone from 142 to 163 of 215. Rerunning on the DDR2 board, with its bigger heap, gave 156. Int32, Int64 and Nativeint arithmetic in hardware took it to 161, as every operation had been a host call. Weak arrays and ephemerons, with proper weak semantics in the collector, took it to 163.</p>
