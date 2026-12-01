---
title: Notes from week 48
description: "The good news this week is that day10 now downloads each source archive
  just once on each host. Otherwise, the week was mostly about getting OCaml 4.14.5
  out to the workers and comparing what\u2019s in the OBuilder and day10 base images,
  until a crawler made ocaml.org very slow on Sunday afternoon."
url: https://www.tunbury.org/2026/11/30/week-48/
date: 2026-11-30T09:00:00-00:00
preview_image: https://www.tunbury.org/images/day10-download-cache.png
authors:
- Mark Elvers
source:
ignore:
keywords:
- base
- cache
- coreutils
- crawler
- day10
- image
- marshalling
- nano
- obuilder
- ocaml-ci
---

<p>The good news this week is that <code class="language-plaintext highlighter-rouge">day10</code> now downloads each source archive just once on each host. Otherwise, the week was mostly about getting OCaml 4.14.5 out to the workers and comparing what’s in the OBuilder and <code class="language-plaintext highlighter-rouge">day10</code> base images, until a crawler made ocaml.org very slow on Sunday afternoon.</p>

<h1><code class="language-plaintext highlighter-rouge">day10</code></h1>

<h2>A download cache</h2>

<p>On opam-repository <a href="https://github.com/ocaml/opam-repository/pull/31319">#31319</a>, the colibri2 release, almost every <code class="language-plaintext highlighter-rouge">day10</code> job failed with curl exit 6, while OBuilder passed. The error message in the log was very misleading, as it reported the failed download in a container without networking, masking the HTTP 503 that git.frama-c.com had returned, and the opam.ocaml.org cache fallback returned 404 for the unpublished package.</p>

<p>I’ve mentioned this issue before; the CI system attempts to download the same file for 18 distributions x 2 compiler variants concurrently from a single source IP address. OBuilder runs with the same matrix, but the round-robin allocation of work across the pool of machines distributes the load. My solution was to implement <a href="https://github.com/mtelvers/fetcher">mtelvers/fetcher</a> for opam to use via the convenient <code class="language-plaintext highlighter-rouge">OPAMFETCH</code> environment variable, but I had never deployed it. This tool coalesced concurrent fetches and cached the results.</p>

<p>With the offline build mechanism added last week, <code class="language-plaintext highlighter-rouge">fetcher</code> was no longer needed. Instead, I could use a simple lock file to block other processes while exactly one ran <code class="language-plaintext highlighter-rouge">OpamDownload.download_as</code>. If the download fails, then the error can be written to the log, and the layer not cached, allowing a retry to meaningfully happen.</p>

<p>Testing across macOS, FreeBSD and Windows found a race condition on macOS: two processes creating the same two-character prefix directory crashed with “File exists”. With the fix, the macOS test went from 25 crashes in 60 runs to 0 in 120, and a direct stress test on Linux went from 656 failures out of 800 to 0. While testing, I also noticed that the Linux and Windows layers were each keeping a copy of opam’s own download cache, so those are now excluded.</p>

<p>Within a few hours, 2,457 builds had taken their source from the cache. On doris, 1,107 builds needed only 10 downloads, and the colibrics archive, which started all this, is used by 782 layers on doris and was downloaded once.</p>

<p><img src="https://www.tunbury.org/images/day10-download-cache.png" alt="day10 download cache per worker"></p>

<p><em>Builds needing a source archive against archives actually downloaded, per worker, after the first 8 hours</em></p>

<h2>What’s in a base image?</h2>

<p>When a package passes on OBuilder but fails on <code class="language-plaintext highlighter-rouge">day10</code>, or vice versa, the first question is often whether the base images differ. I had an outstanding action to put these two in sync. I started by comparing the packages installed in each <code class="language-plaintext highlighter-rouge">day10</code> base on doris with those in the matching <code class="language-plaintext highlighter-rouge">ocaml/opam</code> image across 17 platforms. On Debian and Ubuntu, they are close, but on Fedora, CentOS, and openSUSE, they are far apart because OBuilder installs entire package groups.</p>

