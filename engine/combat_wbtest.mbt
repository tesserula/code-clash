///|
fn versus(
  first~ : Int32 = 0,
  second~ : Int32 = 7,
  distance~ : Double = 74.0,
) -> Match {
  let m = Match::new(first, second, "versus", 1, skip_intro=true)
  m.players[0].x = 135.0
  m.players[1].x = 135.0 + distance
  m
}

///|
fn frames(m : Match, n : Int32, a~ : Int32 = 0, b~ : Int32 = 0) -> Unit {
  for _ in 0..<n {
    m.tick(a, b)
  }
}

///|
fn until(m : Match, condition : () -> Bool) -> Unit raise {
  for _ in 0..<360 {
    if condition() {
      return
    }
    m.tick(0, 0)
  }
  fail("The expected state was not reached within 360 frames.")
}

///|
test "24 fighters have independent move profiles" {
  assert_true(roster.length() == 24)
  for i, f in roster {
    for j in 0..<i {
      let b = roster[j]
      assert_true(
        f.id != b.id &&
        f.name != b.name &&
        f.style != b.style &&
        f.code != b.code,
      )
    }
    assert_true(f.power * f.speed * f.life > 0.85)
    let spec = ability(f.style, false)
    assert_true(spec.total > spec.active + spec.start)
    assert_true(is_melee(f.style) == (spec.reach > 0.0))
  }
}

///|
test "normal attack windup, range and hit stop" {
  let m = versus()
  let a = m.players[0]
  let b = m.players[1]
  m.tick(LIGHT, 0)
  assert_true(animation(a, m) == "wind")
  frames(m, 3)
  assert_true(b.hp == b.max)
  m.tick(0, 0)
  assert_true(b.max - b.hp == 6)
  assert_true(animation(a, m) == "punch" && animation(b, m) == "hurt")
  let time = m.left
  let x = b.x
  frames(m, m.freeze)
  assert_true(m.left == time && b.x == x)
  frames(m, 60)
  assert_true(m.stats[0].hits == 1 && m.stats[0].damage == 6)
  assert_true(b.hp.to_double() == b.damage_bar)
  let far = versus(first=8, second=3, distance=120.0)
  frames(far, 70, a=LIGHT)
  assert_true(far.stats[0].hits == 0 && far.players[0].attack is None)
}

///|
test "a confirmed hold stops after three hits" {
  let m = versus()
  frames(m, 125, a=LIGHT)
  assert_true(m.stats[0].combo == 3 && m.stats[0].hits == 3)
  assert_true(m.players[0].attack is None && m.players[0].combo == 0)
}

///|
test "jab can cancel into heavy or skill" {
  for next in [HEAVY, SKILL] {
    let m = versus(second=8, distance=65.0)
    m.tick(LIGHT, 0)
    frames(m, 8)
    m.tick(next, 0)
    frames(m, 50)
    assert_true(m.stats[0].combo >= 2 && m.stats[0].damage > 13)
  }
}

///|
test "guard blocks, parries, and breaks when depleted" {
  let m = versus()
  frames(m, 9, b=GUARD)
  m.tick(HEAVY, GUARD)
  frames(m, 17, b=GUARD)
  assert_true(m.stats[1].blocks == 1)
  assert_true(m.players[1].hp == m.players[1].max && m.players[1].grit < 100.0)
  let perfect = versus()
  frames(perfect, 6, a=LIGHT, b=GUARD)
  assert_true(perfect.stats[1].parries == 1 && perfect.players[0].stun > 0)
  assert_true(perfect.players[1].meter >= 20.0)
  let turtle = versus()
  frames(turtle, 10, b=GUARD)
  turtle.players[1].grit = 18.0
  turtle.tick(HEAVY, GUARD)
  frames(turtle, 17, b=GUARD)
  assert_true(turtle.stats[0].damage > 0)
  assert_true(turtle.drain().any(e => e.name == "break"))
}

///|
test "defensive reversal grants one brief damage advantage" {
  let m = versus()
  m.tick(LIGHT, GUARD)
  frames(m, 10, b=GUARD)
  m.tick(0, LIGHT)
  frames(m, 7)
  assert_true(m.stats[1].parries == 1 && m.stats[1].damage > 6)
  assert_true(m.players[1].riposte == 0)
}

///|
test "jumps, side changes, double taps and arena constraints" {
  let m = versus(first=3, second=13, distance=55.0)
  m.tick(RIGHT | JUMP, 0)
  assert_true(m.players[0].y > 0.0)
  frames(m, 48, a=RIGHT)
  assert_true(m.players[0].x > m.players[1].x)
  assert_true(m.players[0].dir == -1 && m.players[0].y == 0.0)
  m.tick(0, 0)
  m.tick(RIGHT, 0)
  m.tick(0, 0)
  m.tick(RIGHT, 0)
  assert_true(m.players[0].dash > 0)
  frames(m, 240, a=RIGHT, b=LEFT)
  assert_true(m.players[0].x == 448.0 && m.players[1].x == 32.0)
  frames(m, 230, a=LEFT, b=RIGHT)
  assert_true(m.players[0].x - m.players[1].x >= 49.0)
}

