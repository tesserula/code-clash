///|
fn pose(action : String, frame : Double) -> Pose {
  let phase = @math.PI * frame / 4.0
  let wave = @math.sin(phase)
  let step = if action == "walk" { wave * 6.0 } else { 0.0 }
  let s : Pose = {
    wave,
    step,
    breath: (@math.sin(phase) * 1.6 + 0.5).floor(),
    x: 0.0,
    y: 0.0,
    tilt: 0.0,
    reach: 0.0,
    up: 0.0,
    back: 0.0,
    guarding: false,
    air: false,
    hurt: false,
    hit: false,
    wind: false,
    victory: false,
    dead: false,
    blink: action == "blink",
    skill: false,
    flipped: false,
  }
  match action {
    "walk" => {
      s.breath = (-step.abs() * 0.55 + 0.5).floor()
      s.tilt = 0.09
      s.x = 2.0
    }
    "jump" => {
      s.air = true
      s.tilt = -0.09
      s.breath = 0.0
      s.up = 6.0
    }
    "fall" => {
      s.air = true
      s.tilt = 0.11
      s.y = 1.0
      s.up = 8.0
      s.back = 5.0
    }
    "guard" => {
      s.guarding = true
      s.y = 7.0
      s.tilt = 0.1
      s.x = -3.0
      s.breath = 0.0
    }
    "dash" => {
      s.tilt = 0.33
      s.x = 9.0
      s.y = 5.0
      s.back = -8.0
      s.breath = 0.0
    }
    "hurt" => {
      s.hurt = true
      s.x = -6.0
      s.y = -3.0
      s.tilt = -0.29
      s.up = -9.0
      s.breath = 0.0
    }
    "follow" => {
      s.tilt = 0.18
      s.x = 7.0
      s.y = 2.0
      s.reach = 14.0
      s.up = 6.0
      s.back = -6.0
      s.breath = 0.0
    }
    "recover" => {
      s.tilt = 0.07
      s.x = 1.0
      s.y = 4.0
      s.reach = -5.0
      s.up = -3.0
      s.back = -1.0
      s.breath = 0.0
    }
    "ko" => {
      s.hurt = true
      s.dead = true
      s.breath = 0.0
    }
    "win" => {
      s.victory = true
      s.tilt = -0.08
      s.y = -2.0
      s.up = 15.0
      s.back = 13.0
    }
    "wind" => {
      s.wind = true
      s.tilt = -0.15
      s.reach = -16.0
      s.x = -4.0
      s.y = 3.0
      s.back = 5.0
      s.up = -5.0
      s.breath = 0.0
    }
    "coil" => {
      s.wind = true
      s.tilt = -0.3
      s.reach = -20.0
      s.x = -6.0
      s.y = 5.0
      s.up = 5.0
      s.back = 13.0
      s.breath = 0.0
    }
    "punch" => {
      s.hit = true
      s.x = 5.0
      s.tilt = 0.16
      s.reach = 25.0
      s.up = 1.0
      s.breath = 0.0
    }
    "hook" => {
      s.hit = true
      s.x = 7.0
      s.tilt = 0.23
      s.reach = 29.0
      s.up = 7.0
      s.back = -5.0
      s.breath = 0.0
    }
    "smash" => {
      s.hit = true
      s.x = 10.0
      s.tilt = 0.27
      s.reach = 38.0
      s.up = 13.0
      s.back = 6.0
      s.breath = 0.0
    }
    "kick" => {
      s.air = true
      s.hit = true
      s.x = -3.0
      s.tilt = -0.28
      s.reach = 30.0
      s.up = -10.0
      s.breath = 0.0
    }
    "cast" => {
      s.hit = true
      s.skill = true
      s.x = 6.0
      s.tilt = 0.23
      s.reach = 18.0
      s.up = 2.0
      s.back = 10.0
      s.breath = 0.0
    }
    "rush" => {
      s.hit = true
      s.skill = true
      s.x = 8.0
      s.tilt = 0.35
      s.reach = 29.0
      s.up = 9.0
      s.back = -9.0
      s.breath = 0.0
    }
    "charge" => {
      s.y = 6.0
      s.wind = true
      s.tilt = -0.12
      s.reach = -18.0
      s.up = -8.0
      s.back = 4.0
      s.breath = if wave < 0 { -1.0 } else if wave > 0 { 1.0 } else { 0.0 }
    }
    _ => ()
  }
  return s
}

