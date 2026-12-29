#import "board.typ": board
#import "parse.typ": is-parsed-map

#let _step-keys = (
  "map",
  "cell",
  "checker",
  "coordinates",
  "annotations",
  "colors",
  "player-style",
  "facing",
  "outside",
)

#let sequence(
  ..maps,
  cell: 16pt,
  gap: 8pt,
  separator: [→],
  checker: false,
  coordinates: false,
  player-style: auto,
  facing: none,
  outside: auto,
  colors: (:),
  labels: none,
) = {
  assert(
    maps.named().len() == 0,
    message: "Unexpected named arguments to sequence: " + maps.named().keys().join(", "),
  )
  assert(type(gap) == length, message: "sequence gap must be a length")
  let items = maps.pos()
  assert(items.len() > 0, message: "sequence needs at least one map")
  let rendered = items.map(item => {
    if type(item) == str or (type(item) == content and item.func() == raw) or is-parsed-map(item) {
      board(
        item,
        cell: cell,
        checker: checker,
        coordinates: coordinates,
        player-style: player-style,
        facing: facing,
        outside: outside,
        colors: colors,
      )
    } else if type(item) == dictionary and "map" in item {
      for key in item.keys() {
        assert(key in _step-keys, message: "Unknown sequence step key: " + repr(key))
      }
      board(
        item.map,
        cell: item.at("cell", default: cell),
        checker: item.at("checker", default: checker),
        coordinates: item.at("coordinates", default: coordinates),
        annotations: item.at("annotations", default: ()),
        colors: colors + item.at("colors", default: (:)),
        player-style: item.at("player-style", default: player-style),
        facing: item.at("facing", default: facing),
        outside: item.at("outside", default: outside),
      )
    } else if type(item) == content {
      item
    } else {
      panic("sequence items must be XSB strings, raw content, parsed maps, step dictionaries, or content returned by board")
    }
  })
  let has-labels = if labels == none {
    false
  } else {
    assert(type(labels) == array, message: "sequence labels must be an array of content")
    assert(
      labels.len() == rendered.len() - 1,
      message: "sequence labels must have one entry per arrow ("
        + str(rendered.len() - 1)
        + "), got "
        + str(labels.len()),
    )
    labels.len() > 0
  }
  let columns = range(rendered.len() * 2 - 1).map(_ => auto)
  let layout-items = ()
  for (i, item) in rendered.enumerate() {
    if i > 0 {
      if has-labels {
        layout-items.push(align(center, stack(
          dir: ttb,
          spacing: 1pt,
          align(center, labels.at(i - 1)),
          align(center, separator),
        )))
      } else {
        layout-items.push(align(center, separator))
      }
    }
    layout-items.push(item)
  }
  grid(columns: columns, column-gutter: gap, row-gutter: 0pt, align: horizon, ..layout-items)
}