<table>
  <thead>
    <tr>
      <th>Platform</th>
      <th>Only in OBuilder</th>
      <th>Only in <code class="language-plaintext highlighter-rouge">day10</code></th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td>Debian 12/13/testing/unstable, Ubuntu 22.04/24.04</td>
      <td><code class="language-plaintext highlighter-rouge">libcap-dev libx11-dev libzstd-dev nano</code> (plus X11 dependencies)</td>
      <td>&nbsp;</td>
    </tr>
    <tr>
      <td>Ubuntu 26.04/26.10</td>
      <td>the same, plus GNU coreutils</td>
      <td>uutils coreutils, and on 26.04 <code class="language-plaintext highlighter-rouge">build-essential</code>, which the OBuilder image lacks</td>
    </tr>
    <tr>
      <td>Alpine 3.24</td>
      <td><code class="language-plaintext highlighter-rouge">zstd-dev libx11-dev ncurses-dev nano</code>, which pull in <code class="language-plaintext highlighter-rouge">pkgconf</code> and <code class="language-plaintext highlighter-rouge">python3</code></td>
      <td><code class="language-plaintext highlighter-rouge">diffutils bzip2 unzip</code></td>
    </tr>
    <tr>
      <td>Arch</td>
      <td><code class="language-plaintext highlighter-rouge">libx11 nano</code></td>
      <td><code class="language-plaintext highlighter-rouge">which</code></td>
    </tr>
    <tr>
      <td>Fedora 43/44/45</td>
      <td>the <code class="language-plaintext highlighter-rouge">c-development</code> group (<code class="language-plaintext highlighter-rouge">autoconf automake bison byacc flex libtool gdb strace valgrind ccache perf</code>…), plus <code class="language-plaintext highlighter-rouge">libX11-devel libzstd-devel nano</code></td>
      <td><code class="language-plaintext highlighter-rouge">openssl</code></td>
    </tr>
    <tr>
      <td>CentOS 9/10</td>
      <td>the <code class="language-plaintext highlighter-rouge">Development Tools</code> group, which pulls in hundreds of packages, including Java, GTK3, PipeWire and Mesa on CentOS 9</td>
      <td>EPEL, <code class="language-plaintext highlighter-rouge">openssl</code></td>
    </tr>
    <tr>
      <td>openSUSE 16.0/Tumbleweed</td>
      <td>the <code class="language-plaintext highlighter-rouge">devel_C_C++</code> and <code class="language-plaintext highlighter-rouge">devel_basis</code> patterns, plus <code class="language-plaintext highlighter-rouge">libcap-devel libX11-devel libzstd-devel bubblewrap</code></td>
      <td>&nbsp;</td>
    </tr>
  </tbody>
</table>

<p><code class="language-plaintext highlighter-rouge">zstd</code> is an interesting omission, as OCaml 5.1 and later detect it during the configure script and enable compressed marshalling. The other is GNU coreutils on Ubuntu 25.10 and later, which OBuilder swaps in because the uutils <code class="language-plaintext highlighter-rouge">install</code> breaks OCaml before 4.12.</p>

<p>I wondered why OBuilder had the packages it did, so I checked the git history of ocaml-dockerfile.</p>

<table>
  <thead>
    <tr>
      <th>Package</th>
      <th>Added</th>
      <th>Reason given</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td><code class="language-plaintext highlighter-rouge">libx11-dev</code></td>
      <td>2014</td>
      <td>none at the time, later described as for <code class="language-plaintext highlighter-rouge">graphics</code>, which left the compiler in 4.09</td>
    </tr>
    <tr>
      <td><code class="language-plaintext highlighter-rouge">nano</code></td>
      <td>2016</td>
      <td>“to satisfy <code class="language-plaintext highlighter-rouge">opam pin</code> going interactive”</td>
    </tr>
    <tr>
      <td><code class="language-plaintext highlighter-rouge">ncurses-dev</code> (Alpine)</td>
      <td>2016</td>
      <td>“needed as an ocaml compiler dependency for custom bytecode”</td>
    </tr>
    <tr>
      <td><code class="language-plaintext highlighter-rouge">Development Tools</code> (CentOS)</td>
      <td>2014</td>
      <td>none</td>
    </tr>
    <tr>
      <td><code class="language-plaintext highlighter-rouge">libcap-dev</code></td>
      <td>2018</td>
      <td>for building bubblewrap</td>
    </tr>
    <tr>
      <td><code class="language-plaintext highlighter-rouge">c-development</code> (Fedora)</td>
      <td>2023</td>
      <td>“lighter than the big set”</td>
    </tr>
    <tr>
      <td>zstd</td>
      <td>2023</td>
      <td>OCaml 5.1 marshal compression</td>
    </tr>
    <tr>
      <td>GNU coreutils (Ubuntu)</td>
      <td>2026</td>
      <td>uutils <code class="language-plaintext highlighter-rouge">install</code> breaks OCaml &lt; 4.12 (my own commit)</td>
    </tr>
  </tbody>
