// Public API entrypoint for the sokoban Typst package.
// Coordinates are zero-based (column, row), including walls.

#import "src/theme.typ": palette as _palette
#import "src/parse.typ": first-map as _first-map, parse as _parse
#import "src/geometry.typ": cells as _cells, rect-cells as _rect-cells
#import "src/annotations.typ": (
  area as _area,
  arrow as _arrow,
  cell-label as _cell-label,
  cell-marks as _cell-marks,
  half-cell as _half-cell,
)
#import "src/board.typ": board as _board
#import "src/sequence.typ": sequence as _sequence

#let palette = _palette
#let first-map = _first-map
#let parse = _parse
#let cells = _cells
#let rect-cells = _rect-cells
#let area = _area
#let half-cell = _half-cell
#let cell-marks = _cell-marks
#let arrow = _arrow
#let cell-label = _cell-label
#let board = _board
#let sequence = _sequence
