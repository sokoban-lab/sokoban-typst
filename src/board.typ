#import "theme.typ": palette, resolve-color, resolve-fill, resolve-stroke
#import "parse.typ": as-map
#import "geometry.typ": boundary-loops

#let _arrow-shape = (
  (-0.32, -0.11),
  (0.04, -0.11),
  (0.04, -0.30),
  (0.34, 0.0),
  (0.04, 0.30),
  (0.04, 0.11),
  (-0.32, 0.11),
)

#let _normalize-facing(facing) = {
  if facing in (top, "up", "top") { "up" } else if facing in (bottom, "down", "bottom") { "down" } else if (
    facing in (left, "left")
  ) {
    "left"
  } else if facing in (right, "right") { "right" } else {
    panic("Unknown facing direction: " + repr(facing))
  }
}

#let _player-arrow(cell, dir, fill) = {
  let raw = _arrow-shape.map(((x, y)) => {
    if dir == "right" { (x, y) } else if dir == "left" { (-x, -y) } else if dir == "down" { (-y, x) } else { (y, -x) }
  })
  let min-x = calc.min(..raw.map(p => p.at(0)))
  let min-y = calc.min(..raw.map(p => p.at(1)))
  let pts = raw.map(((x, y)) => ((x - min-x) * cell, (y - min-y) * cell))
  polygon(fill: fill, stroke: none, ..pts)
}

#let _place-measured(x, y, align-x, align-y, body) = context {
  let size = measure(body)
  place(top + left, dx: x - size.width * align-x, dy: y - size.height * align-y, body)
}

#let _piece-tile(c, cell, p, player-style, arrow-dir) = {
  box(width: cell, height: cell)[
    #if c in (".", "*", "+") {
      place(center + horizon, circle(radius: cell * 0.13, fill: p.goal, stroke: none))
    }
    #if c in ("$", "*") {
      place(center + horizon, rect(
        width: cell * 0.78,
        height: cell * 0.78,
        radius: cell * 0.06,
        fill: p.box,
        stroke: 0.7pt + p.wall,
      ))
      place(center + horizon, rotate(45deg, rect(width: cell * 0.42, height: 0.65pt, fill: p.wall, stroke: none)))
      place(center + horizon, rotate(-45deg, rect(width: cell * 0.42, height: 0.65pt, fill: p.wall, stroke: none)))
      if c == "*" { place(center + horizon, circle(radius: cell * 0.10, fill: p.goal, stroke: none)) }
    }
    #if c in ("@", "+") {
      if player-style == "arrow" {
        place(center + horizon, _player-arrow(cell, arrow-dir, p.player-arrow))
      } else {
        place(center + horizon, circle(radius: cell * 0.30, fill: p.player, stroke: 0.5pt + p.wall))
      }
      if c == "+" { place(center + horizon, circle(radius: cell * 0.10, fill: p.goal, stroke: none)) }
    }
  ]
}

#let _render-area-foreground(a, cell, margin, p) = [
  #let area-color = resolve-color(a.color, p.accent)
  #let positions = a.positions
  #let stroke = resolve-stroke(a.stroke, area-color)
  #if stroke != none {
    for loop in boundary-loops(positions) {
      let pts = loop.map(((x, y)) => (x * cell, y * cell))
      place(top + left, dx: margin, dy: margin, polygon(fill: none, stroke: stroke, ..pts))
    }
  }
  #if a.label != none and positions.len() > 0 {
    let label-size = if a.label-size == auto { cell * 0.55 } else { a.label-size }
    let label-text = text(size: label-size, fill: area-color, a.label)
    if a.label-pos == top + left {
      let best = positions.at(0)
      for pos in positions {
        if pos.at(1) < best.at(1) or (pos.at(1) == best.at(1) and pos.at(0) < best.at(0)) { best = pos }
      }
      place(top + left, dx: margin + best.at(0) * cell + 2pt, dy: margin + best.at(1) * cell + 2pt, label-text)
    } else {
      let min-x = calc.min(..positions.map(pos => pos.at(0)))
      let max-x = calc.max(..positions.map(pos => pos.at(0)))
      let min-y = calc.min(..positions.map(pos => pos.at(1)))
      let max-y = calc.max(..positions.map(pos => pos.at(1)))
      let x0 = margin + min-x * cell
      let x1 = margin + (max-x + 1) * cell
      let y0 = margin + min-y * cell
      let y1 = margin + (max-y + 1) * cell
      let (x, y, ax, ay) = if a.label-pos == center {
        ((x0 + x1) / 2, (y0 + y1) / 2, 0.5, 0.5)
      } else if a.label-pos == top + right {
        (x1 - 2pt, y0 + 2pt, 1.0, 0.0)
      } else if a.label-pos == bottom + left {
        (x0 + 2pt, y1 - 2pt, 0.0, 1.0)
      } else {
        (x1 - 2pt, y1 - 2pt, 1.0, 1.0)
      }
      _place-measured(x, y, ax, ay, label-text)
    }
  }
]

