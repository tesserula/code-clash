///|
/// Wind-up, active frames, recovery, reach, damage, lift and forward drive.
/// An archetype without melee data casts one or more projectiles instead.
fn melee_data(
  style : String,
) -> (Int32, Int32, Int32, Double, Double, Double, Double)? {
  match style {
    "dash" => Some((8, 16, 14, 92.0, 17.0, 3.1, 7.8))
    "ram" => Some((15, 21, 17, 73.0, 18.0, 4.9, 6.6))
    "zig" => Some((7, 18, 13, 82.0, 18.0, 4.6, 8.3))
    "blink" => Some((14, 7, 15, 85.0, 17.0, 4.1, 1.1))
    "upper" => Some((6, 15, 14, 85.0, 19.0, 7.6, 3.65))
    "slash" => Some((13, 8, 17, 117.0, 18.0, 6.0, 1.4))
    "steam" => Some((7, 18, 12, 105.0, 5.8, 2.5, 1.68))
    _ => None
  }
}

///|
pub fn is_melee(style : String) -> Bool {
  melee_data(style) is Some(_)
}

///|
pub fn ability(style : String, ultimate : Bool) -> Move {
  let (start, active, recovery, reach, power, lift, drive) = melee_data(style).unwrap_or(
    (12, 1, 18, 0.0, 0.0, 0.0, 0.0),
  )
  let windup = start + (if ultimate { 3 } else { 0 })
  let duration = active + (if ultimate && drive != 0.0 { 7 } else { 0 })
  let cool = match style {
    "ram" => 204
    "blink" | "homing" => 202
    "clone" => 214
    "wheel" => 207
    "drain" | "quake" => 183
    "meteor" => 196
    "sand" => 187
    _ => 170
  }
  {
    kind: if ultimate {
      "super"
    } else {
      "skill"
    },
    style,
    ultimate,
    start: windup,
    active: duration,
    total: windup + duration + recovery,
    reach: if ultimate && reach > 0.0 {
      reach + 20.0
    } else {
      reach
    },
    power,
    lift,
    drive,
    cool,
    pursuit: false,
    f: 0,
    hit: false,
    struck: false,
    count: 0,
    hit_frame: 0,
  }
}

///|
fn normal_attack(kind : String) -> Move {
  let (start, active, total, reach, power, lift) = match kind {
    "jab" => (5, 4, 18, 83.0, 6.0, 0.0)
    "hook" => (6, 4, 19, 89.0, 7.0, 0.8)
    "finish" => (9, 5, 30, 96.0, 10.0, 4.5)
    "heavy" => (13, 6, 36, 98.0, 16.0, 5.4)
    "air" => (6, 10, 26, 87.0, 8.0, 1.8)
    "dive" => (9, 9, 32, 90.0, 13.0, 2.7)
    _ => abort("Unknown normal attack")
  }
  {
    kind,
    style: "",
    ultimate: false,
    start,
    active,
    total,
    reach,
    power,
    lift,
    drive: 0.0,
    cool: 0,
    pursuit: false,
    f: 0,
    hit: false,
    struck: false,
    count: 0,
    hit_frame: 0,
  }
}

///|
fn Match::emit(
  self : Match,
  a : Player,
  attack : Move,
  x~ : Double = a.x + a.dir.to_double() * 28.0,
  y~ : Double = a.y + 34.0,
  vx~ : Double = a.dir.to_double() * 5.4,
  vy~ : Double = 0.0,
  ay~ : Double = 0.0,
  dir~ : Int32 = a.dir,
  delay~ : Int32 = 0,
  ttl~ : Int32 = 126,
  r~ : Double = 9.0,
  h~ : Double = 10.0,
  power~ : Double = 14.0,
  lift~ : Double = 3.3,
  pierce~ : Bool = false,
  tag~ : Int32 = 0,
) -> Unit {
  let ex = attack.ultimate
  let style = attack.style
  self.bolts.push({
    owner: a.side,
    ex,
    style,
    x,
    y,
    vx,
    vy,
    ay,
    dir,
    age: 0,
    delay,
    ttl,
    r: if ex {
      r * 1.26
    } else {
      r
    },
    h: if ex {
      h * 1.28
    } else {
      h
    },
    power: if ex {
      power * 1.65
    } else {
      power
    },
    lift: if ex {
      lift + 0.65
    } else {
      lift
    },
    pierce,
    can_hit: 0,
    tag,
    returning: false,
    source: a.x,
  })
}

