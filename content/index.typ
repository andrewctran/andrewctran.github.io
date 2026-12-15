#set document(title: "Andrew Tran")

#import "@rookery/core:0.2.0": ideas
#import "@rheo/feeds:0.1.1": configure, feed, spine

// One Atom entry per post. Only a post sets a date, so the dated pages in the
// spine are the posts; the homepage and the style guide drop out.
#configure(feeds: (
  feed(
    title: "Andrew Tran",
    base-url: "https://drewtran.com",
    author: "Andrew Tran",
    sources: (spine(select: ".post-body"),),
  ),
))

#let email = link("mailto:hi@drewtran.com")[hi\@drewtran.com]

#page-columns(
  context {
    let posts = ideas(tagged: "post", body: false)
    if posts.len() == 0 {
      notice("Nothing published yet.")[
        Essays, reviews and notes will be listed here, newest first.

        To hear when the first post is up, email #email.
      ]
    } else {
      // A pill for every topic the posts are tagged with.
      let topics = posts.map(p => p.tags).flatten().dedup().filter(t => t != "post").sorted()
      window(
        tagged: "post",
        sort: "date",
        unfurl: 0,
        backlink: false,
        display-date: true,
        display-tags: true,
        display-filter: true,
        display-filter-tags: topics,
      )
    }
  },
  [
    #side-box("About the author")[
      I'm Andrew Tran, a Ph.D. candidate in Comparative Literature at the #link("https://www.unc.edu")[University of North Carolina].
      Most of my research originates, in some capacity, from directing the #link("https://machinelearninghumanities.org")[Machine Learning Humanities] collaborative.
      I'm currently CTO at #link("https://www.caseblink.com")[CaseBlink], a member of technical staff at #link("https://breadcrumb.ai")[Breadcrumb], and a participating member of the #link("https://orgorgorgorgorg.org")[Organization Research Group].
      Previously, I have been an Engineering Fellow at #link("https://www.kleinerperkins.com")[Kleiner Perkins], a software engineer at #link("https://nextdoor.com")[Nextdoor], #link("https://withotis.com")[Otis], and #link("https://public.com")[Public].

      #email
    ]
    #side-box("Weeknotes")[
      My weekly research journal is at #link("https://weeknotes.drewtran.com")[weeknotes.drewtran.com].
    ]
    #side-box("Education")[
      #entity(role: "current")[Ph.D. Comparative Literature, #link("https://www.unc.edu")[University of North Carolina]]
      #entity(role: "2020")[M.A. East Asian Studies, #link("https://duke.edu")[Duke University]]
      #entity(role: "2016")[B.S. Computer Science, #link("https://www.princeton.edu")[Princeton University]]
    ]
  ],
)
