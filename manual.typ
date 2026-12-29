#import "lib.typ": area, arrow, board, cell-label, cell-marks, cells, first-map, half-cell, palette, parse, rect-cells, sequence

#set page(
  paper: "a4",
  margin: (x: 18mm, top: 18mm, bottom: 20mm),
  footer: context align(center, text(size: 8pt, fill: luma(130), counter(page).display())),
)
#set text(lang: "en", size: 10pt)
#set par(leading: 0.65em)
#set heading(numbering: "1.1")
#show heading: set block(above: 1.1em, below: 0.55em, sticky: true)
#show heading: set text(fill: rgb("234a7a"))
#show raw.where(block: true): it => block(
  width: 100%,
  fill: rgb("f4f6f8"),
  inset: (x: 9pt, y: 7pt),
  radius: 2pt,
  above: 6pt,
  below: 8pt,
  text(size: 8.1pt, it),
)
#show raw.where(block: false): set text(fill: rgb("a33226"))

#let red-ink = rgb("e02020")
#let blue-ink = rgb("2f62d8")
#let orange-ink = rgb("e07a00")

#let demo(body) = align(center, block(above: 2pt, below: 12pt, breakable: false, body))
#let side-by-side(code, body) = block(breakable: false, grid(
  columns: (1.3fr, 0.75fr),
  column-gutter: 10pt,
  align: (left + top, center + horizon),
  code, body,
))