///|
/// Capture cast position once. Delayed shots keep their original owner and
/// direction even if the fighters exchange sides before the shot is released.
fn Match::cast(self : Match, a : Player, foe : Player, attack : Move) -> Unit {
  let style = attack.style
  let ex = attack.ultimate
  let d = a.dir.to_double()
  let start_y = a.y + 34.0
  let target = foe.x
  match style {
    "wheel" => {
      self.emit(
        a,
        attack,
        vx=d * 6.6,
        r=14.0,
        h=14.0,
        power=9.0,
        ttl=93,
        pierce=true,
      )
      if ex {
        self.emit(
          a,
          attack,
          vx=d * 7.2,
          y=start_y + 11.0,
          r=12.0,
          h=12.0,
          power=3.85,
          ttl=87,
          pierce=true,
          delay=13,
          tag=1,
        )
      }
    }
    "fangs" => {
      self.emit(a, attack, vx=d * 6.0, y=start_y - 8.0, power=9.7, lift=1.8)
      self.emit(a, attack, vx=d * 7.4, y=start_y + 11.0, power=9.0, delay=16)
      if ex {
        self.emit(
          a,
          attack,
          vx=d * 8.0,
          y=start_y + 3.0,
          power=6.0,
          delay=29,
          tag=1,
        )
      }
    }
    "delay" => {
      self.emit(
        a,
        attack,
        x=target,
        y=75.0,
        vx=0.0,
        delay=22,
        ttl=9,
        r=if ex { 34.0 } else { 24.0 },
        h=75.0,
        power=19.0,
        lift=5.0,
      )
      if ex {
        for sign in [-1.0, 1.0] {
          self.emit(
            a,
            attack,
            x=target + sign * 52.0,
            y=75.0,
            vx=0.0,
            delay=35,
            ttl=9,
            r=21.0,
            h=75.0,
            power=8.0,
            tag=1,
          )
        }
      }
    }
    "clone" => {
      let count = if ex { 3 } else { 2 }
      for i in 0..<count {
        self.emit(
          a,
          attack,
          vx=d * (5.2 + i.to_double() * 0.4),
          y=23.0,
          r=15.0,
          h=21.0,
          power=if i == 2 { 5.0 } else { 9.0 },
          lift=2.1 + i.to_double(),
          delay=i * 16,
          tag=i,
        )
      }
    }
    "homing" => {
      self.emit(
        a,
        attack,
        y=start_y + 8.0,
        vx=d * 4.1,
        vy=2.4,
        r=10.0,
        h=8.0,
        power=15.0,
      )
      if ex {
        self.emit(
          a,
          attack,
          y=start_y + 13.0,
          vx=d * 4.0,
          vy=4.3,
          power=9.0,
          delay=18,
          tag=1,
        )
      }
    }
    "bounce" => {
      self.emit(
        a,
        attack,
        vx=d * 5.6,
        vy=-2.5,
        ay=-0.22,
        power=16.0,
        r=12.0,
        h=12.0,
      )
      if ex {
        self.emit(
          a,
          attack,
          vx=d * 6.5,
          vy=3.1,
          ay=-0.25,
          power=9.0,
          delay=12,
          tag=1,
        )
      }
    }
    "quake" => {
      self.emit(
        a,
        attack,
        vx=d * 5.9,
        y=11.0,
        r=19.0,
        h=12.0,
        power=16.0,
        lift=6.0,
      )
      if ex {
        self.emit(
          a,
          attack,
          vx=d * 7.0,
          y=24.0,
          r=18.0,
          h=24.0,
          power=8.0,
          lift=5.0,
          delay=20,
          tag=1,
        )
      }
    }
    "drain" => {
      self.emit(
        a,
        attack,
        vx=d * 5.6,
        vy=0.5,
        power=14.0,
        lift=3.4,
        r=13.0,
        h=12.0,
      )
      if ex {
        self.emit(a, attack, vx=d * 6.2, power=8.0, delay=15, tag=1)
      }
    }
    "meteor" => {
      self.emit(
        a,
        attack,
        x=target - d * 75.0,
        y=174.0,
        vx=d * 3.6,
        vy=-6.3,
        ay=-0.18,
        r=19.0,
        h=20.0,
        power=15.0,
        lift=5.2,
      )
      if ex {
        self.emit(
          a,
          attack,
          x=target - d * 30.0,
          y=175.0,
          vx=d * 2.0,
          vy=-8.7,
          power=9.0,
          r=24.0,
          h=24.0,
          delay=13,
          tag=1,
        )
      }
    }
    "tri" =>
      for i in [-1, 0, 1] {
        self.emit(
          a,
          attack,
          vx=d * 6.4,
          vy=1.86 * i.to_double(),
          power=7.6,
          r=9.0,
          h=7.0,
          tag=i,
        )
      }
    "steps" => {
      let count = if ex { 4 } else { 3 }
      for i in 0..<count {
        let height = (32 + i * 5).to_double()
        self.emit(
          a,
          attack,
          x=a.x + (56 + i * 64).to_double() * d,
          y=height,
          vx=0.0,
          h=height,
          r=22.0,
          delay=2 + i * 10,
          ttl=11,
          power=8.5,
          lift=4.5,
          tag=i,
        )
      }
    }
    "portal" => {
      self.emit(
        a,
        attack,
        x=target + d * 98.0,
        y=34.0,
        vx=-d * 6.2,
        dir=-a.dir,
        delay=13,
        power=15.0,
        r=12.0,
        h=12.0,
      )
      if ex {
        self.emit(a, attack, delay=16, power=8.0, tag=1)
      }
    }
    "lazy" => {
      self.emit(
        a,
        attack,
        vx=d * 0.24,
        r=15.0,
        h=15.0,
        power=15.0,
        lift=3.7,
        ttl=145,
      )
      if ex {
        self.emit(
          a,
          attack,
          vx=d * 0.45,
          y=start_y + 16.0,
          delay=13,
          power=10.0,
          r=12.0,
          h=12.0,
          tag=1,
        )
      }
    }
    "arc" => {
      let speed = (((target - a.x).abs() - 18.0) / 36.0).clamp(min=2.4, max=7.0)
      self.emit(a, attack, vx=d * speed, vy=5.1, ay=-0.32, power=10.0, lift=4.0)
      self.emit(
        a,
        attack,
        vx=d * (speed + 0.6),
        vy=4.0,
        ay=-0.32,
        power=9.0,
        lift=3.0,
        delay=13,
        tag=1,
      )
      if ex {
        self.emit(
          a,
          attack,
          vx=d * 6.5,
          y=22.0,
          power=6.0,
          r=12.0,
          h=11.0,
          delay=25,
          tag=2,
        )
      }
    }
    "spread" =>
      for i, dy in [0.0, -11.0, 14.0] {
        self.emit(
          a,
          attack,
          vx=d * (5.4 + 0.4 * i.to_double()),
          y=start_y + dy,
          delay=i * 10,
          r=8.0,
          h=8.0,
          power=7.0,
          lift=2.0 + i.to_double(),
          tag=i,
        )
      }
    "sand" =>
      self.emit(
        a,
        attack,
        vx=d * 3.8,
        y=36.0,
        h=34.0,
        r=15.0,
        power=5.8,
        lift=3.4,
        pierce=true,
        ttl=136,
      )
    "beam" =>
      self.emit(
        a,
        attack,
        x=a.x + d * 232.0,
        y=a.y + 36.0,
        vx=0.0,
        r=215.0,
        h=if ex { 22.0 } else { 11.0 },
        power=16.8,
        delay=13,
        ttl=9,
      )
    _ => ()
  }
}

