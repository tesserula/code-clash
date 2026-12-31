///|
fn face(a : Player, b : Player) -> Int32 {
  if a.x <= b.x {
    1
  } else {
    -1
  }
}

///|
fn Player::timers(self : Player) -> Unit {
  if self.stun > 0 {
    self.stun -= 1
  }
  if self.blockstun > 0 {
    self.blockstun -= 1
  }
  if self.flash > 0 {
    self.flash -= 1
  }
  if self.inv > 0 {
    self.inv -= 1
  }
  if self.dash_cool > 0 {
    self.dash_cool -= 1
  }
  if self.cool > 0 {
    self.cool -= 1
  }
  if self.parry_cool > 0 {
    self.parry_cool -= 1
  }
  if self.parry > 0 {
    self.parry -= 1
  }
  if self.chain_time > 0 {
    self.chain_time -= 1
  }
  if self.combo_time > 0 {
    self.combo_time -= 1
  }
  if self.buf_time > 0 {
    self.buf_time -= 1
  }
  if self.down > 0 {
    self.down -= 1
  }
  if self.riposte > 0 {
    self.riposte -= 1
  }
  if self.combo_time == 0 {
    self.combo = 0
    self.combo_damage = 0
  }
  if self.chain_time == 0 {
    self.chain = 0
  }
  if self.buf_time == 0 {
    self.buffer = 0
  }
  self.hit_ago += 1
  if self.hit_ago > 22 {
    self.damage_bar = (self.damage_bar - 1.3).max(self.hp.to_double())
  }
}

///|
const ATTACKS : Int32 = LIGHT | HEAVY | SKILL | SUPER

///|
fn Match::control(self : Match, p : Player, b : Player, mask : Int32) -> Unit {
  p.timers()
  let edge = mask & p.previous.lnot()
  p.previous = mask
  let want = (if (mask & RIGHT) != 0 { 1 } else { 0 }) -
    (if (mask & LEFT) != 0 { 1 } else { 0 })
  if (edge & (JUMP | ATTACKS)) != 0 {
    p.buffer = if (edge & SUPER) != 0 {
      SUPER
    } else if (edge & SKILL) != 0 {
      SKILL
    } else if (edge & HEAVY) != 0 {
      HEAVY
    } else if (edge & LIGHT) != 0 {
      LIGHT
    } else {
      JUMP
    }
    p.buf_time = 10
  }
  // A held skill survives recovery but can only activate once per key press.
  if (p.buffer == SUPER && p.meter >= 100.0 && (mask & SUPER) != 0) ||
    (p.buffer == SKILL && p.cool == 0 && (mask & SKILL) != 0) {
    p.buf_time = 10
  }
  p.walk = 0
  if p.down > 0 || p.stun > 0 {
    p.guarding = false
    return
  }
  if p.blockstun > 0 {
    p.guarding = true
    return
  }
  if p.attack is None && p.dash == 0 {
    p.dir = face(p, b)
  }
  if p.dash > 0 {
    p.dash -= 1
    if p.dash > 0 {
      p.vx = p.last_dir.to_double() * 6.5
      return
    }
    p.vx *= 0.48
  }
  if p.attack is Some(m) {
    // A confirmed MoonBit kick can cancel into a chasing heavy.
    if m.style == "dash" &&
      m.kind == "skill" &&
      m.hit &&
      p.buffer == HEAVY &&
      p.y == 0.0 &&
      m.f >= m.hit_frame + 2 &&
      m.f <= m.hit_frame + 8 {
      let follow = self.begin(p, "heavy")
      p.attack = Some({ ..follow, start: 6, total: 29, pursuit: true, })
      return
    }
    let cancel = m.hit &&
      m.f >= m.start + 3 &&
      (m.kind == "jab" || m.kind == "hook")
    if !cancel || ((p.buffer & ATTACKS) == 0 && (mask & LIGHT) == 0) {
      return
    }
    if (p.buffer == SUPER && p.meter < 100.0) ||
      (p.buffer == SKILL && p.cool > 0) {
      return
    }
    p.attack = None
  }
  p.guarding = (mask & GUARD) != 0 && p.y <= 0.0
  if p.guarding {
    if (edge & GUARD) != 0 && p.parry_cool == 0 {
      p.parry = 6
      p.parry_cool = 30
    }
    p.buffer = 0
    return
  }
  p.grit = (p.grit + 0.43).min(100.0)
  if p.buffer == JUMP && p.y == 0.0 {
    p.vy = 8.6
    p.air_act = false
    p.buffer = 0
    self.tell("jump", p, y=0.0)
  }
  if !p.air_act {
    let mut action = if p.buffer != 0 {
      p.buffer
    } else if (mask & LIGHT) != 0 && p.chain != 0 {
      LIGHT
    } else {
      0
    }
    if action == SKILL && p.cool > 0 {
      if (edge & SKILL) != 0 {
        self.tell("locked", p, seconds=(p.cool + 59) / 60)
      }
      if p.cool > 9 {
        p.buffer = 0
      }
      action = 0
    }
    if action == SUPER && p.meter < 100.0 {
      self.tell("low", p)
      p.buffer = 0
      action = 0
    }
    if (action & ATTACKS) != 0 {
      let airborne = p.y > 0.0 || p.vy > 0.0
      let kind = match action {
        SUPER => "super"
        SKILL => "skill"
        HEAVY => if airborne { "dive" } else { "heavy" }
        _ => if airborne { "air" } else { ["jab", "hook", "finish"][p.chain] }
      }
      ignore(self.begin(p, kind))
      if airborne {
        p.air_act = true
      }
      return
    }
  }
  if want != 0 {
    if (edge & (LEFT | RIGHT)) != 0 && p.y == 0.0 && p.vy <= 0.0 {
      if p.last_dir == want && self.frame - p.last_tap <= 13 && p.dash_cool == 0 {
        p.dash = 10
        p.dash_cool = 31
        p.vx = want.to_double() * 6.5
        p.inv = 4
        self.tell("dash", p)
        p.last_tap = -100
        return
      }
      p.last_tap = self.frame
      p.last_dir = want
    }
    p.walk = want
    let speed = (if p.y > 0.0 { 2.67 } else { 2.55 }) *
      roster[p.id].speed *
      (if want != p.dir { 0.84 } else { 1.0 })
    p.vx = want.to_double() * speed
  }
}