#let a = ```
######
#@ $ #
#  . #
######
```
#let b = "
######
#  @$#
#  . #
######
"
#let checker-map = "
#######
#--$--#
#-----#
#--@--#
#######
"
#let facing-map = "
#####
# @.#
#   #
#####
"
#let traced = "
// leading comment
########
#---#--#
#-----.#
#####$-#
#####@-#
########

trace: UULL
"
#let gate-map = first-map(traced)
#let picorral-map = "
########
#.$.$.-#
#.--$@$#
#.-$---#
 ##----#
  ######
"
#let picorral-region = cells("
####
####
###.
", origin: (1, 1))
#let multiroom-map = "
########
#---$.-#
#--$@.-#
#--$$.-#
###-$.-#
  #-$.-#
  #$-.$#
  #--..#
  ######
"
#let red-room = cells("
####
###.
###.
", origin: (1, 1))
#let blue-room = cells("
##
##
##
#.
", origin: (3, 3))
#let style-map = "
########
#@--.--#
#--$---#
#------#
########
"
#let marks-map = "
#######
#@ $ .#
#----.#
#######
"
#let arrow-board = board.with(cell: 20pt, player-style: "arrow")
#let swatch(c) = box(
  width: 10pt,
  height: 10pt,
  fill: c,
  stroke: 0.4pt + luma(140),
  radius: 1.5pt,
  baseline: 15%,
)

#v(8pt)
#align(center)[
  #text(size: 2.2em, weight: "bold", fill: rgb("234a7a"))[sokoban]
  #v(2pt)
  #text(size: 1.1em, fill: luma(90))[Vector Sokoban diagrams in Typst]
]
#v(10pt)

This manual is the usage guide for `lib.typ`. It covers input syntax, boards, annotations, and sequences. Each example shows its source followed by the rendered result, and the complete working file is `manual.typ`.

#outline(title: [Contents], depth: 2, indent: 1em)

= Getting started

Import the public functions from `lib.typ`:

```typst
#import "lib.typ": (
  palette, first-map, parse, cells, rect-cells, area, half-cell,
  cell-marks, arrow, cell-label, board, sequence,
)
```

XSB maps are plain text. Pass them as strings, Typst `raw` content (including code blocks), or parsed map dictionaries returned by `parse`:

````typst
#let level = ```
######
#@ $ #
#  . #
######
```

#board(level, cell: 22pt, coordinates: true, facing: right)
````

#demo(board(a, cell: 22pt, coordinates: true, facing: right))

#pagebreak(weak: true)

= Input and parsing

Maps use the standard XSB characters:

#block(breakable: false)[
  #table(
    columns: (auto, 1fr, auto, 1fr),
    inset: (x: 7pt, y: 4pt),
    align: (left + horizon, left + horizon, left + horizon, left + horizon),
    raw("#"), [wall], raw("$"), [box],
    raw("."), [goal], raw("@"), [player],
    raw("*"), [box on goal], raw("+"), [player on goal],
    [space, #raw("-"), #raw("_")], [floor], raw("~"), [transparent exterior],
  )
]

Parsing rules:

- `LF`, `CRLF`, and lone `CR` newlines are normalized. Leading and trailing blank lines are ignored, while internal blank lines and spaces are preserved. Start multiline maps in column 0.
- Rows may have different lengths. Short rows are padded on the right with transparent `~` cells.
- `outside: auto` (the default) treats any non-wall cell reachable from the border as transparent exterior, so levels should be enclosed by walls. `outside: none` disables this and keeps only explicit `~` cells and padding as exterior.
- Invalid XSB characters report the character, its `(x, y)` position, and the 1-based line number. Empty maps and masks are errors. If input contains comments, `trace:`, or metadata, pass only the map block or extract it with `first-map`.
- `parse(xsb, outside: auto)` returns the normalized `(width, height, cells)` dictionary without drawing anything. You can modify it and pass it directly back to `board` or `sequence`.

== Extracting a map from annotated text

`first-map(source)` accepts a string or `raw` content and returns the first contiguous XSB map block as a string. It skips leading comments and stops at a blank line, a comment line, a `trace:` line, or metadata.

#block(breakable: false)[
  ```typst
  #let source = "
  // leading comment
  ########
  #---#--#
  #-----.#
  #####$-#
  #####@-#
  ########

  trace: UULL
  "

  #let map = first-map(source)

  #board(
    map, cell: 22pt, facing: top,
    annotations: area(((3, 2), (4, 2), (5, 2)), color: rgb("2f62d8")),
  )
  ```

  #demo(board(
    gate-map,
    cell: 22pt,
    facing: top,
    annotations: area(((3, 2), (4, 2), (5, 2)), color: blue-ink),
  ))
]

== Exterior detection and modifying parsed maps

`outside: auto` (the default) flood-fills non-wall cells from the border and turns them into transparent `~` cells; `outside: none` keeps them as floor:

#block(breakable: false)[
  ```typst
  #let irregular = "
    ####
    #@.#
    ####
  "
  #grid(
    columns: 2, column-gutter: 12mm,
    board(irregular, cell: 18pt),
    board(irregular, cell: 18pt, outside: none),
  )
  ```

  #let irregular-demo = "
  ####
  #@.#
  ####
"
  #demo(grid(
    columns: 2,
    column-gutter: 12mm,
    align(center)[#board(irregular-demo, cell: 18pt)#v(2pt)#text(size: 8pt, fill: luma(100))[`outside: auto`]],
    align(center)[#board(irregular-demo, cell: 18pt, outside: none)#v(2pt)#text(size: 8pt, fill: luma(100))[`outside: none`]],
  ))
]

You can also edit the dictionary returned by `parse` and pass it straight back to `board`:

#block(breakable: false)[
  ```typst
  #{
    let state = parse(level)
    state.cells.at(1).at(1) = " "
    state.cells.at(1).at(2) = "@"
    board(state, cell: 20pt, facing: right)
  }
  ```

  #{
    let edited = parse(a)
    edited.cells.at(1).at(1) = " "
    edited.cells.at(1).at(2) = "@"
    demo(board(edited, cell: 20pt, facing: right))
  }
]

#pagebreak(weak: true)

= Board

== Options

#block(breakable: false)[
  #table(
    columns: (auto, auto, 1fr),
    inset: (x: 7pt, y: 4pt),
    align: (left + horizon, left + horizon, left + horizon),
    table.header([*Option*], [*Default*], [*Description*]),
    raw("xsb"), [required], [Map block as a string, `raw` content, or a parsed `(width, height, cells)` dictionary.],
    raw("cell"), raw("16pt"), [Cell size.],
    raw("checker"), raw("false"), [Alternate floor colors using `even` and `odd`.],
    raw("coordinates"), raw("false"), [Draw column and row indices, adding one cell of margin.],
    raw("annotations"), raw("()"), [A single annotation or an array of annotations.],
    raw("colors"),
    raw("(:)"),
    [Palette overrides for `floor`, `wall`, `grid`, `box`, `goal`, `player`, `player-arrow`, `even`, `odd`, `accent`, `arrow`, and `label`.],

    raw("player-style"),
    raw("auto"),
    [`auto` picks `"arrow"` when `facing` is given and `"dot"` otherwise; also accepts `"dot"` or `"arrow"`.],
    raw("facing"),
    raw("none"),
    [Player direction: `top`, `right`, `bottom`, `left`, or string aliases `"up"`, `"top"`, `"right"`, `"down"`, `"bottom"`, `"left"`.],

    raw("outside"),
    raw("auto"),
    [`auto` detects border-reachable non-wall cells as exterior; `none` disables detection.],
  )
]

== Reusing options

There is no global configuration. Reuse a set of board options with Typst's `.with()`. Setting `facing` automatically switches the player token to an arrow, so `player-style: "arrow"` is optional:

```typst
#let arrow-board = board.with(cell: 20pt, player-style: "arrow")
#arrow-board(a, facing: left)
```

The `facing` option in all four directions (using Typst alignments `top`, `right`, `bottom`, `left`):

#demo(grid(
  columns: (1fr, 1fr, 1fr, 1fr),
  column-gutter: 4pt,
  ..(top, right, bottom, left).zip(("top", "right", "bottom", "left")).map(((direction, name)) => align(center)[
    #board(facing-map, cell: 18pt, facing: direction)
    #v(2pt)
    #text(size: 8pt, fill: luma(100))[#name]
  ]),
))

== Colors and themes

The default palette is exported as `palette`. Override any subset through `colors`, and annotations left at `color: auto` automatically inherit the updated colors:

#block(breakable: false)[
  #table(
    columns: (auto, auto, auto, auto, auto, auto),
    inset: (x: 6pt, y: 4pt),
    align: (left + horizon, left + horizon, left + horizon, left + horizon, left + horizon, left + horizon),
    swatch(palette.floor), [`floor`],
    swatch(palette.wall), [`wall`],
    swatch(palette.grid), [`grid`],
    swatch(palette.box), [`box`],
    swatch(palette.goal), [`goal`],
    swatch(palette.player), [`player`],
    swatch(palette.player-arrow), [`player-arrow`],
    swatch(palette.even), [`even`],
    swatch(palette.odd), [`odd`],
    swatch(palette.accent), [`accent`],
    swatch(palette.arrow), [`arrow`],
    swatch(palette.label), [`label`],
  )
]

#block(breakable: false)[
  ```typst
  #board(
    level, cell: 20pt, facing: right,
    colors: (
      floor: rgb("f3f4f6"), wall: rgb("1f2937"),
      player-arrow: rgb("0f766e"), accent: rgb("0f766e"),
      arrow: rgb("be123c"), label: rgb("1f2937"),
    ),
    annotations: (
      area((3, 2)),
      arrow((1, 1), (2, 1)),
      cell-label((4, 2), [G]),
    ),
  )
  ```

  #demo(board(
    a,
    cell: 20pt,
    facing: right,
    colors: (
      floor: rgb("f3f4f6"),
      wall: rgb("1f2937"),
      player-arrow: rgb("0f766e"),
      accent: rgb("0f766e"),
      arrow: rgb("be123c"),
      label: rgb("1f2937"),
    ),
    annotations: (
      area((3, 2)),
      arrow((1, 1), (2, 1)),
      cell-label((4, 2), [G]),
    ),
  ))
]

= Annotations

Annotations are passed to `board` as one annotation or an array. Coordinates are zero-based `(column, row)` from the top-left. `positions` accepts one `(x, y)` pair or an array of pairs, and cell lists are deduplicated in first-seen order.

/ #raw(
    "cells(mask, origin: (0, 0))",
  ): Builds a cell list from a multiline mask. Any non-whitespace character except `.` selects a cell; spaces and `.` leave it empty. `mask` may be a string, `raw` content, or an array of strings. Leading spaces are significant, and `origin` is added to every coordinate.
/ #raw(
    "rect-cells(at, size)",
  ): Returns every cell in a rectangle starting at `at` with `size: (w, h)`, in row-major order. It is useful for rectangular `area` calls.
/ #raw(
    "area(positions, color: auto, fill: auto, stroke: auto, label: none, label-pos: top + left, label-size: auto)",
  ): Fills, outlines, and optionally labels a cell set. `color: auto` resolves to `palette.accent`. `fill: auto` uses the color at 75% transparency; `fill: none` disables the fill. `stroke: auto` draws a 1.6pt outline, and `stroke` also accepts `none`, a color, a length, or a Typst stroke dictionary such as `(dash: "dashed")`. `label-pos` accepts Typst alignments (`top + left`, `center`, `top + right`, `bottom + left`, `bottom + right`) or their string aliases (`"top-left"`, `"center"`, `"top-right"`, `"bottom-left"`, `"bottom-right"`). The default `label-size` is `0.55 × cell`; pass an explicit length for long labels on small boards. `top + left` anchors the label at the top-leftmost selected cell, while the other positions align to the region's bounding box with 2pt padding.
/ #raw(
    "half-cell(at, ..)",
  ): Shorthand for `area(rect-cells(at, (2, 2)), ..)` with the same options. It marks a 2×2 half-cell block.
/ #raw(
    "cell-marks(positions, color: auto, size: 30%, shape: \"square\")",
  ): Draws centered geometric marks on each cell. `color: auto` resolves to `palette.accent`. `size` accepts a ratio of `cell` (default `30%`), an explicit length, or a positive number multiplier. Use `shape: "circle"` for circular marks.
/ #raw(
    "arrow(from, to, color: auto, stroke: auto, dash: none, label: none, label-size: auto, thickness: 1.2pt, head-size: auto)",
  ): Draws an arrow from cell center `from` to cell center `to`. `color: auto` resolves to `palette.arrow`. `stroke` accepts `auto`, a color, a length, a stroke dictionary such as `(dash: "dashed", cap: "round")`, or a native Typst stroke. `dash` is a shorthand for dashed/dotted shafts; the default `head-size` is `0.28 × cell` and `label-size` defaults to `0.5 × cell`. Labels sit near the midpoint, above mostly horizontal arrows and to the right of mostly vertical arrows.
/ #raw(
    "cell-label(at, label, color: auto, size: auto, weight: \"bold\")",
  ): Draws text centered inside one cell. `label` can be any Typst content; `color: auto` resolves to `palette.label`, and `size` defaults to `0.65 × cell`.

`area` outlines are not drawn cell by cell. The library merges the boundary edges of the union into closed loops and removes collinear points. Holes become separate loops, disjoint components stay separate, and cells that only touch diagonally remain separate components. Dashes therefore run continuously around each boundary with mitered corners.

Drawing order is fixed:

+ Cell base colors.
+ Translucent `area` fills, below the grid and pieces, in declaration order.
+ Grid lines, pieces, and coordinates.
+ Area outlines and labels, `cell-marks`, `arrow`, and `cell-label`, above the board in declaration order.

The examples below use the shorthands `blue-ink = rgb("2f62d8")`, `orange-ink = rgb("e07a00")`, `red-ink = rgb("e02020")`, and `arrow-board = board.with(cell: 20pt, player-style: "arrow")`.

== Half-cells, checkerboards, and simple marks

#let checker-code = ```typst
#let checker-map = "
#######
#--$--#
#-----#
#--@--#
#######
"

