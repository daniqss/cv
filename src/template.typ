#let accent = rgb("#1a1a1a")
#let muted = rgb("#555555")

#let paged-only(f) = it => context if target() == "paged" { f(it) } else { it }

#let icon(path, alt) = box(baseline: 1pt, text(fill: accent, image(
  path,
  height: 11pt,
  alt: alt,
)))

#let entry(title: none, date: none, github: none, deploy: none, body) = block(
  breakable: false,
  {
    if title != none or date != none {
      grid(
        columns: (1fr, auto),
        align: (left + bottom, right + bottom),
        heading(level: 2, {
          text(weight: "bold")[#title]
          if deploy != none {
            h(4pt)
            link(deploy, icon("assets/globe.svg", "Deploy"))
          }
          if github != none {
            h(4pt)
            link(github, icon("assets/github.svg", "GitHub"))
          }
        }),
        text(fill: muted, emph(date)),
      )
      v(2pt)
    }
    body
    v(5pt)
  },
)

#let bullet(body) = {
  set par(leading: 0.4em)
  set block(spacing: 0.5em)
  set text(size: 11pt)
  list(marker: text(fill: muted)[•], body)
}

#let cv(cv_data) = {
  set document(title: cv_data.meta.title, author: cv_data.header.name)
  set page(paper: "a4", margin: (x: 1.7cm, top: 1.35cm, bottom: 1.2cm))
  set text(size: 11.5pt, lang: cv_data.meta.lang)
  set par(justify: true, leading: 0.58em)

  // html export ignores grids, so keep their cells as a plain container there
  show grid: it => context if target() == "html" {
    block(it.children.map(cell => cell.body).join())
  } else { it }

  show title: paged-only(it => text(size: 19pt, weight: "bold", it.body))

  // undo the default heading size and spacing, so headings look like the original blocks
  show heading: set text(size: 11.5pt)
  show heading: set block(above: 1.2em, below: 1.2em)
  show heading.where(level: 1): paged-only(it => block(sticky: true, {
    v(6pt)
    text(size: 11.5pt, weight: "bold", tracking: 0.5pt, it.body)
    v(-3pt)
    line(length: 100%, stroke: 0.6pt + accent)
    v(4pt)
  }))

  show heading.where(level: 2): paged-only(it => it.body)

  title(cv_data.header.name)
  v(2pt)
  {
    set text(fill: muted)
    show list: paged-only(it => it
      .children
      .map(item => item.body)
      .join[ #h(5pt) • #h(5pt) ])
    list(
      cv_data.header.location,
      link("https://github.com/daniqss", cv_data.header.github),
      cv_data.header.phone,
      link("mailto:" + cv_data.header.email, cv_data.header.email),
    )
  }

  v(4pt)
  cv_data.profile

  for s in cv_data.sections {
    heading(level: 1, upper(s.title))
    for e in s.entries {
      entry(
        title: e.title,
        date: e.date,
        github: e.at("github", default: none),
        deploy: e.at("deploy", default: none),
        e.body,
      )
    }
  }
}
