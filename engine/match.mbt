///|
/// Advance one fixed 1/60 s step. Freeze and cut-ins stall gameplay clocks,
/// including cooldowns and the round timer, without stalling frame numbers.
pub fn Match::tick(self : Match, left_mask : Int32, right_mask : Int32) -> Unit {
  if self.phase == "done" {
    return
  }
  self.frame += 1
  if self.charge_time > 0 {
    self.charge_time -= 1
    if self.charge_time == 0 {
      self.charge = -1
    }
    return
  }
  if self.freeze > 0 {
    self.freeze -= 1
    return
  }
  if self.phase == "intro" {
    self.countdown -= 1
    if self.countdown <= 0 {
      self.skip_intro()
    } else if self.countdown == 33 {
      self.tell("bell", self.players[0])
    }
    return
  }
  if self.phase == "ko" {
    self.finish_step()
    return
  }
  let one = self.players[0]
  let two = self.players[1]
  let second = if self.practice {
    match self.dummy {
      1 => GUARD
      2 => self.ai(two, one)
      _ => right_mask
    }
  } else if self.mode != "versus" {
    self.ai(two, one)
  } else {
    right_mask
  }
  self.contacts.clear()
  self.control(one, two, left_mask)
  self.control(two, one, second)
  self.advance_move(one, two)
  self.advance_move(two, one)
  self.motion(one)
  self.motion(two)
  separate(one, two)
  // Gather every attack before resolving them. This also allows double KOs.
  self.melee(one, two)
  self.melee(two, one)
  self.bolts.retain(p => self.advance_spell(p))
  for contact in self.contacts {
    let (source, target, hit) = contact
    self.resolve(source, target, hit)
  }
  if self.practice {
    for p in self.players {
      p.meter = 100.0
      if p.hp <= 0 || p.hit_ago >= 105 {
        p.hp = p.max
        p.damage_bar = p.max.to_double()
      }
    }
  } else {
    self.left -= 1
    if one.hp <= 0 || two.hp <= 0 || self.left <= 0 {
      self.conclude()
    }
  }
}

///|
fn Match::finish_step(self : Match) -> Unit {
  self.end_frame += 1
  for p in self.players {
    if self.end_frame > 9 {
      p.damage_bar = (p.damage_bar - 3.0).max(p.hp.to_double())
    }
    p.flash = 0
    if p.hp <= 0 {
      // Show the first frames of the launch at half speed.
      if self.end_frame > 14 || self.end_frame % 2 == 1 {
        self.motion(p)
      }
    } else {
      p.y = (p.y - 5.0).max(0.0)
    }
  }
  if self.end_frame >= 112 {
    if self.wins.any(n => n >= self.goal) {
      self.phase = "done"
      self.tell("done", self.players[self.winner])
    } else {
      self.new_round(false)
    }
  }
}

///|
fn Match::conclude(self : Match) -> Unit {
  let a = self.players[0]
  let b = self.players[1]
  for p in self.players {
    p.finish_pose = animation(p, self)
    p.finish_move = p.attack
  }
  self.phase = "ko"
  self.end_frame = 0
  self.reason = if a.hp <= 0 || b.hp <= 0 { "ko" } else { "timeout" }
  // Compare health percentages without rounding.
  let diff = a.hp * b.max - b.hp * a.max
  self.winner = if diff > 0 { 0 } else if diff < 0 { 1 } else { -1 }
  if self.winner >= 0 {
    self.wins[self.winner] += 1
  }
  self.bolts.clear()
  self.freeze = self.freeze.max(if self.reason == "ko" { 13 } else { 7 })
  self.charge = -1
  self.charge_time = 0
  for p in self.players {
    p.attack = None
    p.guarding = false
    p.walk = 0
    p.stun = 0
    p.inv = 0
    p.down = 0
    p.vx = 0.0
    if p.hp <= 0 {
      p.vy = 6.5
      p.vx = -p.dir.to_double() * 4.6
    }
  }
  self.tell("ko", self.players[self.winner.max(0)], reason=self.reason)
}

