#import "@rookery/core:0.2.0": gutter, idea, ideate, slug
#import "@rheo/contents-panel:0.2.2": contents, stack

// The contents panel sits in the right rail, the same column as the margin
// notes, as on weeknotes.ohrg.org: rookery's `gutter` floats it right at the
// top of the note, and `sticky` keeps it in view while the notes scroll past.
#let rail = stack.with(wrap: gutter.with(sticky: true))

// One post, as `content/<name>.typ`:
//
//   #set document(title: "A title", date: datetime(year: 2026, month: 12, day: 14), keywords: ("systems",))
//   #show: post.with(<a-title>)
//
//   == Intro
//   Opening paragraph.
//
//   == A section
//   ...
//
// The post is one idea, `idea:<name>`, tagged `post` plus the document's
// keywords: its topics, which the homepage turns into filter pills and the
// Atom feed into categories. Its date is the document's.
//
// A post is laid out like a week on weeknotes.drewtran.com: each `==` section
// becomes an idea of its own, `<name>-<heading>`, bracketed and shown with its
// permalink, and listed in the contents panel. Open with `== Intro`, as a week
// does: text before the first `==` would become an untitled idea with a name
// generated from its first words.
//
// Drafts live in `content/drafts/`, which no spine includes, so they are
// never built. Publishing one is moving it up to `content/` and setting its
// date to that day.
#let post(name, doc) = context {
  // `.post-body` is the region the Atom feed carries: the post without the
  // site's header, footer and contents panel.
  // `.note-layout` is one block holding the rail and the note, so the rail can
  // float: `body` is a flex column (it keeps the footer at the bottom), and a
  // float does nothing as a flex item of its own.
  html.elem("div", attrs: (class: "note-layout"))[
    #show: contents.with(separator: idea, levels: (1,), stack: rail)
    #html.elem("div", attrs: (class: "post-body"), idea(
      name,
      title: document.title,
      tags: ("post",) + document.keywords,
      display-tags: true,
      display-date: true,
      // No rule down the whole post: each section is bracketed instead.
      display-frame: false,
      ideate(
        doc,
        separator: heading.where(level: 2),
        title: (content, labels) => content,
        name: (content, labels) => str(name) + "-" + slug(content),
        tags: (content, labels) => (slug(content),),
        // A section shows its permalink and is bracketed; its tag is kept for
        // search (`tags:writing`) but not drawn.
        display-name: true,
        display-tags: false,
        display-frame: true,
      ),
    ))
  ]
}
