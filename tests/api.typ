#import "../lib.typ": (
  palette, first-map, parse, cells, rect-cells, area, half-cell, cell-marks, arrow, cell-label,
  board, sequence,
)
#import "../src/geometry.typ": normalize-cells, boundary-loops

#set page(width: 120mm, height: auto, margin: 8mm)

// cells: multiline masks, dots/spaces as holes, origin offset and ragged rows.
#assert.eq(cells("##.\n.##"), ((0, 0), (1, 0), (1, 1), (2, 1)))
#assert.eq(cells("##\n.#", origin: (2, 3)), ((2, 3), (3, 3), (3, 4)))
#assert.eq(cells(("x.", ".x")), ((0, 0), (1, 1)))
#assert.eq(cells("\n\n##\n\n"), ((0, 0), (1, 0)))
#assert.eq(cells("x\n\nx"), ((0, 0), (0, 2)))

// Mask parsing shares newline/blank-line handling with XSB; spaces stay significant.
#assert.eq(cells("##\r\n.#\r\n"), ((0, 0), (1, 0), (1, 1)))
#assert.eq(cells("  \n##\n  "), ((0, 0), (1, 0)))
#assert.eq(cells(" #\n# "), ((1, 0), (0, 1)))
#assert.eq(cells(raw("##.\n.##", block: true)), cells("##.\n.##"))
#assert.eq(cells(raw("##.\r\n.##")), cells("##.\n.##"))

// palette contains all expected keys.
#assert.eq(
  palette.keys().sorted(),
  ("accent", "arrow", "box", "even", "floor", "goal", "grid", "label", "odd", "player", "player-arrow", "wall"),
)

// rect-cells: row-major order and empty dimensions.
#assert.eq(rect-cells((1, 2), (2, 2)), ((1, 2), (2, 2), (1, 3), (2, 3)))
#assert.eq(rect-cells((1, 1), (0, 2)), ())
#assert.eq(rect-cells((1, 1), (2, 0)), ())

// parse: auto outside detection is the default; none keeps only explicit `~`.
#let irregular = "
  ####
  #@.#
  ####
  "
#let detected = parse(irregular)
#assert.eq(detected.width, 6)
#assert.eq(detected.height, 3)
#assert.eq(detected.cells.at(0).at(0), "~")
#assert.eq(detected.cells.at(1).at(1), "~")
#assert.eq(detected.cells.at(0).at(2), "#")
#assert.eq(detected.cells.at(1).at(3), "@")
#assert.eq(detected.cells.at(1).at(4), ".")
#let kept = parse(irregular, outside: none)
#assert.eq(kept.cells.at(0).at(0), " ")
#assert.eq(kept.cells.at(1).at(1), " ")

// Short XSB rows are transparent on the right; auto outside also floods open interiors.
#let short = "####\n#@\n####"
#assert.eq(parse(short, outside: none).cells.at(1), ("#", "@", "~", "~"))
#assert.eq(parse(short).cells.at(1), ("#", "~", "~", "~"))

// CRLF, raw input, explicit interior `~`, and blank edge rows.
#assert.eq(parse("####\r\n#@.#\r\n####\r\n"), parse("####\n#@.#\n####"))
#assert.eq(parse(raw("####\n#@.#\n####", block: true)), parse("####\n#@.#\n####"))
#assert.eq(parse("\n  \n  ####\n  #~@#\n  ####\n").cells.at(1).at(1), "~")

// first-map: extract the first map block from comments, trailing metadata and traces.
#let traced = "
// leading comment
######
#@ $ #
#  . #
######

trace: LlUrR
"
#assert.eq(first-map(traced), "######\n#@ $ #\n#  . #\n######")
#assert.eq(first-map(raw(traced, block: true)), first-map(traced))
#let multiple = "#####\n#@$.#\n#####\n\n#####\n#.$@#\n#####\ntrace: x"
#assert.eq(first-map(multiple), "#####\n#@$.#\n#####")
#assert.eq(first-map("#####\n#@$.#\n#####\n; trailing note"), "#####\n#@$.#\n#####")
#assert.eq(parse(first-map(traced)), parse("######\n#@ $ #\n#  . #\n######"))

// Duplicate coordinates are removed in normal order.
#assert.eq(normalize-cells(((1, 1), (2, 1), (1, 1))), ((1, 1), (2, 1)))
#assert.eq(normalize-cells((3, 4)), ((3, 4),))
#assert.eq(area(((1, 1), (1, 1), (2, 1))).positions, ((1, 1), (2, 1)))
#assert.eq(cell-marks(((1, 1), (1, 1))).positions, ((1, 1),))
#assert.eq(area(()).positions, ())
#assert.eq(cell-marks(()).positions, ())

