#import "geometry.typ": is-position, normalize-cells, rect-cells

#let _normalize-label-pos(pos) = {
  if pos in (top + left, "top-left") { top + left } else if pos in (center, center + horizon, "center") {
    center
  } else if pos in (top + right, "top-right") { top + right } else if pos in (bottom + left, "bottom-left") {
    bottom + left
  } else if pos in (bottom + right, "bottom-right") { bottom + right } else {
    panic("Unknown label position: " + repr(pos))
  }
}

#let _check-label-size(label-size) = {
  assert(
    label-size == auto or type(label-size) == length,
    message: "label-size must be auto or a length",
  )
}

#let arrow(
  from,
  to,
  color: auto,
  stroke: auto,
  dash: none,
  label: none,
  label-size: auto,
  thickness: 1.2pt,
  head-size: auto,
) = {
  assert(is-position(from), message: "arrow from must be an (x, y) integer pair")
  assert(is-position(to), message: "arrow to must be an (x, y) integer pair")
  assert(stroke != none, message: "arrow stroke cannot be none")
  assert(type(thickness) == length, message: "arrow thickness must be a length")
  assert(
    head-size == auto or type(head-size) == length,
    message: "arrow head-size must be auto or a length",
  )
  _check-label-size(label-size)
  (
    kind: "arrow",
    from: from,
    to: to,
    color: color,
    stroke: stroke,
    dash: dash,
    label: label,
    label-size: label-size,
    thickness: thickness,
    head-size: head-size,
  )
}

#let cell-label(at, label, color: auto, size: auto, weight: "bold") = {
  assert(is-position(at), message: "cell-label at must be an (x, y) integer pair")
  assert(
    size == auto or type(size) == length,
    message: "cell-label size must be auto or a length",
  )
  (
    kind: "cell-label",
    at: at,
    label: label,
    color: color,
    size: size,
    weight: weight,
  )
}

// Arbitrary set of cells: optional tint, union boundary outline and label.
// `fill` is painted on the background layer (behind grid lines and pieces);
// the boundary and label are painted on top of the board.
#let area(
  positions,
  color: auto,
  fill: auto,
  stroke: auto,
  label: none,
  label-pos: top + left,
  label-size: auto,
) = {
  let normalized-pos = _normalize-label-pos(label-pos)
  _check-label-size(label-size)
  (
    kind: "area",
    positions: normalize-cells(positions),
    color: color,
    fill: fill,
    stroke: stroke,
    label: label,
    label-pos: normalized-pos,
    label-size: label-size,
  )
}

// A 2x2 half-cell block, equivalent to `area(rect-cells(at, (2, 2)), ..)`.
#let half-cell(
  at,
  color: auto,
  fill: auto,
  stroke: auto,
  label: none,
  label-pos: top + left,
  label-size: auto,
) = area(
  rect-cells(at, (2, 2)),
  color: color,
  fill: fill,
  stroke: stroke,
  label: label,
  label-pos: label-pos,
  label-size: label-size,
)

// Small centered marks (squares by default) on the given cells, drawn on top.
#let cell-marks(positions, color: auto, size: 30%, shape: "square") = {
  assert(
    (type(size) == ratio and size > 0%)
      or (type(size) == length and size > 0pt)
      or (type(size) in (int, float) and size > 0),
    message: "cell-marks size must be a positive ratio, length, or number",
  )
  assert(
    shape in ("square", "circle"),
    message: "Unknown cell mark shape: " + str(shape),
  )
  (
    kind: "cell-marks",
    positions: normalize-cells(positions),
    color: color,
    size: size,
    shape: shape,
  )
}