</table>

<p>Honestly, the <code class="language-plaintext highlighter-rouge">day10</code> lists feel as random as the ocaml-dockerfile ones. A set per OCaml version would be nice, but it doesn’t play well with a base image which comes first and is reused across compilers. What I’d like is the minimal set of packages needed to satisfy opam, <code class="language-plaintext highlighter-rouge">build-essential</code> plus any required extras, as that’s what a typical user would have. opam 2.6 itself only requires curl or wget, tar and unzip, and recommends make and a C compiler. The proposal is a per-distribution baseline (<code class="language-plaintext highlighter-rouge">build-essential</code>, <code class="language-plaintext highlighter-rouge">build-base</code>, <code class="language-plaintext highlighter-rouge">base-devel</code>, or <code class="language-plaintext highlighter-rouge">gcc gcc-c++ make</code>), plus whatever building the compilers proves necessary, and zstd everywhere. I need to do more testing here to determine which packages will break under a given decision.</p>

<h2>why3find and <code class="language-plaintext highlighter-rouge">-j 7</code></h2>

<p><a href="https://github.com/ocaml/opam-repository/pull/31325">why3find.1.3.1</a> failed on <code class="language-plaintext highlighter-rouge">day10</code> macOS only, with two proofs in <code class="language-plaintext highlighter-rouge">mergesort</code> failing. Initially, I misread this to be a knife-edge timing: <code class="language-plaintext highlighter-rouge">mergesort</code> took 0.984 s against a 1 s limit. However, the real problem was that <code class="language-plaintext highlighter-rouge">day10</code> set <code class="language-plaintext highlighter-rouge">OPAMJOBS</code> from the host’s 8 cores, while each macOS VM only has 4 vCPUs. With the worker paused, I ran it four times at each setting: <code class="language-plaintext highlighter-rouge">-j 4</code> passed every time and <code class="language-plaintext highlighter-rouge">-j 7</code> failed every time. <code class="language-plaintext highlighter-rouge">day10</code> now reads the CPU count from the VM image’s configuration, <a href="https://github.com/mtelvers/day10/commit/c81efd7">c81efd7</a>.</p>

<h2>HOME on Windows</h2>

<p>On <a href="https://github.com/ocaml/opam-repository/pull/31326">parseff</a>, the Windows test jobs failed with git complaining <code class="language-plaintext highlighter-rouge">unable to access '//.config/git/config': Permission denied</code>, which also hid the cram test diffs. <code class="language-plaintext highlighter-rouge">day10</code> sets <code class="language-plaintext highlighter-rouge">HOME</code> on Linux, FreeBSD and macOS, but not on Windows, so Cygwin fell back to <code class="language-plaintext highlighter-rouge">/</code>. This is now set to <code class="language-plaintext highlighter-rouge">C:\Users\ContainerAdministrator</code> in <a href="https://github.com/mtelvers/day10/commit/b90faf5">b90faf5</a>. This cleared the <code class="language-plaintext highlighter-rouge">//.config</code> errors, and the diffs reappeared.</p>

<h2>Base image freshness</h2>

