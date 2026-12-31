///|
let teams : ReadOnlyArray[String] = ["#caff39", "#ff508e"]

///|
fn panel(
  c : Context,
  x : Double,
  y : Double,
  w : Double,
  h : Double,
  col : String,
  k~ : Double = 2,
) -> Unit {
  box(c, x + k, y, w - k * 2, h, col)
  box(c, x, y + k, w, h - k * 2, col)
}

///|
fn meter(
  c : Context,
  x : Double,
  y : Double,
  w : Double,
  h : Double,
  ratio : Double,
  col1 : String,
  col2 : String,
  shine : String,
  loss~ : Double = 0,
  count~ : Int32 = 0,
) -> Unit {
  polygon(
    c,
    [x - 3, y - 2, x + w + 4, y - 2, x + w - 1, y + h + 2, x - 3, y + h + 2],
    fx_ink,
  )
  polygon(
    c,
    [x - 1, y - 1, x + w + 2, y - 1, x + w - 2, y + h + 1, x - 1, y + h + 1],
    "#316653",
  )
  polygon(c, [x, y, x + w, y, x + w - 4, y + h, x, y + h], "#381f31")
  if loss > ratio {
    box(c, x, y, ((w - 3) * loss).floor(), h, "#ff5142")
  }
  for i in 0..<h.to_int() {
    let j = i.to_double()
    let width = px((w - j * 4 / h) * ratio).max(0)
    box(
      c,
      x,
      y + j,
      width,
      1,
      if i == 0 {
        shine
      } else if j > h * 0.62 {
        col2
      } else {
        col1
      },
    )
    if width > 1 && ratio < 1 {
      box(c, x + width - 1, y + j, 1, 1, fx_white)
    }
  }
  for j in 1..<count {
    box(
      c,
      x + px(j.to_double() * (w - 3) / count.to_double()),
      y,
      1,
      h,
      "#00121836",
    )
  }
}

///|
fn player_hud(
  c : Context,
  p : @engine.Player,
  w : Double,
  t : Int32,
  m : @engine.Match,
) -> Unit {
  let right = p.side == 1
  let tone = teams[p.side]
  let tag = if right {
    if m.mode == "versus" {
      "2P"
    } else {
      "CPU"
    }
  } else {
    "1P"
  }
  let length = px(w / 2) - 82
  c.save()
  if right {
    c.translate(w, 0)
    c.scale(-1, 1)
  }
  panel(c, 7, 6, 41, 41, fx_ink, k=4)
  panel(c, 9, 8, 37, 37, tone, k=3)
  panel(c, 11, 10, 33, 33, "#0c3831")
  box(c, 12, 25, 31, 16, if right { "#72314e" } else { "#4e702a" })
  let face = portrait(
    p.id,
    if right {
      -1
    } else {
      1
    },
    right && p.id == m.players[0].id,
  )
  c.save()
  if right {
    c.translate(55, 0)
    c.scale(-1, 1)
  }
  c.crop(face, 9, 0, 62, 60, 11, 11, 33, 32)
  c.restore()
  let (col, shade, shine) = if right {
    ("#ff4b8c", "#ce225e", "#ffb0d5")
  } else {
    ("#bcfa32", "#63ce27", "#f4ffa5")
  }
  let health = p.hp.to_double() / p.max.to_double()
  meter(
    c,
    49,
    22,
    length + 4,
    12,
    health,
    col,
    shade,
    shine,
    loss=p.damage_bar / p.max.to_double(),
    count=10,
  )
  if health < 0.21 && t % 40 < 20 {
    box(c, 51, 23, (length * health - 3).max(0), 9, "#fff9c759")
  }
  panel(c, 48, 8, if tag == "CPU" { 21 } else { 16 }, 11, tone, k=1)
  for i in 0..<m.goal {
    let x = length + 44 - i.to_double() * 10
    let won = m.wins[p.side] > i
    polygon(c, [x, 7, x + 5, 13, x, 19, x - 5, 13], fx_ink)
    polygon(
      c,
      [x, 9, x + 3, 13, x, 17, x - 3, 13],
      if won {
        fx_yellow
      } else {
        "#36644c"
      },
    )
    if won {
      box(c, x - 1, 11, 2, 2, fx_white)
    }
  }
  let energy = p.meter / 100
  let glow = energy >= 1 && t % 32 < 16
  meter(
    c,
    62,
    40,
    length * 0.64,
    5,
    energy,
    if glow {
      fx_white
    } else {
      "#ffd22b"
    },
    if glow {
      fx_yellow
    } else {
      "#e38c1c"
    },
    fx_white,
    count=4,
  )
  meter(
    c,
    67 + px(length * 0.64),
    40,
    px(length * 0.36) - 19,
    5,
    1 - p.cool.to_double() / p.cool_max.to_double(),
    if p.cool > 0 {
      "#50a49f"
    } else {
      fx_aqua
    },
    "#19958e",
    fx_white,
  )
  if p.guarding {
    let ratio = p.grit / 100
    box(c, 48, 36, length, 2, fx_ink)
    box(
      c,
      48,
      36,
      ratio * length,
      2,
      if ratio > 0.29 {
        fx_aqua
      } else {
        fx_hot
      },
    )
  }
  c.restore()
  fn at(x : Double) -> Double {
    if right {
      w - x
    } else {
      x
    }
  }
  let align = if right { "right" } else { "left" }
  letters(c, tag, at(50), 10, 1, fx_ink, align~)
  let name = @engine.roster[p.id].name
  let start = at(if tag == "CPU" { 73 } else { 68 })
  letters(c, name, start, 12, 1, fx_ink, align~)
  letters(c, name, start, 10, 1, fx_white, align~)
  letters(
    c,
    "EX",
    at(47),
    39,
    1,
    if glow {
      fx_white
    } else {
      "#ffd538"
    },
    align~,
  )
  if p.combo > 1 && p.combo_time > 0 {
    let x = at(51)
    heading(
      c,
      numbered("hits", p.combo),
      x,
      69,
      if p.combo_time > 34 {
        3
      } else {
        2
      },
      fx_yellow,
    )
    let score = numbered("points", p.combo_damage)
    if @ui.language() == "zh" {
      heading(c, score, x, 87, 1, fx_white, lean=0)
    } else {
      letters(c, score, x, 79, 1, fx_white, align="center")
    }
  }
}

