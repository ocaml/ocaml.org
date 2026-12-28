# How to Contribute

Welcome to OCaml.org's contributing guide. Thank you for taking the time to read it! Your help with OCaml.org is extremely welcome. We are particularly motivated to support new contributors and people who are looking to learn and develop their skills. If you get stuck, please don’t hesitate to [ask questions on Discuss](https://discuss.ocaml.org/) or [raise an issue](https://github.com/ocaml/ocaml.org/issues/new).

This guide documents the best way to contribute to the project when adding things listed below in Contributing Content. If you're looking for a guide on how to setup the project and suggest a change to the code, you can refer to our [HACKING](./HACKING.md) guide, which will also give instructions on how to rebuild the website when making changes, if necessary.

- **Good First Issues**: if you are either new to the repository or still getting started with OCaml in general, issues marked as a `good first issue` are ideal.
- **Suggesting Changes**: most of the site content is stored in the `data` directory as Markdown or YAML. To suggest a change or update this content, you can edit those files directly and rebuild the website, detailed in the [HACKING](./HACKING.md) guide. This will promote the content into their `.ml` counterparts. If you would like to suggest entirely new website content or code, please [open an issue](https://github.com/ocaml/ocaml.org/issues) to discuss it first.
- **Implementing Pages**: most pages are implemented in `src/ocamlorg_frontend/pages` using the [.eml templating preprocessor](https://camlworks.github.io/dream/#templates). This is a mixture of OCaml and HTML.

## Reporting Bugs

We use GitHub issues to track all bugs and feature requests. Feel free to [open an issue](https://github.com/ocaml/ocaml.org/issues/new) if you have found a bug or wish to see a feature implemented.

Please include images and browser-specific information if the bug is related to some visual aspect of the site. This tends to make it easier to reproduce and fix.

## Contributing Content

We've provided a list of community-driven content below. When adding content to any of these sections, it's best to fork the repo, add your file, and open a pull request (PR).

Anyone can contribute to these sections:
- [Images](#images)
- [The OCaml Planet](#ocaml-planet)
- [Job Board](#content-job)
- [Success Stories](#content-success-story)
- [Academic Users](#content-academic-user)
- [Industrial Users](#content-industrial-user)
- [OCaml Books](#content-book)
- [OCaml Cookbook Recipes](#content-cookbook)
- [Recurring Events](#content-recurring-event)
- [Upcoming Events](#content-upcoming_event)
- [Tutorials and Exercises](#content-tutorial)
- [Tutorials and Tool Pages](#content-attribution)

OCaml Platform maintainers can contribute to these sections:
- [The OCaml Changelog](#content-changelog)
- [Backstage OCaml](#content-backstage)
- [Platform Tools Releases](#content-platform-tools-release)

All files in `data/` must be encoded in UTF-8, without a byte-order mark. The build rejects any other file and reports its path and the offset of the first invalid byte. Most editors use UTF-8 by default; the repository's `.editorconfig` sets it for editors that support EditorConfig. See [Working With `data/`](HACKING.md#working-with-data) in the HACKING guide for the other rules that apply to `data/`.

The following sections give more details on how to contribute.

### <a name="images"></a>Adding Images

Some of the data that can be contributed by users may include images or other media; e.g., success stories, academic and industrial users, or books.

Images can be added to the corresponding subfolder in the `data/media/` folder.

For example, to add a university logo associated with an academic institution, you have to add the image file to the `data/media/academic_institution/` folder.

Videos or other media should not be added to the OCaml.org GitHub repository.

### <a name="ocaml-planet"></a>Add Your RSS Feed or YouTube Channel to the OCaml Planet <!-- markdownlint-disable-line MD013 -->

Anyone can contribute to the [OCaml Planet](https://ocaml.org/ocaml-planet), which is composed of three types of content:

- Community blog posts fetched from RSS feeds
- Videos fetched from YouTube channels
- Original blog posts linked from original source

#### Add Your RSS Feed

If you write about OCaml and have an RSS or Atom feed, you can add your feed to [`data/planet-sources.yml`](data/planet-sources.yml).

A daily scraping workflow downloads the feed entries and opens a pull request creating a Markdown file for each item in [`data/planet/`](data/planet/). For instance: [`building-ahrefs-codebase-with-melange.md`](data/planet/ahrefs/building-ahrefs-codebase-with-melange.md). These files are machine-managed, so don't edit them by hand.

If you enable the `publish_all: true` flag in `data/planet-sources.yml`, you must make sure your feed only contains articles about OCaml.

#### Add Your YouTube Channel

If you have a YouTube channel and publish videos about OCaml (mention "OCaml" in the description of every video that should appear on the OCaml Planet!), you can add your channel to [`data/youtube.yml`](data/youtube.yml).

#### Link Original Blog Post

To contribute an individual link to your original blog post to the OCaml Planet, add a new Markdown file in [`data/planet/-individual_external_links/`](data/planet/-individual_external_links/).

Create a `.md` file with the following header:

```yaml
---
title: Title of Your Self-Hosted Post Here (title case)
description: one-sentence description
url: direct URL to your original blog post
date: 2023-06-13  (this format)
preview_image: direct link to preview image
---
```

### <a name="content-job"></a>Add an Entry to the Job Board

> Contribute to the [Job Board](https://ocaml.org/jobs).

The job board displays OCaml job opportunities.

To add a new entry to the job board, you can add it to [`data/jobs.yml`](data/jobs.yml).

Please make sure that the job involves mostly writing OCaml. Contributions to add jobs unrelated to OCaml, or where OCaml is a negligible part of the job, won't be accepted.

If you notice that a job opportunity is outdated (e.g., already fulfilled or not open anymore), we also welcome PRs to remove it.

### <a name="content-success-story"></a>Add a Success Story

> Contribute to the [Success Stories](https://ocaml.org/industrial-users).

Success stories are drafted by the ocaml.org maintainers through an interview with the featured company. They cannot be contributed by third parties.

If your company would like to be featured, please [open an issue](https://github.com/ocaml/ocaml.org/issues/new) or otherwise reach out to a maintainer.

If you know a company that uses OCaml and might be a good fit, please [open an issue](https://github.com/ocaml/ocaml.org/issues/new) so a maintainer can reach out.

The remainder of this section documents the file format used by maintainers when adding a new success story to the repository.

You can contribute a new success story by adding a Markdown file in [data/success_stories/](data/success_stories/). For instance: [janestreet.md](data/success_stories/janestreet.md).

The success stories should be structured in the following way:

- An overview of your company
- The challenge you faced and solved
- The solution you implemented, which should describe the role OCaml played in solving the challenge
- A post-mortem describing the results you had after implementing the solution

You can read [Ahrefs' Success Story](https://ocaml.org/success-stories/petabyte-scale-web-crawling-and-data-processing) for a good example.

### <a name="content-academic-user"></a>Add an Academic User

> Contribute to the [Academic Users](https://ocaml.org/academic-users).

You can add a new academic user by creating a new Markdown file in [data/academic_institutions/](data/academic_institutions). When submitting an academic institution to our webpage, please structure the data as follows:

Information about the institution
- **`name`**: The full name of the academic institution.  
- **`description`**: A brief overview of the institution, including its background and key details.  
- **`url`**: The official website of the institution.  
- **`logo`**: A link to the institution’s logo image.  
- **`continent`**: The continent where the institution is located.  

A list of courses available at the institution. Each course entry must include:  
- **`name`**: The full name of the course.  
- **`acronym`**: The course code or identifier.  
- **`url`**: A direct link to the course webpage.  

Location
- **`lat`**: The latitude of the institution’s location.  
- **`long`**: The longitude of the institution’s location.

For instance: [cornell.md](data/academic_institutions/cornell.md).

### <a name="content-industrial-user"></a>Add an Industrial User

> Contribute to the [Industrial Users](https://ocaml.org/industrial-users).

Companies are welcome to add themselves to the list.

**If you are not affiliated with the company you want to add, please contact the company first and get their approval before opening a pull request.** Listings display the company's logo and make a public claim about their use of OCaml, which raises trademark and other legal concerns. A public citation that the company uses OCaml is *not* required, but the company's explicit approval *is*.

If you've come across a company that uses OCaml and don't want to reach out yourself, please [open an issue](https://github.com/ocaml/ocaml.org/issues/new) so a maintainer can contact them.

Add a new industrial user by creating a new Markdown file in [data/industrial_users/](data/industrial_users/). When submitting an industrial user to our webpage, please structure the data as follows:
  
Information about the organization
- **`name`**: The full name of the organization.  
- **`description`**: A brief overview of the organization, including its mission and key details.  
- **`logo`**: A link to the organization’s logo image.  
- **`url`**: The official website of the organization.  

Locations  
- A list of countries where the organization operates.  

Additional Information  
- **`consortium`**: Indicates whether the organization is part of a consortium (`true` or `false`).  
- **`featured`**: Indicates whether the organization is highlighted as a featured entity (`true` or `false`).

For instance: [cryptosense.md](data/industrial_users/cryptosense.md).

### <a name="content-book"></a>Add a Book

> Contribute to the [OCaml Books](https://ocaml.org/books).

Add a new OCaml book by creating a new Markdown file in [data/books/](data/books/). For instance: [ocaml-from-the-very-beginning.md](data/books/ocaml-from-the-very-beginning.md).

### <a name="content-cookbook"></a>Add a Recipe to the OCaml Cookbook

The OCaml Cookbook is a place where OCaml developers share how to solve common
tasks in OCaml using packages from the OCaml ecosystem.

Here are the steps to contribute a recipe for an existing task:
- Find the task in the [data/cookbook/tasks.yml](data/cookbook/tasks.yml) file.
- Go to the task folder inside [data/cookbook/](data/cookbook/) that has the
  same name as the task's `slug`.
- Create a `.ml` file containing the recipe and a YAML header with metadata about
  the recipe.

If the recipe does not fit into any existing task, you also need to create a
task. Add a `task:` entry in [data/cookbook/tasks.yml](data/cookbook/tasks.yml)
file. Fields `title`, `description`, and `slug` are mandatory. The task must be
located under a relevant `category:` field.

Finally, it is also possible to create and organise groups of tasks by creating
new categories. Categories are recursive and may have subcategories, which are
full categories too. A task listed in
[data/cookbook/tasks.yml](data/cookbook/tasks.yml) may have no recipes yet. On the
other hand, it is not allowed to have a task folder in
[data/cookbook/](data/cookbook/) that does not correspond to a task from the
[data/cookbook/tasks.yml](data/cookbook/tasks.yml) file because it triggers a
compilation error.

Each recipe is a way to perform a task using a combination of open-source
libraries.

#### Guidelines for New OCaml Cookbook Recipes

When contributing new recipes to the OCaml Cookbook, please adhere to the following:

1. **Task Selection**:
   - Focus on practical, reusable tasks relevant to a wide audience.
   - Ensure the task demonstrates idiomatic OCaml usage.
   - Avoid tasks that are overly trivial or highly specific to niche cases.

2. **Code Standards**:
   - Write clear, idiomatic OCaml code.
   - Ensure the code compiles without errors or warnings.
   - Use standard OCaml libraries and tools wherever possible.

3. **Evaluation Criteria**:
   - Does the recipe address a useful real-world task?
   - Is the code ready for production use?
   - If using a package, does it implicitly recommend the package for production?
   - Avoid duplicating existing recipes unless demonstrating package differences.

Following these guidelines will help us maintain a high-quality and consistent OCaml Cookbook.

### <a name="content-recurring-event"></a>Add A Recurring Event

> Contribute a [Recurring Event](https://ocaml.org/community).

You can add a new recurring event by adding it to the YAML file [data/events/recurring.yml](data/events/recurring.yml).

### <a name="content-upcoming_event"></a>Add an Upcoming Event

> Contribute to the [Upcoming Event](https://ocaml.org/community).

You can add a new upcoming event by creating a new Markdown file in [data/events/](data/events/).

### <a name="content-tutorial"></a>Tutorials and Exercises

Tutorials live in `data/tutorials/`, one subdirectory per section, and exercises in `data/exercises/`. The code blocks in them are tests: [mdx](https://github.com/realworldocaml/mdx) runs every OCaml and shell block of the files listed in `data/tutorials/dune` (all exercises are tested) and fails the build if the output in the file differs from what the current compiler produces. Run the tests with `make test_code_examples`, and see what is covered with `make mdx-coverage`.

#### How mdx Reads a Code Block

- Only fences written as three backticks at the start of a line count. Indented or quoted fences and `~~~` fences are not tested. A space between the backticks and the label (```` ``` ocaml ````) is mdx's legacy label syntax: ```` ``` ocaml ```` still runs, as a plain code block (so it fails if it holds `#` prompts), and any other word after the space fails the whole file; the coverage check rejects both.
- ` ```ocaml ` blocks are evaluated in a toplevel. A block whose first non-blank line starts with `#` and a space is a toplevel session: each phrase ends with `;;`, continuation lines are indented by two spaces, and what follows a phrase is its expected output. A block without prompts is evaluated as a whole; it must run without an error, an exception or a warning, which mdx would otherwise append to the file as a ` ```mdx-error ` block.
- ` ```sh ` and ` ```bash ` blocks are shell sessions: lines starting with a `$` and a space are commands, the other lines are their expected output, and `mdx` runs them with `sh` in the build directory. Label them `sh`: mdx also accepts `bash` but still runs it with `sh`, so the coverage check rejects `bash` in tested files. ` ```shell ` is **not** run; use it for commands the reader is meant to type but that cannot run in a test, such as installing opam or creating a switch.
- Use ` ```text ` for anything that is not code to run: elided output, pseudo-code, the shape of a value.
- A `<!-- $MDX ... -->` comment on the line just before a fence changes how it is handled. The usual ones are `skip` (do not run), `env=name` (run in a separate toplevel, so that an `open` does not leak into the rest of the file), `dir=examples` for shell blocks, and `file=examples/foo.ml` to show and check a file's contents.
- Fenced blocks inside HTML comments are still run.
- Expected output is what the `ocaml` and `utop` toplevels print, except for columns: mdx records them one higher, in location lines and in the positions that `Assert_failure`, `Match_failure` and `Undefined_recursive_module` carry, and the page shows the toplevel's numbers (see `UPSTREAM.md`). OCaml.org pins an mdx that otherwise prints toplevel output the way they do, and every tested directory loads `data/tutorials/real_paths.ml` as a prelude, so that types are printed with their full paths (`'a option`, not `'a t`); a new mdx stanza needs the same `copy` rule and `preludes` entry as the existing ones.
- The page does not show the location line of an error or a warning, such as `Line 1, characters 4-7:`: it underlines the located text of the phrase instead, as the toplevel does in a terminal, and keeps the line for screen readers only. So the location must be exactly what mdx records, which only a block that mdx runs guarantees (a `skip` block, or a file not listed in `data/tutorials/dune`, does not): in a block it does not run, add one to both columns the toplevel prints, and to the column of such an exception position. A phrase whose output has more than one location keeps them all as text.
- To test commands that compile a file the tutorial shows, put the file in the section's `examples/` directory, show it with `file=examples/foo.ml`, and run the commands in a ` ```sh ` block marked `dir=examples`; `data/tutorials/guides/0tt_01_command_line_arguments.md` is the model. Dune picks up the example files as dependencies on its own.
- A tutorial that grows a Dune project step by step gets one complete project per step, in `<section>/examples/<tutorial>/<n>-<step>/`. Show its files with `file=` (this works on ` ```lisp ` blocks for `dune` files too), and run the commands the reader types, such as `opam exec -- dune exec hello`, in a ` ```sh ` block marked `dir=` that step; the test runs them as written. Steps that no block runs are still built by a rule in `data/tutorials/dune`; end the directory name with `-error` when the tutorial shows that step failing to build. The rule builds steps under `getting-started`, `guides` and `language`, but only the first and the last have the mdx stanza settings that steps need; a comment in `data/tutorials/dune` lists what another section needs.
- A toplevel session the reader runs in `dune utop` needs an mdx environment (`env=name`) whose prelude in `<section>/examples/preludes/` loads that step's libraries, listed under `preludes` in `data/tutorials/dune`. End the name of a step that is only loaded into a toplevel with `-utop`: the build rule skips it, since the prelude builds its libraries, and it may not build as a whole. All preludes of a section load into the same process, so two steps whose libraries share module names cannot both be loaded. `data/tutorials/language/1ms_03_dune.md` is the model.

#### Checking a Change

Run `make test_code_examples`. When the only differences are output that legitimately changed, for instance after a compiler upgrade, `opam exec -- dune promote` writes the new output into the file; review the diff before committing it. When mdx reports a syntax error inside a block that is valid OCaml, the cause is almost always a continuation line that is not indented, or a comment placed before the `#` prompt instead of after it.

Skip a block only when it cannot run: it reads the terminal, needs a library or files the test has no access to, loops or overflows by design, or deliberately does not type-check, or it is a fragment or an excerpt. Say why in a comment on the line above the directive (or above the fence, for an inline `skip` label); the coverage check fails on a skip without one:

```markdown
<!-- Reads from standard input, which the test harness does not provide. -->
<!-- $MDX skip -->
```

The coverage report lists these reasons. A file added to `data/tutorials/dune` must keep at least one live block; `tool/check-mdx-coverage.sh` fails the build otherwise. It also rejects labels mdx would silently ignore, and `<!-- $MDX ... -->` lines mdx would not recognise as directives (labels are comma-separated, and nothing may follow the `-->`).

### <a name="content-changelog"></a>OCaml Changelog

The [OCaml Changelog](https://ocaml.org/changelog) is a user-oriented blog that serves as a newsfeed for the OCaml ecosystem. It's important to note that despite its name, it's not a traditional changelog, but rather a curated blog of significant updates and news about the stable OCaml tooling.

The Changelog covers developments across:

- [The OCaml Compiler](https://github.com/ocaml/ocaml)
- [OCaml Platform Tools](https://ocaml.org/docs/platform)
- [OCaml Infrastructure](https://infra.ocaml.org/)
- [OCaml.org itself](https://ocaml.org/)

#### Purpose and Audience

The primary audience for the Changelog is OCaml users. Content should focus on changes, updates, and news that directly impact users of OCaml and its ecosystem.

Good candidates for Changelog posts include:

1. Announcements of new releases
2. Significant feature additions or changes
3. Important updates to OCaml.org that affect user experience
4. Infrastructure changes that impact users
5. Regular updates on ongoing development as part of Developer Previews

The Changelog is not meant for:

1. Internal refactoring that doesn't result in user-visible changes
2. Highly technical details that are only relevant to OCaml core developers
3. Sharing complete changelogs (although there is a `changelog` tag where you can include the changelogs as part of release announcements)

#### Contributing a Post

To contribute a new post to the Changelog:

1. Create a new Markdown file in the `data/changelog/` directory.
2. Use a clear, descriptive filename (e.g., `2025-08-26-ocaml-eglot-brings-lsp-support-to-emacs.md`).
3. Include relevant metadata at the top of the file (title, tags, etc.).
4. Write the post content, focusing on how the news or change affects OCaml users.
5. Submit a pull request with your new file.

### <a name="content-backstage"></a>Backstage OCaml

As a dual to the OCaml Changelog, Backstage OCaml is a channel TODO

#### Contributing a Backstage Post

To contribute a new post to Backstage OCaml:

1. Create a new Markdown file in the `data/backstage/` directory.
2. Use a clear, descriptive filename (e.g., `2025-06-05-portable-external-dependencies-for-dune-package-management.md`).
3. Include relevant metadata at the top of the file (title, tags, etc.).
4. Write the post content, focusing on how the news or change affects OCaml users.
5. Submit a pull request with your new file.

### <a name="content-platform-tools-release"></a>Platform Tools Releases

As part of the [OCaml Changelog page](https://ocaml.org/changelog) and the [Backstage OCaml page](https://ocaml.org/backstage), we list stable, and respectively, unstable releases of all the OCaml Platform tools, as well as the OCaml compiler.

#### Contributing Release Notes

To contribute OCaml Platform Tools release notes:

1. Create a new Markdown file in the `data/platform_releases/` directory.
2. Use a clear, descriptive filename (e.g., `2025-02-03-dune-release-2.1.0.md`).
3. Include relevant metadata at the top of the file (title, tags, etc.).
4. Submit a pull request with your new file.

### <a name="content-attribution"></a>Editing a Tutorial or Tool Page

Tutorials (`data/tutorials/`) and tool pages (`data/tool_pages/`) carry a
per-document **"Authors and history"** record in `data/attribution.jsonl`,
regenerated from git history so contributors are credited uniformly. You don't
need to do anything about it: pull requests should **not** touch
`data/attribution.jsonl`. After your pull request merges, a workflow updates
the records on `main` and proposes the change in a separate, automated pull
request (see [`tool/attribution`](tool/attribution/README.md)).

To correct a record (a wrong name, a missing credit, a mechanical commit
counted as authorship), edit the inputs listed in that README, such as
`.mailmap` or `attribution/overrides/`, never the store itself.

## Git and GitHub Workflow

The preferred workflow for contributing to a repository is to fork the main repository on GitHub, clone, and develop on a new branch.

If you aren't familiar with how to work with Github or would like to learn it, here is [a great tutorial](https://app.egghead.io/playlists/how-to-contribute-to-an-open-source-project-on-github).

Feel free to use any approach while creating a PR. Here are a few suggestions from the Dev team:

- If you are not sure whether your changes will be accepted or want to discuss the method before delving into it, please create an issue and ask.
- Clone the repo locally (or continue editing directly in GitHub if the change is small). Check out the branch that you created.
- Create a draft PR with a small initial commit. Here's how you can [create a draft pull request.](https://github.blog/2019-02-14-introducing-draft-pull-requests/).
- Continue developing and feel free to ask questions in the PR if you run into obstacles or uncertainty as you make changes.
- Review your implementation according to the checks noted in the PR template.
- Once you feel your branch is ready, change the PR status to "ready to review."
- Consult the tasks noted in the PR template.
- When merging, consider cleaning up the commit body.
- Close any issues that were addressed by this PR.