#let _render-cell-marks(a, cell, margin, p) = [
  #let mark-color = resolve-color(a.color, p.accent)
  #let s = if type(a.size) == length {
    a.size
  } else if type(a.size) == ratio {
    cell * (a.size / 100%)
  } else {
    a.size * cell
  }
  #for pos in a.positions {
    let cx = margin + pos.at(0) * cell + cell / 2
    let cy = margin + pos.at(1) * cell + cell / 2
    let glyph = if a.shape == "square" {
      rect(width: s, height: s, fill: mark-color, stroke: none)
    } else if a.shape == "circle" {
      circle(radius: s / 2, fill: mark-color, stroke: none)
    } else {
      panic("Unknown cell mark shape: " + str(a.shape))
    }
    place(top + left, dx: cx - s / 2, dy: cy - s / 2, glyph)
  }
]

#let _render-arrow(a, cell, margin, p) = [
  #let arrow-color = resolve-color(a.color, p.arrow)
  #let x = margin + a.from.at(0) * cell + cell / 2
  #let y = margin + a.from.at(1) * cell + cell / 2
  #let u = margin + a.to.at(0) * cell + cell / 2
  #let v = margin + a.to.at(1) * cell + cell / 2
  #let dx = u - x
  #let dy = v - y
  #if dx != 0pt or dy != 0pt {
    let angle = calc.atan2(dx / 1pt, dy / 1pt)
    let head = if a.head-size == auto { cell * 0.28 } else { a.head-size }
    let base = if a.dash == none {
      (paint: arrow-color, thickness: a.thickness)
    } else {
      (paint: arrow-color, thickness: a.thickness, dash: a.dash)
    }
    let shaft-stroke = if a.stroke == auto {
      base
    } else if type(a.stroke) == dictionary {
      base + a.stroke
    } else if type(a.stroke) == color {
      base + (paint: a.stroke)
    } else if type(a.stroke) == length {
      base + (thickness: a.stroke)
    } else {
      a.stroke
    }
    let head-paint = if type(shaft-stroke) == dictionary {
      shaft-stroke.paint
    } else if type(shaft-stroke) == stroke and shaft-stroke.paint != auto {
      shaft-stroke.paint
    } else {
      arrow-color
    }
    let head-thickness = if type(shaft-stroke) == dictionary {
      shaft-stroke.thickness
    } else if type(shaft-stroke) == stroke and shaft-stroke.thickness != auto {
      shaft-stroke.thickness
    } else {
      a.thickness
    }
    let head-stroke = head-thickness + head-paint
    place(top + left, dx: x, dy: y, line(start: (0pt, 0pt), end: (dx, dy), stroke: shaft-stroke))
    place(top + left, dx: u, dy: v, line(
      start: (0pt, 0pt),
      end: (head * calc.cos(angle + 150deg), head * calc.sin(angle + 150deg)),
      stroke: head-stroke,
    ))
    place(top + left, dx: u, dy: v, line(
      start: (0pt, 0pt),
      end: (head * calc.cos(angle - 150deg), head * calc.sin(angle - 150deg)),
      stroke: head-stroke,
    ))
    if a.label != none {
      let mx = (x + u) / 2
      let my = (y + v) / 2
      let gap = 2pt + head-thickness / 2
      let label-size = if a.label-size == auto { cell * 0.5 } else { a.label-size }
      let label-text = text(size: label-size, fill: head-paint, a.label)
      let abs-dx = if dx < 0pt { -dx } else { dx }
      let abs-dy = if dy < 0pt { -dy } else { dy }
      if abs-dx >= abs-dy {
        _place-measured(mx, my - gap, 0.5, 1.0, label-text)
      } else {
        _place-measured(mx + gap, my, 0.0, 0.5, label-text)
      }
    }
  }
]

