///|
/// Use a fixed 32-bit recurrence for portable input and AI replays.
pub fn seeded(seed : Int32) -> () -> Double {
  let mut state = seed.reinterpret_as_uint()
  fn() {
    state = 1664525U * state + 1013904223U
    state.to_double() / 4294967296.0
  }
}

///|
/// Decision distance includes travel during forward dashes and teleports.
fn preferred_range(style : String) -> Double {
  match style {
    "dash" => 205.0
    "ram" => 169.0
    "zig" => 193.0
    "blink" => 315.0
    "upper" => 123.0
    "slash" => 128.0
    "steam" => 120.0
    "tri" => 195.0
    "steps" => 234.0
    "delay" => 340.0
    _ => 370.0
  }
}

///|
/// CPU fighters feed exactly the same input masks into the simulation as
/// human players. Decisions are held for several frames based on difficulty.
pub fn Match::ai(self : Match, a : Player, b : Player) -> Int32 {
  let bot = a.bot
  let rand = self.random
  let lvl = self.level
  let distance = (a.x - b.x).abs()
  let toward = if face(a, b) > 0 { RIGHT } else { LEFT }
  let away = if toward == RIGHT { LEFT } else { RIGHT }
  if bot.wait > 0 {
    bot.wait -= 1
  }
  if a.stun > 0 || a.down > 0 {
    bot.mask = 0
    bot.think = bot.think.min(5)
    return 0
  }
  if bot.think > 0 {
    bot.think -= 1
    return bot.mask
  }
  bot.think = [15, 9, 5][lvl] +
    (rand() * [12.0, 10.0, 7.0][lvl]).floor().to_int()
  bot.mask = 0
  let melee_danger = b.attack is Some(m) &&
    distance < 115.0 &&
    m.f <= m.start + m.active
  let shot = self.bolts.search_by(p => {
    p.owner == b.side &&
    p.delay < 10 &&
    (p.x - a.x).abs() - p.r < [35.0, 55.0, 68.0][lvl] &&
    (p.y + p.vy.min(0.0) * 4.0 - a.y - 32.0).abs() < p.h + 35.0
  })
  if (melee_danger || shot is Some(_)) &&
    a.attack is None &&
    rand() < [0.16, 0.42, 0.69][lvl] &&
    a.grit > 20.0 {
    if shot is Some(i) && self.bolts[i].vy > -3.0 && rand() < 0.37 {
      bot.mask = toward
      return toward | JUMP
    }
    bot.mask = GUARD
    return GUARD
  }
  if a.attack is Some(m) {
    if m.style == "dash" &&
      m.hit &&
      !m.ultimate &&
      rand() < [0.1, 0.38, 0.8][lvl] {
      return HEAVY
    }
    if m.hit &&
      (m.kind == "jab" || m.kind == "hook") &&
      rand() < [0.23, 0.64, 0.91][lvl] {
      bot.think = 6
      if distance < 91.0 {
        return if rand() < 0.29 { HEAVY } else { LIGHT }
      }
    }
    bot.think = bot.think.min(4)
    return 0
  }
  if b.attack is Some(m) &&
    distance < 111.0 &&
    m.f >= m.start + m.active &&
    bot.wait <= 0 &&
    rand() < [0.2, 0.5, 0.83][lvl] {
    bot.wait = [44, 32, 20][lvl]
    return if distance <= 80.0 { LIGHT } else { HEAVY }
  }
  let style = roster[a.id].style
  let close = is_melee(style)
  let reach = preferred_range(style)
  let ex_reach = if close { reach + 12.0 } else { reach.min(330.0) }
  if a.meter >= 100.0 && distance < ex_reach && rand() < 0.74 {
    return SUPER
  }
  if bot.wait <= 0 {
    let min_range = if close { 22.0 } else { 68.0 }
    if a.cool == 0 &&
      distance < reach &&
      distance > min_range &&
      rand() < [0.32, 0.58, 0.81][lvl] {
      bot.wait = [39, 28, 19][lvl]
      return SKILL
    }
    if distance < (if lvl == 2 { 95.0 } else { 90.0 }) &&
      (a.y - b.y).abs() < 70.0 {
      bot.wait = [40, 28, 17][lvl] +
        (rand() * [28.0, 22.0, 11.0][lvl]).floor().to_int()
      if rand() < [0.63, 0.84, 0.97][lvl] {
        return if distance > 79.0 || rand() < 0.33 { HEAVY } else { LIGHT }
      }
    }
  }
  if distance > 78.0 {
    if rand() < [0.72, 0.91, 0.98][lvl] {
      bot.mask = toward
    }
    if distance > 120.0 && distance < 240.0 && a.y == 0.0 && rand() < 0.14 {
      return bot.mask | JUMP
    }
  } else if rand() < 0.39 && a.x > 66.0 && a.x < 414.0 {
    bot.mask = away
  } else if rand() < [0.06, 0.25, 0.39][lvl] {
    bot.mask = GUARD
  }
  bot.mask
}
