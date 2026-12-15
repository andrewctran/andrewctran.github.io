# drewtran.com

The personal site of Andrew Tran, published at [drewtran.com](https://drewtran.com).

The site is written in [Typst](https://typst.app) and compiled by [Rheo](https://rheo.ohrg.org), a static site engine, with [Rookery](https://rookery.ohrg.org) for posts, search and the Atom feed. It is the main blog, modeled on [www.ohrg.org](https://www.ohrg.org); the weekly research journal is a separate site, [weeknotes.drewtran.com](https://weeknotes.drewtran.com), built the same way from `andrewctran/weeknotes.drewtran.com`. GitHub Actions builds the site and deploys it to GitHub Pages on every push to `master`.

## Quick start

You need `bash`, `curl` and `unzip` on macOS or Linux, plus [`just`](https://github.com/casey/just), a command runner. Install it with `brew install just`, or, where Homebrew has no prebuilt package and would compile it from source (as on Intel Macs), with the official installer: `curl --proto '=https' --tlsv1.2 -sSf https://just.systems/install.sh | bash -s -- --to ~/.local/bin`. You don't need to install Rheo: `bin/rheo` downloads the version pinned in `rheo.toml` into `.rheo-binary/` the first time it runs.

```sh
just dev
```

This compiles the site, serves it at http://localhost:3000, and opens it in your browser. Saving any file under `content/` or `style.css` rebuilds the site and reloads the page. Stop the server with Ctrl+C.

## Commands

| Command | What it does |
| --- | --- |
| `just dev` | Serves the site at http://localhost:3000 with live reload. |
| `just build` | Builds the deployable site into `build/html`, the same way CI does. |
| `just print` | Builds the PDF and EPUB editions into `build/pdf` and `build/epub`. |
| `just clean` | Deletes `build/`. |

Running `just` on its own lists these recipes, which are defined in `Justfile`. CI doesn't use `just`: the deploy workflow calls `build.sh` directly.

Run `bin/rheo` directly for anything else; it passes its arguments to Rheo, for example `bin/rheo --version`.

## Project layout

```
content/
  index.typ            homepage: the list of posts, the side boxes and the feed
  design.typ           style guide, published as /design.html (linked from nowhere)
  <post>.typ           one file per published post
  drafts/              unpublished posts, in no spine, so never built
  _lib/
    prelude.typ        spliced into the top of every page
    template.typ       header, footer, Search, Subscribe and the Rookery theme
    post.typ           `post`: turns a post's file into a Rookery note
    components.typ     page-columns, notice, side-box, entity
style.css              every style on the site
rheo.toml              Rheo settings: content directory, stylesheet, PDF/EPUB spines, packages
Justfile               the dev, build, print and clean recipes
bin/rheo               runs the pinned Rheo, downloading it on first use
build.sh               the production build used by CI and `just build`
CNAME                  the custom domain, copied into the build for GitHub Pages
.github/workflows/     the deploy workflow
```

## How a page is built

Every `.typ` file in `content/` outside `_lib/` and `drafts/` becomes a page, so `content/notes.typ` is published at `/notes.html`. Rheo splices `content/_lib/prelude.typ` into the top of each one. The prelude imports the components, `post`, and Rookery's `idea`, `window`, `outline` and `footnote`, and wraps the page in `template`. So a page can call any component without importing it, and gets the header and footer automatically.

A page sets its own title on its first line:

```typst
#set document(title: "Andrew Tran - Notes")
```

`template.typ` emits the header, the page and the footer as siblings of `<body>`, not inside a wrapper element. Typst refuses `#set document` inside a container, so `body` itself is styled as the page column.

Link to another page by its label, which is the file name without `.typ`. Rheo turns `#link(label("index"))[Home]` into a link to `index.html`.

## Design system

Live examples of everything below are at `/design.html` (http://localhost:3000/design.html during `just dev`).

**Type.** Every piece of text, headings included, is `sans-serif` at 14px with a 1.4em line height, and hierarchy comes from bold. The one exception is a post's title, which is 20px (`--title-size`) on its own page, on one line with its permalink, tags and date. Paragraphs after the first in a container get 1em of space above them.

**Color.**

| Token | Value | Used for |
| --- | --- | --- |
| Ink | `#000` | text |
| Paper | `#fff` | background |
| Muted | `#666` | secondary text, Rookery names and dates |
| Link | `blue` | every link, underlined on hover |
| Side box | `lavender` | `side-box` fill |
| Notice box | `#f0f0f0` | `notice` fill |
| Rule | `#ccc` | the line under the header |
| Box border | `#aaa` | box outlines |

**Lines and spacing.** All lines are 1px. Boxes are padded 8px 14px, and a box heading after the first gets 8px above it. The page column is 960px wide and splits 1.55:1 into a main and a side column with a 26px gap. Side boxes are 14px apart. Below 700px the page becomes one column with the side column first.

The tokens are CSS custom properties at the top of `style.css`. The Rookery theme in `template.typ` repeats the colors, line width, label font and label size, so Rookery's ideas and windows match the rest of the site. The end of `style.css` also forces Rookery's text to the single 14px size, because Rookery's own stylesheet loads after ours and shrinks labels and tags.

## Components

The components live in `content/_lib/components.typ`. In HTML each one emits the classes styled in `style.css`. In the PDF and EPUB it renders as an equivalent filled box or plain block instead.

```typst
// Two columns: writing on the left, information on the right.
#page-columns(
  notice("Nothing published yet.")[...],
  side-box("About the author")[...],
)

// A gray box for a short message, such as an empty state.
#notice("Title")[
  First line.

  Second line.
]

// A lavender box of information.
#side-box("Education")[
  #entity(role: "2020")[M.A. East Asian Studies, Duke University]
]

// One item in a side box, with an optional parenthetical note.
#entity(role: "current")[Ph.D. Comparative Literature]
```

To add a component, define it in `components.typ` with a `context if target() == "html"` branch and a fallback for other outputs. Export it through the import line in `prelude.typ`, style its classes in `style.css`, and add a live example to `content/design.typ`.

## Posts

A post is a file at the root of `content/`. It must not go in a subfolder, because Rheo would publish an index page for the folder:

```typst
#set document(
  title: "My writing and development setup",
  date: datetime(year: 2026, month: 12, day: 14),
  keywords: ("systems",),
)
#show: post.with(<writing-and-development-setup>)

== Intro

Opening paragraph.

== Writing

...
```

- **`keywords`** are the post's topics. The homepage turns every topic into a filter pill, and the Atom feed uses them as categories. Every post is also tagged `post`.
- **The post** is the Rookery note `idea:<name>`, published at `/ideas/<name>.html` (which the homepage links to) and at `/<name>.html` (which the feed links to). Both pages carry a contents panel listing the post's sections.
- **Every `==` section becomes its own note**, laid out exactly like a section on weeknotes.drewtran.com: bracketed, with its permalink (`[idea:writing-and-development-setup-writing]`) beside its heading, at `/ideas/<name>-<heading>.html`. Open every post with `== Intro`, because text before the first `==` would become an untitled note with a name generated from its first words.
- **The date** is what makes a page a post to the feed: the feed takes every page in the spine that sets one. The homepage and the style guide set none.

**Drafts** live in `content/drafts/`, which is excluded from the HTML, PDF and EPUB spines, so a draft is never built or deployed. To publish one, move it up to `content/` and set its `date` to that day. The first post, `drafts/writing-and-development-setup.typ`, is waiting there as a skeleton.

Until the first post is published, the homepage shows a "Nothing published yet" notice, and the header's Subscribe is a plain email link. Rookery writes no search index and `@rheo/feeds` writes no `feed.xml` for a site with no posts, so search and the Atom feed appear in the header with the first post.

## PDF and EPUB

`just print` compiles every page in the spine into one PDF and one EPUB titled "Andrew Tran". The style guide is left out through the `exclude` lists under `[pdf.spine]` and `[epub.spine]` in `rheo.toml`.

These format-level lists replace the top-level `[spine] exclude` rather than adding to it. That's why each repeats `_lib/**` and `drafts/**`: without the first the PDF build pulls in the helper files and fails, and without the second drafts would be printed. If you add a page that shouldn't be printed, add it to both lists.

## Deployment

`.github/workflows/deploy.yml` runs on every push to `master`, and can also be started by hand from the Actions tab. It restores `.rheo-binary/` from cache, runs `bash build.sh`, and publishes `build/html` to GitHub Pages. The repository's Pages source must stay set to "GitHub Actions".

`build.sh` deletes `build/html` before compiling, because Rheo never removes files it didn't write, and a deleted page or asset would otherwise linger. Rheo publishes only the pages, the one stylesheet named in `rheo.toml` and its package assets. Anything else the site needs has to be copied in by `build.sh`, as `CNAME` is.

## Packages and upgrading

Every package is downloaded from GitHub, never from releases.ohrg.org, where the newer versions are published. `rheo.toml` pins them:

| Package | Version | Source |
| --- | --- | --- |
| Rheo | 0.6.4 | GitHub releases of `freecomputinglab/rheo` (`bin/rheo`) |
| `@rookery/core`, `@rookery/search` | 0.2.0 | the `freecomputinglab/rookery` git tree, pinned to a commit |
| `@rheo/feeds`, `@rheo/contents-panel` | 0.1.1, 0.2.2 | GitHub releases of `freecomputinglab/rheo-packages` |

Rheo's built-in source for `@rheo` packages is not GitHub, which is why `rheo.toml` sets `[packages.rheo]`. weeknotes.drewtran.com pins the same versions, and the two sites should be upgraded together.

To upgrade Rheo, change `version` in `rheo.toml`. `bin/rheo` downloads the new release on its next run, and CI picks it up because its cache key is a hash of `rheo.toml`. To upgrade a package, change the `rev` or the version in its `@...:x.y.z` imports, and check its `min_version` in `typst.toml` against the Rheo version.