///|
/// Returns false when a projectile expires or has spent its last hit.
fn Match::advance_spell(self : Match, p : Bolt) -> Bool {
  let a = self.players[p.owner]
  let b = self.players[1 - p.owner]
  if p.delay > 0 {
    p.delay -= 1
    return true
  }
  p.age += 1
  if p.age > p.ttl {
    return false
  }
  if p.age == 1 &&
    (p.style == "beam" || p.style == "delay" || p.style == "meteor") {
    self.tell("release", a, x=p.x, y=p.y, style=p.style)
  }
  match p.style {
    "wheel" => {
      if !p.returning && (p.age > 37 || p.x > ARENA_WIDTH + 7.0 || p.x < -7.0) {
        p.returning = true
        p.power *= 0.87
        p.can_hit = p.can_hit.min(p.age + 3)
      }
      if p.returning {
        p.vx = if a.x > p.x { 7.0 } else { -7.0 }
        p.vy = ((a.y + 35.0 - p.y) * 0.08).clamp(min=-4.0, max=4.0)
        if (a.x - p.x).abs() < 12.0 {
          return false
        }
      }
    }
    "homing" => p.vy = ((b.y + 34.0 - p.y) * 0.125).clamp(min=-4.0, max=4.0)
    "lazy" =>
      if p.age >= 20 {
        p.vx = p.dir.to_double() * (p.vx.abs() + 0.53).min(9.0)
      }
    "drain" => p.vy = @math.cos(p.age.to_double() * 0.15) * 1.3
    "bounce" =>
      if p.y <= 11.0 && p.vy < 0.0 {
        p.vy = 4.8
        p.y = 11.0
      }
    _ => ()
  }
  p.vy += p.ay
  p.x += p.vx
  p.y += p.vy
  if p.y < -p.h {
    return false
  }
  if p.style != "beam" && (p.x < -150.0 || p.x > ARENA_WIDTH + 150.0) {
    return false
  }
  if p.age >= p.can_hit &&
    (p.x - b.x).abs() < p.r + 18.0 &&
    (p.y - b.y - 33.0).abs() < p.h + 29.0 &&
    b.inv <= 0 {
    self.contacts.push(
      (
        a,
        b,
        {
          damage: p.power,
          lift: p.lift,
          knock: if p.style == "sand" {
            2.1
          } else {
            3.65
          },
          stun: if p.style == "sand" {
            11
          } else {
            17
          },
          skill: true,
          ex: p.ex,
          projectile: true,
          dir: p.dir,
          light: false,
          attack: None,
        },
      ),
    )
    if !p.pierce {
      return false
    }
    if p.style == "wheel" {
      p.can_hit = if p.returning { p.ttl + 1 } else { p.age + 55 }
    } else {
      p.can_hit = p.age + 10
      p.tag += 1
      if p.tag >= (if p.ex { 4 } else { 3 }) {
        return false
      }
    }
  }
  true
}