///|
fn Match::begin(self : Match, p : Player, kind : String) -> Move {
  let spec = match kind {
    "skill" | "super" => ability(roster[p.id].style, kind == "super")
    _ => normal_attack(kind)
  }
  p.attack = Some(spec)
  p.buffer = 0
  p.guarding = false
  p.parry = 0
  if p.y == 0.0 {
    p.vx *= 0.2
  }
  if p.riposte > 0 && p.y == 0.0 && kind == "jab" {
    p.vx = p.dir.to_double() * 3.25
  }
  if kind == "skill" {
    p.cool = if self.practice { 30 } else { spec.cool }
    p.cool_max = p.cool
    if spec.style == "ram" {
      p.armor = 1
    }
  }
  if kind == "super" {
    p.meter = 0.0
    p.inv = spec.start + 4
    self.charge_time = 27
    self.charge = p.side
    self.stats[p.side].supers += 1
    self.tell("super", p)
  }
  spec
}

///|
fn Match::advance_move(self : Match, p : Player, b : Player) -> Unit {
  guard p.attack is Some(m) else { return }
  m.f += 1
  if m.f > m.total {
    p.attack = None
    p.armor = 0
    return
  }
  if m.style == "" {
    let d = p.dir.to_double()
    if m.f == m.start {
      self.tell("swing", p, kind=m.kind)
      if p.y == 0.0 {
        p.vx = d * (if m.kind == "heavy" { 3.8 } else { 2.0 })
      }
      if m.kind == "dive" {
        p.vy = p.vy.min(-4.0)
      }
    }
    if m.pursuit && m.f <= m.start {
      p.vx = d * ((b.x - p.x) * d - 63.0).clamp(min=0.0, max=8.6)
    }
    return
  }
  if m.f == m.start {
    self.tell("cast", p, style=m.style, ex=m.ultimate)
    if !is_melee(m.style) {
      self.cast(p, b, m)
    }
    if m.style == "upper" {
      p.vy = 6.8
    }
    if m.style == "zig" {
      p.vy = 6.93
    }
    if m.style == "blink" {
      let behind = b.x + p.dir.to_double() * 59.0
      self.tell("dash", p)
      p.x = if behind > 32.0 && behind < ARENA_WIDTH - 32.0 {
        behind
      } else {
        b.x - p.dir.to_double() * 57.0
      }
      p.dir = face(p, b)
    }
  }
  if m.f >= m.start && m.f < m.start + m.active && m.drive != 0.0 {
    if m.style == "steam" && m.f > m.start && (m.f - m.start) % 6 == 0 {
      m.struck = false
    }
    p.vx = if m.struck {
      0.45 * p.dir.to_double()
    } else {
      m.drive * p.dir.to_double() * (if m.ultimate { 1.33 } else { 1.0 })
    }
    if m.style == "zig" && m.f - m.start == 8 {
      p.vy = -6.25
    }
  }
}
