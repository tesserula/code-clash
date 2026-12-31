// The guide runs a real bout with a passive opponent. Use the same hit
// boxes, projectile rules and freeze frames as the full-sized arena.

///|
extern "js" fn profile_canvas() -> Surface = "()=>document.querySelector('#profile canvas')"

///|
priv struct Study {
  id : Int32
  c : Context
  bg : Surface
  arena : Surface
  mut bout : @engine.Match?
  mut clock : Double
  mut age : Int32
  mut ex : Bool
  mut fx : Effects
}

///|
fn Study::new(img : Surface, id : Int32) -> Study {
  let c = img.ctx()
  c.smooth(false)
  {
    id,
    c,
    bg: theatre(id + 1, @engine.roster[id].color),
    arena: surface(576, 288),
    bout: None,
    clock: 0,
    age: 0,
    ex: false,
    fx: Effects::new(),
  }
}

///|
fn Study::play(self : Study, ex : Bool, sound : @audio.Sound) -> Unit {
  let m = @engine.Match::new(self.id, 23, "versus", 1, skip_intro=true)
  ignore(m.drain())
  m.training_target = true
  m.players[0].x = 122
  m.players[0].meter = 100
  let reach : Double = match @engine.roster[self.id].style {
    "dash" => 149
    "ram" => 138
    "zig" | "blink" => 145
    "upper" => 93
    "slash" | "steps" => 103
    "steam" => 88
    _ => 153
  }
  m.players[1].x = 122 + reach
  self.bout = Some(m)
  self.ex = ex
  self.age = 0
  self.fx = Effects::new()
  sound.play(if ex { "confirm" } else { "select" }, rate=1.06, level=0.72)
  by_id("profile").attr("data-move", if ex { "ex" } else { "skill" })
}

///|
fn Study::update(self : Study, dt : Double, sound : @audio.Sound) -> Unit {
  let last = self.clock.floor().to_int()
  self.clock += dt * 60
  let frames = self.clock.floor().to_int() - last
  if frames == 0 {
    return
  }
  if self.bout is Some(m) {
    for _ in 0..<frames {
      m.tick(
        if self.age != 9 {
          0
        } else if self.ex {
          @engine.SUPER
        } else {
          @engine.SKILL
        },
        0,
      )
      self.fx.update(m)
      for e in m.drain() {
        if e.name != "super" {
          self.fx.add(e, m)
        }
        sound.event(e, strength=0.72)
      }
      self.age += 1
    }
    if self.age > (if self.ex { 150 } else { 118 }) {
      self.bout = None
      by_id("profile").remove_attr("data-move")
    }
  } else if still() || last / 3 == (last + frames) / 3 {
    return
  }
  self.render(if still() { 0 } else { self.clock })
}

///|
let study_ink = "#041820"

///|
let cream = "#fffeed"

///|
fn pedestal(
  c : Context,
  x : Double,
  y : Double,
  w : Double,
  tint : String,
) -> Unit {
  disk(c, x, y + 5, w, "#011010", ratio=0.112)
  disk(c, x, y + 2, w, tint, ratio=0.105)
  disk(c, x, y + 1, w, "#03232a", ratio=0.105)
  disk(c, x, y, w - 2, tint, ratio=0.098)
  disk(c, x, y, w - 6, "#082633", ratio=0.094)
  disk(c, x, y, w - 9, tint + "3a", ratio=0.08)
  for i in 0..<9 {
    let a = i.to_double() * fx_pi / 8
    box(
      c,
      x + @math.cos(a) * w - 1,
      y + 3 + @math.sin(a) * w * 0.1,
      2,
      2,
      study_ink,
    )
  }
}

///|
fn theatre(n : Int32, t : String) -> Surface {
  let layer = surface(216, 122)
  let c = layer.ctx()
  let rng = @scenery.seeded(n.to_double() * 445)
  box(c, 0, 0, 216, 122, "#031a21")
  let grad = c.radial(107, 66, 2, 119)
  grad.stop(0, t + "d4")
  grad.stop(0.54, t + "41")
  grad.stop(1, t + "08")
  c.paint(grad)
  c.rect(0, 0, 216, 122)
  for y = 0; y < 103; y = y + 3 {
    for x = y % 2; x < 216; x = x + 3 {
      if (x - 108) * (x - 108) + (y - 60) * (y - 60) > 49 * 49 && rng() > 0.25 {
        box(
          c,
          x.to_double(),
          y.to_double(),
          if rng() < 0.42 {
            2
          } else {
            1
          },
          1,
          t + "1f",
        )
      }
    }
  }
  for _ in 0..<26 {
    box(c, rng() * 230, 8 + rng() * 88, 5 + rng() * 38, 1, t + "21")
  }
  for j in 0..<34 {
    let a = j.to_double() * fx_pi / 17
    polygon(
      c,
      [
        108 + @math.cos(a) * 22,
        60 + @math.sin(a) * 22,
        108 + @math.cos(a - 0.03) * 49,
        60 + @math.sin(a - 0.03) * 49,
        108 + @math.cos(a + 0.04) * 49,
        60 + @math.sin(a + 0.04) * 49,
      ],
      t + "32",
    )
  }
  for r in [46.0, 49.0] {
    for j in 0..<365 {
      if j % 30 > 25 || (j > 62 && j < 117) {
        continue
      }
      let a = j.to_double() * 0.01745
      box(
        c,
        108 + r * @math.cos(a),
        60 + r * @math.sin(a),
        1,
        1,
        if r == 46 {
          t + "66"
        } else {
          t + "36"
        },
      )
    }
  }
  box(c, 0, 99, 216, 23, "#041825b8")
  for j in 0..<14 {
    let i = j.to_double()
    polygon(
      c,
      [i * 19 - 21, 99, i * 19 - 20, 99, i * 28 - 78, 122, i * 28 - 79, 122],
      t + "30",
    )
  }
  for y in [99.0, 103.0, 110.0, 119.0] {
    box(c, 0, y, 216, 1, t + "34")
  }
  for x in [6.0, 201.0] {
    let edge = if x == 6 { 6.0 } else { 209.0 }
    box(c, x, 6, 9, 1, t)
    box(c, edge, 6, 1, 9, t)
    box(c, x, 115, 9, 1, t)
    box(c, edge, 107, 1, 9, t)
  }
  letters(c, "#" + two_digits(n), 12, 11, 1, t)
  layer
}