///|
fn two_digits(n : Int32) -> String {
  if n < 10 {
    "0\{n}"
  } else {
    n.to_string()
  }
}

///|
fn hud(c : Context, m : @engine.Match, t : Int32, v : Layout) -> Unit {
  let scale : Double = if v.h > v.w * 1.12 { 1.32 } else { 1 }
  c.save()
  c.scale(scale, scale)
  c.translate(0, if scale > 1 { 6 } else { 0 })
  let w = px(v.w / scale)
  let mid = (w / 2).floor()
  for p in m.players {
    player_hud(c, p, w, t, m)
  }
  polygon(
    c,
    [mid - 34, 4, mid + 34, 4, mid + 28, 35, mid, 42, mid - 28, 35],
    "#001b19",
  )
  box(c, mid - 26, 4, 52, 1, "#558756")
  if m.practice {
    for j in 0..<120 {
      let a = j.to_double() * fx_pi / 60
      box(
        c,
        mid - 2 + @math.cos(a) * 16,
        20 + @math.cos(a) * @math.sin(a) * 17,
        4,
        4,
        fx_acid,
      )
    }
  } else {
    let timer = two_digits((m.left + 59) / 60)
    heading(
      c,
      timer,
      mid,
      25,
      3,
      if m.left <= 600 && m.frame % 40 < 25 {
        "#ff5440"
      } else {
        fx_white
      },
      lean=0,
    )
  }
  let line = if m.practice {
    @ui.t("trainingHud")
  } else if m.mode == "arcade" {
    numbered("stageHud", m.stage_number)
  } else {
    numbered("round", m.round)
  }
  if @ui.language() == "zh" {
    heading(c, line, mid, 46, 1, fx_yellow, lean=0)
  } else {
    letters(c, line, mid, 42, 1, fx_ink, align="center")
    letters(c, line, mid, 41, 1, fx_yellow, align="center")
  }
  c.restore()
}

///|
fn notices(c : Context, m : @engine.Match, v : Layout) -> Unit {
  let mid = v.w / 2
  let y = px(v.ground * (if m.phase == "ko" { 0.438 } else { 0.53 }))
  if m.phase == "intro" {
    let opening = m.countdown > 33 && !m.practice
    let slide = if opening {
      -(m.countdown - 87).max(0)
    } else {
      (m.countdown - 27).max(0)
    }
    let x = px(mid + slide.to_double() * 7)
    if opening {
      heading(c, numbered("round", m.round), x, y, 5, fx_white, outline=3)
      if m.mode == "arcade" {
        heading(
          c,
          numbered("stageNumber", m.stage_number),
          mid,
          y + 34,
          2,
          fx_acid,
        )
      }
    } else {
      heading(
        c,
        @ui.t(if m.practice { "ready" } else { "go" }),
        x,
        y,
        7,
        fx_acid,
        outline=3,
      )
    }
  } else if m.phase == "ko" && m.end_frame > 5 {
    let word = if m.winner < 0 {
      @ui.t("draw")
    } else if m.reason == "ko" {
      "K.O."
    } else {
      @ui.t("timeout")
    }
    heading(
      c,
      word,
      mid,
      y,
      (4 + m.end_frame / 2).min(7),
      fx_yellow,
      outline=4,
      lean=0.18,
    )
    if m.end_frame >= 43 && m.winner >= 0 {
      let p = m.players[m.winner]
      let title = if p.hp == p.max {
        @ui.t("perfect")
      } else {
        @ui.t("winner").replace_all(old="{name}", new=@engine.roster[p.id].name)
      }
      heading(c, title, mid, y + 39, 2, fx_white)
    }
  }
}

///|
fn super_cut(c : Context, hero : @engine.Player, v : Layout) -> Unit {
  let w = v.w
  box(c, 0, 0, w, v.h, "#000d1b79")
  let y = px(v.ground * 0.52)
  let f = @engine.roster[hero.id]
  polygon(c, [0, y - 20, w, y - 49, w, y + 22, 0, y + 52], "#021e21ec")
  polygon(c, [0, y - 22, w, y - 51, w, y - 48, 0, y - 19], f.color)
  polygon(c, [0, y + 48, w, y + 20, w, y + 23, 0, y + 51], fx_acid)
  let x = px(w * 0.5 - 95 * hero.dir.to_double())
  fighter(c, hero.id, "win", 0, x, y + 46, size=1.05, dir=hero.dir)
  let tx = w / 2 + 60 * hero.dir.to_double()
  heading(c, f.code.to_upper(), tx, y, 3, fx_yellow, outline=2)
  heading(c, f.name, tx, y + 22, 1, fx_white)
}
