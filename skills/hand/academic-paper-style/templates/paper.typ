// Same specimen as paper.html. Copy the HTML for a new page.
// typst compile paper.typ
// EB Garamond if it is installed, otherwise Libertinus Serif (ships with Typst).

#set page(
  paper: "us-letter",
  margin: (top: 0.55in, bottom: 0.52in, x: 0.64in),
  header: context {
    if counter(page).get().first() > 1 [
      #set text(size: 8pt)
      #grid(
        columns: (1fr, auto),
        column-gutter: 1em,
        text(tracking: 0.12em)[#smallcaps[How to Compare Rates in a Small Sample]],
        align(right)[Author],
      )
    ]
  },
  footer: context {
    if counter(page).get().first() == 1 [
      #align(right)[#text(size: 9pt)[Author]]
    ]
  },
)

#let ink = rgb("#1c1915")
#let red = rgb("#a32727")
#let paper = rgb("#f7f5f0")

#set page(
  fill: paper,
  foreground: context {
    let pg = counter(page).get().first()
    // Page 1 starts the rule under the title. Later pages start under the running header.
    let top-skip = if pg == 1 { 3.22in } else { 0.95in }
    let rule-h = if pg == 1 { 7.05in } else { 8.85in }
    place(
      top + center,
      dy: top-skip,
      line(start: (0pt, 0pt), end: (0pt, rule-h), stroke: 0.55pt + ink),
    )
  },
)
#set text(font: ("EB Garamond", "Libertinus Serif"), size: 11pt, fill: ink, hyphenate: true, lang: "en")
#set par(justify: true, leading: 0.62em)

#align(center)[
  #line(length: 100%, stroke: 0.8pt + ink)
  #v(9pt)
  #text(size: 30pt)[How to Compare]
  #v(1pt)
  #text(size: 30pt, style: "italic", fill: red)[Rates]
  #v(1pt)
  #text(size: 30pt)[in a Small Sample]
  #v(8pt)
  #line(length: 100%, stroke: 0.8pt + ink)
]

#v(12pt)

#let sec(num, name) = block(above: 0.95em, below: 0.28em)[
  #text(style: "italic", fill: red)[#num]
  #h(0.35em)
  #text(tracking: 0.06em)[#smallcaps[#name]]
]

#let rulecall(body) = block(above: 0.7em, below: 0.7em)[
  #line(length: 100%, stroke: 0.5pt + ink)
  #v(0.4em)
  #align(center)[
    #text(fill: red, size: 8pt, tracking: 0.24em)[#smallcaps[Rule]]
    #v(0.28em)
    #text(style: "italic", weight: "bold")[#body]
  ]
  #v(0.35em)
  #line(length: 100%, stroke: 0.5pt + ink)
]

#let hatch = tiling(size: (5pt, 5pt))[
  #place(line(start: (0pt, 5pt), end: (5pt, 0pt), stroke: 0.45pt + ink))
]

#let drop-cap(letter, rest) = layout(size => {
  let cap = text(size: 33pt, weight: 500)[#letter]
  let cap-w = measure(cap).width + 4pt
  let cap-h = measure(cap).height
  let avail = size.width - cap-w
  let words = rest.split(" ")
  let n = 0
  for i in range(1, words.len() + 1) {
    let h = measure(width: avail, words.slice(0, i).join(" ")).height
    if h > cap-h {
      n = calc.max(1, i - 1)
      break
    }
    n = i
  }
  [
    #block(above: 0pt, below: 0.15em, breakable: false)[
      #place(top + left, cap)
      #box(width: 100%, height: cap-h)[
        #pad(left: cap-w, top: 1pt)[#words.slice(0, n).join(" ")]
      ]
    ]
    #words.slice(n).join(" ")
  ]
})