<p>On Sunday, I rebuilt my local <code class="language-plaintext highlighter-rouge">day10</code> cache for the Ubuntu 24.04 base, but within hours I saw <code class="language-plaintext highlighter-rouge">conf-sqlite3</code> fail with a 404 for <code class="language-plaintext highlighter-rouge">libsqlite3-dev</code>. The rebuild had simply replayed Docker’s build cache, including <code class="language-plaintext highlighter-rouge">apt update</code>, so the “new” base had the apt index from 22 November. <code class="language-plaintext highlighter-rouge">docker build --pull</code> only refreshes the <code class="language-plaintext highlighter-rouge">FROM</code> image, which feels like what you want, but those images only move every month, so <code class="language-plaintext highlighter-rouge">FROM</code>/<code class="language-plaintext highlighter-rouge">RUN apt update</code> could be cached for three to four weeks.</p>

<p>The base is now built with <code class="language-plaintext highlighter-rouge">--no-cache</code>, <a href="https://github.com/mtelvers/day10/commit/ac27c52">ac27c52</a>. The workers which rebuild their bases automatically every 7 days were probably replaying the cache too.</p>

<h1>OCaml 4.14.5</h1>

<p>Last week I updated the base image builder for OCaml 4.14.5 and openSUSE Leap 16.1, so on Sunday it was time to roll it out everywhere.</p>

<ul>
  <li><a href="https://github.com/ocurrent/ocaml-ci/pull/1086">ocaml-ci#1086</a> and <a href="https://github.com/ocurrent/opam-repo-ci/pull/498">opam-repo-ci#498</a> bump ocaml-version and ocaml-dockerfile. Both were merged, and the <code class="language-plaintext highlighter-rouge">day10</code> branches were rebased onto them.</li>
  <li>FreeBSD: a one-line change in <a href="https://github.com/ocurrent/freebsd-infra/pull/30">freebsd-infra#30</a>, then rosemary was rebuilt.</li>
  <li>OpenBSD: a new 4.14.5 image on oregano, swapped in with the pool paused for about a minute (<a href="https://github.com/ocurrent/obuilder/pull/227">obuilder#227</a>). 756 cached results built on the old image were retired, which freed 310 GB.</li>
  <li>macOS: m1-worker-01 to -03 were rebuilt. <a href="https://github.com/ocurrent/macos-infra/pull/67">macos-infra#67</a></li>
</ul>

<h1>ocaml.org and a crawler</h1>

<p>On Sunday afternoon, my monitor alerted that ocaml.org was slow. The load average on the server was 390, with about 20,000 TLS connections from about 5,500 IP addresses. 93% of the requests were for <code class="language-plaintext highlighter-rouge">/ocaml-planet</code>, with different combinations of author, keyword, source, and year filters, each using an old Chrome user agent. Every URL was unique, so every request missed the cache.</p>

<p>The planet’s keyword search (<a href="https://github.com/ocaml/ocaml.org/pull/3907">#3907</a>) is a fine feature for people, but each filtered page links to about 160 more filter combinations, and unknown values, zero-result combinations, case and ordering all create yet more URLs. A crawler following links will never finish. A one-line Varnish rule now returns 429 for planet URLs with four or more filters. Within four minutes, the load was down to 19, and later to about 3. The crawler kept going at about 900 requests per second, but now they are refused cheaply.</p>

<p>The proper fix is <a href="https://github.com/ocaml/ocaml.org/pull/4077">ocaml.org#4077</a>, which canonicalises filter URLs with a redirect, caps the number of selections, and adds <code class="language-plaintext highlighter-rouge">nofollow</code> and <code class="language-plaintext highlighter-rouge">noindex</code>.</p>

<h1>Cambridge machines</h1>

<h2>hipp</h2>

<p>Following the CVE updates and the updated list of machines, hipp was reinstalled and repurposed for some spatial search work.</p>

<h1>32-bit OCaml</h1>

<p>The arm32-multicore nightly failed on 26 November on a rebase conflict in <code class="language-plaintext highlighter-rouge">asmcomp/power/emit.mlp</code>, following upstream’s <a href="https://github.com/ocaml/ocaml/pull/15232">POWER subf change</a> and VSX work. The conflicts were resolved the same afternoon.</p>
