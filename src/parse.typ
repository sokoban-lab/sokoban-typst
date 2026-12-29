#let xsb-chars = ("#", " ", "-", "_", ".", "$", "*", "@", "+", "~")

#let source-text(source, what) = {
  let text = if type(source) == str {
    source
  } else if type(source) == content and source.func() == raw {
    source.text
  } else {
    panic(what + " must be a string or raw content")
  }
  text.replace("\r\n", "\n").replace("\r", "\n")
}

#let trim-lines(text) = {
  let rows = text.split("\n")
  let start = 0
  let end = rows.len()
  while start < end and rows.at(start).trim() == "" { start += 1 }
  while end > start and rows.at(end - 1).trim() == "" { end -= 1 }
  let result = ()
  for i in range(start, end) { result.push(rows.at(i)) }
  (lines: result, start: start)
}

#let lines(text) = trim-lines(text).lines

// Extract the first contiguous XSB map block from text that may also contain
// leading comments, trailing comments, or `trace:` metadata.
#let first-map(source) = {
  let rows = source-text(source, "XSB source").split("\n")
  let block = ()
  let started = false
  for row in rows {
    let valid = row.clusters().all(c => c in xsb-chars)
    if started {
      if row.trim() == "" or not valid { break }
      block.push(row)
    } else if row.trim() != "" and valid and "#" in row {
      started = true
      block.push(row)
    }
  }
  assert(block.len() > 0, message: "No XSB map block found")
  block.join("\n")
}

#let _parse-grid(xsb) = {
  let info = trim-lines(source-text(xsb, "XSB map"))
  let rows = info.lines
  assert(rows.len() > 0, message: "Empty XSB map")
  let raw-rows = rows.map(r => r.clusters())
  let w = calc.max(..raw-rows.map(r => r.len()))
  assert(w > 0, message: "Empty XSB map")
  for (y, row) in raw-rows.enumerate() {
    for (x, c) in row.enumerate() {
      assert(
        c in xsb-chars,
        message: "Invalid XSB cell "
          + repr(c)
          + " at ("
          + str(x)
          + ", "
          + str(y)
          + ") on line "
          + str(info.start + y + 1)
          + "; if this is a comment, trace:, or metadata line, pass only the map block or use first-map(...) to extract it",
      )
    }
  }
  // Short rows are transparent on the right, just like explicit `~` cells.
  raw-rows.map(row => row + range(w - row.len()).map(_ => "~"))
}

#let _remove-outside(grid) = {
  let h = grid.len()
  let w = grid.first().len()
  // Flood-fill from the border through non-wall cells: any cell reaching the
  // border is outside the level and becomes transparent. The level itself
  // must be enclosed by walls.
  let visited = range(h).map(_ => range(w).map(_ => false))
  let queue = ()
  for y in range(h) {
    for x in range(w) {
      if (x == 0 or y == 0 or x == w - 1 or y == h - 1) and grid.at(y).at(x) != "#" {
        visited.at(y).at(x) = true
        queue.push((x, y))
      }
    }
  }
  let head = 0
  while head < queue.len() {
    let (x, y) = queue.at(head)
    head += 1
    for (dx, dy) in ((1, 0), (-1, 0), (0, 1), (0, -1)) {
      let nx = x + dx
      let ny = y + dy
      if nx >= 0 and nx < w and ny >= 0 and ny < h and not visited.at(ny).at(nx) and grid.at(ny).at(nx) != "#" {
        visited.at(ny).at(nx) = true
        queue.push((nx, ny))
      }
    }
  }
  range(h).map(y => range(w).map(x => if visited.at(y).at(x) { "~" } else { grid.at(y).at(x) }))
}

#let parse(xsb, outside: auto) = {
  assert(outside == auto or outside == none, message: "outside must be auto or none")
  let tiles = _parse-grid(xsb)
  let map-cells = if outside == auto { _remove-outside(tiles) } else { tiles }
  (width: tiles.first().len(), height: tiles.len(), cells: map-cells)
}

#let is-parsed-map(value) = (
  type(value) == dictionary and "width" in value and "height" in value and "cells" in value
)

#let as-map(xsb, outside: auto) = {
  if is-parsed-map(xsb) {
    assert(type(xsb.width) == int and xsb.width > 0, message: "Parsed map width must be a positive integer")
    assert(type(xsb.height) == int and xsb.height > 0, message: "Parsed map height must be a positive integer")
    assert(
      type(xsb.cells) == array and xsb.cells.len() == xsb.height,
      message: "Parsed map cells must be an array of length height",
    )
    for (y, row) in xsb.cells.enumerate() {
      assert(
        type(row) == array and row.len() == xsb.width,
        message: "Parsed map row " + str(y) + " must be an array of length width",
      )
      for (x, c) in row.enumerate() {
        assert(
          c in xsb-chars,
          message: "Invalid XSB cell " + repr(c) + " at (" + str(x) + ", " + str(y) + ")",
        )
      }
    }
    xsb
  } else {
    parse(xsb, outside: outside)
  }
}