///|
test "every special hits in both directions and expires" {
  for i, f in roster {
    for reverse in [false, true] {
      let m = versus(first=i, second=0, distance=75.0)
      if reverse {
        m.players[0].x = 210.0
        m.players[1].x = 135.0
      }
      m.tick(SKILL, 0)
      assert_true(m.players[0].cool > 0)
      frames(m, 229)
      assert_true(m.stats[0].damage >= 8, msg=f.name)
      assert_true(m.drain().filter(e => e.name == "cast").length() == 1)
      assert_true(m.bolts.is_empty() && m.players[0].cool == 0)
    }
  }
}

///|
test "supers cost a full meter and outdamage regular skills at close range" {
  for i, f in roster {
    let m = versus(first=i, second=0, distance=75.0)
    let reg = versus(first=i, second=0, distance=75.0)
    m.tick(SUPER, 0)
    assert_true(m.players[0].attack is None)
    assert_true(m.drain().any(e => e.name == "low"))
    m.players[0].meter = 100.0
    m.tick(0, 0)
    m.tick(SUPER, 0)
    reg.tick(SKILL, 0)
    assert_true(m.players[0].meter == 0.0)
    assert_true(m.charge == 0 && m.charge_time > 0)
    frames(m, 245)
    frames(reg, 245)
    assert_true(m.stats[0].damage > reg.stats[0].damage, msg=f.name)
    assert_true(m.stats[0].supers == 1 && m.charge == -1 && m.bolts.is_empty())
  }
}

///|
test "48 fighter guide positions let each demonstration hit the target" {
  for i, f in roster {
    let reach = match f.style {
      "dash" => 149.0
      "ram" => 138.0
      "zig" => 145.0
      "blink" => 145.0
      "upper" => 93.0
      "slash" => 103.0
      "steam" => 88.0
      "steps" => 103.0
      _ => 153.0
    }
    for button in [SKILL, SUPER] {
      let m = versus(first=i, second=23)
      m.players[0].x = 122.0
      m.players[1].x = 122.0 + reach
      m.players[0].meter = 100.0
      frames(m, 9)
      m.tick(button, 0)
      frames(m, if button == SKILL { 109 } else { 141 })
      assert_true(m.stats[0].hits > 0, msg=f.name)
    }
  }
}

///|
test "cooldown, boomerang, lifesteal, teleport, armor and delayed attacks" {
  let m = versus(second=8, distance=198.0)
  m.tick(SKILL, 0)
  frames(m, 55)
  m.tick(SKILL, 0)
  frames(m, 80)
  assert_true(m.stats[0].hits == 2)
  assert_true(m.drain().any(e => e.name == "locked"))
  let ruby = versus(first=13, second=8, distance=176.0)
  ruby.players[0].hp = 62
  ruby.tick(SKILL, 0)
  frames(ruby, 55)
  assert_true(ruby.players[0].hp > 62)
  let kotlin = versus(first=11, second=8, distance=178.0)
  kotlin.tick(SKILL, 0)
  frames(kotlin, 22)
  assert_true(
    kotlin.players[0].x > kotlin.players[1].x && kotlin.players[0].dir == -1,
  )
  let ram = versus(first=8, second=3, distance=68.0)
  ram.tick(SKILL, LIGHT)
  frames(ram, 25)
  assert_true(ram.drain().any(e => e.name == "hit" && e.armor))
  assert_true(ram.stats[0].damage > 0)
  let js = versus(first=2, second=8, distance=176.0)
  js.tick(SKILL, 0)
  frames(js, 28)
  assert_true(js.stats[0].damage == 0)
  frames(js, 20)
  assert_true(js.stats[0].damage > 0)
  let dodge = versus(first=2, second=8, distance=176.0)
  dodge.tick(SKILL, 0)
  frames(dodge, 14)
  frames(dodge, 64, b=LEFT)
  assert_true(dodge.stats[0].hits == 0)
}