///|
fn Match::motion(self : Match, p : Player) -> Unit {
  let projected = p.x + p.vx
  p.x = projected.clamp(min=32.0, max=ARENA_WIDTH - 32.0)
  if p.x != projected &&
    p.y > 3.0 &&
    (p.hp <= 0 || p.stun != 0) &&
    p.vx.abs() > 2.6 &&
    !p.wall {
    p.wall = true
    self.tell(
      "wall",
      p,
      x=if p.x == 32.0 { 4.0 } else { ARENA_WIDTH - 4.0 },
      dir=if p.x == 32.0 { 1 } else { -1 },
      speed=p.vx.abs(),
    )
  }
  p.vx *= if p.y > 0.0 { 0.938 } else if p.stun != 0 { 0.84 } else { 0.72 }
  if p.vx.abs() < 0.1 {
    p.vx = 0.0
  }
  if p.y > 0.0 || p.vy != 0.0 {
    p.y += p.vy
    p.vy -= 0.415
    if p.y <= 0.0 {
      let speed = p.vy.abs()
      p.y = 0.0
      p.vy = 0.0
      p.wall = false
      p.air_act = false
      if p.stun > 2 && p.hp > 0 {
        p.down = 9
        p.inv = 14
        p.stun = 0
      }
      self.tell(
        "land",
        p,
        y=0.0,
        speed~,
        slam=p.down != 0 || p.hp == 0 || p.launched,
      )
      p.launched = false
    }
  }
}

///|
fn separate(a : Player, b : Player) -> Unit {
  let dx = b.x - a.x
  if dx.abs() >= 49.0 || (a.y - b.y).abs() > 60.0 {
    return
  }
  let half_gap = if dx < 0.0 { -24.5 } else { 24.5 }
  let center = ((a.x + b.x) / 2.0).clamp(min=56.5, max=ARENA_WIDTH - 56.5)
  a.x = center - half_gap
  b.x = center + half_gap
}

///|
fn Match::melee(self : Match, a : Player, b : Player) -> Unit {
  guard a.attack is Some(m) else { return }
  if m.reach == 0.0 ||
    m.struck ||
    m.f < m.start ||
    m.f >= m.start + m.active ||
    b.inv > 0 {
    return
  }
  let dx = (b.x - a.x) * a.dir.to_double()
  let vert = b.y - a.y
  let max_up = if m.style == "steam" {
    102.0
  } else if m.style == "upper" || m.kind == "heavy" {
    80.0
  } else {
    52.0
  }
  if dx < -12.0 || dx > m.reach || vert > max_up || vert < -53.0 {
    return
  }
  let light = m.kind == "jab" || m.kind == "hook"
  m.struck = true
  m.count += 1
  let multiplier = if !m.ultimate {
    1.0
  } else if m.style == "steam" {
    1.72
  } else {
    1.94
  }
  self.contacts.push(
    (
      a,
      b,
      {
        damage: m.power * multiplier,
        lift: m.lift + (if m.ultimate { 1.3 } else { 0.0 }),
        knock: if light {
          1.7
        } else if m.style == "steam" {
          1.3
        } else if m.ultimate {
          8.0
        } else {
          5.4
        },
        stun: if light {
          16
        } else if m.style == "steam" {
          10
        } else {
          21
        },
        skill: m.style != "",
        ex: m.ultimate,
        dir: a.dir,
        light,
        attack: Some(m),
        projectile: false,
      },
    ),
  )
}

