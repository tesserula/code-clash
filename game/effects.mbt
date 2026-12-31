///|
/// Effects age in display ticks, even while a hit freezes the fighters. Each
/// burst owns its seed, so a replay never depends on the draw rate or AI RNG.
priv struct Effects {
  mut tick : Int32
  mut pose_time : Double
  mut light : Double
  mut shake : Double
  mut pulse : Impulse?
  list : Array[Effect]
  ghosts : Array[Afterimage]
}

///|
priv enum EffectKind {
  Emblem(Int32, Double, Double)
  Contact(Bool)
  Debris(Int32)
  Charge
  Cast
}

///|
priv struct Effect {
  kind : EffectKind
  event : @engine.Event
  color : String
  seed : Double
  born : Int32
  life : Int32
}

///|
priv struct Afterimage {
  id : Int32
  pose : String
  x : Double
  y : Double
  dir : Int32
  born : Int32
}

///|
fn Effects::new() -> Effects {
  {
    tick: 0,
    pose_time: 0,
    light: 0,
    shake: 0,
    pulse: None,
    list: [],
    ghosts: [],
  }
}

///|
fn Effects::add(self : Effects, e : @engine.Event, m : @engine.Match) -> Unit {
  let attacker = m.players[e.side]
  let impact = e.name is ("hit" | "parry" | "block" | "break")
  let seed = (self.tick * 313 + e.side * 113).to_double() + e.x * 71
  if !m.training_target &&
    e.name == "hit" &&
    !e.light &&
    !e.armor &&
    e.damage > 9 {
    let p = m.players[1 - e.side]
    let victim = @engine.roster[p.id]
    let y = p.y + (if victim.id == "rust" { 64 } else { 83 })
    self.list.push({
      kind: Emblem(p.id, p.x, y),
      event: e,
      color: victim.color,
      seed,
      born: self.tick,
      life: 31,
    })
  }
  if impact || e.name == "wall" || e.slam {
    let pulse = Impulse::new(e, self.tick)
    // Simultaneous attacks share one camera. Prefer the strongest contact.
    match self.pulse {
      Some(last) if last.tick == self.tick && last.force > pulse.force => ()
      _ => self.pulse = Some(pulse)
    }
    self.shake = self.shake.max(pulse.force * 3.1)
    self.light = if !impact {
      0
    } else if e.finisher {
      0.12
    } else if e.ex {
      0.16
    } else if e.light {
      0.028
    } else {
      0.064
    }
  }
  let (kind, life) = match e.name {
    _ if impact => {
      // At full extension the leading foot must sit on top of the hit star.
      let under = e.name == "hit" &&
        !e.projectile &&
        e.style == "dash" &&
        (e.x - attacker.x).abs() > 50
      let life = if e.finisher {
        29
      } else if e.ex {
        26
      } else if e.light {
        15
      } else {
        21
      }
      (Contact(under), life)
    }
    "jump" | "land" | "wall" | "dash" =>
      (Debris(m.stage), if e.slam { 25 } else { 17 })
    "super" => (Charge, 27)
    "cast" => (Cast, 17)
    _ => return
  }
  self.list.push({
    kind,
    event: e,
    color: @engine.roster[attacker.id].color,
    seed,
    born: self.tick,
    life,
  })
}

///|
fn Effects::update(self : Effects, m : @engine.Match) -> Unit {
  self.tick += 1
  if m.freeze == 0 {
    self.pose_time += 1
  }
  self.shake *= 0.79
  self.light *= 0.57
  self.list.retain(f => self.tick - f.born < f.life)
  self.ghosts.retain(g => self.tick - g.born < 10)
  if self.tick % 3 == 0 {
    for p in m.players {
      let driving = match p.attack {
        Some(a) => a.drive != 0 && a.f >= a.start && a.f < a.start + a.active
        None => false
      }
      if p.dash != 0 || driving {
        self.ghosts.push({
          id: p.id,
          pose: if p.dash != 0 {
            "dash"
          } else {
            "rush"
          },
          x: p.x,
          y: p.y,
          dir: p.dir,
          born: self.tick,
        })
      }
    }
  }
}

///|
fn Effects::focus(
  self : Effects,
  c : Context,
  x : Double,
  y : Double,
  w : Double,
  h : Double,
  burst : Double,
) -> Unit {
  if burst <= 0 {
    return
  }
  guard self.pulse is Some(pulse) else { return }
  let r = @scenery.seeded(pulse.tick.to_double() * 93)
  c.save()
  c.alpha(burst)
  box(c, 0, 0, w, h, "#08061ea6")
  for i in 0..<43 {
    let a = i.to_double() * fx_tau / 43
    let near = 62.0 + r() * 91 + (1.0 - burst) * 123
    fx_ray(
      c,
      x,
      y,
      a,
      w.max(h) * 1.26,
      near,
      r() * 17 + 4,
      if i % 3 != 0 {
        "#ffae303c"
      } else {
        "#fff58c83"
      },
    )
  }
  c.restore()
}

