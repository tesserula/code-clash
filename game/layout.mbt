///|
priv struct Layout {
  w : Double
  h : Double
  ground : Double
  spread : Double
  size : Double
}

// CSS on-screen sizes and canvas pixels share the same scale and anchors.

///|
fn layout(screen : Surface, bout : @engine.Match?, touch : Bool) -> Layout {
  let root = by_id("game")
  let w = px(root.width()).max(1)
  let h = px(root.height()).max(1)
  let ratio = w / h
  let vertical = ratio < 1.12
  let compact = ratio < 0.76
  let u = if vertical { (w / 260).min(h / 410) } else { (w / 440).min(h / 320) }
  let width = px(w / u)
  let height = px(h / u)
  let ground = px(
    height *
    (if vertical { if compact { 0.534 } else { 0.565 } } else { 0.625 }),
  )
  let spread = px(((if vertical { 0.258 } else { 0.253 }) * width).min(148))
  let size = if vertical {
    (width / 365).min(height * 0.244 / 95).min(0.99)
  } else {
    (width / 478).min(1.065)
  }
  let name_y = if vertical {
    px(height * (if compact { 0.311 } else { 0.302 }))
  } else {
    px(ground - 115 * size)
  }
  let card = (w / 222).min(h * (if compact { 0.224 } else { 0.192 }) / 85)
  root.toggle("vertical", vertical)
  root.toggle("compact", compact)
  root.toggle("narrow", ratio < 1.49)
  for
    pair in [
      ("u", u),
      ("card-unit", card),
      ("spread", spread * u),
      ("ground", ground * u),
      ("names-y", name_y * u),
    ] {
    let (prop, n) = pair
    root.css("--" + prop, "\{n}px")
  }
  let view = match bout {
    None => Layout::{ w: width, h: height, ground, spread, size, }
    Some(m) => {
      let bw = px(ratio * 286).max(480)
      let bh = px(bw / ratio)
      let factor = if ratio < 0.83 {
        if touch && m.mode == "versus" {
          0.56
        } else {
          0.603
        }
      } else if ratio < 1.08 {
        0.641
      } else if touch {
        0.684
      } else {
        0.768
      }
      Layout::{ w: bw, h: bh, ground: px(bh * factor), spread, size, }
    }
  }
  screen.set_w(view.w.to_int())
  screen.set_h(view.h.to_int())
  screen.ctx().smooth(false)
  view
}

///|
fn selection(c : Context, menu : @ui.Menu, v : Layout) -> Unit {
  let t = menu.time
  let stage = if menu.mode == "arcade" { 0 } else { menu.stage }
  @scenery.draw(c.scene(), t, v.ground.to_int(), stage, true, still=still())
  for i in 0..<2 {
    let id = menu.picks[i]
    let dir = if i == 0 { 1 } else { -1 }
    let elapsed = t - menu.anim[i]
    let blink = (t + i.to_double() * 1.6) % 4.9 > 4.78
    let action = if elapsed < 0.09 {
      "wind"
    } else if elapsed < 0.24 {
      "punch"
    } else if elapsed < 0.56 {
      "win"
    } else if blink {
      "blink"
    } else {
      "idle"
    }
    let frame = (t * 5.5).floor().to_int() + i * 3
    let (factor, drift, r) = match @engine.roster[id].id {
      "rust" => (1.04, 0.0, 46.0)
      "moonbit" => (1.0, 7.0, 36.0)
      _ => (1.08, 2.0, 36.0)
    }
    let size = v.size * factor
    let x = px(v.w / 2) + dir.to_double() * (drift - v.spread)
    @scenery.shadow(c.scene(), x, v.ground, r=px(r * size).max(15))
    fighter(
      c,
      id,
      action,
      frame,
      x,
      v.ground,
      size~,
      dir~,
      alt=i == 1 && menu.picks[0] == menu.picks[1],
    )
  }
}

///|
let cover_cache : Map[(Int32, Bool), Surface] = Map([])

///|
fn cover(index : Int32, music : Bool) -> @ui.Element {
  if cover_cache.get((index, music)) is Some(img) {
    return copy_image(img).as_element()
  }
  let (w, h) = if music { (101, 55) } else { (144, 60) }
  let art = surface(w * 3, h * 3)
  let c = art.ctx()
  if music {
    @scenery.draw(c.scene(), 1.8, 148, (index - 1).max(0), false)
    if index == 0 {
      let logo = make_logo()
      c.tile(0, 0, 303, 165, "#0128257d")
      c.blit(
        logo,
        14,
        52,
        275,
        275 * logo.height().to_double() / logo.width().to_double(),
      )
    }
  } else {
    @scenery.draw(c.scene(), 1.2, 155, index, false)
  }
  let out = surface(w, h)
  out.ctx().smooth(true)
  out.ctx().blit(art, 0, 0, w.to_double(), h.to_double())
  cover_cache[(index, music)] = out
  copy_image(out).as_element()
}
