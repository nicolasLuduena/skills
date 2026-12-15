---
name: academic-paper-style
description: "Two-column academic-paper visual style for HTML visual artifacts, explainers, tutorials, guides, reports, and interactive lessons. Use whenever generating a standalone visual artifact or HTML page unless another layout is requested."
---

# Academic paper style

The default visual style for an HTML visual artifact, explainer, tutorial, guide, or report. Set it as a flowing journal offprint: two columns on wide screens, cream paper, EB Garamond, one red accent, rules instead of boxes.

[`templates/paper.html`](templates/paper.html) is the component and CSS reference. Lessons and reference pages from `teach` use this style.

## Build the artifact

1. Start from [`templates/paper.html`](templates/paper.html). Keep the design tokens (`--paper`, `--ink`, `--red`, `--desk`) and classes (`.page`, `.title`, `.accent`, `.cols`, `.wide`, `.lede`, `h2 .num`, `.rule`, booktabs `table`, `.formula`, `.pair`, `figure`, `.foot`). Drop components the content does not need.
2. Put prose and column-width figures in `.cols` (two equal columns with a hairline gutter rule on wide viewports, collapsing to one column below 720px). Put wide diagrams, large tables, or interactive widgets in `.wide` so they span the full sheet.
3. Keep a standalone artifact in one flowing HTML file. Load EB Garamond from Google Fonts, with Palatino and Georgia as fallbacks, and inline its SVGs and scripts. A `teach` lesson links shared pieces from `./assets/` (the stylesheet, a quiz, a simulator) instead of pasting them into every lesson. Height flows naturally; the `@media print` block handles printing if needed.
4. Done when the page renders cleanly as one centered, flowing sheet in the offprint palette and type, responsive on narrow panes, with every component matching the rules below.

A chat reply, an issue, a dashboard, or a page that already names its own layout stays in that format.

## Page

- Paper `#f7f5f0`, ink `#1c1915`, accent `#a32727`, desk `#d8d3ca`. The accent marks one title word, section numerals, the rule label, and one highlight mark per figure.
- EB Garamond (loaded via Google Fonts), then Palatino, then Georgia. Body 12pt on screen (11pt in print), line-height 1.5, justified and hyphenated inside `.col`. Lining figures in prose; tabular lining figures in tables and SVGs.
- One centered sheet (`max-width: 900px`, auto height). Two equal columns in `.cols` with a hairline gutter rule; `.wide` spans full width.

## Title and opening

- Hairline rule, centered title, hairline rule. The title is large roman; one key word takes its own line in red italic (`.accent`).
- The opening paragraph (`.lede`) starts with a drop cap three lines tall.

## Components

- **Section**: red italic numeral (`01`) and small-caps title on one line. Bold a term on the line that defines it.
- **Rule callout** (`.rule`): hairline, `Rule` in red letter-spaced small caps, the instruction in centered bold italic, hairline. Put the concrete threshold or number inside the instruction.
- **Table**: booktabs (top rule above header, hairline under header, bottom rule under the table, horizontal rules only). Small-caps headers, right-aligned numbers, bold `tfoot` or `.total` row when the column sums. Italic caption below; write "Illustrative example" for synthetic numbers or name the source when measured.
- **Formula** (`.formula`): centered italic; the next sentence plugs in small numbers the reader can check. Put a key equation in `.formula.box`.
- **Figure**: crisp ink strokes on paper (a baseline and a few ticks), at most one red mark (triangle, dot, or short italic label), diagonal black hatch (`#hatch`) for a highlighted series. Italic caption matching tables.
- **Footer** (`.foot`): right-aligned author or date line at the bottom of the sheet.

## Voice

Plain words and short sentences. State a claim, then a concrete example or number the reader can check. Define a term before using it in a rule.
