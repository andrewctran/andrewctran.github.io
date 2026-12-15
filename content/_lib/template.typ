#import "@rookery/core:0.2.0": idea, ideas, rookery
#import "@rookery/search:0.2.0": search-modal
#import "@rheo/feeds:0.1.1": feeds-modal, mail-icon
#import "@rheo/contents-panel:0.2.2": contents
#import "/content/_lib/post.typ": rail

// Rookery's theme, set from the tokens in `style.css` so posts, the list of
// posts and the contents panel match the rest of the site.
#let THEME = (
  link-color: "rgba(230, 230, 250, 0.8)",
  fold-color: "rgba(230, 230, 250, 0.4)",
  name-color: rgb("#666666"),
  date-color: rgb("#666666"),
  border-color: rgb("#aaaaaa"),
  rule-width: "1px",
  label-font: "sans-serif",
  label-size: "14px",
)

// Citations, `@key`, draw from `content/references.bib` (export it from
// Zotero, or write BibTeX by hand). Typst refuses an empty bibliography, so
// none is loaded until the file has an entry.
#let BIB = read("/content/references.bib")
#let BIBLIOGRAPHY = if BIB.trim() == "" { none } else {
  arguments(bytes(BIB), style: "chicago-notes")
}

#let SITE = "Andrew Tran"
#let EMAIL = "hi@drewtran.com"
#let WEEKNOTES = "https://weeknotes.drewtran.com"

#let subscribe-mail = "mailto:" + EMAIL + "?subject=subscribe"

// Search, Weeknotes and Subscribe, in that order. `feeds-modal` always offers the Atom feed, and
// @rheo/feeds writes no `feed.xml` until there is a post; rookery likewise
// writes no search index for an empty rookery. Until the first post, the
// header offers email alone rather than links to missing files.
#let header-actions() = context {
  let weeknotes = link(WEEKNOTES)[Weeknotes]
  if ideas(tagged: "post", body: false).len() == 0 {
    weeknotes
    html.elem("span", attrs: (class: "site-subscribe"))[
      #link(subscribe-mail)[Subscribe]
    ]
  } else {
    search-modal(placeholder: "Search posts")
    weeknotes
    feeds-modal(
      icon-size: 14,
      feed-desc: [Pull each new post into an #link("https://aboutfeeds.com")[RSS/Atom reader].],
      options: (
        (
          icon: mail-icon(size: 14),
          label: "Email",
          href: subscribe-mail,
          desc: [Email #strong[#EMAIL] with #strong[subscribe] in the subject line.],
        ),
      ),
    )
  }
}

#let site-header() = html.elem("header", attrs: (class: "site-header"))[
  #html.elem("h1", attrs: (class: "site-title"), link(label("index"))[#SITE])
  #html.elem("div", attrs: (class: "site-actions"), header-actions())
]

#let site-footer() = html.elem("footer", attrs: (class: "site-footer"))[
  #html.elem("span", attrs: (class: "last-updated"))[
    Last updated #datetime.today().display("[year]-[month]-[day]")
  ]
  #html.elem("span", attrs: (class: "colophon"))[
    Built with #link("https://rheo.ohrg.org")[Rheo] and #link("https://rookery.ohrg.org")[Rookery]
  ]
]

// `doc` is not wrapped in an element: pages open on `#set document(..)`,
// which Typst refuses inside a container.
#let chrome(doc) = {
  context if target() == "html" { site-header() }
  doc
  context if target() == "html" { site-footer() }
}

// The chrome for the page rookery mints per idea, at `ideas/<name>.html`. A
// named top-level binding, because rookery stores it document-wide.
#let idea-page(id: none, note: (:), doc) = {
  let name = if note.len() == 0 {
    [Ideas]
  } else if note.at("title", default: none) != none {
    note.title
  } else {
    raw(id.split(":").last())
  }
  set document(title: [#SITE - #name])
  show: chrome
  // A post's own page gets the same contents panel as its vertebra.
  if "post" in note.at("tags", default: (:)) {
    // In one block with the note, so the rail can float (see `rail`).
    html.elem("div", attrs: (class: "note-layout"))[
      #show: contents.with(separator: idea, title: note.title, stack: rail)
      #doc
    ]
  } else {
    doc
  }
}

#let template(doc) = {
  show: rookery.with(
    theme: THEME,
    idea-page-template: idea-page,
    // Footnotes and citations sit in the margin beside the line that cites
    // them, as on weeknotes.drewtran.com. Under "notes" a citation becomes a
    // margin note holding its full reference. Below 769px they fall back to
    // a block under the post.
    footnotes: "horizontal",
    citations: "notes",
    bibliography: BIBLIOGRAPHY,
    // The margin notes already give each reference in full.
    display-bibliography: false,
    // Every note keeps a right rail, notes or not, because the contents panel
    // sits in it: without one, text runs under the panel.
    display-right-gutter: true,
    // The homepage already lists every post.
    index-page: false,
  )
  show: chrome
  doc
}