#columns(2, gutter: 0.4in)[
  #drop-cap("S", "even wins in ten tries is 70 percent. Write it as 7 and 10, because the percent alone throws away the sample. Ten tries is a short record. The next ten can land far from seven, and one lucky week is a thin basis for a change.")

  Comparing two rates is three steps. Start from the counts. Take out the part both sides share. Then ask whether the gap that remains is larger than the noise. The numbers below are small enough to recompute by hand.

  #sec[01][A rate is a count]

  A *rate* is the wins divided by the tries. Keep both numbers on the page. "70 percent" is harder to check than "7 of 10".

  #align(center)[
    #text(fill: red, style: "italic", size: 10pt)[7 of 10 = 70%]
    #v(1pt)
    #box(width: 100%, height: 16pt)[
      #place(top + left, dx: 70% - 3.5pt, polygon(fill: red, (3.5pt, 7pt), (0pt, 0pt), (7pt, 0pt)))
      #place(top + left, dy: 8pt, line(length: 100%, stroke: 0.7pt + ink))
    ]
    #grid(
      columns: (1fr, 1fr, 1fr),
      align: (left, center, right),
      text(size: 8pt)[0], text(size: 8pt)[50], text(size: 8pt)[100],
    )
  ]

  Read the marker as a share of the line from 0 to 100. A rate of 70 percent sits well to the right of the middle, and it still rests on only ten tries.

  One extra win moves the rate from 7 of 10 to 8 of 10, which is 70 percent to 80. On the line those two marks sit close. In the counts they do not. Write the counts beside the marker every time you plot one.

  A rate with a large denominator moves less. 70 wins in 100 tries is the same 70 percent, and one extra win moves it by a single point. The line looks the same. The sample does not. The denominator is the part worth reading twice.

  #colbreak()

  #sec[02][Take out the common count]

  Two shops can share a floor. North converts 40 of 200 visits. South converts 30 of 200. Both already include the same 200 visits, so the raw win counts mix size into the comparison.

  *Common count* is the part both rates already include. Subtract it, and what remains is the *gap*.

  #align(center)[
    $ "gap" = r_A - r_B $ \
    $ 0.20 - 0.15 = 0.05 $
  ]

  #figure(
    caption: [Illustrative example],
    table(
      columns: (1.3fr, 1fr, 1fr, 1fr),
      align: (left, right, right, right),
      stroke: (x, y) => (
        top: if y == 0 { 0.9pt } else if y == 3 { 0.4pt } else { 0pt },
        bottom: if y == 0 { 0.45pt } else if y == 3 { 0.9pt } else { 0pt },
        left: 0pt,
        right: 0pt,
      ),
      inset: (x: 4pt, y: 3.5pt),
      table.header(
        text(size: 9pt)[#smallcaps[Shop]],
        text(size: 9pt)[#smallcaps[Visits]],
        text(size: 9pt)[#smallcaps[Wins]],
        text(size: 9pt)[#smallcaps[Rate]],
      ),
      [North], [200], [40], [0.200],
      [South], [200], [30], [0.150],
      text(weight: "bold")[Combined], text(weight: "bold")[400], text(weight: "bold")[70], text(weight: "bold")[0.175],
    ),
  )

  North has 10 more wins out of the same 200 visits. That is 5 extra wins per 100 tries. The combined row sums the counts: 70/400 = 0.175, which sits between the two rates.

  #rulecall[Write both counts before you write either percentage. If you cannot name both denominators, you do not have a comparison yet.]

  The same gap can mean a different thing when the floors differ. Give South 400 visits and 60 wins. The rate is still 0.15, and the gap in rates is still 0.05. The win counts are now 40 and 60, and the shops no longer share a floor. The comparison is the two rates, and only because both denominators, 200 and 400, are written down.

  #sec[03][How wide the noise is]

  A gap of 0.05 can be luck. The noise on a gap is wider than the noise on one rate, because both counts move. Add the two variances, then take the square root. That width is the *standard error*.

  #align(center)[
    #box(stroke: 0.7pt + ink, inset: (x: 8pt, y: 5pt))[
      $ "se"^2 = p_A (1 - p_A) / n_A + p_B (1 - p_B) / n_B $
    ]
  ]

  North contributes 0.20 × 0.80 / 200 = 0.00080. South contributes 0.15 × 0.85 / 200 = 0.00064. The sum is 0.00144, and its square root is about 0.038. Twice that is about 0.076. The gap of 0.05 sits inside the band.

  // Band runs 0 to 0.076 on a 0 to 0.12 line. The gap, 0.05, is 0.05/0.12 of the way across.
  #align(center)[
    #box(width: 100%, height: 22pt)[
      #place(top + left, dx: 41.7% - 3.5pt, polygon(fill: red, (3.5pt, 7pt), (0pt, 0pt), (7pt, 0pt)))
      #place(top + left, dy: 8pt, rect(width: 63.3%, height: 10pt, fill: hatch, stroke: 0.6pt + ink))
      #place(top + left, dy: 13pt, line(length: 100%, stroke: 0.7pt + ink))
    ]
    #text(size: 9pt, style: "italic")[Hatched band: two standard errors, 0.076. The red mark is the gap, 0.05.]
  ]

  #rulecall[Trust a gap that clears two standard errors. When the gap falls short, collect more tries and keep both rates on the page.]

  A gap that would clear this band is larger. At two standard errors of 0.076, North needs a rate near 0.23 against South's 0.15: about 46 wins in 200 visits. That is 16 more wins than South's 30, from the same 200 visits. These shops, at 40 and 30, are short of that.

  Check the square. 0.038 × 0.038 = 0.001444, next to the sum 0.00144. The rounding sits in the last digit. If your recomputation lands there, the band is the right width.

  Read the figure as a test. The hatched band is the noise. The red mark is the gap. A mark inside the band is a lead. A mark past the right end of the band is a result you can carry forward.

  #sec[04][How many tries you need]

  The tries you need grow fast as the gap shrinks. For rates near one in five, a planning line that clears about two standard errors is below. The 1.2 is a round stand-in. Recompute it when a rate sits near zero or near one.

  #align(center)[$ n = (1.2 / "gap")^2 $]

  A gap of 0.10 needs 144 tries a side. A gap of 0.05 needs 576. A gap of 0.02 needs 3,600. The shops above have 200, short of 576, which matches the standard-error check.

  // Widths are n / 3600 of one maximum, so 144 : 576 : 3600 stays 1 : 4 : 25.
  #align(center)[
    #stack(
      dir: ttb,
      spacing: 5pt,
      ..((("0.10", 144, "144", false), ("0.05", 576, "576", false), ("0.02", 3600, "3,600", true))).map(row => {
        let (gap, n, label, hatched) = row
        let w = 148pt * n / 3600
        grid(
          columns: (26pt, w, auto),
          column-gutter: 6pt,
          align: horizon,
          align(right, text(size: 9pt)[#gap]),
          rect(
            width: 100%,
            height: 9pt,
            stroke: 0.6pt + ink,
            fill: if hatched { hatch } else { none },
          ),
          text(
            size: 9pt,
            fill: if hatched { red } else { ink },
            style: if hatched { "italic" } else { "normal" },
          )[#label],
        )
      }),
    )
  ]
  #align(center)[#text(size: 9pt, style: "italic")[Illustrative example. Computed from $n = (1.2 / "gap")^2$.]]

  The bars are that planning line, drawn to scale. A gap of 0.10 is a short job, 144 tries. A gap of 0.02 is a different project, 3,600 tries. The hatched bar is there so the small gap is the one you see. Most of the work hides in the small gaps.

  576 tries a side is 1,152 visits for a gap of 0.05. The two shops have 400 visits between them, about a third of the planning line. Keep the 0.05 gap on the page, and count again before you treat it as settled.

  Write the two counts, the gap, and the standard error on one line, with the date. A month later the line says which gaps survived new tries.

  #rulecall[Size the sample from the gap you care about. A gap of 0.05 at these rates wants about 576 tries a side.]
]