// Boundary loops: empty, rectangles, L-shape, holes, diagonals, disconnected.
#assert.eq(boundary-loops(()), ())
#assert.eq(boundary-loops(((0, 0),)), (((0, 0), (1, 0), (1, 1), (0, 1)),))
#assert.eq(
  boundary-loops(((0, 0), (1, 0))),
  (((0, 0), (2, 0), (2, 1), (0, 1)),),
)
#assert.eq(
  boundary-loops(rect-cells((0, 0), (2, 2))),
  (((0, 0), (2, 0), (2, 2), (0, 2)),),
)
#let l-shape = ((1, 0), (0, 1), (1, 1))
#let l-loops = boundary-loops(l-shape)
#assert.eq(l-loops.len(), 1)
#assert.eq(l-loops.at(0).len(), 6)
#let ring = rect-cells((0, 0), (3, 3)).filter(p => p != (1, 1))
#let ring-loops = boundary-loops(ring)
#assert.eq(ring-loops.len(), 2)
#assert.eq(ring-loops.map(loop => loop.len()), (4, 4))
#let diagonal-loops = boundary-loops(((0, 0), (1, 1)))
#assert.eq(diagonal-loops.len(), 2)
#assert.eq(diagonal-loops.map(loop => loop.len()), (4, 4))
#let disconnected-loops = boundary-loops(((0, 0), (3, 0)))
#assert.eq(disconnected-loops.len(), 2)
#assert.eq(disconnected-loops.map(loop => loop.len()), (4, 4))

// Annotation constructors and defaults.
#let a = area((1, 2), color: red)
#assert.eq(a.kind, "area")
#assert.eq(a.positions, ((1, 2),))
#assert.eq(a.color, red)
#assert.eq(a.fill, auto)
#assert.eq(a.stroke, auto)
#assert.eq(a.label-pos, top + left)
#assert.eq(a.label-size, auto)
#assert.eq(area((1, 2)).color, auto)
#let a-right = area((1, 2), label: [标签], label-pos: "top-right", label-size: 7pt)
#assert.eq(a-right.label-pos, top + right)
#assert.eq(a-right.label-size, 7pt)
#assert.eq(area((1, 2), label-pos: center + horizon).label-pos, center)
#assert.eq(area((1, 2), label-pos: bottom + left).label-pos, bottom + left)
#assert.eq(area((1, 2), label-pos: bottom + right).label-pos, bottom + right)
#let h = half-cell((1, 1))
#assert.eq(h.positions, ((1, 1), (2, 1), (1, 2), (2, 2)))
#assert.eq(h.color, auto)
#assert.eq(h.fill, auto)
#assert.eq(h.label-pos, top + left)
#assert.eq(h.label-size, auto)
#let h-center = half-cell((1, 1), label: [半位], label-pos: center, label-size: 6pt)
#assert.eq(h-center.label-pos, center)
#assert.eq(h-center.label-size, 6pt)
#let default-marks = cell-marks(((1, 2), (3, 4)))
#assert.eq(default-marks.kind, "cell-marks")
#assert.eq(default-marks.color, auto)
#assert.eq(default-marks.size, 30%)
#assert.eq(default-marks.shape, "square")
#assert.eq(cell-marks(((1, 2), (3, 4)), shape: "circle", size: 5pt).shape, "circle")
#let plain-arrow = arrow((0, 0), (1, 0))
#assert.eq(plain-arrow.kind, "arrow")
#assert.eq(plain-arrow.color, auto)
#assert.eq(plain-arrow.stroke, auto)
#assert.eq(plain-arrow.dash, none)
#assert.eq(plain-arrow.label, none)
#assert.eq(plain-arrow.label-size, auto)
#assert.eq(plain-arrow.thickness, 1.2pt)
#assert.eq(plain-arrow.head-size, auto)
#let styled-arrow = arrow(
  (0, 0),
  (1, 0),
  stroke: (dash: "dashed", cap: "round"),
  dash: "dashed",
  label: [推],
  label-size: 7pt,
  thickness: 1.6pt,
  head-size: 8pt,
)
#assert.eq(styled-arrow.stroke, (dash: "dashed", cap: "round"))
#assert.eq(styled-arrow.dash, "dashed")
#assert.eq(styled-arrow.label, [推])
#assert.eq(styled-arrow.label-size, 7pt)
#assert.eq(styled-arrow.thickness, 1.6pt)
#assert.eq(styled-arrow.head-size, 8pt)
#let lbl = cell-label((0, 0), [A])
#assert.eq(lbl.kind, "cell-label")
#assert.eq(lbl.color, auto)
#assert.eq(lbl.size, auto)
#assert.eq(lbl.weight, "bold")
#assert.eq(cell-label((0, 0), [B], size: 8pt, weight: "regular").size, 8pt)

