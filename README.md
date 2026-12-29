# sokoban

[![CI](https://img.shields.io/github/actions/workflow/status/sokoban-lab/sokoban-typst/ci.yml?label=CI)](https://github.com/sokoban-lab/sokoban-typst/actions/workflows/ci.yml)

A Typst package for vector diagrams of Sokoban.

## Features

- **Boards**
  - **XSB input**: Accepts strings, `raw` content, and code blocks, with `first-map` extraction from commented text.
  - **Irregular maps**: Detects transparent exterior cells automatically and pads short rows.
  - **Board styling**: Supports checkerboard shading, coordinate labels, and circular or directional player tokens.
- **Annotations**
  - **Regions**: Fills and outlines arbitrary cell sets built from masks, rectangles, or coordinates, including holes, disconnected components, and continuous dashed boundaries.
  - **Half-cells and marks**: Draws 2×2 half-cells, centered square or circular markers, and inline text marks.
  - **Labels and arrows**: Attaches arbitrary Typst content to regions and arrows with configurable positions, sizes, dash styles, and arrowheads.
- **Sequences**: Arranges maps as state rows with arrows and optional transition labels.
- **Typst-native**: No dependencies; options compose through `.with()` and native `grid` layouts.

## Example

````typst
#import "lib.typ": board, half-cell, arrow, cell-label

// Maps can be passed directly as XSB code blocks or parsed map dicts.
#let level = ```
#######
#--$--#
#-----#
#--@--#
#######
```

// Setting `facing` automatically switches the player token to an arrow.
#board(
  level,
  cell: 20pt,
  checker: true,
  coordinates: true,
  facing: top,
  annotations: (
    half-cell((1, 1), color: rgb("2f62d8"), label: [E]),
    half-cell((4, 2), color: rgb("e07a00"), label: [O], label-pos: top + right, stroke: (dash: "dashed")),
    arrow((1, 3), (2, 3), color: rgb("e02020")),
    cell-label((3, 2), [A]),
  ),
)
````

See [`manual.typ`](manual.typ) for the full usage guide, API reference, and rendered examples (`typst compile manual.typ`).

## License

Licensed under either of

- [Apache License, Version 2.0](LICENSE-APACHE)
- [MIT license](LICENSE-MIT)

at your option.