///|
fn Effect::progress(self : Effect, tick : Int32) -> Double {
  1.0 - (self.life - (tick - self.born)).to_double() / self.life.to_double()
}

///|
fn fx_move(m : @engine.Match, p : @engine.Player) -> @engine.Move? {
  if m.phase == "ko" && m.end_frame < 7 {
    p.finish_move
  } else {
    p.attack
  }
}

///|
/// Pressure waves, afterimages and shield contours frame the silhouettes.
fn Effects::behind(self : Effects, c : Context, m : @engine.Match) -> Unit {
  for f in self.list {
    if f.kind is Contact(_) && f.event.name != "break" {
      f.pressure(c, f.progress(self.tick))
    }
  }
  for p in m.players {
    if fx_move(m, p) is Some(a) &&
      a.style == "dash" &&
      a.f >= a.start &&
      a.f < a.start + a.active + 3 {
      moon_trail(
        c,
        p.x,
        -p.y,
        p.dir.to_double(),
        (a.f - a.start).to_double() / a.active.to_double(),
      )
    }
  }
  for g in self.ghosts {
    let fade = if @engine.roster[g.id].id == "moonbit" { 0.016 } else { 0.043 }
    c.alpha((10 - self.tick + g.born).to_double() * fade)
    fighter(c, g.id, g.pose, 0, g.x, -g.y, dir=g.dir)
  }
  c.alpha(1)
  for p in m.players {
    if p.meter >= 100 {
      for n in 0..<7 {
        let z = ((self.tick + n * 19) % 60).to_double()
        let x = p.x + @math.cos(n.to_double() * 47 + z * 0.01) * 36
        box(
          c,
          x,
          -p.y - z,
          1.0 + z % 2,
          3,
          if z % 3 == 0 {
            fx_white
          } else {
            fx_yellow
          },
        )
      }
    }
    if p.guarding || p.armor != 0 {
      c.save()
      c.translate(px(p.x), -px(p.y + 31))
      c.scale(p.dir.to_double(), 1)
      c.alpha(0.34)
      let col = if p.armor != 0 {
        fx_yellow
      } else if p.parry != 0 {
        fx_white
      } else {
        fx_aqua
      }
      polygon(
        c,
        [20, -38, 37, -32, 46, -10, 46, 10, 37, 33, 19, 36, 29, 14, 29, -8],
        col,
      )
      c.alpha(1)
      polygon(
        c,
        [
          20, -38, 37, -32, 46, -10, 46, 10, 37, 33, 19, 36, 34, 29, 43, 9, 43, -10,
          34, -29,
        ],
        col,
      )
      c.restore()
    }
  }
}

///|
fn Effects::contact(self : Effects, c : Context, p : @engine.Player) -> Unit {
  for f in self.list {
    if f.kind is Contact(true) && f.event.side == p.side {
      f.impact(c, f.progress(self.tick))
    }
  }
}

///|
fn Effects::front(self : Effects, c : Context, m : @engine.Match) -> Unit {
  for p in m.players {
    if fx_move(m, p) is Some(a) &&
      a.f >= a.start &&
      a.f <= a.start + a.active + 3 {
      fx_strike(c, p, a)
    }
  }
  for b in m.bolts {
    spell(c, b, m)
  }
  for f in self.list {
    let t = f.progress(self.tick)
    let e = f.event
    match f.kind {
      Emblem(id, x, y) => fx_emblem(c, id, x, y, e.dir.to_double(), t)
      Contact(under) => {
        if !under && e.name != "break" {
          f.impact(c, t)
        }
        f.sparks(c, t)
      }
      Debris(stage) => f.debris(c, t, stage)
      Charge => {
        let r = @scenery.seeded(f.seed)
        for i in 0..<18 {
          fx_ray(
            c,
            e.x,
            -e.y,
            i.to_double() * 0.35,
            38.0 + t * 12,
            59.0 + r() * t * 63,
            1.0 + r() * 3,
            if i % 2 != 0 {
              fx_white
            } else {
              f.color
            },
          )
        }
      }
      Cast => {
        c.alpha(1.0 - t)
        fx_ring(
          c,
          e.x + e.dir.to_double() * 30,
          -e.y,
          3.0 + t * 31,
          f.color,
          width=2,
        )
        c.alpha(1)
      }
    }
  }
}
