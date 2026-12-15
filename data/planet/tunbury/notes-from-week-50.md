---
title: Notes from week 50
description: "This week, the Macs moved to Cambridge, and day10\u2019s base images
  now refresh daily rather than weekly. The other day10 work was mostly finishing
  the base-package comparison, and doris turned out to need a newer kernel than Ubuntu
  26.04 includes. On the fun side, Doom now runs on a RISC-V core written in Hardcaml,
  which has its own post."
url: https://www.tunbury.org/2026/12/14/week-50/
date: 2026-12-14T09:00:00-00:00
preview_image: https://www.tunbury.org/images/macs-rack-front.jpg
authors:
- Mark Elvers
source:
ignore:
keywords:
- alpine
- base
- bases
- cgroup
- cgroups
- day10
- doris
- dune
- dying
- ocurrent
---

<p>This week, the Macs moved to Cambridge, and <code class="language-plaintext highlighter-rouge">day10</code>’s base images now refresh daily rather than weekly. The other <code class="language-plaintext highlighter-rouge">day10</code> work was mostly finishing the base-package comparison, and doris turned out to need a newer kernel than Ubuntu 26.04 includes. On the fun side, Doom now runs on a RISC-V core written in Hardcaml, which has <a href="https://www.tunbury.org/2026/12/10/hardcaml-rv32im/">its own post</a>.</p>

<h1>The Macs move to Cambridge</h1>

<p>The four Mac minis have been in a temporary location since moving out of their old data centre. They now have new DNS names under caelum.ci.dev.</p>

<p><img src="https://www.tunbury.org/images/macs-rack-front.jpg" alt="The Macs in rack 24"></p>

<p><em>m1-worker-01 to -04 in rack 24</em></p>

<p><img src="https://www.tunbury.org/images/macs-rack-rear.jpg" alt="The rear of the rack"></p>

<p><em>Power and network for the Macs from the rear</em></p>

<p>While I was in Cambridge, I checked on a few other machines. sleepy shows its BIOS splash and then sits with the disk light on, so I suspect its primary disk has failed.</p>

<h1><code class="language-plaintext highlighter-rouge">day10</code></h1>

<h2>Fresh bases every day</h2>

<p>Last week’s stale package indexes kept coming back, so it was time to decide on a strategy. My first thought was to pause the worker, update the base in place and then delete the depext layers. Changing the base requires deleting all the layers with depexts anyway, so the worker has to be paused for that regardless. The code for that turned out to be more extensive than I’d anticipated with most of it getting a command into each kind of base, runc on Linux, a jail on FreeBSD, a VM disk on macOS and a snapshot on Windows. That is parked on a branch for now.</p>

<p>The much smaller change is to rebuild the bases daily. Before, <code class="language-plaintext highlighter-rouge">day10</code> used <code class="language-plaintext highlighter-rouge">--no-cache</code> to force the <code class="language-plaintext highlighter-rouge">apt update</code> step to run, which also rebuilt the opam and <code class="language-plaintext highlighter-rouge">day10-install</code> stages every time. Now, a build argument that carries the current time invalidates only the update step, so a Debian 13 base rebuilds in 93 seconds (<a href="https://github.com/mtelvers/day10/commit/11bbbe8">11bbbe8</a>). I did try prefetching every depext package into the base, which gives a stable base for the whole day, but on Alpine that took 653 seconds per rebuild, as apk has no download-only mode and exporting a 2.5 GB image takes three and a half minutes. I think ultimately this is the best approach, I just need to find a way to do it which I’m happy with!</p>

<p>The Linux workers now rebuild their bases daily.</p>

<h2>The base-package comparison</h2>

<p>I have noted previously that the packages installed in the OBuilder base images vs the <code class="language-plaintext highlighter-rouge">day10</code> base images differ. <code class="language-plaintext highlighter-rouge">day10</code>’s set is smaller in most cases, so is this impacting which packages can build?</p>

<p>To answer that, I ran every package’s latest version on doris with two bases side by side: A with OBuilder’s packages and B with <code class="language-plaintext highlighter-rouge">day10</code>’s, on the same opam-repository commit, with OCaml 5.5.2 and 4.14.5, with and without tests.</p>

