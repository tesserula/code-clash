// Pick a consistent frame from each fighter's idle loop.

///|
let poses : ReadOnlyArray[Int32] = [
  18, 11, 14, 7, 35, 9, 12, 19, 30, 14, 11, 12, 10, 8, 5, 19, 4, 8, 12, 12, 19, 24,
  8, 20,
]

///|
fn roster(zh : Bool) -> Unit {
  let cols = 6
  let rows = (@engine.roster.length() + cols - 1) / cols
  let width = 216
  let height = 161
  let gap = 10
  let margin = 24
  let top = 100
  let w = cols * width + (cols - 1) * gap + margin * 2
  let h = top + rows * height + (rows - 1) * gap + 28
  let c = poster("roster-poster", w, h)
  let light = "#fbffde"
  let layer = canvas(w, h)
  @scenery.draw(layer.ctx().scene(), 3.14, h - 17, 0, false)
  c.draw(layer, 0, 0)
  c.tile(0, 0, w, top - 7, "#001d1888")
  c.logo(margin - 10, 18, 327, round=true)
  c.tile(362, 24, 2, 46, "#329479")
  let heading = if zh { "语言斗士图鉴" } else { "Fighter Guide" }
  c.label(heading, 386, 49, 36, "#097042")
  c.label(heading, 386, 46, 36, light)
  for i in 0..<7 {
    for y in 0..<14 {
      c.tile(
        637 + i * 12 + (14 - y) / 2,
        40 + y,
        6,
        1,
        if i % 2 == 1 {
          "#64c63c"
        } else {
          "#319252"
        },
      )
    }
  }
  c.panel(w - margin - 201, 26, 201, 42, "#caff39")
  c.panel(w - margin - 199, 28, 197, 38, "#03231e")
  let count = @engine.roster.length().to_string()
  c.label(
    count + (if zh { " 位斗士" } else { " FIGHTERS" }),
    w - margin - 101,
    46,
    24,
    light,
    align="center",
  )
  for i, f in @engine.roster {
    let profile = canvas(width, 122)
    profile.profile(i, poses[i])
    let name = @ui.bio(i)
    let x = margin + i % cols * (width + gap)
    let y = top + i / cols * (height + gap)
    c.panel(x - 3, y - 3, width + 6, height + 6, "#000e16")
    c.panel(x - 1, y - 1, width + 2, height + 2, f.color)
    c.tile(x, y, width, height, "#001b19")
    c.draw(profile, x, y)
    c.tile(x, y + 122, width, 1, f.color + "9e")
    c.tile(x, y + 123, width, 38, "#031e21")
    c.tile(x, y + 123, width, 38, f.color + "0c")
    for j in 0..<4 {
      c.tile(x + 4 + j * 3, y + 126, 2, 2, f.color)
    }
    c.label(f.name, x + 10, y + 142, if zh { 18 } else { 16 }, f.color)
    c.label(name.title, x + width - 9, y + 135, 12, light, align="right")
    c.label(name.special, x + width - 9, y + 150, 12, "#add1c5", align="right")
  }
}