///|
fn claw(p : Context, angle : Double, closed : Bool) -> Unit {
  p.group(0.0, 0.0, angle, fn() {
    if closed {
      p.path(
        "M-14 0Q-14 -14 -3 -15Q10 -17 15 -7L11 -2L16 1Q15 13 1 14Q-13 14 -14 0Z",
        rust[0],
        outline=black,
        width=2.7,
      )
      p.path(
        "M-12 0Q-13 -11 -3 -13Q8 -16 13 -7L8 -3L0 -2L13 1Q8 10 -3 9Q-10 7 -12 0",
        rust[2],
      )
      p.line("M-8 -6Q-2 -13 7 -10", rust[3], width=3.0)
      p.line("M-6 -8L-2 -10", rust[4], width=2.0)
      p.line("M12 -3L2 -2", black, width=2.0)
    } else {
      p.path(
        "M-3 15Q-18 12 -17 -2Q-16 -14 -5 -20L-4 -6L1 -3L5 -6L8 -19Q20 -11 16 3Q14 15 -3 15Z",
        rust[0],
        outline=black,
        width=2.8,
      )
      p.path(
        "M-15 2Q-17 -11 -6 -18L-5 -6L0 -1L6 -5L9 -17Q18 -9 15 1L11 8L3 11L-8 10Z",
        rust[1],
      )
      p.path(
        "M-15 1Q-16 -10 -6 -18L-5 -6L0 -1L6 -5L9 -17Q15 -11 14 -3L10 4Q3 10 -9 6Z",
        rust[2],
      )
      p.path(
        "M-15 0Q-16 -10 -6 -18L-6 -12Q-11 -7 -12 0Z M9 -16L12 -11L8 -8Z",
        rust[3],
      )
      p.line("M-12 -8L-8 -13", rust[4], width=2.2)
      p.tile(-13.0, -5.0, 2.0, 2.0, rust[3])
    }
    claw_tips(p, closed)
  })
}

