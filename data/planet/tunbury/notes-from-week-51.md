---
title: Notes from week 51
description: "day10\u2019s base images now hold every depext package. The R630s gave
  up on their 10G links for a reliable 1G connection, and ZINC now has a screen, a
  keyboard, an SD card and Ethernet, and can boot without the Raspberry Pi."
url: https://www.tunbury.org/2026/12/21/week-51/
date: 2026-12-21T09:00:00-00:00
preview_image: https://www.tunbury.org/images/zinc-toplevel-screen.jpg
authors:
- Mark Elvers
source:
ignore:
keywords:
- board
- clete
- conf-graphviz
- day10
- keyboard
- ocaml-ci
- package
- prefetched
- toxis
- zinc
---

<p><code class="language-plaintext highlighter-rouge">day10</code>’s base images now hold every depext package. The R630s gave up on their 10G links for a reliable 1G connection, and ZINC now has a screen, a keyboard, an SD card and Ethernet, and can boot without the Raspberry Pi.</p>

<h1><code class="language-plaintext highlighter-rouge">day10</code></h1>

<h2>Prefetched bases, one at a time</h2>

<p>Last week, the bases started rebuilding daily to keep their package indexes fresh. The first day looked good: 3,146 passed and 67 failed, with no package install failures. Then on Wednesday, an Arch job failed with a 404 for <code class="language-plaintext highlighter-rouge">gst-plugins-bad-libs</code>. Even a day-old index is risky for a rolling release like Arch.</p>

<p>We need to have a frozen index with a downloaded package cache, as that’s the only thing which will save us here. <code class="language-plaintext highlighter-rouge">day10</code> has supported this since October as <code class="language-plaintext highlighter-rouge">--prefetch-base</code>: when the base is built, every package needed by any depext in opam-repository is downloaded into it, so a later install never needs the mirror. There is a small gap where a new package is added which needs a new depext. In that case, the package manager will try to download the package, and the chances are low that a new package adds support for a fast-moving package. I briefly considered running a caching proxy or even being a distro mirror, but I wanted to see whether prefetching actually fixes the problem before building infrastructure to make it fast. It’s a few GBs of downloads, but that’s OK in the short term.</p>

<p>The other problem was that all the bases were built at the same time, so they all refreshed simultaneously, and pruning left the next build cold. Now, an hourly check in ocluster-worker picks the single oldest base past its age limit, deletes it and then immediately rebuilds it by submitting a health-check of zarith to itself (<a href="https://github.com/mtelvers/ocluster/commit/bc05ae2">bc05ae2</a>). Each base’s age comes from its own <code class="language-plaintext highlighter-rouge">build.log</code>.</p>

<table>
  <thead>
    <tr>
      <th>Platform</th>
      <th>Time to build</th>
      <th>Package cache</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td>Alpine 3.24</td>
      <td>701 s</td>
      <td>2.5 GB</td>
    </tr>
    <tr>
      <td>Debian 13</td>
      <td>615 s</td>
      <td>2.5 GB</td>
    </tr>
    <tr>
      <td>Fedora 45</td>
      <td>2,170 s</td>
      <td>5.6 GB</td>
    </tr>
    <tr>
      <td>openSUSE Tumbleweed</td>
      <td>1,451 s</td>
      <td>1.9 GB</td>
    </tr>
    <tr>
      <td>Ubuntu 22.04</td>
      <td>1,378 s</td>
      <td>2.4 GB</td>
    </tr>
    <tr>
      <td>CentOS 9</td>
      <td>1,065 s</td>
      <td>3.4 GB</td>
    </tr>
  </tbody>
</table>

<p><em>Some of the 18 prefetched bases on doris</em></p>

<p>thyme, the FreeBSD worker, followed on Thursday after a <code class="language-plaintext highlighter-rouge">conf-graphviz</code> job hit the same stale catalogue problem. thyme’s prefetched base holds 1,406 packages (6.3 GB), up from 76; the <code class="language-plaintext highlighter-rouge">conf-graphviz</code> rerun installed all 38 of its packages without fetching anything.</p>

<p>Since the switch, there have been no depext failures caused by a stale index. The thing to watch this week will be the 7-day rebuild.</p>

<h2>Windows</h2>

<p><code class="language-plaintext highlighter-rouge">day10 build</code> and <code class="language-plaintext highlighter-rouge">day10 exec</code> now put the Cygwin or MSYS2 tools on PATH for tests.</p>

