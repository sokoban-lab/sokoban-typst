// Default color palette for Sokoban diagrams.
#let palette = (
  floor: rgb("faf8f2"),
  wall: rgb("555b63"),
  grid: rgb("c8c8c8"),
  box: rgb("d5a66a"),
  goal: rgb("ba4545"),
  player: rgb("3678a5"),
  player-arrow: rgb("b0342c"),
  even: rgb("e6edf5"),
  odd: rgb("faf8f2"),
  accent: rgb("2f62d8"),
  arrow: rgb("c0392b"),
  label: black,
)

#let resolve-color(c, fallback) = if c == auto { fallback } else { c }

#let resolve-fill(fill, color) = {
  if fill == auto { color.transparentize(75%) } else { fill }
}

#let resolve-stroke(stroke, color, thickness: 1.6pt) = {
  let base = (paint: color, thickness: thickness, cap: "square", join: "miter")
  if stroke == none { none } else if stroke == auto { base } else if type(stroke) == dictionary {
    base + stroke
  } else if type(stroke) == color { base + (paint: stroke) } else if type(stroke) == length {
    base + (thickness: stroke)
  } else { stroke }
}