///|
fn crab(p : Context, s : Pose) -> Unit {
  let y = -31.0 + s.breath + s.y
  for side in [-1.0, 1.0] {
    for i = 0.0; i < 3.0; i = i + 1.0 {
      let root = (23.0 - i * 8.0) * side
      let dx = side * (39.0 - i * 10.0) +
        s.step * (if i % 2.0 != 0.0 { 1.0 } else { -1.0 }) +
        (if s.air { side * 3.0 } else { 0.0 })
      let dy = -3.0 -
        i % 2.0 +
        (if s.air { -7.0 + i } else { 0.0 }) -
        0.0.max(s.step * (if i % 2.0 != 0.0 { -1.0 } else { 1.0 }))
      let ky = y + 11.0 + i * 1.8
      p.path(
        "M\{(root + s.x)} \{(y + 6.0)} L\{dx} \{(ky - 4.0)} L\{(dx + (side * 4.0))} \{(ky + 2.0)} L\{(dx + (side * 2.0))} \{dy} L\{(dx - (side * 1.0))} \{(dy + 2.0)} L\{(dx - (side * 4.0))} \{(ky + 4.0)} L\{root} \{(y + 16.0)}Z",
        rust[1],
        outline=black,
        width=2.5,
      )
      p.line(
        "M\{root} \{(y + 10.0)}L\{dx} \{ky}L\{(dx + side)} \{(dy - 4.0)}",
        rust[2],
        width=3.0,
      )
      p.tile(dx - 2.0, ky - 2.0, 4.0, 2.0, rust[3])
    }
  }
  let lx = -46.0 -
    s.back / 2.0 +
    (if s.guarding { 15.0 } else { 0.0 }) +
    s.step * 0.55
  let ly = y -
    23.0 -
    s.back -
    s.wave * 2.8 +
    (if s.guarding { -2.0 } else { 0.0 }) -
    (if s.hurt { 14.0 } else { 0.0 })
  let rx = (if s.guarding { 27.0 } else { 45.0 }) + s.reach * 0.67 + s.x * 0.5
  let ry = y -
    12.0 -
    s.up -
    s.wave * 1.5 +
    (if s.guarding { -8.0 } else { 0.0 }) +
    (if s.hit { 10.0 } else { 0.0 })
  joint(
    p,
    "M\{(-25.0 + s.x)} \{(y + 5.0)}L\{(lx + 4.0)} \{(y + 2.0)}L\{lx} \{ly}",
    rust,
    7.0,
  )
  joint(
    p,
    "M\{(25.0 + s.x)} \{(y + 6.0)}L\{(rx - 5.0)} \{(if s.hit { (ry + 2.0) } else { (y + 2.0) })}L\{rx} \{ry}",
    rust,
    8.0,
  )
  if !s.guarding {
    p.group(lx, ly, 0.0, fn() {
      claw(p, if s.hurt { -0.78 } else { -0.31 + s.wave * 0.07 }, false)
    })
  }
  p.group(s.x, y, s.tilt, fn() {
    p.path(
      "M-34 0Q-34 -15 -18 -20Q-4 -24 14 -21Q30 -18 34 -4L36 4L31 6L30 11Q21 19 4 20Q-12 22 -25 14L-32 10L-31 6L-36 4Z",
      rust[0],
      outline=black,
      width=3.0,
    )
    p.path(
      "M-34 3L-30 -9Q-23 -21 -2 -21Q28 -22 32 -6L34 2L29 5Q26 14 4 16Q-17 17 -30 7L-29 5Z",
      rust[1],
    )
    p.path(
      "M-31 1L-29 -9Q-21 -20 -1 -21Q25 -22 31 -7L33 1L28 2Q21 12 7 13Q-19 14 -31 1",
      rust[2],
    )
    p.path("M-30 -5Q-22 -20 -5 -20L7 -19Q-13 -17 -23 -8Z", rust[3])
    p.path(
      "M-29 -2L-23 -5L-22 -1L-27 1Z M-20 -5L-18 -6L-17 -4L-19 -3Z M27 -6L31 -4L31 -1L28 -2Z",
      rust[3],
    )
    p.line("M-27 -9L-20 -15", rust[4], width=2.5)
    p.tile(-23.0, 3.0, 4.0, 2.0, rust[1])
    p.tile(-16.0, 4.0, 3.0, 2.0, rust[3])
    shell(p, s)
    for side in [-1.0, 1.0] {
      let ex = 4.0 + side * 13.0
      p.group(ex, -18.0 - side * 0.7, 0.0, fn() {
        if s.blink {
          p.line("M-7 1Q0 -4 8 0", black, width=3.8)
          return
        }
        p.ellipse(0.0, 0.0, 10.0, 10.7, bone, outline=black, width=2.8)
        p.path("M-8 3Q-1 11 8 3Q0 15 -8 3", "#ffd5a6")
        if s.dead {
          p.line("M-4 -4L4 4 M4 -4L-4 4", black, width=3.0)
        } else if s.victory {
          p.line("M-4 2Q0 -6 5 1", black, width=2.6)
        } else {
          p.ellipse(
            if s.hurt {
              0.0
            } else {
              3.0
            },
            if s.hurt {
              0.0
            } else {
              1.0
            },
            if s.hurt {
              2.4
            } else {
              3.4
            },
            4.0,
            black,
          )
          if !s.hurt {
            p.tile(3.0, -2.0, 2.0, 2.0, "#ffffff")
          }
          if !s.hurt {
            p.line(
              if side == -1.0 {
                "M-10 -9L8 -4"
              } else {
                "M-8 -4L9 -10"
              },
              black,
              width=3.2,
            )
          }
        }
      })
    }
    if (s.hurt || s.hit) || s.victory {
      p.path(
        "M-5 3Q5 -9 16 -2L15 7L6 10L-2 8Z",
        black,
        outline=black,
        width=1.8,
      )
      p.path("M0 7Q5 1 12 5L12 7L6 9Z", "#ff5880")
      p.path("M3 -1H12L10 2H4Z", bone)
    } else {
      p.path(
        "M-6 -1Q7 5 18 -3Q15 9 7 9Q-1 8 -6 -1Z",
        bone,
        outline=black,
        width=2.2,
      )
      p.line("M1 3L3 6 M12 2L11 5", "#faaf84", width=1.2)
    }
    p.tile(21.0, -4.0, 6.0, 2.0, "#ff4625")
    p.tile(-14.0, -4.0, 6.0, 2.0, "#ff4625")
  })
  if s.guarding {
    p.group(-15.0, ly + 12.0, 0.6, fn() { claw(p, 0.33, true) })
  }
  p.group(rx, ry, 0.0, fn() {
    claw(
      p,
      if s.hit {
        -0.06
      } else if s.hurt {
        0.95
      } else {
        0.28 - s.wave * 0.06
      },
      (s.hit || s.wind) || s.guarding,
    )
  })
}