<table>
  <thead>
    <tr>
      <th>Platform</th>
      <th>Run</th>
      <th>OBuilder’s set</th>
      <th><code class="language-plaintext highlighter-rouge">day10</code>’s set</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td>Fedora 45</td>
      <td>5.5.2</td>
      <td>3,536</td>
      <td>3,538</td>
    </tr>
    <tr>
      <td>Fedora 45</td>
      <td>5.5.2, with tests</td>
      <td>3,445</td>
      <td>3,446</td>
    </tr>
    <tr>
      <td>openSUSE 16.0</td>
      <td>5.5.2</td>
      <td>3,482</td>
      <td>3,480</td>
    </tr>
    <tr>
      <td>openSUSE 16.0</td>
      <td>4.14.5, with tests</td>
      <td>3,353</td>
      <td>3,352</td>
    </tr>
    <tr>
      <td>Alpine 3.24</td>
      <td>5.5.2</td>
      <td>3,381</td>
      <td>3,381</td>
    </tr>
    <tr>
      <td>Alpine 3.24</td>
      <td>4.14.5, with tests</td>
      <td>3,168</td>
      <td>3,166</td>
    </tr>
  </tbody>
</table>

<p><em>Packages passing; the other runs were similar</em></p>

<p>Every difference was down to a flaky test, such as a dune rename race in <code class="language-plaintext highlighter-rouge">http-date</code> or a random test in <code class="language-plaintext highlighter-rouge">crockford</code>, and rerunning them alone passed. Across CentOS, Fedora, openSUSE, and Alpine, the only packages that genuinely needed something from OBuilder’s larger base were conf-libelf and 0install on CentOS, and those are now fixed in opam-repository (<a href="https://github.com/ocaml/opam-repository/pull/31437">#31437</a> and <a href="https://github.com/ocaml/opam-repository/pull/31438">#31438</a>). So <code class="language-plaintext highlighter-rouge">day10</code>’s smaller set is fine, and nobody needed the zstd-enabled compiler.</p>

<p>The Alpine run had one surprise: an <code class="language-plaintext highlighter-rouge">eio_main</code> test hung in <code class="language-plaintext highlighter-rouge">futex_wait</code> for 7.5 hours before I noticed and killed it.</p>

<h2>Native symlinks on Windows</h2>

<p>Unikraft and tw both failed on Windows because MSYS2’s <code class="language-plaintext highlighter-rouge">ln -s</code> makes a copy, and dune can’t delete Cygwin’s own symlinks. Setting <code class="language-plaintext highlighter-rouge">MSYS</code> and <code class="language-plaintext highlighter-rouge">CYGWIN</code> to <code class="language-plaintext highlighter-rouge">winsymlinks:native</code> fixes both. The containers already run with the symlink privilege, as OCaml 5.4 creates native links itself.</p>

<h2>dpkg on RPM bases</h2>

<p>Fixed the <code class="language-plaintext highlighter-rouge">day10</code> crash when merging dpkg status files on bases that don’t have one.</p>

<h1>doris and dying cgroups</h1>

<p>doris locked up on Wednesday evening during the base comparison runs. SSH took minutes to give me a shell. PID 1 was waiting on a cgroup lock, and dozens of kernel cgroup clean-up threads were stuck. By the next morning it had recovered by itself, but <code class="language-plaintext highlighter-rouge">/sys/fs/cgroup/cgroup.stat</code> showed 39,437 dying cgroups and only 62 live ones, with 29.9 GB of per-CPU memory accounting. The other workers had the same build-up on a smaller scale.</p>

<table>
  <thead>
    <tr>
      <th>Worker</th>
      <th>Uptime</th>
      <th>Dying cgroups</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td>doris (x86_64, 256 CPUs)</td>
      <td>17 hours</td>
      <td>39,437</td>
    </tr>
    <tr>
      <td>okypous (arm64)</td>
      <td>22 days</td>
      <td>14,710</td>
    </tr>
    <tr>
      <td>orithia (ppc64le)</td>
      <td>22 days</td>
      <td>4,830</td>
    </tr>
    <tr>
      <td>carpenter (riscv64)</td>
      <td>58 days</td>
      <td>349</td>
    </tr>
  </tbody>
</table>

<p>Every build step is its own <code class="language-plaintext highlighter-rouge">runc run</code>, and each container’s memory cgroup can’t be freed while page cache is still charged to it. doris has 1 TB of RAM, so the cache is never reclaimed, and the kernel only cleared the backlog at about 85 a minute. I wondered if we were missing an exit status somewhere, or whether <code class="language-plaintext highlighter-rouge">--fork</code> rather than <code class="language-plaintext highlighter-rouge">xargs</code> was to blame, but neither was the case. The obvious <code class="language-plaintext highlighter-rouge">day10</code> fix would be to run the containers under a parent cgroup with memory accounting turned off, but runc re-enabled every controller on the parent, so that couldn’t work.</p>

<p>It turns out to be a known kernel problem, and the fix, “eliminate the problem of dying memory cgroup for LRU folios”, first appeared in 7.1. Ubuntu’s <code class="language-plaintext highlighter-rouge">linux-oem-26.04b</code> has 7.3.0-1007, so I installed it on doris and repeated the same run:</p>

<table>
  <thead>
    <tr>
      <th>&nbsp;</th>
      <th>7.0</th>
      <th>7.3.0-1007-oem</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td>Dying cgroups after one run</td>
      <td>+5,893</td>
      <td>0-6 throughout</td>
    </tr>
    <tr>
      <td>Per-CPU memory</td>
      <td>grew to 29.9 GB</td>
      <td>0.5-0.7 GB</td>
    </tr>
    <tr>
      <td>Results</td>
      <td>3,538 / 80 / 73 / 960</td>
      <td>identical</td>
    </tr>
  </tbody>
</table>

<p>It has stayed at 0-4 since, even with two runs alongside the live worker. The OEM kernels are amd64 only, so okypous and orithia will need something else.</p>

<h1>bench.ci.dev</h1>

<p>bench.ci.dev died again, this time with Postgres crash-looping on <code class="language-plaintext highlighter-rouge">No space left on device</code>. The pipeline’s <code class="language-plaintext highlighter-rouge">/tmp</code> held 49 GB of leaked <code class="language-plaintext highlighter-rouge">git-checkout</code> directories. To list a commit’s top-level files, it cloned the whole repository, and the temporary copy was only removed on a clean shutdown.</p>

<p>Rather than a cron job to tidy up, it now runs <code class="language-plaintext highlighter-rouge">git ls-tree</code> against the existing mirror (<a href="https://github.com/ocurrent/current-bench/pull/505">current-bench#505</a>). I then spent a little time bringing current-bench up to OCaml 4.14.5 (<a href="https://github.com/ocurrent/current-bench/pull/506">#506</a>), which turned up a fix of mine for ocurrent that had never been submitted on its own (<a href="https://github.com/ocurrent/ocurrent/pull/480">ocurrent#480</a>), and CI on ocurrent’s master that broke with dune 3.25 (<a href="https://github.com/ocurrent/ocurrent/pull/481">#481</a>).</p>

<h1>orithia</h1>

<p>The ppc64le <code class="language-plaintext highlighter-rouge">day10</code> worker went down on Saturday with about 200 opam-repo-ci jobs queued. A power cycle left it in the initramfs needing an fsck. Its logs show a kernel BUG which I have assumed to be the root cause.</p>

<h1>Ubuntu 26.04 and logrotate</h1>

<p>The upgrade to Ubuntu 26.04 leaves an obsolete cloud-init logrotate file behind, which makes logrotate fail. It was on 16 machines.</p>

<h1>CVE Patching</h1>

<p>s390x and mint are now on fixed kernels, which takes two more machines off the CVE list.</p>

<h1>bremusa</h1>

<p>I tried moving it to its 10G port, but that link collects CRC errors steadily and only comes up with autonegotiation forced off, so it’s back on 1G.</p>

<h1>monteverde</h1>

<p>Unattended-upgrades updated the NVIDIA libraries from 615 to 620 under the loaded kernel module. Reloading the modules fixed it without a reboot.</p>

<h1>32-bit OCaml</h1>

<p>The nightly has been red since Thursday. Upstream added array-indexing tests (ocaml/ocaml#15161) using literals like <code class="language-plaintext highlighter-rouge">0x1000_0000_0000_0000</code>, which don’t compile on 32-bit, so I guarded them with <code class="language-plaintext highlighter-rouge">arch64</code>. On ppc64be, though, one of them then failed in the assembler with <code class="language-plaintext highlighter-rouge">operand out of range</code>. The Power emitter handles a large offset in <code class="language-plaintext highlighter-rouge">Iindexed</code> with <code class="language-plaintext highlighter-rouge">addis</code> and <code class="language-plaintext highlighter-rouge">ori</code>, and an offset beyond 32 bits doesn’t fit <code class="language-plaintext highlighter-rouge">addis</code>. The fix loads the offset into a register first. My first attempt used r0, but PPC’s <code class="language-plaintext highlighter-rouge">ld</code> treats r0 as a literal zero, so it uses r11. It passes the array tests on the PPC64BE host.</p>

<h1>Old OCaml compilers</h1>

<p>Olivier Andrieu’s <a href="https://github.com/ocaml/opam-repository-archive/pull/41">PR#41</a> on opam-repository-archive, for building old OCaml compilers with recent GCC versions, has been merged. It is based upon my <a href="https://github.com/ocurrent/opam-repository/tree/patches">overlay repository</a>.</p>