// Rendering paths: duplicate cells, fill/stroke variants, raw input and sequence.
#let map = "#####\n#@$.#\n#####"
#let duplicate = area(((1, 1), (1, 1), (2, 1), (2, 1)), label: [D])
#assert.eq(duplicate.positions, ((1, 1), (2, 1)))
#let _ = board(map, annotations: (
  duplicate,
  area(cells("##\n##", origin: (1, 1)), stroke: (dash: "dashed")),
  area((1, 1), fill: none, stroke: none),
  area((2, 1), fill: rgb("eeeeee"), stroke: 2pt + blue),
  area((3, 1), stroke: green),
  area((3, 1), stroke: 3pt),
  half-cell((1, 1), label: [H], label-pos: bottom + left, label-size: 7pt),
  area(((1, 1), (2, 1)), label: [强], label-pos: top + right, label-size: 6pt),
  area(((2, 1), (3, 1)), label: [中], label-pos: center, label-size: 7pt),
  area(((1, 1), (3, 2)), label: [角], label-pos: bottom + right, label-size: 6pt),
  cell-marks(((2, 1), (2, 1)), shape: "square", size: 30%),
  cell-marks((2, 1), shape: "circle", size: 5pt),
  cell-marks((3, 1), shape: "circle", size: 0.25),
  arrow((1, 1), (2, 1)),
  arrow((1, 1), (2, 1), dash: "dashed", label: $x^2$, thickness: 1.6pt, head-size: 8pt),
  arrow((1, 1), (2, 1), stroke: (dash: "dashed", cap: "round"), label: [R], label-size: 7pt),
  arrow((1, 1), (2, 1), stroke: 2pt + blue, label: [S]),
  arrow((2, 1), (2, 2), label: [下推], thickness: 0.8pt),
  cell-label((3, 1), [M]),
  cell-label((2, 1), [N], color: auto, size: 8pt, weight: "regular"),
))
#let standalone = board(map, annotations: half-cell((1, 1)))
#assert(type(standalone) == content)
#let empty-overlays = board(map, annotations: (area(()), cell-marks(())))
#assert(type(empty-overlays) == content)
#let raw-board = raw("#####\n#@$.#\n#####", block: true)
#assert(type(board(raw-board)) == content)

// Board accepts parsed maps directly (including mutated cells).
#let parsed-map = parse(map)
#assert.eq(type(parsed-map), dictionary)
#assert(type(board(parsed-map)) == content)
#let mutated = parsed-map
#mutated.cells.at(1).at(1) = " "
#mutated.cells.at(1).at(2) = "@"
#assert(type(board(mutated, facing: right)) == content)

// Implicit arrow style when facing is set, and player-style: "arrow" without facing.
#assert(type(board(map, facing: top)) == content)
#assert(type(board(map, facing: right)) == content)
#assert(type(board(map, facing: bottom)) == content)
#assert(type(board(map, facing: left)) == content)
#assert(type(board(map, player-style: "arrow")) == content)

#let reused = board.with(cell: 10pt, facing: "left")
#assert(type(reused(map, annotations: area((1, 1)))) == content)

// Palette overrides flow into color: auto annotations and player-arrow.
#assert(type(board(
  map,
  facing: right,
  colors: (
    player-arrow: rgb("2255aa"),
    accent: rgb("008844"),
    arrow: rgb("aa3300"),
    label: rgb("444444"),
  ),
  annotations: (
    area((1, 1), label: [A]),
    cell-marks((2, 1)),
    arrow((1, 1), (2, 1), label: [P]),
    cell-label((3, 1), [L]),
  ),
)) == content)

#let seq = sequence(
  map,
  raw(map, block: true),
  parsed-map,
  (map: map, annotations: half-cell((1, 1), label: [S]), facing: top),
  board(map, cell: 12pt, coordinates: true, annotations: half-cell((1, 1), label: [B])),
  separator: [⇒],
  cell: 9pt,
  facing: right,
)
#assert(type(seq) == content)

#let seq-labeled = sequence(
  map,
  (map: map, annotations: cell-label((3, 1), [G])),
  board(map, cell: 10pt),
  labels: ([推 R], $x^2$),
  separator: [⇒],
  cell: 9pt,
  facing: "right",
)
#assert(type(seq-labeled) == content)
#let seq-single-label = sequence(
  map,
  board(map, cell: 12pt),
  labels: (raw("push"),),
)
#assert(type(seq-single-label) == content)
#let seq-one = sequence(map, labels: ())
#assert(type(seq-one) == content)

// Board styling variants: checker, coordinates, custom colors, outside: none,
// all facing values (alignments and strings), player/box on goal (`+`, `*`),
// self-arrow, and L-shape top-left label.
#let goal-state-map = "#####\n#+*$#\n#####"
#for style in (auto, "dot", "arrow") {
  for dir in (top, right, bottom, left, "up", "top", "down", "bottom", "left", "right") {
    assert(type(board(
      goal-state-map,
      checker: true,
      coordinates: true,
      colors: (floor: rgb("ffffff"), wall: rgb("333333")),
      outside: none,
      player-style: style,
      facing: dir,
      annotations: (
        arrow((1, 1), (1, 1), label: [self]),
        area(((2, 0), (1, 1), (2, 1)), label: [L], label-pos: top + left),
      ),
    )) == content)
  }
}
