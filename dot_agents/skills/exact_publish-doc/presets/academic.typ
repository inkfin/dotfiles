// Academic / CJK Book Typst Template (Zero LaTeX)
// Compatible with: weavon / pandoc -t typst --template=academic.typ

#set page(
  paper: "a4",
  margin: (top: 26mm, bottom: 24mm, left: 26mm, right: 26mm),
  fill: rgb("#fdfcf9"),
  header: context {
    if counter(page).get().first() > 1 [
      #set text(size: 8.5pt, fill: rgb("#7c786e"), font: ("IBM Plex Sans", "Noto Sans CJK SC", "PingFang SC"))
      $if(title)$$title$$endif$
      #h(1fr)
      $if(date)$$date$$endif$
      #v(-4pt)
      #line(length: 100%, stroke: 0.5pt + rgb("#d8d3c8"))
    ]
  },
  footer: context [
    #set align(center)
    #set text(size: 8.5pt, fill: rgb("#8a857a"))
    — #counter(page).display() —
  ],
)

#set text(
  font: ("Newsreader", "Noto Serif CJK SC", "Noto Serif CJK JP", "Songti SC", "SimSun"),
  size: 10.5pt,
  fill: rgb("#1f1e1b"),
  lang: "zh",
)

#set par(
  leading: 0.85em,
  spacing: 1.15em,
  justify: true,
)

#show heading: it => {
  set text(font: ("IBM Plex Sans", "Noto Sans CJK SC", "PingFang SC", "Microsoft YaHei"), fill: rgb("#151412"))
  v(1.25em, weak: true)
  it
  v(0.65em, weak: true)
}

#show heading.where(level: 1): set text(size: 15pt, weight: "bold")
#show heading.where(level: 2): set text(size: 12.5pt, weight: "bold")
#show heading.where(level: 3): set text(size: 11pt, weight: "semibold")

#show raw.where(block: false): box.with(
  fill: rgb("#f0ece2"),
  inset: (x: 3pt, y: 0pt),
  outset: (y: 2pt),
  radius: 2pt,
)

#show raw.where(block: true): block.with(
  width: 100%,
  fill: rgb("#f5f2eb"),
  stroke: 0.6pt + rgb("#e2ddd0"),
  inset: 10pt,
  radius: 3pt,
)

#show raw: set text(
  font: ("IBM Plex Mono", "Noto Sans Mono CJK SC", "Menlo", "Consolas"),
  size: 9pt,
)

#show quote: it => block(
  width: 100%,
  inset: (left: 11pt, y: 3pt),
  stroke: (left: 2pt + rgb("#4a463d")),
  text(fill: rgb("#3d3a33"), size: 10pt, it.body),
)

// Three-line academic table styling
#show figure.where(kind: table): set figure.caption(position: top)
#show table: it => block(width: 100%, above: 0.9em, below: 1.1em, it)
#set table(
  stroke: (x, y) => (
    top: if y == 0 { 1.2pt + rgb("#222222") } else if y == 1 { 0.6pt + rgb("#666666") } else { none },
    bottom: 0.4pt + rgb("#e2ddd0"),
  ),
  inset: (x: 10pt, y: 6.5pt),
)
#show table.cell.where(y: 0): set text(
  font: ("IBM Plex Sans", "Noto Sans CJK SC", "PingFang SC"),
  weight: "semibold",
  size: 9.5pt,
)

// Title block
$if(title)$
#align(center)[
  #text(font: ("IBM Plex Sans", "Noto Sans CJK SC", "PingFang SC"), size: 20pt, weight: "bold", fill: rgb("#151412"))[$title$]
  $if(subtitle)$
  #v(4pt)
  #text(size: 10.5pt, fill: rgb("#6b675e"))[$subtitle$]
  $endif$
  $if(date)$
  #v(4pt)
  #text(size: 9.5pt, fill: rgb("#7c786e"))[$date$]
  $endif$
]
#v(14pt)
$endif$

$if(abstract)$
#block(
  width: 100%,
  fill: rgb("#f5f2eb"),
  stroke: (y: 0.75pt + rgb("#d5cfc2")),
  inset: (x: 14pt, y: 10pt),
)[
  #text(font: ("IBM Plex Sans", "Noto Sans CJK SC", "PingFang SC"), weight: "bold", size: 9.5pt)[摘要 ]
  #text(size: 9.8pt)[$abstract$]
]
#v(14pt)
$endif$

$body$
