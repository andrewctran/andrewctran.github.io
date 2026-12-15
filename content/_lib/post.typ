#import "@rookery/core:0.2.0": idea
#import "@rheo/contents-panel:0.2.2": contents

// One post, as `content/<name>.typ`:
//
//   #set document(title: "A title", date: datetime(year: 2026, month: 12, day: 14), keywords: ("systems",))
//   #show: post.with(<a-title>)
//
//   Opening paragraph.
//
//   == A section
//   ...
//
// The post is one idea, `idea:<name>`, tagged `post` plus the document's
// keywords: its topics, which the homepage turns into filter pills and the
// Atom feed into categories. Its date is the document's. Its `==` sections
// are ordinary headings, listed in the contents panel beside the post.
//
// Drafts live in `content/drafts/`, which no spine includes, so they are
// never built. Publishing one is moving it up to `content/` and setting its
// date to that day.
#let post(name, doc) = context {
  show: contents.with(levels: (2,))

  // `.post-body` is the region the Atom feed carries: the post without the
  // site's header, footer and contents panel.
  html.elem("div", attrs: (class: "post-body"), idea(
    name,
    title: document.title,
    tags: ("post",) + document.keywords,
    display-tags: true,
    display-date: true,
    doc,
  ))
}