#arrow-board(
  checker-map,
  checker: true, facing: top,
  annotations: (
    half-cell((1, 1), color: blue-ink, label: [E]),
    half-cell(
      (4, 2),
      color: orange-ink,
      label: [O],
      label-pos: top + right,
      label-size: 8pt,
      stroke: (dash: "dashed"),
    ),
    arrow((1, 3), (2, 3), color: red-ink),
    cell-label((3, 2), [A]),
  ),
)
```

#side-by-side(checker-code, arrow-board(
  checker-map,
  checker: true,
  facing: top,
  annotations: (
    half-cell((1, 1), color: blue-ink, label: [E]),
    half-cell((4, 2), color: orange-ink, label: [O], label-pos: top + right, label-size: 8pt, stroke: (dash: "dashed")),
    arrow((1, 3), (2, 3), color: red-ink),
    cell-label((3, 2), [A]),
  ),
))

== Regions and masks

Build arbitrary regions with `cells` masks and combine them with `rect-cells`, coordinate arrays, or the `+` operator:

#let picorral-code = ```typst
#let picorral-map = "
########
#.$.$.-#
#.--$@$#
#.-$---#
 ##----#
  ######
"

#let picorral-region = cells("
####
####
###.
", origin: (1, 1))

#arrow-board(
  picorral-map,
  facing: left,
  annotations: (
    area(picorral-region, color: blue-ink, stroke: none),
    area(((4, 1), (4, 2), (3, 3)), color: red-ink),
  ),
)
```

#side-by-side(picorral-code, arrow-board(
  picorral-map,
  facing: left,
  annotations: (
    area(picorral-region, color: blue-ink, stroke: none),
    area(((4, 1), (4, 2), (3, 3)), color: red-ink),
  ),
))

#block(breakable: false)[
  The multiroom example below uses the same map twice. On the left, two separate areas overlap at `(3, 3)`; on the right, the cell lists are added before creating one `area`, so the shared cell is deduplicated:

  ```typst
  #let multiroom-map = "
  ########
  #---$.-#
  #--$@.-#
  #--$$.-#
  ###-$.-#
    #-$.-#
    #$-.$#
    #--..#
    ######
  "
  #let red-room = cells("
  ####
  ###.
  ###.
  ", origin: (1, 1))
  #let blue-room = cells("
  ##
  ##
  ##
  #.
  ", origin: (3, 3))

  #grid(
    columns: 2,
    column-gutter: 8mm,
    arrow-board(multiroom-map, facing: left, annotations: (
      area(red-room, color: red-ink),
      area(blue-room, color: blue-ink),
    )),
    arrow-board(multiroom-map, facing: left, annotations: (
      area(red-room + blue-room, color: red-ink),
    )),
  )
  ```

  #demo(grid(
    columns: 2,
    column-gutter: 10mm,
    arrow-board(multiroom-map, facing: left, annotations: (
      area(red-room, color: red-ink),
      area(blue-room, color: blue-ink),
    )),
    arrow-board(multiroom-map, facing: left, annotations: (
      area(red-room + blue-room, color: red-ink),
    )),
  ))
]

== Labels and arrow styles

#let style-code = ```typst
#let style-map = "
########
#@--.--#
#--$---#
#------#
########
"

