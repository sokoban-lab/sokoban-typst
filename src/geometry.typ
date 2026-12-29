#import "parse.typ": lines, source-text

#let is-position(pos) = (
  type(pos) == array and pos.len() == 2 and pos.all(v => type(v) == int)
)

#let position-key(pos) = str(pos.at(0)) + "," + str(pos.at(1))

// Build a cell list from a multiline mask. Non-whitespace characters other than
// `.` mark a cell; spaces and `.` leave it empty.
#let cells(mask, origin: (0, 0)) = {
  assert(
    is-position(origin),
    message: "cells origin must be an (x, y) integer pair",
  )
  let source = if type(mask) == array {
    for row in mask {
      assert(type(row) == str, message: "cells mask array rows must be strings")
    }
    mask.join("\n")
  } else { mask }
  let rows = lines(source-text(source, "cells mask"))
  assert(rows.len() > 0, message: "Empty cells mask")
  let out = ()
  for (y, row) in rows.enumerate() {
    for (x, c) in row.clusters().enumerate() {
      if c != "." and c.trim() != "" {
        out.push((origin.at(0) + x, origin.at(1) + y))
      }
    }
  }
  out
}

// All cell coordinates inside a rectangle, row by row.
#let rect-cells(at, size) = {
  assert(
    is-position(at),
    message: "rect-cells at must be an (x, y) integer pair",
  )
  assert(
    is-position(size) and size.at(0) >= 0 and size.at(1) >= 0,
    message: "rect-cells size must be a non-negative (width, height) integer pair",
  )
  let out = ()
  for dy in range(size.at(1)) {
    for dx in range(size.at(0)) {
      out.push((at.at(0) + dx, at.at(1) + dy))
    }
  }
  out
}

// Normalize a single (x, y) pair or an array of pairs into a deduplicated
// array of pairs, preserving first-seen order.
#let normalize-cells(positions) = {
  assert(type(positions) == array, message: "positions must be an (x, y) pair or an array of pairs")
  let flat = if is-position(positions) {
    (positions,)
  } else {
    for pos in positions {
      assert(
        is-position(pos),
        message: "each cell position must be an (x, y) integer pair",
      )
    }
    positions
  }
  let out = ()
  let seen = (:)
  for pos in flat {
    let key = position-key(pos)
    if key not in seen {
      seen.insert(key, true)
      out.push(pos)
    }
  }
  out
}

// Merge the unit edges of a cell union into closed boundary loops (clockwise,
// with the cell interior on the right). At diagonal contacts the rightmost turn
// keeps each touching component on its own loop.
#let _boundary-edges(positions) = {
  let member = (:)
  for pos in positions { member.insert(position-key(pos), true) }
  let has(x, y) = position-key((x, y)) in member
  let edges = ()
  for pos in positions {
    let (x, y) = pos
    if not has(x, y - 1) { edges.push((x, y, x + 1, y)) }
    if not has(x + 1, y) { edges.push((x + 1, y, x + 1, y + 1)) }
    if not has(x, y + 1) { edges.push((x + 1, y + 1, x, y + 1)) }
    if not has(x - 1, y) { edges.push((x, y + 1, x, y)) }
  }
  edges
}

#let _trace-loops(edges) = {
  let outgoing = (:)
  for (i, edge) in edges.enumerate() {
    let (x, y, _, _) = edge
    let key = position-key((x, y))
    outgoing.insert(key, outgoing.at(key, default: ()) + (i,))
  }
  let used = edges.map(_ => false)
  let loops = ()
  for start in range(edges.len()) {
    if not used.at(start) {
      let (sx, sy, ex, ey) = edges.at(start)
      used.at(start) = true
      let points = ((sx, sy),)
      let prev = (sx, sy)
      let cur = (ex, ey)
      while cur != (sx, sy) {
        points.push(cur)
        let dx = cur.at(0) - prev.at(0)
        let dy = cur.at(1) - prev.at(1)
        let best = -1
        let best-score = 99
        // Prefer the rightmost turn (score 0) over straight (1), left (2), and
        // reversal (3) so the cell interior stays on the right and diagonally
        // touching components trace separate loops.
        for i in outgoing.at(position-key(cur), default: ()) {
          if not used.at(i) {
            let (ax, ay, bx, by) = edges.at(i)
            let vx = bx - ax
            let vy = by - ay
            let score = if vx == -dy and vy == dx { 0 } else if vx == dx and vy == dy { 1 } else if (
              vx == dy and vy == -dx
            ) { 2 } else { 3 }
            if score < best-score {
              best-score = score
              best = i
            }
          }
        }
        if best < 0 { panic("Open boundary loop in area") }
        used.at(best) = true
        let (_, _, nx, ny) = edges.at(best)
        prev = cur
        cur = (nx, ny)
      }
      loops.push(points)
    }
  }
  loops
}

#let _simplify-loop(points) = {
  let simplified = ()
  let n = points.len()
  for i in range(n) {
    let prev = points.at(calc.rem(i - 1 + n, n))
    let cur = points.at(i)
    let next = points.at(calc.rem(i + 1, n))
    let cross = (
      (cur.at(0) - prev.at(0)) * (next.at(1) - cur.at(1)) - (cur.at(1) - prev.at(1)) * (next.at(0) - cur.at(0))
    )
    if cross != 0 { simplified.push(cur) }
  }
  simplified
}

#let boundary-loops(positions) = _trace-loops(_boundary-edges(positions)).map(_simplify-loop)