#let _render-cell-label(a, cell, margin, p) = [
  #let label-color = resolve-color(a.color, p.label)
  #let label-size = if a.size == auto { cell * 0.65 } else { a.size }
  #let (x, y) = a.at
  #place(top + left, dx: margin + x * cell, dy: margin + y * cell, box(width: cell, height: cell, align(
    center + horizon,
    text(size: label-size, fill: label-color, weight: a.weight, a.label),
  )))
]

#let board(
  xsb,
  cell: 16pt,
  checker: false,
  coordinates: false,
  annotations: (),
  colors: (:),
  player-style: auto,
  facing: none,
  outside: auto,
) = {
  assert(type(cell) == length, message: "board cell must be a length")
  assert(type(checker) == bool, message: "board checker must be a boolean")
  assert(type(coordinates) == bool, message: "board coordinates must be a boolean")
  assert(type(colors) == dictionary, message: "board colors must be a dictionary")
  for key in colors.keys() {
    assert(key in palette, message: "Unknown palette color key: " + repr(key))
  }
  assert(player-style in (auto, "dot", "arrow"), message: "Unknown player style: " + repr(player-style))
  let resolved-style = if player-style == auto {
    if facing != none { "arrow" } else { "dot" }
  } else {
    player-style
  }
  let arrow-dir = if facing == none { "right" } else { _normalize-facing(facing) }

  let annotations = if type(annotations) == dictionary { (annotations,) } else { annotations }
  assert(type(annotations) == array, message: "annotations must be an annotation or an array of annotations")
  for a in annotations {
    assert(
      type(a) == dictionary and "kind" in a,
      message: "Each annotation must be a dictionary with a kind field",
    )
  }

  let m = as-map(xsb, outside: outside)
  let p = palette + colors
  let margin = if coordinates { cell } else { 0pt }
  let place-at(pos, body) = {
    place(top + left, dx: margin + pos.at(0) * cell, dy: margin + pos.at(1) * cell, body)
  }
  let grid-cell = rect(width: cell, height: cell, fill: none, stroke: 0.35pt + p.grid)

  let render-base() = [
    #for (y, row) in m.cells.enumerate() {
      for (x, c) in row.enumerate() {
        if c != "~" {
          let base = if c == "#" { p.wall } else if checker {
            if calc.rem(x + y, 2) == 0 { p.even } else { p.odd }
          } else { p.floor }
          place-at((x, y), rect(width: cell, height: cell, fill: base, stroke: none))
        }
      }
    }
  ]

  let render-area-fills() = [
    // Background annotations: translucent area fills, below grid and pieces.
    #for a in annotations {
      if a.kind == "area" {
        let area-color = resolve-color(a.color, p.accent)
        let fill = resolve-fill(a.fill, area-color)
        if fill != none {
          for pos in a.positions {
            place-at(pos, rect(width: cell, height: cell, fill: fill, stroke: none))
          }
        }
      }
    }
  ]

  let render-grid() = [
    #for (y, row) in m.cells.enumerate() {
      for (x, c) in row.enumerate() {
        if c != "~" { place-at((x, y), grid-cell) }
      }
    }
  ]

  let render-pieces() = [
    #for (y, row) in m.cells.enumerate() {
      for (x, c) in row.enumerate() {
        if c != "~" { place-at((x, y), _piece-tile(c, cell, p, resolved-style, arrow-dir)) }
      }
    }
  ]

  let render-coordinates() = [
    #if coordinates {
      for x in range(m.width) {
        place(top + left, dx: margin + x * cell, box(width: cell, height: cell, align(center + horizon, text(
          size: cell * 0.48,
          str(x),
        ))))
      }
      for y in range(m.height) {
        place(top + left, dy: margin + y * cell, box(width: cell, height: cell, align(center + horizon, text(
          size: cell * 0.48,
          str(y),
        ))))
      }
    }
  ]

  let render-annotations() = [
    // Foreground annotations: painted in declaration order above the board.
    #for a in annotations {
      if a.kind == "area" {
        _render-area-foreground(a, cell, margin, p)
      } else if a.kind == "cell-marks" {
        _render-cell-marks(a, cell, margin, p)
      } else if a.kind == "arrow" {
        _render-arrow(a, cell, margin, p)
      } else if a.kind == "cell-label" {
        _render-cell-label(a, cell, margin, p)
      } else {
        panic("Unknown annotation kind: " + str(a.kind))
      }
    }
  ]

  block(width: m.width * cell + margin, height: m.height * cell + margin, breakable: false)[
    #render-base()
    #render-area-fills()
    #render-grid()
    #render-pieces()
    #render-coordinates()
    #render-annotations()
  ]
}