#arrow-board(
  style-map,
  annotations: (
    half-cell(
      (5, 1), color: orange-ink, label: [Long label],
      label-pos: center, label-size: 6pt,
    ),
    area(
      rect-cells((1, 2), (2, 1)),
      color: red-ink, label: [Blocked],
      label-pos: top + right, label-size: 7pt,
    ),
    area(
      rect-cells((1, 3), (2, 1)),
      color: blue-ink, label: [Pending],
      label-pos: bottom + left, label-size: 7pt,
    ),
    arrow(
      (1, 1), (5, 1), color: red-ink,
      stroke: (dash: "dashed", cap: "round"),
      label: [Push R], label-size: 7pt,
    ),
    arrow(
      (3, 2), (3, 1), color: blue-ink,
      label: [Push U], thickness: 1.6pt, head-size: 8pt,
    ),
  ),
)
```

#side-by-side(style-code, arrow-board(
  style-map,
  annotations: (
    half-cell((5, 1), color: orange-ink, label: [Long label], label-pos: center, label-size: 6pt),
    area(rect-cells((1, 2), (2, 1)), color: red-ink, label: [Blocked], label-pos: top + right, label-size: 7pt),
    area(rect-cells((1, 3), (2, 1)), color: blue-ink, label: [Pending], label-pos: bottom + left, label-size: 7pt),
    arrow((1, 1), (5, 1), color: red-ink, stroke: (dash: "dashed", cap: "round"), label: [Push R], label-size: 7pt),
    arrow((3, 2), (3, 1), color: blue-ink, label: [Push U], thickness: 1.6pt, head-size: 8pt),
  ),
))

== Cell marks

#let marks-code = ```typst
#let marks-map = "
#######
#@ $ .#
#----.#
#######
"