///|
fn target(c : Context, b : @engine.Player, color : String, t : Double) -> Unit {
  c.save()
  c.translate(px(b.x), px(-b.y - 33))
  let bright = if b.flash > 0 { cream } else { color }
  let wobble = if b.stun > 0 {
    @math.sin(t) * 0.1
  } else {
    @math.sin(t * 0.1) * 0.04
  }
  c.alpha(if b.stun > 0 || b.down > 0 { 1 } else { 0.74 })
  for
    item in [
      (24.0, study_ink),
      (22.0, bright),
      (20.0, study_ink),
      (15.0, bright),
      (10.0, study_ink),
      (6.0, cream),
    ] {
    disk(c, 0, 0, item.0, item.1)
  }
  for _ in 0..<4 {
    c.rotate(fx_pi * 0.5)
    box(c, px(wobble * 22) - 2, -29, 4, 10, bright)
  }
  c.restore()
}

///|
fn Study::render(self : Study, t : Double) -> Unit {
  let c = self.c
  let f = @engine.roster[self.id]
  let col = f.color
  c.draw(self.bg, 0, 0)
  for i in 0..<10 {
    let x = 22 + i * 37 % 172
    if x > 69 && x < 156 {
      continue
    }
    let y = (((132 + i * 47).to_double() - t * 0.37) % 107 + 107) % 107
    let k = (1.0 + @math.sin(i.to_double() + t * 0.07)) * 0.5
    c.alpha(0.2 + 0.8 * k)
    @scenery.spark(
      c.scene(),
      x.to_double(),
      y,
      if k > 0.85 {
        2
      } else {
        1
      },
      if i % 2 == 1 {
        cream
      } else {
        col
      },
      false,
    )
  }
  c.alpha(1)
  guard self.bout is Some(m) else {
    pedestal(c, 108, 106, 65, col)
    @scenery.shadow(c.scene(), 108, 106, r=43)
    let dx : Double = match f.id {
      "moonbit" => 9
      "swift" => 3
      "python" => 6
      "cpp" | "bash" => 4
      "lua" | "zig" | "go" | "ts" | "kotlin" => 5
      _ => 0
    }
    fighter(
      c,
      self.id,
      if t % 257 > 249 {
        "blink"
      } else {
        "idle"
      },
      (t / 8).floor().to_int(),
      108 + dx,
      106,
    )
    return
  }
  let a = m.players[0]
  let b = m.players[1]
  let scale = (191.0 / ((b.x - a.x).abs() + 127)).min(0.77)
  let eye = px(108.0 - (a.x + b.x) * 0.5 * scale)
  let n = if still() { 0.0 } else { self.fx.shake }
  pedestal(c, 108, 106, 99, col)
  let world = self.arena.ctx()
  world.clear(576, 288)
  world.save()
  world.translate(48, 216)
  @scenery.shadow(world.scene(), a.x, 0, r=37, dist=a.y)
  @scenery.shadow(world.scene(), b.x, 0, r=20, dist=b.y)
  self.fx.behind(world, m)
  target(world, b, col, t)
  self.fx.contact(world, a)
  fighter(
    world,
    a.id,
    @engine.animation(a, m),
    (self.fx.pose_time / 6).floor().to_int(),
    a.x,
    -a.y,
    dir=a.dir,
  )
  self.fx.front(world, m)
  world.restore()
  c.save()
  c.translate(eye + px(n * @math.cos(t * 3) * 0.4), 106)
  c.scale(scale, scale)
  c.draw(self.arena, -48, -216)
  c.restore()
  if !self.ex && @ui.language() == "zh" {
    if !headings.contains("skillTag") {
      headings["skillTag"] = han_text(@ui.t("skillTag"), 1, cream, cream, 0)
    }
    c.draw(headings["skillTag"], 174, 7)
  } else {
    letters(
      c,
      if self.ex {
        "EX"
      } else {
        @ui.t("skillTag")
      },
      201,
      11,
      1,
      if self.ex {
        "#ffe946"
      } else {
        cream
      },
      align="right",
    )
  }
}