///|
fn bunny(p : Context, s : Pose) -> Unit {
  let flying_kick = s.skill && s.reach == 29.0
  if flying_kick {
    s.x = -13.0
    s.y = -7.0
    s.tilt = -0.25
    s.breath = 0.0
  }
  let y = -34.0 + s.breath + s.y
  let hip = s.x * 0.4 - 4.0
  let mut a = -23.0 + s.step
  let mut b = 16.0 - s.step
  let mut ay = -4.0 + (if s.air { -11.0 } else { 0.0 }) - 0.0.max(s.step)
  let mut by = -4.0 + (if s.air { -5.0 } else { 0.0 }) + 0.0.min(s.step)
  if s.hit && s.air {
    b = 53.0
    by = -37.0
  }
  if flying_kick {
    a = -21.0
    ay = -13.0
    b = 62.0
    by = -30.0
  }
  p.ellipse(-19.0 + hip, y + 12.0, 7.5, 7.0, pink[4], outline=black, width=2.5)
  joint(
    p,
    "M\{hip} \{(y + 14.0)}L\{(a + 6.0)} \{(y + 17.0)}L\{a} \{(ay - 4.0)}",
    pink,
    10.0,
  )
  shoe(p, pink, "moonbit", a, ay, if flying_kick { -0.37 } else { 0.04 }, -1.0)
  if flying_kick {
    p.path(
      "M-14 -27L-12 -35Q2 -34 14 -35L49 -39L55 -25L12 -21L-5 -17L-17 -16L-23 -8L-34 -7L-31 -15Z",
      pink[0],
      outline=black,
      width=3.0,
    )
    p.path(
      "M-16 -26L-9 -35L8 -32L47 -38L53 -28L4 -22L-14 -22L-27 -12L-30 -14Z",
      pink[2],
    )
    p.line("M16 -33L44 -36", pink[3], width=2.0)
    p.path(
      "M43 -40L51 -40Q67 -53 72 -39L71 -28Q69 -19 56 -22L51 -24H44Z",
      pink[0],
      outline=black,
      width=3.0,
    )
    p.path("M45 -38H53Q63 -47 70 -40L69 -31Q68 -25 57 -26L45 -28Z", pink[2])
    p.line("M57 -39Q63 -44 67 -38V-33", pink[4], width=3.5)
    p.line("M53 -38L53 -29", black, width=2.0)
    flying_shoe(p)
  } else {
    joint(
      p,
      "M\{hip} \{(y + 12.0)}L\{(b - 1.0)} \{(if (s.hit && s.air) { by } else { (y + 16.0) })}L\{b} \{(by - 5.0)}",
      pink,
      11.0,
    )
    shoe(p, pink, "moonbit", b, by, if s.air { -0.72 } else { 0.0 }, 1.0)
  }
  let hx = 6.0 + s.x
  let hy = y - 17.0
  let fx = if flying_kick { 25.0 } else { 31.0 + s.reach + s.x * 0.6 }
  let fy = if flying_kick { -48.0 } else { y - 4.0 - s.up + s.wave * 1.5 }
  joint(
    p,
    "M\{hx} \{y}L\{(fx - 9.0)} \{(if s.hit { (fy + 3.0) } else { (y + 9.0) })}L\{fx} \{fy}",
    pink,
    9.0,
  )
  p.group(hip, y + 6.0, s.tilt + 0.22, fn() {
    p.path(
      "M-14 11L-13 0L-10 -10Q-7 -17 9 -11L15 -8L12 10Q1 20 -14 11Z",
      pink[0],
      outline=black,
      width=2.6,
    )
    p.path("M-13 8L-9 -11L12 -8L10 9Q1 17 -13 8Z", pink[2])
    p.path("M-6 7Q-2 -3 3 -3Q-1 2 2 4Q6 8 10 4Q5 14 -6 7", "#ff88b6")
    jacket(p, s)
  })
  p.group(hx, hy, s.tilt * 0.78 - 0.065, fn() {
    p.group(-7.0, -13.0, 0.08 + s.wave * 0.054, fn() {
      p.path(
        "M-4 3Q-15 -16 -32 -17Q-48 -18 -43 -28Q-39 -37 -23 -32Q-6 -28 4 -4L5 3Z",
        pink[0],
        outline=black,
        width=2.7,
      )
      p.path(
        "M-3 1Q-11 -20 -32 -20Q-46 -21 -42 -28Q-38 -35 -25 -31Q-8 -28 3 -3Z",
        pink[2],
      )
      p.path("M-41 -26Q-36 -35 -22 -28L-21 -26Q-29 -29 -41 -26Z", pink[3])
      p.line("M-36 -29L-29 -30", pink[4], width=2.4)
    })
    p.group(-8.0, -12.0, -0.07 + s.wave * 0.035, fn() {
      p.path(
        "M-1 9Q-15 -4 -31 -1Q-57 5 -61 -6Q-66 -19 -49 -19Q-39 -19 -30 -15Q-6 -14 5 4Z",
        pink[0],
        outline=black,
        width=2.8,
      )
      p.path(
        "M-1 7Q-16 -8 -35 -4Q-57 1 -60 -9Q-62 -19 -46 -18L-28 -14Q-6 -12 4 5Z",
        pink[2],
      )
      p.path("M-60 -9Q-61 -20 -44 -17L-32 -14Q-47 -15 -60 -9Z", pink[3])
      p.line("M-54 -14L-47 -16L-42 -15", pink[4], width=2.5)
      p.line("M-29 -12L-25 -12", pink[3], width=1.6)
      rabbit_ears(p, s)
    })
    p.path(
      "M-26 -1Q-24 -20 -3 -20Q16 -21 24 -8Q32 4 20 14Q10 22 -6 19Q-25 17 -26 -1Z",
      pink[0],
      outline=black,
      width=3.0,
    )
    p.path(
      "M-24 -3Q-20 -19 -3 -19Q17 -20 24 -5Q26 8 13 13Q2 18 -12 13Q-24 9 -24 -3",
      pink[2],
    )
    p.path("M-21 -9Q-12 -21 4 -18L9 -15Q-8 -18 -15 -7Z", pink[3])
    p.line("M9 -16L15 -13", pink[4], width=2.0)
    if s.hurt {
      p.ellipse(9.0, 11.0, 4.0, 3.0, black)
    } else if s.hit || s.victory {
      p.path("M2 8L17 7Q10 17 2 8Z", bone, outline=black, width=2.0)
    } else {
      p.line("M2 10Q8 13 15 8", black, width=2.2)
    }
    rabbit_face(p, s)
    p.group(
      0.0,
      if s.hurt {
        -5.0
      } else {
        -1.0
      },
      if s.hurt {
        -0.2
      } else {
        0.02
      },
      fn() {
        let rim = "M-31 -6L-22 -8L-20 -10L2 -8L6 -6L8 -8L29 -10L31 -8L29 2L23 8H12L8 5L5 -1L2 5L-3 7H-15L-21 2L-22 -4L-31 -3Z"
        p.path(rim, mint, outline=black, width=2.3)
        p.path(
          "M-18 -7L1 -5L-1 1L-4 4H-14L-18 0Z M10 -5L28 -7L26 1L22 5H14L11 2Z", "#00191b",
        )
        p.path(
          "M-16 -4L-11 -4L-16 1Z M-14 2L-7 -5L-4 -5L-12 3H-14Z M12 -3L16 -4L12 1Z M13 2L20 -5L23 -5L15 3Z",
          "#26edba",
        )
        p.line("M-19 -9L-9 -8 M17 -8L27 -9", "#fffda4", width=1.4)
        if !s.hurt && s.wave >= -0.5 {
          p.path(
            "M-13 -15L-12 -10L-8 -9L-12 -8L-13 -4L-14 -8L-18 -9L-14 -10Z", "#fff",
          )
        }
      },
    )
  })
  let lx = if flying_kick {
    -34.0
  } else if s.guarding {
    -3.0
  } else {
    s.x * 0.4 - 20.0 - s.back * 0.5
  }
  let ly = if flying_kick {
    -34.0
  } else if s.guarding {
    y - 11.0
  } else {
    y + 2.0 - s.back - s.wave * 2.0
  }
  joint(
    p,
    "M\{(hip - 4.0)} \{y}L\{(hip - 16.0)} \{(y + 12.0)}L\{lx} \{ly}",
    pink,
    8.0,
  )
  hand(
    p,
    s,
    pink,
    "moonbit",
    lx,
    ly,
    if s.guarding {
      0.25
    } else {
      -0.19
    },
    if flying_kick {
      0.82
    } else {
      1.0
    },
    -1.0,
  )
  hand(
    p,
    s,
    pink,
    "moonbit",
    if s.guarding {
      20.0
    } else {
      fx
    },
    if s.guarding {
      y - 11.0
    } else {
      fy
    },
    if flying_kick {
      0.3
    } else if s.hit {
      1.2
    } else {
      0.22
    },
    if flying_kick {
      0.82
    } else if s.hit {
      1.24
    } else {
      1.02
    },
    1.0,
  )
}