///|
test "knockouts, simultaneous KOs, rounds, training and timeout" {
  let duel = versus()
  for n in 1..<=2 {
    duel.skip_intro()
    let a = duel.players[0]
    let b = duel.players[1]
    a.x = b.x - 60.0
    b.hp = 1
    duel.tick(LIGHT, 0)
    until(duel, fn() { duel.phase == "ko" })
    assert_true(duel.wins[0] == n && duel.winner == 0)
    until(duel, fn() { duel.phase != "ko" })
  }
  assert_true(duel.phase == "done")
  let double_ko = versus()
  for p in double_ko.players {
    p.hp = 1
  }
  double_ko.tick(LIGHT, LIGHT)
  frames(double_ko, 10)
  assert_true(double_ko.winner == -1 && double_ko.wins == [0, 0])
  let draw = versus()
  frames(draw, ROUND_FRAMES)
  assert_true(draw.winner == -1 && draw.reason == "timeout")
  let timeout = versus()
  timeout.players[0].hp -= 1
  timeout.left = 1
  timeout.tick(0, 0)
  assert_true(timeout.winner == 1)
  let practice = Match::new(0, 7, "training", 1, skip_intro=true)
  practice.players[1].hp = 3
  practice.tick(SUPER, 0)
  frames(practice, ROUND_FRAMES + 40)
  assert_true(practice.phase == "fight" && practice.left == ROUND_FRAMES)
  assert_true(
    practice.players[1].hp == practice.players[1].max &&
    practice.players[0].meter == 100.0,
  )
}

///|
test "one held super survives recovery without repeating in training" {
  let m = Match::new(0, 7, "training", 1, skip_intro=true)
  m.tick(HEAVY, 0)
  frames(m, 166, a=SUPER)
  assert_true(m.stats[0].supers == 1)
}

///|
test "MoonBit can chase a confirmed kick near maximum range, but not a block" {
  for distance in [50.0, 80.0, 99.0, 123.0, 155.0, 180.0, 215.0] {
    for delay in [0, 3, 6, 8] {
      let m = versus(first=7, second=0, distance~)
      m.tick(SKILL, 0)
      until(m, fn() { m.players[0].attack is Some(a) && a.hit })
      frames(m, m.freeze + delay)
      m.tick(HEAVY, 0)
      frames(m, 45)
      assert_true(m.stats[0].combo == 2)
    }
  }
  let blocked = versus(first=7, second=0, distance=111.0)
  frames(blocked, 8, b=GUARD)
  blocked.tick(SKILL, GUARD)
  for _ in 0..<20 {
    if blocked.stats[1].blocks != 0 {
      break
    }
    blocked.tick(0, GUARD)
  }
  assert_true(blocked.stats[1].blocks == 1)
  frames(blocked, blocked.freeze)
  blocked.tick(HEAVY, GUARD)
  frames(blocked, 8)
  assert_true(blocked.players[0].attack is Some(m) && m.kind == "skill")
  assert_true(blocked.stats[0].combo == 0)
}

///|
test "Zig clears PHP ground wave and punishes on descent" {
  let m = versus(first=15, second=12, distance=170.0)
  m.tick(0, SKILL)
  frames(m, 9)
  m.tick(SKILL, 0)
  until(m, fn() { m.bolts.any(p => (p.x - m.players[0].x).abs() < 8.0) })
  assert_true(m.players[0].y > 30.0)
  frames(m, 80)
  assert_true(m.stats[1].hits == 0 && m.stats[0].hits > 0)
}

///|
fn swing(key : Int32, life~ : Int32 = 120, x~ : Double = 103.0) -> Match {
  let m = versus()
  m.players[0].x = x
  m.players[1].x = x + 74.0
  m.players[1].hp = life
  m.tick(key, 0)
  for _ in 0..<26 {
    if m.freeze != 0 {
      break
    }
    m.tick(0, 0)
  }
  m
}

///|
test "freeze reflects impact strength and recovery has distinct poses" {
  let light = swing(LIGHT)
  let heavy = swing(HEAVY)
  let finisher = swing(HEAVY, life=4)
  assert_true(light.drain().any(e => e.name == "hit" && e.light))
  assert_true(heavy.drain().any(e => e.name == "hit" && e.kind == "heavy"))
  assert_true(finisher.drain().any(e => e.name == "hit" && e.finisher))
  assert_true(light.freeze < heavy.freeze && heavy.freeze < finisher.freeze)
  let a = heavy.players[0]
  let b = heavy.players[1]
  let positions = (a.x, a.y, b.x, b.y)
  frames(heavy, heavy.freeze)
  assert_true(positions == (a.x, a.y, b.x, b.y))
  let poses = []
  for _ in 0..<38 {
    poses.push(animation(a, heavy))
    heavy.tick(0, 0)
  }
  for pose in ["smash", "follow", "recover", "idle"] {
    assert_true(poses.contains(pose))
  }
  assert_true(heavy.drain().any(e => e.name == "land" && e.slam))
}

///|
test "KO holds a finishing pose, hits a corner, and lands once" {
  let m = swing(HEAVY, life=5, x=367.0)
  let a = m.players[0]
  let b = m.players[1]
  while m.freeze > 0 {
    assert_true(animation(a, m) == "smash" && animation(b, m) == "hurt")
    m.tick(0, 0)
  }
  frames(m, 70)
  let events = m.drain()
  assert_true(events.filter(e => e.name == "wall").length() == 1)
  assert_true(events.filter(e => e.name == "land" && e.slam).length() == 1)
  assert_true(animation(a, m) == "win" && animation(b, m) == "ko")
  assert_true(m.wins == [1, 0])
}