<p>Unrelated, I added MSYS2 support to <code class="language-plaintext highlighter-rouge">conf-graphviz</code> (<a href="https://github.com/ocaml/opam-repository/pull/31494">#31494</a>), and proposed a way for <code class="language-plaintext highlighter-rouge">conf-capnproto</code> to get <code class="language-plaintext highlighter-rouge">capnp</code> on Windows from a new <code class="language-plaintext highlighter-rouge">capnproto-win32-bin</code> package (<a href="https://github.com/ocaml/opam-repository/pull/31496">#31496</a>), which is under discussion.</p>

<h1>Infrastructure</h1>

<h2>R630 networking</h2>

<p>Hannes <a href="https://github.com/ocaml/opam-repository/pull/31470#issuecomment-7705784399">commented</a> on the opam-repo-ci stability:</p>

<blockquote>
  <p>bug du jour: “failed: Failed: Closing duplicate connection”</p>
</blockquote>

<p>I mentioned this a <a href="https://www.tunbury.org/2026/12/07/week-49/#10g-links">few weeks ago</a>. The root cause was that toxis and many of the other R630 machines kept dropping jobs because their 10G links were flapping. toxis had collected 37,332 CRC errors and clete 11,340. I tried forcing the 10G ports down to 1G, which superficially fixed toxis and phoebe but not laodoke, and clete refused to link at 1G at all, although it would link at 100M.</p>

<p>Malcolm reseated the cables. These are 10GBASE-T, which we’ve both had reliability problems with in the past. The situation continued to deteriorate, so I opted to switch to the onboard 1G ports instead. clete and phoebe had appeared not to have an onboard NIC, but it was simply disabled in the BIOS. Under load, the busiest second on any of them was about 50 MB/s, 40% of the link, with no errors.</p>

<h2>opam-repo-ci leaking file descriptors</h2>

<p>Shon noticed opam-repo-ci running revdeps that had nothing to do with the PR (<a href="https://github.com/ocurrent/opam-repo-ci/issues/499">opam-repo-ci#499</a>). I thought it was the revdeps quirk I’d seen before, but the analysis had diffed against a stale copy of master, so it treated master’s own changes as part of the PR. Two fetches of master had failed with <code class="language-plaintext highlighter-rouge">Unix_error(15, "pipe")</code>, because the engine had 999 of its 1,024 file descriptors open, almost all of them pipes whose other end had closed, leaking about two per analysis. <a href="https://github.com/ocurrent/ocurrent/pull/482">PR#482</a> should address this.</p>

<h2>Other items</h2>

<ul>
  <li>Reviewed and merged Antonin’s PRs on OCaml-CI to fix colours in logs <a href="https://github.com/ocurrent/ocaml-ci/pull/1088">#1088</a> and leading spaces being trimmed from diffs in the web UI <a href="https://github.com/ocurrent/ocaml-ci/pull/1090">#1090</a>.</li>
  <li>Updated current-bench to OCaml 4.14.5 and current dependencies <a href="https://github.com/ocurrent/current-bench/pull/506">#506</a>, and reviewed Jérôme’s <a href="https://github.com/ocurrent/current-bench/pull/507">#507</a>, which keeps benchmark selection on the same PR or branch.</li>
  <li>Addressed space issues on sherwood, which had 425 GB of orphaned R temporary directories in its RAM-backed <code class="language-plaintext highlighter-rouge">/tmp</code>, and its root filesystem was at 99%.</li>
  <li>riscv-bm-03 had a <code class="language-plaintext highlighter-rouge">btrfs subvolume sync</code> which had hung, causing the entire worker to stall. A remount cleared it.</li>
  <li><a href="https://www.conservationevidencecopilot.com/">Conservation Copilot</a> suffered from a Celery worker crash loop and WebSockets dropping every six seconds. These are now fixed in PR#26.</li>
  <li>Malcolm reported a serious issue with some of our Micron 7450 NVMe drives, which is resolved in a <a href="https://www.micron.com/products/storage/ssd/micron-ssd-firmware#accordion-e6c186b05b-item-e124228d2a">firmware update</a>. Surprisingly, this can be applied to a live system without even the need to pause I/O!</li>
</ul>

<h1>32-bit OCaml</h1>

<p>The Power emitter fix from last week is committed, and the nightly has now passed seven times in a row.</p>

<h1>ZINC</h1>

<p>After <a href="https://www.tunbury.org/2026/12/02/zinc-fpga/">the ZINC post</a>, the board has grown real devices. There’s an 80x25 VGA text console, a PS/2 keyboard via the board’s USB bridge, an SD card, and 100 Mb/s Ethernet. The VGA and PS/2 hardware came from the <a href="https://www.tunbury.org/2026/12/10/hardcaml-rv32im/">RISC-V core that runs Doom</a>, so the two projects now share more than the board. The network stack is written in OCaml: ARP, IPv4, ping, DHCP, a small TCP and an HTTP server, about 540 lines in total, plus 370 lines of Hardcaml for the MAC.</p>

<p><img src="https://www.tunbury.org/images/zinc-toplevel-screen.jpg" alt="The OCaml toplevel on ZINC's own screen"></p>

<p><em>The OCaml 5.5.2 toplevel on ZINC, with the board’s own screen and keyboard</em></p>

<p>Programs can now be loaded from the SD card, which loads the toplevel in 5.9 seconds rather than 21.5 over the serial link, and the DDR2 start-up and read levelling now happen in hardware. On Friday, it booted from the card with no host at all!</p>

<p>The toplevel’s remaining host calls are moving into microcode one primitive at a time: the lexer’s automata, the console and keyboard, input_value, reify_bytecode, and an FPU with exact <code class="language-plaintext highlighter-rouge">printf</code> formatting checked against C’s. A toplevel session has gone from 1,019 host calls to 168. That has filled the chip, and the latest attempt to save space failed timing, so I’m now considering restructuring the core.</p>

<h1>Jupiter 2</h1>

<p>The upstream K3 fan-control patches build unmodified on Ubuntu’s 7.3 kernel, and the fan steps up at 55C on jupiter2. The eFuse calibration cells on this board are blank, so which calibration value is right is still an open question.</p>