///|
fn Match::resolve(self : Match, a : Player, b : Player, hit : Hit) -> Unit {
  if b.inv > 0 || b.hp <= 0 {
    return
  }
  let dir = hit.dir
  let d = dir.to_double()
  let x = b.x - d * 20.0
  let y = b.y + 34.0
  let projectile = hit.projectile
  if b.guarding && b.parry > 0 {
    b.parry = 0
    b.meter = (b.meter + 22.0).min(100.0)
    b.grit = (b.grit + 25.0).min(100.0)
    b.riposte = 25
    if !projectile {
      a.stun = 20
      a.vx = -d * 1.55
      a.attack = None
      a.armor = 0
    }
    self.freeze = self.freeze.max(6)
    b.inv = 6
    self.stats[b.side].parries += 1
    self.tell("parry", b, x~, y~, dir~, projectile~)
    return
  }
  let mut stun = hit.stun
  if b.guarding {
    b.grit -= if hit.ex {
      53.0
    } else if hit.light {
      13.0
    } else if hit.skill {
      24.0
    } else {
      31.0
    }
    if b.grit > 0.0 {
      b.vx = d * hit.knock * 0.63
      b.blockstun = if hit.light { 7 } else { 11 }
      let chip = if hit.skill {
        (hit.damage * 0.14).floor().to_int()
      } else {
        0
      }
      b.hp = (b.hp - chip).max(1)
      b.meter = (b.meter + 6.0).min(100.0)
      a.meter = (a.meter + 3.0).min(100.0)
      b.hit_ago = 0
      self.stats[b.side].blocks += 1
      self.freeze = self.freeze.max(3)
      self.tell("block", b, x~, y~, dir~, projectile~)
      return
    }
    b.guarding = false
    b.grit = 68.0
    stun = 34
    self.tell("break", b, x~, y~, dir~, projectile~)
  }
  let armor = b.armor > 0 && !hit.ex
  if armor {
    b.armor -= 1
  } else {
    b.armor = 0
    b.attack = None
    b.dash = 0
    b.chain = 0
    b.stun = stun
    b.walk = 0
    b.vx = d * hit.knock
    if b.y == 0.0 && hit.lift < 1.0 {
      b.vy = 0.0
    } else {
      b.vy = hit.lift.max(if b.y > 0.0 { 1.2 } else { 0.0 })
      b.launched = true
    }
  }
  let factor = (1.0 - a.combo.to_double() * 0.081).max(0.53)
  let raw = hit.damage *
    roster[a.id].power *
    factor *
    (if a.riposte != 0 { 1.25 } else { 1.0 }) *
    (if armor { 0.47 } else { 1.0 })
  let damage = raw.round().to_int().clamp(min=1, max=b.hp)
  a.riposte = 0
  b.hp -= damage
  b.flash = 6
  b.hit_ago = 0
  b.combo = 0
  b.combo_time = 0
  b.combo_damage = 0
  if hit.attack is Some(m) {
    m.hit = true
    m.hit_frame = m.f
    a.chain = match m.kind {
      "jab" => 1
      "hook" => 2
      _ => 0
    }
    a.chain_time = 28
  }
  if roster[a.id].style == "drain" && hit.skill {
    a.hp = (a.hp + (damage.to_double() * 0.42).round().to_int()).min(a.max)
  }
  let gain = if hit.ex { 0.0 } else { damage.to_double() * 1.22 + 3.0 }
  a.meter = (a.meter + gain).min(100.0)
  b.meter = (b.meter + damage.to_double() * 0.73 + 1.0).min(100.0)
  a.combo += 1
  a.combo_time = 40
  a.combo_damage += damage
  let stats = self.stats[a.side]
  stats.damage += damage
  stats.hits += 1
  stats.combo = stats.combo.max(a.combo)
  let hitstop = if hit.ex {
    10
  } else if hit.light {
    4
  } else if hit.damage < 9.0 {
    3
  } else {
    7
  }
  self.freeze = self.freeze.max(hitstop)
  self.tell(
    "hit",
    a,
    x~,
    y~,
    dir~,
    projectile~,
    kind=hit.attack.map_or("", m => m.kind),
    style=hit.attack.map_or("", m => m.style),
    lift=hit.lift,
    finisher=!self.practice && b.hp <= 0,
    damage~,
    light=hit.light,
    skill=hit.skill,
    ex=hit.ex,
    armor~,
    combo=a.combo,
  )
}

///|
/// Return the sprite pose without mutating simulation state.
pub fn animation(p : Player, game : Match) -> String {
  if game.phase == "ko" || game.phase == "done" {
    if game.reason == "ko" && game.end_frame < 7 && p.hp > 0 {
      return p.finish_pose
    }
    if game.winner == p.side {
      return if game.reason == "ko" && game.end_frame < 13 {
        "recover"
      } else {
        "win"
      }
    }
    if p.hp <= 0 {
      return if p.y > 0.0 || game.end_frame < 3 { "hurt" } else { "ko" }
    }
    return "guard"
  }
  if p.down != 0 {
    return "ko"
  }
  if p.stun != 0 {
    return "hurt"
  }
  if p.guarding {
    return "guard"
  }
  if p.dash != 0 {
    return "dash"
  }
  if p.attack is Some(m) {
    if m.f < m.start {
      if m.ultimate {
        return "charge"
      }
      if m.start >= 8 && m.f < 4 {
        return "wind"
      }
      return if m.kind == "heavy" || m.kind == "finish" || m.style != "" {
        "coil"
      } else {
        "wind"
      }
    }
    if m.f < m.start + m.active + 3 {
      if m.style != "" {
        return if m.drive != 0.0 { "rush" } else { "cast" }
      }
      return match m.kind {
        "jab" => "punch"
        "hook" => "hook"
        "heavy" | "finish" => "smash"
        _ => "kick"
      }
    }
    if p.y == 0.0 {
      if m.f < m.start + m.active + 7 {
        return "follow"
      }
      if m.f <= m.total - 2 {
        return "recover"
      }
    }
  }
  if p.y > 0.0 {
    return if p.vy > 0.0 { "jump" } else { "fall" }
  }
  if p.walk != 0 {
    return "walk"
  }
  if (game.frame + p.side * 53) % 239 > 232 {
    "blink"
  } else {
    "idle"
  }
}
