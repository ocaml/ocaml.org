---
title: 'Unikernels in 2026: a conversation with Justin Cormack'
description: 'Notes from a chat with Justin Cormack: Git, container images and satellite
  updates are the same design, proofs are easier now, and using AI to collaborate
  is still unsolved.'
url: https://gazagnaire.org/blog/2026-12-02-cormack-unikernels.html
date: 2026-12-02T00:00:00-00:00
preview_image: https://gazagnaire.org/blog/og/2026-12-02-cormack-unikernels.png?v=9a413f05c8
authors:
- Thomas Gazagnaire
source:
ignore:
keywords:
- concurrency
- cryptography
- domain
- immutability
- justin
- mirageos
- oci
- oracle
- satellite
- unikernel
---

<p><a href="https://ignorepreviousdirections.com/">Justin Cormack</a> invited me for
his series <em>Unikernels in 2026</em>, after
<a href="https://buttondown.com/justincormack/archive/unikernels-in-2026-part-1-geoffrey-huntley/">Geoffrey Huntley</a>
and
<a href="https://buttondown.com/justincormack/archive/unikernels-in-2026-part-2-felipe-huici/">Felipe Huici</a>
of <a href="https://unikraft.org/">Unikraft</a>. I met Justin when we were building
<a href="https://gazagnaire.org/blog/2026-04-23-docker-story.html">Unikernel Systems</a>. After
<a href="https://www.docker.com/">Docker</a> acquired us we built
<a href="https://www.docker.com/products/docker-desktop/">Docker Desktop</a>
together, and he later became Docker's CTO. We had not caught up for a
while and could have talked much longer :-) The
<a href="https://buttondown.com/justincormack/archive/unikernels-in-2026-part-3-thomas-gazagnaire/">full transcript</a>
is on his newsletter; here are the bits I wanted to write down properly.</p>
<h2>Git, container images and satellite updates are the same thing</h2>
<p>The idea for <a href="https://irmin.org/">Irmin</a> came from XenStore, the small
control database every Xen domain uses. At Citrix,
<a href="https://vincenthz.github.io/">Vincent Hanquez</a> and I rewrote the
XenStore daemon in OCaml as
<a href="https://doi.org/10.1145/1596550.1596581">OXenstored</a>, and scaling it
to hundreds of VMs meant an immutable state, where every transaction
commits on its own branch and then merges, as in Git. Irmin keeps two
kinds of storage. One is a key-value store where the keys are the
hashes of the values: if two people write the same value it gets the
same key, which removes the concurrency problem and scales well. The
other maps names (<code>main</code>, someone's branch) to a hash. There the
transaction is harder, but localised: a large update in the store,
then one swap of the pointer.</p>
<pre><code class="language-ocaml">let store : (string, string) Hashtbl.t = Hashtbl.create 16

let put v =
  let k = Digest.BLAKE256.(to_hex (string v)) in
  Hashtbl.replace store k v;
  k

let head = Atomic.make (put "image v1")

let update ~check v =
  let current = Atomic.get head in
  let next = put v in
  check ~current ~next &amp;&amp; Atomic.compare_and_set head current next
</code></pre>
<p>Everyone implements this, at every level. Git does it, the
<a href="https://github.com/opencontainers/image-spec">OCI image format</a> does
it, secure update systems like <a href="https://theupdateframework.io/">TUF</a>
or the IETF <a href="https://www.rfc-editor.org/rfc/rfc9019">SUIT</a>
architecture do it. Even blockchains do it, with
<a href="https://bitcoin.org/bitcoin.pdf">complex</a>
<a href="https://ethereum.org/en/developers/docs/consensus-mechanisms/pos/">synchronisation</a>
<a href="https://arxiv.org/abs/2001.11965">behaviour</a> to let untrusted actors
decide what the next head of the ledger is, which explains why
<a href="https://tezos.com/">Tezos</a>
<a href="https://tarides.com/blog/2021-03-04-florence-and-beyond-the-future-of-tezos-storage/">decided to use Irmin</a>
to store its ledger.</p>
<p>First you negotiate. Which hashes do I have, and
which ones does the remote have? How do I send the diff efficiently?
Then comes the check, which decides whether <code>next</code> may replace
<code>current</code>. Is it signed by the right key? Does it descend from
<code>current</code>, as in Git, or carry a higher version number, as in TUF and
SUIT, so that nobody can roll the device back to an old, vulnerable
version? Then the head moves, ideally with one
compare-and-swap that fails if someone else moved it in the meantime.
Justin
added that OCI and Git look the same if you squint, and that
immutability is what made containers
different from VM images.</p>
<figure class="my-8">
  <a href="https://gazagnaire.org/blog/images/cormack-heads.svg"><img src="https://gazagnaire.org/blog/images/cormack-heads.svg" class="w-full mx-auto" alt="Two versions of an image in an immutable store. Each points to a root directory, then to directories and files, all stored under their hashes. Version 2 changes one file, so it adds a new file, bin directory and root, and shares the etc directory with version 1. Two mutable cells, a 1.0 tag and the head, point to version 1, and a dashed arrow moves the head to version 2 after a check and a compare-and-swap."></a>
  <figcaption class="text-xs text-gray-500 mt-2 leading-tight text-center">Changing one file writes the dashed objects and shares the rest; then the head moves, while the tag stays on v1. This is the Git and Irmin layout; an OCI image points to a list of layers instead. Secure boot techniques such as <a href="https://docs.kernel.org/admin-guide/device-mapper/verity.html">dm-verity</a> use a similar scheme to check the filesystem, with the root hash trusted at startup and each block checked as it is read.</figcaption>
</figure>
<h2>Running containers in space</h2>
<p>A satellite has a
<a href="https://gazagnaire.org/blog/2026-02-19-nasa-fprime.html">flight computer</a>, carefully written, that you do not
want to change often. Then there is the payload computer, where people
put the mission: a
<a href="https://www.raspberrypi.com/products/compute-module-5/">Raspberry Pi CM5</a>
on cheap missions, something like an
<a href="https://developer.nvidia.com/embedded/jetson-modules">NVIDIA Jetson</a>
on expensive ones. Operators that host scientific or commercial
missions are realising that this computer is used for a few months and
then sits idle when the mission finishes. They are also starting to
realise that they could get a higher density by running
<a href="https://parsimoni.co/blog/2025-07-07-announcing-the-world-s-first-app-store-for-satellites-supported-by-esa.html">several applications on it</a>,
perhaps for several users, and reuse existing satellites instead of
sending new ones all the time. That raises two questions:
how do you do secure updates, and can you
<a href="https://gazagnaire.org/blog/2026-02-25-satellite-software.html">trust sharing it with other tenants</a>?
The cloud and containers have been answering both for twenty years.
The difference in space is that the check has to work offline, since a
satellite can be out of contact for hours and cannot phone home to ask
whether a signature is still good. It also has to be ridiculously
secure, because you cannot easily reboot a satellite or SSH in to
patch its software.</p>
<p>At <a href="https://parsimoni.co/">Parsimoni</a> we are building a secure runtime
for that, as part of SpaceOS (a first version
<a href="https://parsimoni.co/blog/2025-03-24-spaceos-is-now-in-orbit-on-clustergate-1.html">went to orbit in 2025</a>).
We try to keep it as compatible as possible with Docker, and it also
runs
<a href="https://unikraft.org/">Unikraft</a> and <a href="https://mirageos.org/">MirageOS</a>
applications. The runtime itself reuses
<a href="https://gazagnaire.org/blog/2026-02-23-asplos-unikernels.html">unikernel technology</a> (a small
PID 1, a small firewall, a small storage system); for now it runs on a minimal Linux, like everyone else, with
a user space written only in OCaml. Updates follow the same
idea as Git and OCI above, with a signature as part of the check.</p>
<h2>Proofs are easier now, the oracle is the hard part</h2>
<p>I did <a href="https://gazagnaire.org/pub/gazagnaire-phd.pdf">my PhD</a> in formal methods and was a little depressed at the end:
a few papers that nobody really read, on generic results. What has changed is
that the models now write proofs well, and you can write a proof just
for your system. You do not need to read the proof; you trust the
kernel of the prover. But you need an oracle, something outside the
model's control, to test against (I wrote more about this after the
first <a href="https://gazagnaire.org/blog/2026-10-16-thought-experiment-1.html">Thought Experiment</a>
evening in Paris), and the proof is only as good as the specification.
People who have done verified cryptography for years told me that even
this year they fixed many issues in their proofs thanks to LLMs. Sometimes the specification itself is wrong, and the bindings you
write to use the proof in a real system are usually buggy.</p>
<p>The MirageOS <a href="https://github.com/mirleft/ocaml-tls">TLS stack</a>, written by
<a href="https://hannes.robur.coop/">Hannes Mehnert</a> and
<a href="https://github.com/pqwy">David Kaloper-Meršinjak</a>, was built as a
pure state machine: a state and a message in, a new state and messages
out. You can replay it, write tests for it, and use it as an oracle
against other implementations. I have been doing the same kind of
differential testing for the
<a href="https://gazagnaire.org/blog/2026-04-15-ccsds-protocol-stack.html">space protocol stack</a>, and for
<a href="https://gazagnaire.org/blog/2026-09-23-tailwind-parity.html">Tailwind</a>, where the oracle is
headless Chrome comparing pixels. It is easy when there is an existing
implementation to compare against, and easier still when the system is
<a href="https://gazagnaire.org/blog/2026-11-23-eio-fs-net.html">deterministic</a>, as Justin pointed out. I also ask the models to write
Lean models of my code and compare them with the OCaml version. When they differ, the bug can be in either, but I know where
to look.</p>
<h2>AI and software engineering</h2>
<p>It is an understatement to say that AI is changing a lot of things in
our industry right now. It puts real pressure on open-source
maintainers in every community, who now receive far more generated
patches and bug reports than they can review. Many people also ask why we are
building all these data centres to write more crappy code, and I share that feeling. But I
also find it an incredible tool to write better quality code. It
has so much impact on my companies that I need to understand it, and
not using it would be a fault. I use it a lot, to experiment and to
build proofs of complicated things, and it has helped me find bugs in
libraries I maintain. The question becomes a different one: writing a
new library is now easy, but what does it mean for it to be correct?
What is the spec? I think the industry is changing in an interesting
way, where we may need to think more about what we are building
instead of just building.</p>
<p>What I have not found yet is how to use it to improve
collaboration instead of creating more silos. I do not know how to
solve that, and Justin does not think anyone has. His answer was to
look at the ecosystems that worked, like OCaml or the cloud native
stack, where many people share a model of what they are building. I
still wonder whether the friction of collaboration, people arguing
about things, is also what made the software good, although, as Justin
said, slowly emailing patches around also let through a lot of
security issues.</p>
<p>I really enjoyed speaking with Justin, and you should subscribe to
<a href="https://ignorepreviousdirections.com/">his newsletter</a>.</p>
