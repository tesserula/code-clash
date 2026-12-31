///|
fn arenas(zh : Bool) -> Unit {
  let colors = ["#bcfa37", "#ff70cf", "#ffad61", "#69f9ff", "#ff7740"]
  let times = [1.86, 6.3, 3.8, 1.33, 3.69]
  let stages = ["forest", "neon", "pier", "ice", "magma"]
  let c = poster("arenas-poster", 704, 1066)
  c.tile(0, 0, 704, 1066, "#001418")
  c.logo(13, 10, 212)
  c.label(
    if zh {
      "场地与配乐"
    } else {
      "Stages & Music"
    },
    if zh {
      552
    } else {
      512
    },
    32,
    24,
    "#f7ffd9",
  )
  let scene = canvas(506, 186)
  let ctx = scene.ctx().scene()
  for i, key in stages {
    let y = 66 + i * 197
    let tint = colors[i]
    let gradient = c.gradient(20, 181)
    gradient.stop(0, tint + "1e")
    gradient.stop(1, "#002121")
    c.paint(gradient)
    c.rect(20, y, 664, 186)
    c.tile(18, y, 3, 186, tint)
    c.label(
      if zh {
        "第 0\{i+1} 关"
      } else {
        "STAGE 0\{i+1}"
      },
      37,
      y + 32,
      12,
      tint,
    )
    c.label(@ui.t(key), 36, y + 62, if zh { 24 } else { 17 }, "#fbffee")
    c.tile(37, y + 94, 116, 1, tint + "4f")
    c.label("BGM", 37, y + 118, 12, "#b5c6c2")
    for k in 0..<8 {
      let height = 3 + (k * 31 + i * 5) % 11
      c.tile(78 + 5 * k, y + 123 - height, 3, height, tint)
    }
    c.label(@ui.t(key + "Track"), 37, y + 143, if zh { 18 } else { 16 }, tint)
    @scenery.draw(ctx, times[i], 163, i, false)
    @scenery.foreground(ctx, times[i], 163, i, false)
    c.draw(scene, 178, y)
  }
}
