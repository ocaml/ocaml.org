---
title: UK Universities can open outreach before the under-16 social ban next year
description: The UK under-16 social media ban arrives in May 2027, so I outline a
  three-step plan for Cambridge to publish newsfeeds, host its own social and video
  services, and syndicate widely.
url: https://anil.recoil.org/notes/uk-u16-open-publishing
date: 2026-12-15T00:00:00-00:00
preview_image: https://anil.recoil.org/images/tapestry-ios.640.webp
authors:
- Anil Madhavapeddy
source:
ignore:
keywords:
- ban
- bluesky
- colleges
- feed
- feeds
- instagram
- media
- open
- outreach
- social
---

<p><strong>Exec summary.</strong> <em>From May 2027, under-16s in the UK will be barred from social media with <a href="https://anil.recoil.org/news.xml#whats-in-scope-for-the-u16-ban">infinite feeds or persuasive features</a>, which covers the platforms most of our outreach and teaching videos currently rely on. I discuss a three-step migration for the University and Colleges: first <a href="https://anil.recoil.org/news.xml#first-publish-newsfeeds-and-aggregate-them">publish newsfeeds</a> that anyone can follow, <a href="https://anil.recoil.org/news.xml#second-run-our-own-blogging-and-video-services">run our own blogging and video services</a>, and then <a href="https://anil.recoil.org/news.xml#third-syndicate-to-bluesky-and-other-platforms">syndicate to Bluesky and other platforms</a>, with the hosting <a href="https://anil.recoil.org/news.xml#a-collective-call-to-action">shared across the Colleges</a>. There's a summary <a href="https://anil.recoil.org/news.xml#a-collective-call-to-action">call to action</a> and technical details on <a href="https://anil.recoil.org/news.xml#appendix-how-the-open-alternatives-work">how the open alternatives work</a>.</em></p>
<h2><a href="https://anil.recoil.org/news.xml#background" class="anchor" aria-hidden="true"></a>Background</h2>
<p>The UK government <a href="https://www.gov.uk/government/news/childhood-first-government-raises-social-media-age-to-16-from-may-2027">released regulations</a> last week that raise the minimum age for social media accounts to 16, with "highly-effective age checks" required under the <a href="https://www.legislation.gov.uk/ukpga/2023/50/contents">Online Safety Act</a>. This is expected to cover YouTube, X, Facebook, Instagram, Snapchat, TikTok, Reddit, Threads (which I'd entirely forgotten about!), Twitch, Discord and Pinterest, with a definitive list due by next May when enforcement begins. It follows <a href="https://www.esafety.gov.au/about-us/industry-regulation/social-media-age-restrictions/which-platforms-are-age-restricted">Australia's ban</a> from a year ago, which <a href="https://doi.org/10.1136/bmj-2026-363695">early</a> <a href="https://doi.org/10.1001/jamapediatrics.2026.5753">studies</a> suggest hasn't changed teenagers' social media use much. Either way though, a UK ban has implications for how the University and Colleges communicate, and is an opportunity for positive change across our collegiate system.</p>
<p>First, there is the matter of outreach for prospective students. Several of our initiatives like
<a href="https://www.undergraduate.study.cam.ac.uk/insight/">Insight</a> work with pupils
from Year 8 upwards, and our open days are for Year 12s as they choose their university courses
(and sometimes Year 10s before they pick their A-levels).
Most of our departments and colleges currently use Instagram, TikTok and
YouTube to reach those age groups, which is a reasonable choice so far due to the
large audiences present there. This will no longer be suitable as the sole channel.</p>
<p>Second, our educational materials are mostly disseminated via YouTube videos. Even teenagers themselves
<a href="https://www.bristol.ac.uk/policybristol/policy-briefings/adolescent-health-algorithms/">describe</a>
these as "optimised for engagement" rather than their own wellbeing. We can take
this opportunity to do better for young people from the University publishing
side.</p>
<p>Third, publishing openly reaches people that the big platforms don't. Some people are unable to access the platforms we use (e.g. in <a href="https://en.wikipedia.org/wiki/List_of_websites_blocked_in_mainland_China">mainland China</a>). However, a feed from our own website doesn't depend on any other company's service being reachable.</p>
<p>Therefore, irrespective of whether <a href="https://www.cam.ac.uk/research/news/social-media-ban-for-under-16s-in-the-uk-cambridge-expert-reaction">the ban is effective or not</a>,
from <strong>next May we'll need an alternative</strong> to depending on the big
social media sites if we're going to stay on the right side of the law. This
post lays out some considerations towards that.</p>
<h2><a href="https://anil.recoil.org/news.xml#whats-in-scope-for-the-u16-ban" class="anchor" aria-hidden="true"></a>What's in scope for the u16 ban?</h2>
<p>The new rules target the <em>design</em> of the site rather than any specific brands. This seems like a sensible approach as plenty of research has shown that the algorithmic design of a site has a <a href="https://doi.org/10.1038/s41586-026-10098-2">substantial effect on users' political opinions</a>.
A service is considered in scope for the u16 ban if users can see each other's content, and it has either an infinite feed or "persuasive features" such as visible likes, stories or <a href="https://doi.org/10.1177/14614448261446591">recommender algorithms</a>.</p>
<p>Any service that <a href="https://www.gov.uk/government/news/childhood-first-government-raises-social-media-age-to-16-from-may-2027">switches to a 'simple view only feed'</a>
can be used by under-16s. There are also exemptions for email, messaging,
education, professional networking and a few others.
Cambridge should therefore make sure our content is <em>also</em> available through technologies that support this
simpler mode (after all, we're not rewarded on likes or retweets!), and luckily there are plenty of them. I'll start with my thoughts for what we could do next, and leave the <a href="https://anil.recoil.org/news.xml#appendix-how-the-open-alternatives-work">technical explanations</a> until the end.</p>
<h2><a href="https://anil.recoil.org/news.xml#a-three-step-migration-plan-for-cambridge-outreach" class="anchor" aria-hidden="true"></a>A three-step migration plan for Cambridge outreach</h2>
<p>Whatever approach we pick needs to be maintainable over the years, customisable enough
for each College and department to keep its own identity, and something we can
experiment with from the ground up rather than waiting on a top-down
procurement. Here's the plan I'd suggest, with each step building on the one before:</p>
<ol>
<li><a href="https://anil.recoil.org/news.xml#first-publish-newsfeeds-and-aggregate-them">Publish newsfeeds</a> (RSS or Atom) and aggregate them so they're easy to follow.</li>
<li><a href="https://anil.recoil.org/news.xml#second-run-our-own-blogging-and-video-services">Run our own blogging and video services</a> configured to fit the new rules.</li>
<li><a href="https://anil.recoil.org/news.xml#third-syndicate-to-bluesky-and-other-platforms">Syndicate to Bluesky and other platforms</a> including Instagram, TikTok and YouTube.</li>
</ol>
<h3><a href="https://anil.recoil.org/news.xml#first-publish-newsfeeds-and-aggregate-them" class="anchor" aria-hidden="true"></a>First, publish newsfeeds and aggregate them</h3>
<p><img src="https://anil.recoil.org/images/tapestry-ios.webp" alt="%rc" title="Tapestry on iOS, with one chronological feed of the feeds I follow">
The simple first step is to publish RSS or Atom feeds for all our content. 'Feeds' are an <a href="https://anil.recoil.org/news.xml#email-and-feeds">old but rather wonderful</a> web technology that falls outside the ban entirely<sup><a href="https://anil.recoil.org/news.xml#fn:1" class="footnote">[1]</a></sup>. Unlike an algorithmic timeline, a feed reader aggregates posts from the sources you've picked in their order of publication. You can skim headlines or read everything from a particular source, without distractions. I <a href="https://anil.recoil.org/notes/ai-prepping">use feeds extensively</a> instead of email subscriptions since they make managing broadcast content much easier.</p>
<p>Many of us of a certain age will remember <a href="https://en.wikipedia.org/wiki/Google_Reader">Google Reader</a>, which was hugely popular until it was <a href="https://www.science.org/content/blog-post/scientists-and-google-reader-s-demise">shut down</a> in 2013. Feeds survived despite that, and because they're an <a href="https://www.rfc-editor.org/rfc/rfc4287">open standard</a>, teachers, parents and students can pick whichever reader suits their own preferences and work patterns. There are web services like <a href="https://feedly.com">Feedly</a> and <a href="https://www.inoreader.com">Inoreader</a>, <a href="https://netnewswire.com">NetNewsWire</a> for Mac and iPhone, <a href="https://usetapestry.com">Tapestry</a> for iPhone and iPad (which my colleague <a href="https://jonmsterling.com">Jon Sterling</a> has been <a href="https://mathstodon.xyz/@jonmsterling/117761433717277079">evaluating</a>), <a href="https://github.com/spacecowboy/Feeder">Feeder</a> for Android, and the <a href="https://support.mozilla.org/en-US/kb/how-subscribe-news-feeds-and-blogs">Thunderbird</a> email client on the desktop, as well as self-hosted options such as <a href="https://freshrss.org">FreshRSS</a> and <a href="https://miniflux.app">Miniflux</a>.</p>
<p>Cambridge already has plenty of feeds published, but coverage is patchy. The <a href="https://www.cst.cam.ac.uk/news">Cambridge Computer Lab's newsfeed</a> publishes a <a href="https://www.cst.cam.ac.uk/news/feed.rss">feed</a>, and the venerable <a href="https://talks.cam.ac.uk">talks.cam</a> has offered both RSS and calendar feeds for every public talk in Cambridge for decades (this is a poorly publicised feature, I feel). The central <a href="https://www.cam.ac.uk/news">University news</a> has <a href="https://www.cam.ac.uk/news/feed">one too</a>, but it isn't linked from the page. Several of the other department and College sites I tried don't advertise a feed at all.</p>
<p>So my first recommendations are:</p>
<ul>
<li>Every site should publish an Atom feed for its news and events, made easily <a href="https://blog.whatwg.org/feed-autodiscovery">discoverable</a> via a <code>&lt;link rel="alternate"&gt;</code> tag and a visible "follow" link. Since we now have the <a href="https://www.it.cam.ac.uk/software-and-services/websites-and-hosting/websites/cwp">Cambridge Web Platform</a>, this could hopefully be done once there.</li>
<li>Publish calendar feeds for admissions events, as <a href="https://talks.cam.ac.uk">talks.cam</a> currently does. Open days, application deadlines, interview dates and outreach events can then be subscribed to directly in any Apple, Google or Outlook calendars.</li>
<li>Run a shared aggregator that collects the University and College feeds into one page and one combined feed (often known as a '<a href="https://indieweb.org/planet">planet</a>' in the open source world), so that a prospective student could follow (e.g.) everything about Natural Sciences or everything from Pembroke in one place. The same aggregator could also send a weekly email digest.</li>
<li>Write a "how to follow us" guide for prospective students, teachers and parents about this approach. This needs to describe how to use one of the feed readers above.</li>
</ul>
<p>Without likes and retweets, we also need a different way to gather feedback and
measure success. Many feed readers <a href="https://jefftk.com/p/looking-at-rss-user-agents">report how many subscribers</a> they fetch on behalf of when they poll feeds, and we can also measure
email digest signups, calendar subscriptions and aggregator visits. Ultimately
though, what matters are actual admissions enquiries, open day bookings and
student applications, all of which we track comprehensively across Colleges and
departments.</p>
<h3><a href="https://anil.recoil.org/news.xml#second-run-our-own-blogging-and-video-services" class="anchor" aria-hidden="true"></a>Second, run our own blogging and video services</h3>
<p>Short videos and photo logs are incredibly popular among young people these days, and outreach is no exception. However, the u16 ban removes Instagram, TikTok and YouTube as an option, and it's surprisingly hard to find video/photo hosting services that are both ad-free and fit within the new rules. Therefore, hosting our own videos and photos is a good option since they will stay available widely with no ads, and we can configure the service for child safety.</p>
<p>Running our own services also avoids the need for age checks and the <a href="https://arxiv.org/abs/1909.05801">dependency on external services</a> that's been creeping in everywhere. Because this software is configurable and we control updates, it's also a long-term solution that can avoid <a href="https://en.wikipedia.org/wiki/Enshittification">enshittification</a> from commercial incentives (e.g. someone introducing ads), and lets us control compliance and <a href="https://www.cam.ac.uk/about-the-university/how-the-university-and-colleges-work/the-university-as-a-charity">focus on our charitable aims</a>.</p>
<p>This hosting is very practical these days thanks to initiatives from the open source world. <a href="https://joinpeertube.org">PeerTube</a> is free software that I've run for years as three separate sites: for my <a href="https://watch.eeg.cl.cam.ac.uk">research group</a>, the <a href="https://watch.ocaml.org">OCaml programming language</a> (see <a href="https://anil.recoil.org/notes/recapping-ocaml-22">OCaml.org: recapping 2022 and queries on the Fediverse</a>) and my <a href="https://crank.recoil.org">personal videos</a>. Each video can be embedded in any web page just as easily as a YouTube one can; e.g. <a href="https://www.barnes1.net/clairefromclare/">Claire Barnes</a> recently embedded my video of the <a href="https://crank.recoil.org/videos/watch/a3af28c8-dd48-433b-a491-0142ed9d1173">CCI's tenth anniversary</a> in her <a href="https://www.barnes1.net/clairefromclare/posts/20261207_TheFutureOfHumanity_LifeOnEarth.html">post about Cambridge visions for education</a> (alongside ideas from Rowan Williams, Robert Macfarlane, the Chancellor and David Attenborough that are well worth a look), and it's served ad-free directly from my server.</p>
<p><img src="https://anil.recoil.org/images/peertube-instances.webp" alt="%c" title="The same PeerTube software running as three separate servers for OCaml, the EEG and my own videos"></p>
<p>PeerTube can also automatically <a href="https://docs.joinpeertube.org/use/channel-sync">synchronise an existing YouTube channel</a>, and I've been mirroring 100s of our <a href="https://watch.eeg.cl.cam.ac.uk/c/eeg_seminars/videos">EEG research seminars</a> for some time. This is particularly useful when embedding snippets of research talks in lectures as well! Popular educational channels such as <a href="https://www.zoo.cam.ac.uk/directory/bill-sutherland">Bill Sutherland</a>'s <a href="https://www.youtube.com/@Bill_Sutherland">Conservation Concepts</a> (which I've <a href="https://anil.recoil.org/notes/junior-rangers">appeared on</a>) could easily be mirrored in the same way, so that they remain accessible to young people without the ads or recommendations.</p>
<p><img src="https://anil.recoil.org/images/pixelfed-tnhh.webp" alt="%rc" title="Tristan's Pixelfed profile, where he posts photos from his runs">
<a href="https://pixelfed.org">Pixelfed</a> does the same for photos (it can be considered an Instagram alternative), with its social features switched off where needed to comply with the u16 guidelines. My friend <a href="https://tnhh.org">Tristan Henderson</a> uses it to post his <a href="https://pixelfed.social/tnhh">running photos</a> to good effect!</p>
<p>Alongside these, we can <a href="https://anil.recoil.org/news.xml#federated-services">run our own</a> blogging service on a <a href="https://joinmastodon.org">Mastodon</a> instance under our own <code>cam.ac.uk</code> domain. Each post here is just a summary linking back to our own site.
Running our own instance <em>does</em> make us responsible for any social communications that happens on them, and so need good <a href="https://docs.joinmastodon.org/admin/moderation/">safeguarding defaults</a>.</p>
<h3><a href="https://anil.recoil.org/news.xml#third-syndicate-to-bluesky-and-other-platforms" class="anchor" aria-hidden="true"></a>Third, syndicate to Bluesky and other platforms</h3>
<p>Bluesky lets us use our own domain names as social identities too; e.g. the <a href="https://bsky.app/profile/cam.ac.uk">University</a> and the <a href="https://bsky.app/profile/cst.cam.ac.uk">Computer Lab</a> already use their <code>cam.ac.uk</code> domains as Bluesky handles. <a href="https://fed.brid.gy">Bridgy Fed</a> can also bridge a Mastodon account into Bluesky automatically. While Bluesky is in scope for the ban<sup><a href="https://anil.recoil.org/news.xml#fn:2" class="footnote">[2]</a></sup>, an under-16 who is sent a link can still read it and get to our site.</p>
<p>Finally, any content that starts on an open system can be <a href="https://indieweb.org/POSSE">syndicated automatically</a> into closed ecosystems such as Instagram, TikTok and YouTube, so we don't lose our existing audiences there. Searching and archiving an open system is also <a href="https://www.citationneeded.news/posse/"><em>massively</em> easier</a>, which in turn opens up our content to search engines worldwide.</p>
<p>I've been integrating social conversations from a myriad of platforms to this website for <a href="https://anil.recoil.org/notes/bushel-lives">some time now</a>. Here's my rough ranking of how easy it is to get data in/out of them, and my (I am not a lawyer!) assessment of them under the new guidelines:</p>
<div role="region"><table>
<tbody><tr>
<th>Platform</th>
<th>Open data</th>
<th>Access</th>
<th>Under-16 ban</th>
</tr>
<tr>
<td><a href="https://www.rssboard.org/rss-specification">RSS</a> / <a href="https://www.rfc-editor.org/rfc/rfc4287">Atom</a></td>
<td>★★★★★</td>
<td>Plain URLs, no platform</td>
<td>✅ Not social media<sup><a href="https://anil.recoil.org/news.xml#fn:1" class="footnote">[1]</a></sup></td>
</tr>
<tr>
<td><a href="https://bsky.social/about">Bluesky</a></td>
<td>★★★★★</td>
<td>Open API, firehose, <a href="https://constellation.microcosm.blue">backlinks</a></td>
<td>❌ In scope<sup><a href="https://anil.recoil.org/news.xml#fn:2" class="footnote">[2]</a></sup></td>
</tr>
<tr>
<td><a href="https://en.wikipedia.org/wiki/Email">Email</a></td>
<td>★★★★☆</td>
<td>Mailing lists exist already</td>
<td>✅ Exempt<sup><a href="https://anil.recoil.org/news.xml#fn:3" class="footnote">[3]</a></sup></td>
</tr>
<tr>
<td><a href="https://www.discourse.org">Discourse</a></td>
<td>★★★★☆</td>
<td>JSON API on every page</td>
<td>⚠️ Configurable<sup><a href="https://anil.recoil.org/news.xml#fn:4" class="footnote">[4]</a></sup></td>
</tr>
<tr>
<td><a href="https://joinpeertube.org">PeerTube</a></td>
<td>★★★★☆</td>
<td>Open API per server</td>
<td>⚠️ Configurable<sup><a href="https://anil.recoil.org/news.xml#fn:4" class="footnote">[4]</a></sup></td>
</tr>
<tr>
<td><a href="https://pixelfed.org">Pixelfed</a></td>
<td>★★★☆☆</td>
<td>Open API per server</td>
<td>⚠️ Configurable<sup><a href="https://anil.recoil.org/news.xml#fn:4" class="footnote">[4]</a></sup></td>
</tr>
<tr>
<td><a href="https://joinmastodon.org">Mastodon</a></td>
<td>★★★☆☆</td>
<td>Open API per server, no global search</td>
<td>⚠️ Configurable<sup><a href="https://anil.recoil.org/news.xml#fn:4" class="footnote">[4]</a></sup></td>
</tr>
<tr>
<td><a href="https://www.youtube.com">YouTube</a></td>
<td>★★★☆☆</td>
<td>API key, daily quota</td>
<td>❌ In scope<sup><a href="https://anil.recoil.org/news.xml#fn:5" class="footnote">[5]</a></sup></td>
</tr>
<tr>
<td><a href="https://www.reddit.com">Reddit</a></td>
<td>★★☆☆☆</td>
<td>Registered app, commercial terms</td>
<td>❌ In scope<sup><a href="https://anil.recoil.org/news.xml#fn:5" class="footnote">[5]</a></sup></td>
</tr>
<tr>
<td><a href="https://x.com">X</a></td>
<td>★★☆☆☆</td>
<td><a href="https://www.lobstr.io/blog/x-api-pricing">Pay-per-use</a> only</td>
<td>❌ In scope<sup><a href="https://anil.recoil.org/news.xml#fn:5" class="footnote">[5]</a></sup></td>
</tr>
<tr>
<td><a href="https://www.instagram.com">Instagram</a></td>
<td>★☆☆☆☆</td>
<td>Own business account only</td>
<td>❌ In scope<sup><a href="https://anil.recoil.org/news.xml#fn:5" class="footnote">[5]</a></sup></td>
</tr>
<tr>
<td><a href="https://www.linkedin.com">LinkedIn</a></td>
<td>☆☆☆☆☆</td>
<td>Select developers only</td>
<td>✅ Exempt<sup><a href="https://anil.recoil.org/news.xml#fn:3" class="footnote">[3]</a></sup></td>
</tr>
</tbody></table></div><p>LinkedIn is exempt as "professional networking", but is so difficult to get anything out of that you should consider it a write-only platform (try finding a post you made there six months ago).</p>
<h2><a href="https://anil.recoil.org/news.xml#a-collective-call-to-action" class="anchor" aria-hidden="true"></a>A collective call to action</h2>
<p>I've <a href="https://anil.recoil.org/notes/rewilding-the-web-report">complained before</a> that the University's standard web platform has made all our academic sites look the same, but underneath the bland branding it does show that we can host our own sites centrally!
A difficult gap is who maintains this software and hosting. The University IT services already run <a href="https://help.uis.cam.ac.uk/service/collaboration/lists">mailing lists</a> for everyone, but not a Mastodon, PeerTube or Discourse instance that I know of, and most College IT teams are stretched just keeping the lights on with the <a href="https://anil.recoil.org/notes/internet-immune-system">recent flood of security issues</a>!</p>
<p>Instead of each of the 31 Colleges figuring this out separately, we could get together to see if a shared pool across the Colleges is viable. The software is all open source and customisable, so each College would retain its own domain, branding and control, while sharing the hosting and maintenance. We've done this kind of thing before via the <a href="https://www.isl.colleges.cam.ac.uk/casc">Colleges' Administration Software Consortium</a> (CASC) which many Colleges jointly own and develop for our admissions, supervision and rooms software. Nor does it all need to be done in-house, as local firms such as <a href="https://www.mythic-beasts.com">Mythic Beasts</a> are already University suppliers and offer <a href="https://www.mythic-beasts.com/sales/managed">managed hosting</a> including a <a href="https://www.mythic-beasts.com/apps/mastodon">managed Mastodon</a> service.</p>
<p>Here's what I think we should do before the ban takes effect next May:</p>
<ol>
<li><strong>Publish and aggregate newsfeeds</strong>, including calendar feeds for admissions events and a "how to follow us" guide, and measure our reach by subscribers and enquiries rather than likes.</li>
<li><strong>Run our own blogging and video services</strong> with safe defaults, starting by mirroring our popular educational YouTube channels.</li>
<li><strong>Syndicate to Bluesky and other platforms</strong> from our feeds, so they become extra outlets rather than the primary home of our content.</li>
<li><strong>Share the hosting</strong> across the Colleges in a CASC-style consortium, with help from local firms where needed.</li>
</ol>
<p>All this is cheap to experiment with on a small scale, and <a href="https://ryan.freumh.org">Ryan Gibb</a> and I have been <a href="https://watch.eeg.cl.cam.ac.uk/c/eeg_seminars/videos">hosting services</a> like these in the Computer Lab for years now, using the excellent <a href="https://xen-orchestra.com">Xen Orchestra</a> VM cluster run by <a href="https://www.cst.cam.ac.uk/people/mas90">Malcolm Scott</a>.</p>
<p>Beyond this urgent first step, there's a longer-term opportunity too. Every student could leave Cambridge with a simple, privacy-respecting personal website and feed, and the know-how to take it with them into their later lives. Every academic could similarly maintain a portable personal page and an up-to-date <a href="https://orcid.org">ORCID</a> record, and I'd love to see per-person publication feeds so that anyone could follow the work of a particular researcher or group. In this age of AI, access to <a href="https://anil.recoil.org/notes/principles-for-collective-knowledge">trusted primary information</a> is crucial.</p>
<p>I'm happy to prototype such a platform for Colleges, but I'd like for it to not just be <a href="https://www.pem.cam.ac.uk">Pembroke</a> (see <a href="https://anil.recoil.org/notes/pem26">From subject dinners to samosa socials at Pembroke College</a>) involved! Are you interested in such an initiative for your own College, or have other ideas? Please do get in touch, especially if you're in a College or department communications team that's wondering what to do next May! It would be wonderful if we used the next six months to put our outreach on open foundations that serve our educational objectives.</p>
<h2><a href="https://anil.recoil.org/news.xml#appendix-how-the-open-alternatives-work" class="anchor" aria-hidden="true"></a>Appendix: How the open alternatives work</h2>
<p>For those who want some technical detail, here's why I chose the approaches in the plan, working from the most centralised to the most open as in the diagram.</p>
<p><img src="https://anil.recoil.org/images/feed-diagram.svg" alt="%c" title="Who controls the feed, and where each approach sits under the under-16 ban"></p>
<h3><a href="https://anil.recoil.org/news.xml#monolithic-platforms" class="anchor" aria-hidden="true"></a>Monolithic platforms</h3>
<p>The big social sites depend on huge scale in order to generate the advertising revenue they need, and so are unlikely to switch to the simple feeds required by the new rules. Their ranking algorithms represent the <a href="https://pmc.ncbi.nlm.nih.gov/articles/PMC11940074/">persuasive</a> <a href="https://www.nature.com/articles/s41599-024-02960-3">features</a> (and <a href="https://doi.org/10.1186/s12889-026-28300-5">harms</a>) that the new rules target. Earlier this year, a Los Angeles jury <a href="https://www.nytimes.com/2026/03/25/technology/social-media-trial-verdict.html">found Meta and Google liable</a> for designing Instagram and YouTube to be addictive to young users, the first time I know of that social media apps have been judged to be "defective products".</p>
<blockquote>
<p>Rather than deliberating on a single post, a single video, or a single act of
neglect, the jury considered something more unsettling. The possibility that
harm was not incidental to these platforms, but intrinsic to their design.
<cite>-- <a href="https://www.nytimes.com/2026/03/25/technology/social-media-trial-verdict.html">The New York Times</a>, March 2026</cite></p>
</blockquote>
<p>This is why the plan above <a href="https://anil.recoil.org/news.xml#third-syndicate-to-bluesky-and-other-platforms">syndicates</a> to these platforms rather than abandoning them, while making sure our content isn't <em>exclusively</em> available there.</p>
<h3><a href="https://anil.recoil.org/news.xml#the-atproto-middle-ground" class="anchor" aria-hidden="true"></a>The ATProto middle ground</h3>
<p>With the renaming of <a href="https://en.wikipedia.org/wiki/Twitter_under_Elon_Musk">Twitter-&gt;X</a> a few years ago, a number of UK universities <a href="https://www.science.org/content/article/old-twitter-scientific-community-finds-new-home-bluesky">began to migrate</a> to alternatives such as <a href="https://bsky.social/about">Bluesky</a>. Roughly a third seem to have <a href="https://www.insidehighered.com/news/faculty-issues/research/2025/08/08/xs-altmetric-hegemony-ceding-bluesky">quit X entirely</a>, and <a href="https://arxiv.org/abs/2505.24801">many academics</a> have <a href="https://blog.degruyter.com/wp-content/uploads/2025/06/dgb_report_the_platform_dilemma.pdf">followed suit</a>.
The migration has splintered the community though; of the fifty UK university domains I checked, only eleven have a Bluesky account on their own domain, led by <a href="https://bsky.app/profile/ox.ac.uk">Oxford</a>, <a href="https://bsky.app/profile/ucl.ac.uk">UCL</a> and <a href="https://bsky.app/profile/durham.ac.uk">Durham</a> with around 40-55k followers each.</p>
<p>Bluesky has a more open approach to data portability than Twitter though.
It's built on the <a href="https://atproto.com">AT Protocol</a>, which my Cambridge colleague <a href="https://martin.kleppmann.com">Martin Kleppmann</a> describes in his paper on <a href="https://arxiv.org/abs/2402.03239">usable decentralised social media</a>. Each user's posts live in a 'personal data repository' that can be moved between data providers, avoiding lock-in to any single organisation. Meanwhile the social features (like feeds and likes) are computed separately by the app that's used to read them.
If you'd like to learn more, the EFF has a <a href="https://www.eff.org/deeplinks/2024/06/whats-difference-between-mastodon-bluesky-and-threads">good explainer</a> and I've been <a href="https://anil.recoil.org/notes/2026w46">self-hosting this</a> for multiple <a href="https://anil.recoil.org/notes/atproto-for-fun-and-blogging">research uses</a> in Cambridge recently.</p>
<p>The immediate question is whether ATProto is compatible with the u16 ban! The Bluesky app itself isn't, as the government (well, the previous one) has <a href="https://www.lbc.co.uk/article/uk-government-bluesky-under-16s-social-media-ban-5Hjdbf5_2/">confirmed</a>, also following <a href="https://www.esafety.gov.au/about-us/industry-regulation/social-media-age-restrictions/which-platforms-are-age-restricted">Australia's lead</a>. It <em>is</em> possible for us to build a simpler Bluesky client without the social features for (e.g.) universities to publish into while remaining compliant with the u16 guidelines.
There are already some <a href="https://www.disnetdev.com/blog/2026-01-20-skyreader-a-rss-reader-on-the-at-protocol">newsreaders built like this</a>, but they're an emerging area and probably won't be ready by next May. For now I'd treat Bluesky as somewhere we <a href="https://anil.recoil.org/news.xml#third-syndicate-to-bluesky-and-other-platforms">syndicate to</a> rather than our primary home.</p>
<h3><a href="https://anil.recoil.org/news.xml#federated-services" class="anchor" aria-hidden="true"></a>Federated services</h3>
<p>The alternative to ATProto is a protocol known as <a href="https://www.w3.org/TR/activitypub/">ActivityPub</a> (whose <a href="https://anil.recoil.org/ideas/activitypub-resilience">resilience</a> one of my students has studied), which shares content <em>across</em> independent servers run by different people (much like websites are). The best known service built on it is <a href="https://joinmastodon.org">Mastodon</a>, such as my own <a href="https://amok.recoil.org">Recoil instance</a> that I <a href="https://anil.recoil.org/news.xml">run for friends and family</a>. It isn't <a href="https://blogs.lse.ac.uk/impactofsocialsciences/2025/02/24/uk-universities-are-reluctant-to-break-a-toxic-social-media-relationship/">nearly as popular</a> as Bluesky or Twitter unfortunately; I couldn't find a single UK university running its own server, and the only official accounts were <a href="https://mastodon.scot/@uniofaberdeen">Aberdeen</a> and <a href="https://mastodonapp.uk/@plymuni">Plymouth</a>. German universities seem to have a different attitude, with <a href="https://uni-freiburg.de/en/the-university-of-freiburg-is-leaving-the-social-media-platform-x/">Freiburg</a> running its own Mastodon presence since 2021.</p>
<p>Mastodon works rather like email. Each server runs on its own domain name and holds the accounts and posts of its own users, so a College could run (say) <code>social.pem.cam.ac.uk</code> with accounts like <code>@news@social.pem.cam.ac.uk</code> and <code>@admissions@social.pem.cam.ac.uk</code>. When someone on any other server follows one of those accounts, our server pushes each new post across to theirs. Readers don't need an account on our server (or indeed anywhere) to read public posts, and the server's administrators <a href="https://docs.joinmastodon.org/admin/config/">configure</a> who can sign up and how moderation works. <a href="https://github.com/Chocobozzz/PeerTube">PeerTube</a> and Pixelfed apply the same approach to video and photos, so channels on a Cambridge server can be followed from other servers while the media itself is served from ours with no ads or tracking.</p>
<p>These federated services sit in a <a href="https://mastodon.neilzone.co.uk/@neil/117749754634691816">grey zone</a> under the new regulations. Mastodon's infinite scroll and visible favourites probably make it unsuitable for u16s directly. However, services are expected to <a href="https://blog.woof.group/announcements/assessing-the-online-safety-act">assess themselves</a>, so a <em>University-run</em> Mastodon, PeerTube or Pixelfed instance could have paginated timelines, no visible likes and no algorithmic feed as well. This is why the plan <a href="https://anil.recoil.org/news.xml#second-run-our-own-blogging-and-video-services">runs our own</a> instances rather than relying on someone else's.</p>
<h3><a href="https://anil.recoil.org/news.xml#email-and-feeds" class="anchor" aria-hidden="true"></a>Email and feeds</h3>
<p>Traditional email thankfully remains very widely accessible and used, and will remain a primary communications mechanism. Email newsletters to schools and teachers are explicitly exempt from the new rules. The only downside to email is that it's hard to discover past missives if you haven't already subscribed.</p>
<p><a href="https://anil.recoil.org/news.xml#first-publish-newsfeeds-and-aggregate-them">RSS and Atom feeds</a> solve this by keeping every post discoverable on our own sites, while still delivering new ones much like an email inbox. Forums like <a href="https://www.discourse.org">Discourse</a> also sit here, since every category and topic can be <a href="https://meta.discourse.org/t/discourse-rss-feeds/264134">followed by RSS</a> or by email.</p>
<p><small class="credit">Thanks to <a href="https://www.barnes1.net/clairefromclare/">Claire Barnes</a>, <a href="https://jonmsterling.com">Jon Sterling</a>, <a href="https://cbl.eng.cam.ac.uk/hennequin/">Guillaume Hennequin</a> and <a href="https://carlhenrik.com/">Carl Henrik Ek</a> for their comments and feedback on drafts of this post.</small></p>
<div class="footnotes"><ol><li><p></p><p>Feeds have no likes, recommendations or infinite scroll, so fall outside the <a href="https://www.gov.uk/government/news/childhood-first-government-raises-social-media-age-to-16-from-may-2027">government's definition</a> entirely.</p>
 <a href="https://anil.recoil.org/news.xml#fnref:1" class="reversefootnote">↩</a><p></p></li>
<li><p></p><p>The government has <a href="https://www.lbc.co.uk/article/uk-government-bluesky-under-16s-social-media-ban-5Hjdbf5_2/">confirmed</a> that Bluesky is in scope.</p>
 <a href="https://anil.recoil.org/news.xml#fnref:2" class="reversefootnote">↩</a><p></p></li>
<li><p></p><p>Email and professional networking are among the <a href="https://www.gov.uk/government/news/childhood-first-government-raises-social-media-age-to-16-from-may-2027">exemptions</a>.</p>
 <a href="https://anil.recoil.org/news.xml#fnref:3" class="reversefootnote">↩</a><p></p></li>
<li><p></p><p>Each instance or forum needs to assess itself, but can be set up as the <a href="https://www.gov.uk/government/news/childhood-first-government-raises-social-media-age-to-16-from-may-2027">'simple view only feed'</a> that the rules allow. PeerTube, for example, can disable likes and has no recommender.</p>
 <a href="https://anil.recoil.org/news.xml#fnref:4" class="reversefootnote">↩</a><p></p></li>
<li><p></p><p>Named as age-restricted in <a href="https://www.esafety.gov.au/about-us/industry-regulation/social-media-age-restrictions/which-platforms-are-age-restricted">Australia</a>, and very likely to be in scope here too.</p>
 <a href="https://anil.recoil.org/news.xml#fnref:5" class="reversefootnote">↩</a><p></p></li></ol></div><h1>References</h1><ul><li>Madhavapeddy (2026). AI 'prepping' for the medium term. <a href="https://doi.org/10.59350/nedgd-jdy08" target="_blank"><i>10.59350/nedgd-jdy08</i></a></li>
<li>Madhavapeddy (2025). We become Junior Rangers at Shenandoah. <a href="https://doi.org/10.59350/d27v1-5tk68" target="_blank"><i>10.59350/d27v1-5tk68</i></a></li>
<li>Madhavapeddy (2025). Arise Bushel, my sixth generation oxidised website. <a href="https://doi.org/10.59350/0r62w-c8g63" target="_blank"><i>10.59350/0r62w-c8g63</i></a></li>
<li>Madhavapeddy (2026). Rewilding the Web: my workshop report from Edinburgh. <a href="https://doi.org/10.59350/g40yy-ks003" target="_blank"><i>10.59350/g40yy-ks003</i></a></li>
<li>Madhavapeddy (2026). The Internet needs an antibotty immune system, stat. <a href="https://doi.org/10.59350/snnnf-asc02" target="_blank"><i>10.59350/snnnf-asc02</i></a></li>
<li>Madhavapeddy (2025). Four Ps for Building Massive Collective Knowledge Systems. <a href="https://doi.org/10.59350/418q4-gng78" target="_blank"><i>10.59350/418q4-gng78</i></a></li>
<li>Madhavapeddy (2025). Using AT Proto for more than just Bluesky posts. <a href="https://doi.org/10.59350/32rdt-zny05" target="_blank"><i>10.59350/32rdt-zny05</i></a></li>
<li>Barnes et al (2026). Assessing early effects of Australia’s Social Media Minimum Age Act on adolescents’ social media use: observational study. BMJ. <a href="https://doi.org/10.1136/bmj-2026-363695" target="_blank"><i>10.1136/bmj-2026-363695</i></a></li>
<li>Teague et al (2026). Australia’s Social Media Age Restrictions and Adolescent Experiences. American Medical Association (AMA). <a href="https://doi.org/10.1001/jamapediatrics.2026.5753" target="_blank"><i>10.1001/jamapediatrics.2026.5753</i></a></li>
<li>Gauthier et al (2026). The political effects of X’s feed algorithm. Springer Science and Business Media LLC. <a href="https://doi.org/10.1038/s41586-026-10098-2" target="_blank"><i>10.1038/s41586-026-10098-2</i></a></li>
<li>Jones et al (2026). Resilience and disempowerment in algorithmic systems. SAGE Publications. <a href="https://doi.org/10.1177/14614448261446591" target="_blank"><i>10.1177/14614448261446591</i></a></li>
<li>Winstone et al (2026). Algorithmic recommendation and adolescent mental health: a grounded theory study of social and commercial determinants. Springer Science and Business Media LLC. <a href="https://doi.org/10.1186/s12889-026-28300-5" target="_blank"><i>10.1186/s12889-026-28300-5</i></a></li>
<li>Raman et al (2019). Challenges in the Decentralised Web: The Mastodon Case. arXiv. <a href="https://doi.org/10.48550/arXiv.1909.05801" target="_blank"><i>10.48550/arXiv.1909.05801</i></a></li>
<li>Glaser et al (2024). A diary study investigating the differential impacts of Instagram content on youths’ body image. Springer Science and Business Media LLC. <a href="https://doi.org/10.1057/s41599-024-02960-3" target="_blank"><i>10.1057/s41599-024-02960-3</i></a></li>
<li>Quelle et al (2025). Simple contagion drives population-scale platform migration. arXiv. <a href="https://doi.org/10.48550/arXiv.2505.24801" target="_blank"><i>10.48550/arXiv.2505.24801</i></a></li>
<li>Kleppmann et al (2024). Bluesky and the AT Protocol: Usable Decentralized Social Media. Proceedings of the ACM Conext-2024 Workshop on the Decentralization of the Internet. <a href="https://doi.org/10.1145/3694809.3700740" target="_blank"><i>10.1145/3694809.3700740</i></a></li></ul>
