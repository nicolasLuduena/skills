---
name: academic-paper-style
description: "Classic two-column academic paper layout for tutorials, explainers, informational reports, and print-ready HTML, PDF, or doc artifacts."
---

# Academic paper style

The default page for a tutorial, an explainer, an informational report, or a printable HTML page, PDF, or doc. Set it as a journal offprint: two columns, a serif, one red, rules instead of boxes.

`templates/paper.html` is the specimen. Copy it together with `templates/fonts/`. `templates/paper.typ` is the same page for Typst. Lessons and reference pages from `teach` use this page.

## Make the page

1. Copy the specimen and the `fonts/` folder beside it. A single file, such as a `teach` lesson, embeds `fonts/EBGaramond.woff2` and `fonts/EBGaramond-Italic.woff2` as data URIs instead of a sibling folder. Keep these classes: `.page`, `.title`, `.accent`, `.lede`, `h2 .num`, `.rule`, the booktabs `table`, `.formula`, `figure`, `.running`, `.foot`.
2. Replace the words. One word of the title goes in `.accent`. The author's name goes in `.running` and `.foot`.
3. Fill each column by hand. A `.page` is one US Letter sheet. Start a new `.page`, with `.running`, when a column would pass the foot of the sheet.
4. Print to PDF with background graphics on. The specimen sets `@page` to US Letter with zero margin, and each `.page` is `8.5in` by `11in`, so the margin lives inside the sheet. Done when each `.page` is one sheet, the type is EB Garamond or Palatino or Georgia, and every class from step 1 is still in the file.

A chat reply, an issue, a dashboard, or a document that already names its own layout stays in that format.

## Page

- Paper `#f7f5f0`, ink `#1c1915`, accent `#a32727`. The accent marks the title word, the section numerals, the rule label, and one mark on a figure.
- EB Garamond, then Palatino, then Georgia. The files in `templates/fonts/` are EB Garamond (the family Google Fonts serves), SIL Open Font License, see `fonts/OFL.txt`. Body 11pt, line-height 1.45, justified, hyphenated. Lining figures in prose. Tabular lining figures in tables.
- Two equal columns. A hairline vertical rule in the gutter.
- Page 1 carries the title block and `.foot`. Later pages carry `.running`: the title in letter-spaced small caps on the left, the author on the right.

## Title and opening

- A hairline, the title centered, a hairline. The title is large roman. One key word is its own line, in red italic.
- The first paragraph opens with a drop cap three lines tall.

## Sections, rules, tables, formulas, figures

- A section is a red italic numeral (`01`) and the title in small caps, on one line. Bold a term on the line that defines it.
- A rule callout is a hairline, the word Rule in red letter-spaced small caps, the instruction in centered bold italic, and a hairline. Put the number the reader should use inside the instruction.
- A table is booktabs. A rule above the header, a hairline under the header, a rule under the last row. Horizontal rules only. Headers in small caps. Numbers right-aligned. The last row is bold when the column sums. An italic caption sits under the table. Write "Illustrative example" when the numbers are drawn to show the method. Name the source when they were measured.
- A formula is centered and italic. The next sentence plugs in small integers the reader can recompute. A key equation sits in a thin black box.
- A figure is black strokes on the paper: a baseline and a few ticks. One red mark (a triangle, a dot, or a short italic label). A highlighted series uses diagonal black hatch. The caption matches the table captions.

## Voice

Plain words and short sentences. State a claim, then a count the reader can recompute. Define a word in the paragraph, then use it in the rule. One worked example carries a section. Add a second example when it changes the conclusion.