#board(
  marks-map,
  cell: 20pt,
  annotations: (
    cell-marks((2, 1), color: red-ink, size: 30%),
    cell-marks(((4, 1), (4, 2)), color: blue-ink, size: 22%, shape: "circle"),
  ),
)
```

#side-by-side(marks-code, board(
  marks-map,
  cell: 20pt,
  annotations: (
    cell-marks((2, 1), color: red-ink, size: 30%),
    cell-marks(((4, 1), (4, 2)), color: blue-ink, size: 22%, shape: "circle"),
  ),
))

#pagebreak(weak: true)

= Sequences

```typst
#sequence(
  ..maps, cell: 16pt, gap: 8pt, separator: [→], checker: false, coordinates: false,
  player-style: auto, facing: none, outside: auto, colors: (:), labels: none,
)
```

`sequence` lays out one or more XSB strings, `raw` blocks, parsed maps, step dictionaries, or `board(...)` results in a row with `separator` (default `→`) between neighboring items. `gap` is the spacing on both sides of each separator.

- `board(...)` items keep their own cell size, coordinates, colors, facing, and annotations. Strings, `raw` content, and parsed maps use the shared `sequence` options.
- Step dictionaries `(map: ..., annotations: ..., facing: ...)` inherit the shared `sequence` options and override only the keys you supply (merging `colors`).
- All items, including separators, are vertically centered by their full outer box. Coordinate margins are part of a board's box, so maps with `coordinates: true` are taller.
- `labels`, when given, must contain exactly `n - 1` items (one Typst content value per separator), centered above each separator.
- For any other alignment, compose `board(...)` calls with Typst's `grid`.

#block(breakable: false)[
  ````typst
  #let a = ```
  ######
  #@ $ #
  #  . #
  ######
  ```

  #let b = "
  ######
  #  @$#
  #  . #
  ######
  "

  #sequence(
    a,
    (
      map: b,
      coordinates: true,
      annotations: half-cell(
        (1, 1), color: orange-ink, label: [H], label-pos: bottom + left,
        label-size: 8pt, stroke: (dash: "dashed"),
      ),
    ),
    board(a, cell: 18pt, facing: right),
    labels: ([Push R], $x^2$),
    separator: [⇒],
    cell: 22pt, facing: right,
  )
  ````

  #demo(sequence(
    a,
    (
      map: b,
      coordinates: true,
      annotations: half-cell(
        (1, 1),
        color: orange-ink,
        label: [H],
        label-pos: bottom + left,
        label-size: 8pt,
        stroke: (dash: "dashed"),
      ),
    ),
    board(a, cell: 18pt, facing: right),
    labels: ([Push R], $x^2$),
    separator: [⇒],
    cell: 22pt,
    facing: right,
  ))
]

#pagebreak(weak: true)
