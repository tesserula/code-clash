///|
let beasts_gold : Array[String] = [
  "#aa4916", "#dd760d", "#ffbb22", "#ffdf54", "#ffffbe",
]

///|
let beasts_midnight : Array[String] = [
  "#11132a", "#262037", "#393349", "#524765", "#9890ae",
]

///|
let beasts_blush : String = "#ff767b"

///|
let beasts_jade : String = "#52ffca"

///|
let beasts_ember : Array[String] = [
  "#91112e", "#c91b31", "#fa352a", "#ff7837", "#ffe194",
]

///|
fn eye(
  p : Context,
  s : Pose,
  x : Double,
  y : Double,
  sz : Double,
  dir : Double,
  kind : String,
  col : String,
) -> Unit {
  p.group(
    x,
    y,
    0.0,
    fn() {
      if s.dead {
        p.line("M-4 -4L4 4 M4 -4L-4 4", black, width=2.6)
      } else if s.blink || s.victory {
        p.line("M-5 1Q0 -6 5 1", black, width=2.4)
      } else if s.hurt {
        p.ellipse(0.0, 0.0, 6.5, 7.0, bone, outline=black, width=2.0)
        p.ellipse(0.0, 0.0, 2.0, 3.0, black)
      } else if kind == "dot" {
        p.ellipse(0.0, 0.0, 3.5, 5.5, black)
        p.tile(0.0, -4.0, 2.0, 2.0, "white")
      } else if kind == "arc" {
        p.path("M-6 -4L6 -1L4 4Q-6 7 -6 -4Z", col, outline=black, width=2.3)
      } else if kind == "round" {
        p.ellipse(0.0, 0.0, 8.5, 9.5, col, outline=black, width=2.2)
        p.ellipse(2.0 * dir, 0.0, 4.0, 5.6, black)
        p.tile(2.0 * dir - 2.0, -4.0, 2.5, 3.0, "white")
      } else {
        p.path(
          "M-7 -6L6 -2L6 2Q4 8 -3 5Q-7 3 -7 -6Z",
          col,
          outline=black,
          width=2.2,
        )
        p.ellipse(dir * 1.5, 0.5, 2.6, 4.3, black)
        p.tile(dir * 1.5, -2.0, 1.7, 1.6, "#fff")
        p.line("M-8 -7L6 -2", black, width=2.6)
      }
    },
    sx=dir * sz,
    sy=sz,
  )
}

///|
fn eyes(
  p : Context,
  s : Pose,
  x : Double,
  y : Double,
  w : Double,
  sz : Double,
  kind : String,
  col : String,
) -> Unit {
  eye(p, s, x - w, y, sz, 1.0, kind, col)
  eye(p, s, x + w, y - 0.4, sz * 0.94, -1.0, kind, col)
}

///|
fn grin(p : Context, s : Pose, x : Double, y : Double, sz : Double) -> Unit {
  p.group(
    x,
    y,
    0.0,
    fn() {
      if s.hurt {
        p.ellipse(0.0, 0.0, 4.0, 4.0, black)
      } else if s.hit || s.victory {
        p.path(
          "M-7 -3L7 -4Q7 4 0 5Q-7 4 -7 -3Z",
          black,
          outline=black,
          width=1.0,
        )
        p.path("M-4 2Q0 -1 4 2L2 4H-2Z", "#ff5978")
        p.path("M-4 -2H0L-2 1Z", bone)
      } else {
        p.line("M-6 -1Q0 4 6 -2", black, width=2.0)
      }
    },
    sx=sz,
    sy=sz,
  )
}

///|
fn ear(
  p : Context,
  t : Array[String],
  x : Double,
  y : Double,
  sz : Double,
) -> Unit {
  p.ellipse(x, y, 7.0 * sz, 8.0 * sz, t[1], outline=black, width=2.5)
  p.ellipse(x, y, 4.5 * sz, 5.0 * sz, beasts_blush)
}

///|
fn head(p : Context, t : Array[String], w : Double, h : Double) -> Unit {
  p.ellipse(0.0, 0.0, w, h, t[0], outline=black, width=2.8)
  p.ellipse(0.0, -2.0, w - 1.3, h - 3.5, t[2])
  p.ellipse(
    -5.0,
    -h * 0.69,
    w * 0.51,
    h * 0.16,
    t[3],
    outline="",
    width=0.0,
    angle=-0.23,
  )
  p.line("M\{(-w * 0.74)} \{(-h * 0.5)}l4 -4", t[4], width=2.0)
}

///|
fn scarf(p : Context, s : Pose, t : Array[String]) -> Unit {
  p.group(-8.0, 0.0, s.wave * 0.09, fn() {
    p.path(
      "M0 0Q-22 -17 -42 -5L-48 0L-36 -1L-41 7Q-24 -2 -5 10Z",
      t[0],
      outline=black,
      width=2.4,
    )
    p.path("M-1 1Q-27 -16 -44 -2Q-20 -6 -5 7Z", t[2])
    p.path("M-10 0Q-32 -7 -37 2L-28 0Z", t[3])
  })
}

///|
fn diamond(
  p : Context,
  x : Double,
  y : Double,
  w : Double,
  h : Double,
  c : String,
  k : String,
) -> Unit {
  p.path(
    "M\{x} \{(y - h)}l\{w} \{h}l-\{w} \{h}l-\{w} -\{h}Z",
    c,
    outline=k,
    width=1.5,
  )
}

///|
fn add_back(p : Context, s : Pose, t : Array[String], id : String) -> Unit {
  if id == "cpp" {
    p.group(0.0, -12.0, 0.12 * s.wave, fn() {
      p.path(
        "M0 -5Q-34 -9 -53 2L-46 5L-56 14L-44 14L-47 19L-8 17Z",
        t[0],
        outline=black,
        width=2.6,
      )
      p.path("M-7 -4Q-30 -6 -49 2L-39 2L-49 11L-26 7Z", t[1])
      p.path("M-18 -2L-49 2L-42 2Z", t[3])
    })
  } else if id == "js" {
    p.group(-10.0, 8.0, s.wave * 0.08, fn() {
      p.path(
        "M1 4L-25 6L-19 -9L-34 -6L-43 -30L-19 -16L-27 -15L-2 -23L-10 -6L2 -9Z",
        t[1],
        outline=black,
        width=3.0,
      )
      p.path(
        "M-2 0L-22 4L-16 -11L-33 -8L-39 -26L-22 -17L-30 -13L-5 -20L-14 -3L-2 -7Z",
        t[2],
      )
      p.path("M-38 -25L-24 -17L-34 -20Z", t[4])
    })
  } else if id == "ruby" || id == "scala" {
    for d in [-1.0, 1.0] {
      p.group(
        0.0,
        -7.0,
        0.28 * s.wave,
        fn() {
          p.path(
            "M10 13Q13 -19 50 -30Q42 -18 52 2Q37 -6 35 7Q24 -3 19 13Z",
            t[0],
            outline=black,
            width=2.6,
          )
          p.path("M14 7Q19 -14 46 -26L34 -17L36 0L33 -12L20 5Z", t[2])
          p.line("M19 -4L31 -16L41 -22", t[3], width=2.0)
        },
        sx=d,
        sy=1.0,
      )
    }
  } else if ((id == "swift" || id == "kotlin") || id == "r") || id == "cs" {
    p.group(-11.0, 7.0, s.wave * 0.12, fn() {
      p.path(
        "M-1 7Q-47 19 -46 -23Q-33 -12 -26 -15Q-6 -18 -1 7Z",
        t[0],
        outline=black,
        width=2.7,
      )
      p.path("M-6 4Q-41 14 -44 -19Q-33 -10 -26 -14Q-12 -16 -6 4Z", t[2])
      p.path(
        "M-44 -19L-26 -13L-32 -10L-23 -8L-37 -4Z",
        if id == "cs" {
          beasts_gold[2]
        } else {
          bone
        },
      )
      if id == "r" {
        p.line("M-31 -11L-27 2 M-20 -9L-15 3", beasts_midnight[1], width=6.0)
      }
      if id == "kotlin" {
        p.path("M-10 -5L-15 4L-34 0L-22 -8Z", "#a05cff")
      }
    })
  } else if id == "zig" {
    p.group(0.0, 0.0, s.wave * 0.25, fn() {
      p.ellipse(
        -23.0,
        -15.0,
        13.0,
        25.0,
        "#96def5",
        outline=black,
        width=2.6,
        angle=-0.9,
      )
      p.ellipse(
        -27.0,
        -15.0,
        7.0,
        16.0,
        "#e7fffa",
        outline="",
        width=1.0,
        angle=-0.9,
      )
      p.ellipse(
        -33.0,
        0.0,
        14.0,
        9.0,
        "#86aced",
        outline=black,
        width=2.6,
        angle=-0.35,
      )
    })
    p.path(
      "M-10 1L-42 12L-12 13Z",
      beasts_midnight[1],
      outline=black,
      width=2.0,
    )
  }
  let cloth = match id {
    "java" => beasts_ember
    "go" => beasts_gold
    "ts" => tint_ts
    "dart" => beasts_ember
    "lua" => tint_lua
    "haskell" => beasts_midnight
    "ocaml" => beasts_ember
    _ => []
  }
  if !cloth.is_empty() {
    p.group(0.0, -11.0, 0.0, fn() { scarf(p, s, cloth) })
  }
}

///|
fn torso(
  p : Context,
  s : Pose,
  t : Array[String],
  id : String,
  scale : Double,
) -> Unit {
  let suit = match id {
    "js" => beasts_midnight
    "ts" => tint_ts
    "cpp" => tint_cpp
    "java" => beasts_midnight
    "lua" => tint_lua
    "dart" => beasts_midnight
    "zig" => beasts_midnight
    "bash" => tint_bash
    _ => t
  }
  p.group(
    0.0,
    0.0,
    s.tilt + 0.11,
    fn() {
      p.path(
        "M-16 8Q-20 -18 1 -18Q20 -17 17 8L11 14Q-3 20 -16 8Z",
        suit[0],
        outline=black,
        width=2.7,
      )
      p.path("M-15 6Q-18 -15 2 -16Q19 -13 15 7Q9 16 -15 6Z", suit[2])
      p.ellipse(-11.0, -2.0, 3.0, 7.0, suit[3])
      if (id == "cpp" || id == "c") || id == "bash" {
        p.path(
          "M-15 -6L3 -2L17 -7L14 5L3 11L-12 5Z",
          suit[1],
          outline=black,
          width=2.0,
        )
        diamond(
          p,
          3.0,
          3.0,
          6.0,
          5.0,
          if id == "c" {
            beasts_gold[2]
          } else {
            beasts_jade
          },
          black,
        )
      } else if id == "js" || id == "ts" {
        p.tile(
          -5.0,
          -6.0,
          16.0,
          14.0,
          if id == "js" {
            beasts_gold[2]
          } else {
            "#f3fdff"
          },
        )
        let color = if id == "js" { black } else { t[1] }
        p.group(
          if s.flipped {
            6.0
          } else {
            0.0
          },
          0.0,
          0.0,
          fn() {
            p.line(
              if id == "js" {
                "M1 -3L1 4H-2V2"
              } else {
                "M-3 -3H1 M-1 -3V4"
              },
              color,
              width=1.8,
            )
            p.line("M8 -3H4V0H8V4H4", color, width=1.8)
          },
          sx=if s.flipped { -1.0 } else { 1.0 },
          sy=1.0,
        )
      } else if id == "zig" {
        p.line("M-10 -2Q4 3 15 -1M-8 6Q3 11 12 7", t[2], width=4.2)
      } else if (id == "java" || id == "dart") || id == "ocaml" {
        p.line("M-14 -9Q2 0 16 -8", beasts_ember[0], width=8.0)
        p.line("M-13 -10Q3 -3 16 -9", beasts_ember[2], width=5.0)
        p.line("M-5 9L12 9", beasts_gold[2], width=4.0)
      } else {
        p.ellipse(4.0, 1.0, 9.0, 10.0, if id == "lua" { t[0] } else { bone })
        if id == "go" {
          p.path(
            "M-16 -11Q0 0 16 -10L10 -2L-4 1Z",
            beasts_gold[2],
            outline=black,
            width=1.5,
          )
        }
        if (id == "ruby" || id == "lua") || id == "elixir" {
          diamond(
            p,
            3.0,
            1.0,
            6.0,
            8.0,
            if id == "ruby" {
              t[2]
            } else {
              beasts_gold[2]
            },
            black,
          )
        }
      }
      costume(p, s, t, id)
    },
    sx=scale,
    sy=1.0,
  )
}

///|
fn python(p : Context, s : Pose, t : Array[String]) -> Unit {
  let top = -54.0 + s.breath + s.y
  let x = s.x + 6.0 + s.wave * 1.5
  p.group(-18.0, -11.0, s.wave * 0.15, fn() {
    p.path(
      "M2 9Q-43 14 -38 -17L-29 -6L-34 -27Q-16 -20 -17 -6L0 -10Z",
      beasts_gold[2],
      outline=black,
      width=2.5,
    )
    p.line("M-25 -13L-22 -7", beasts_gold[1], width=3.0)
  })
  p.ellipse(-6.0, -11.0, 39.0, 11.0, t[0], outline=black, width=2.5)
  p.ellipse(-4.0, -12.0, 37.0, 8.0, t[2])
  p.path(
    "M-30 -12L-18 -14L-22 -5L-34 -6Z M11 -15L23 -13L19 -5L8 -5Z",
    beasts_gold[2],
  )
  p.ellipse(-1.0, -21.0, 29.0, 10.0, beasts_gold[1], outline=black, width=2.5)
  p.ellipse(-1.0, -22.0, 27.0, 7.0, beasts_gold[2])
  p.line("M-18 -23L-15 -17 M7 -25L10 -15", beasts_gold[3], width=4.0)
  scales(p, s, t, x, top)
  let neck = "M-5 -22Q\{(x - 26.0)} -38 \{x} \{(top + 2.0)}"
  joint(p, neck, t, 21.0)
  p.line(
    "M2 -23Q\{(x - 16.0)} -35 \{(x + 6.0)} \{(top + 2.0)}",
    beasts_gold[3],
    width=10.0,
  )
  snake_pendant(p, x, top, s, t)
  p.group(x, top, s.tilt, fn() {
    cobra_hood(p, s, t)
    p.path(
      "M-15 19Q-45 -3 -27 -19Q-19 -27 -6 -17L-9 16Z",
      beasts_gold[1],
      outline=black,
      width=2.4,
    )
    p.path("M-18 15Q-41 -6 -25 -18Q-15 -23 -10 -13Z", beasts_gold[2])
    p.line("M-24 -14L-20 -3 M-29 -5L-23 2", t[2], width=3.0)
    head(p, t, 24.0, 19.0)
    cobra_crown(p, s, t)
    p.path(
      "M-15 6Q7 0 22 2Q34 5 24 14Q6 24 -11 15Z",
      beasts_gold[2],
      outline=black,
      width=2.4,
    )
    p.path("M-11 7Q4 3 24 4L26 7Q10 11 -9 10Z", beasts_gold[3])
    eyes(p, s, 6.0, -4.0, 10.0, 1.0, "fighter", bone)
    p.tile(20.0, 5.0, 2.0, 2.0, black)
    p.tile(14.0, 6.0, 2.0, 2.0, black)
    p.line("M-6 10Q8 14 24 9", black, width=1.8)
    p.path(
      "M2 12L8 12L6 19Z M17 11L21 10L19 16Z",
      bone,
      outline=black,
      width=1.1,
    )
    if s.hit || s.wave < -0.4 {
      p.line("M12 13Q26 24 36 14L42 18 M36 14L40 10", beasts_blush, width=2.0)
    }
  })
  if s.hit || s.guarding {
    let dist = if s.guarding { 22.0 } else { 30.0 + s.reach }
    joint(p, "M12 -18Q\{dist} -11 \{dist} -33", t, 11.0)
    glove(p, beasts_gold, dist, -33.0 - s.up, 0.8, 1.15)
  }
}

///|
fn go_head(p : Context, s : Pose, t : Array[String]) -> Unit {
  ear(p, t, -19.0, -19.0, 1.0)
  ear(p, t, 20.0, -20.0, 1.0)
  head(p, t, 26.0, 24.0)
  p.path("M-25 0Q-22 -16 -17 -18L-15 -5Z", t[3])
  eyes(p, s, 3.0, -6.0, 10.2, 1.18, "round", bone)
  p.ellipse(-16.0, 8.0, 4.0, 1.8, "#ef8793")
  p.ellipse(20.0, 7.0, 3.0, 1.8, "#ef8793")
  p.path("M-1 9L10 9L9 20H0Z", bone, outline=black, width=1.9)
  p.line("M5 12V19", "#c2aeb3", width=1.1)
  p.ellipse(4.0, 8.0, 11.0, 6.2, "#ffda9b", outline=black, width=1.9)
  p.ellipse(5.0, 4.0, 5.4, 3.5, black)
  p.tile(4.0, 2.0, 3.0, 1.0, "#63798b")
}

///|
fn js_head(p : Context, s : Pose, t : Array[String]) -> Unit {
  p.path(
    "M-24 -2L-26 -26L-10 -18L9 -18L23 -27L24 -4L27 1L24 14L18 20H-18L-25 14L-25 4Z",
    t[1],
    outline=black,
    width=2.9,
  )
  p.path(
    "M-23 -1L-24 -23L-10 -17L10 -17L22 -24L22 -2L24 3L22 12L14 16H-17L-23 11Z",
    t[2],
  )
  p.path("M-22 -18L-14 -14L-21 -10Z M20 -20L15 -14L20 -11Z", t[0])
  p.path("M-4 -17H6L0 -11H5L-3 -6L-1 -10H-5Z", t[1])
  p.line("M-19 -6L-19 1", t[4], width=2.8)
  eyes(p, s, 3.0, 1.0, 10.0, 0.91, "fighter", bone)
  p.path("M1 6H6L4 9Z", black)
  p.line("M-4 10Q0 14 4 9Q9 13 12 9", black, width=1.8)
  p.line(
    "M-19 6L-29 4 M-19 10L-28 12 M21 6L29 4 M21 10L28 12",
    black,
    width=1.8,
  )
}

///|
fn knight(p : Context, s : Pose, t : Array[String]) -> Unit {
  p.path(
    "M-9 -17Q-23 -37 -44 -15Q-41 -38 -24 -37Q-10 -37 -3 -22Z",
    beasts_ember[1],
    outline=black,
    width=2.6,
  )
  p.path("M-39 -25Q-21 -40 -10 -25Q-25 -47 -39 -25Z", beasts_ember[3])
  p.path(
    "M-28 11L-26 -10L-18 -20L0 -27L17 -20L27 -10L29 14L8 23L-11 21Z",
    t[0],
    outline=black,
    width=3.0,
  )
  p.path("M-25 4L-24 -10L-15 -20L0 -25L17 -18L25 -9L26 8L6 20Z", t[2])
  p.path("M-22 -5L-20 -12L-1 -23L-6 -14Z M4 -22L18 -15L22 -9L6 -13Z", t[3])
  p.path(
    "M-18 -5L5 0L27 -7L25 9L5 16L-17 9Z",
    beasts_midnight[0],
    outline=black,
    width=2.6,
  )
  eyes(p, s, 6.0, 6.0, 9.0, 0.89, "arc", beasts_jade)
  p.path("M-9 13L6 10L19 13L7 22L-7 19Z", t[1], outline=black, width=1.6)
  p.line("M1 15V19M6 14V19M11 15V17", t[3], width=1.7)
  p.path(
    "M-11 -23L-7 -28L6 -27L12 -23L7 -5L0 0Z",
    t[1],
    outline=black,
    width=2.4,
  )
  p.line("M-2 -23L1 -10", t[3], width=4.0)
  p.path("M-29 4L-26 -9L-16 -5L-14 15L-26 19Z", t[1], outline=black, width=2.0)
  p.line("M-25 6H-17M-21 2V10", bone, width=2.0)
  p.line("M-1 -14H7 M3 -18V-10 M10 -13H18 M14 -17V-9", bone, width=2.0)
}

///|
fn coffee(p : Context, s : Pose, t : Array[String]) -> Unit {
  p.group(0.0, -22.0, s.wave * 0.12, fn() {
    p.path(
      "M-8 4C-33 -14 5 -11 -5 -28C15 -13 -14 -12 -8 4",
      beasts_ember[2],
      outline=black,
      width=1.6,
    )
    p.path(
      "M5 3C-5 -9 16 -9 9 -22C29 -7 6 -12 5 3",
      beasts_ember[3],
      outline=black,
      width=1.6,
    )
  })
  joint(p, "M-20 -6Q-41 -16 -36 2Q-32 11 -20 9", t, 6.0)
  p.path(
    "M-25 -15L27 -15Q27 17 10 22H-9Q-24 18 -25 -15",
    t[1],
    outline=black,
    width=2.8,
  )
  p.path("M-23 -13L25 -13Q25 14 9 18H-6Q-18 17 -23 -13Z", t[2])
  p.line("M-18 -6L-15 5", bone, width=3.5)
  p.ellipse(1.0, -15.0, 26.0, 7.8, bone, outline=black, width=2.5)
  p.ellipse(1.0, -14.0, 21.5, 4.7, "#692821")
  p.line("M-11 -14Q-5 -17 6 -15", "#c37b3a", width=2.0)
  eyes(p, s, 4.0, 1.0, 10.0, 0.85, "fighter", bone)
  grin(p, s, 5.0, 10.0, 0.85)
}

///|
fn owl(p : Context, s : Pose, t : Array[String]) -> Unit {
  p.path(
    "M-29 -25L-10 -19L0 -22L13 -19L27 -26L24 -9Q33 11 19 20L-15 21Q-31 11 -25 -9Z",
    t[0],
    outline=black,
    width=2.7,
  )
  p.path(
    "M-25 -21L-11 -17L0 -20L13 -17L24 -22L22 -8Q28 10 16 17L-14 18Q-27 9 -23 -8Z",
    t[2],
  )
  p.path("M-21 -5L2 1L24 -7L21 11L6 20L-6 18L-20 9Z", bone)
  p.ellipse(-8.0, 1.0, 12.5, 12.0, t[0], outline=black, width=1.8)
  p.ellipse(15.0, 1.0, 11.7, 11.5, t[0], outline=black, width=1.8)
  eyes(p, s, 4.0, 1.0, 11.6, 0.92, "round", "#8ce8ff")
  p.line("M-23 -14L2 -6L25 -14", t[4], width=3.0)
  p.path("M-2 9L4 5L9 8L4 15Z", beasts_gold[2], outline=black, width=2.0)
  p.line("M-5 -14H6M1 -14V-9", bone, width=2.0)
}

///|
fn beast(p : Context, s : Pose, t : Array[String], id : String) -> Unit {
  if id == "python" {
    return python(p, s, t)
  }
  let floating = ["ruby", "zig", "elixir", "julia"].contains(id)
  let big = ["cpp", "php", "c", "haskell", "bash"].contains(id)
  let torso_y = -26.0 +
    s.breath +
    s.y -
    (if floating { 6.0 + s.wave * 2.0 } else { 0.0 })
  let hip = s.x * 0.54 - 3.0
  let glove_tint = match id {
    "go" => beasts_gold
    "java" => beasts_ember
    "cpp" => tint_cpp
    "dart" => beasts_midnight
    "ocaml" => beasts_ember
    "bash" => beasts_midnight
    "zig" => beasts_midnight
    _ => t
  }
  let boot_tint = match id {
    "java" => beasts_ember
    "js" => beasts_midnight
    "ts" => beasts_midnight
    "ocaml" => beasts_midnight
    "go" => beasts_gold
    "dart" => beasts_midnight
    _ => t
  }
  p.group(hip, torso_y, 0.0, fn() {
    add_back(p, s, t, id)
    silhouette(p, s, t, id)
  })
  if id != "elixir" {
    for d in [-1.0, 1.0] {
      let x = (if big { 19.0 } else { 16.0 }) * d -
        s.step * d +
        (if id == "swift" { 3.0 } else { 0.0 })
      let fx = if (s.air && s.hit) && d > 0.0 { 51.0 } else { x }
      let fy = if (s.air && s.hit) && d > 0.0 {
        -33.0
      } else {
        -4.0 -
        0.0.max(s.step * d) -
        (if s.air { if d < 0.0 { 13.0 } else { 6.0 } } else { 0.0 }) -
        (if floating { 5.0 } else { 0.0 })
      }
      joint(
        p,
        "M\{(hip + (d * 6.0))} \{(torso_y + 6.0)}L\{fx} \{(fy - 5.0)}",
        t,
        if big {
          12.0
        } else {
          9.0
        },
      )
      shoe(p, boot_tint, id, fx, fy, if s.air { -0.6 } else { 0.0 }, d)
    }
  }
  let reach = (if big { 35.0 } else { 32.0 }) + s.x * 0.6 + s.reach
  let front_x = if s.guarding { 22.0 } else { reach }
  let front_y = torso_y - (if s.guarding { 16.0 } else { 6.0 }) - s.up + s.wave
  joint(
    p,
    "M\{(hip + 10.0)} \{(torso_y - 3.0)}L\{(front_x - 8.0)} \{(if s.hit { front_y } else { (torso_y + 5.0) })}L\{front_x} \{front_y}",
    t,
    if big {
      11.0
    } else {
      8.0
    },
  )
  p.group(hip, torso_y, 0.0, fn() {
    torso(p, s, t, id, if big { 1.24 } else { 1.0 })
  })
  p.group(
    s.x,
    torso_y - 24.0 + (if id == "java" { 3.0 } else { 0.0 }),
    s.tilt,
    fn() {
      match id {
        "go" => go_head(p, s, t)
        "js" => js_head(p, s, t)
        "cpp" => knight(p, s, t)
        "java" => coffee(p, s, t)
        "ts" => owl(p, s, t)
        "c" => rhino(p, s, t)
        "cs" => dragon(p, s, t, id)
        "swift" => bird(p, s, t)
        "kotlin" => fox(p, s, t)
        "php" => elephant(p, s, t)
        "ruby" => bat(p, s, t)
        "lua" => cat_mage(p, s, t)
        "zig" => bee(p, s, t)
        "dart" => frog(p, s, t)
        "scala" => dragon(p, s, t, id)
        "elixir" => fire(p, s, t)
        "haskell" => ram(p, s, t)
        "r" => raccoon(p, s, t)
        "julia" => flower(p, s, t)
        "ocaml" => camel(p, s, t)
        "bash" => terminal(p, s, t)
        _ => ()
      }
      facewear(p, s, t, id)
    },
  )
  if id == "cpp" || id == "c" {
    p.path(
      "M\{(hip - 31.0)} \{(torso_y - 4.0)}l7 -9h11l8 6l-3 7h-22Z",
      t[1],
      outline=black,
      width=2.0,
    )
    p.tile(hip - 24.0, torso_y - 11.0, 9.0, 3.0, t[3])
  }
  let lx = if s.guarding { -5.0 } else { hip - 20.0 - s.back }
  let ly = torso_y -
    2.0 -
    s.wave * 1.6 -
    s.back -
    (if s.guarding { 14.0 } else { 0.0 })
  joint(
    p,
    "M\{(hip - 10.0)} \{torso_y}L\{(hip - 16.0)} \{(torso_y + 6.0)}L\{lx} \{ly}",
    t,
    9.0,
  )
  hand(
    p,
    s,
    glove_tint,
    id,
    lx,
    ly,
    if s.guarding {
      0.45
    } else {
      -0.18
    },
    if big {
      1.13
    } else {
      1.0
    },
    -1.0,
  )
  hand(
    p,
    s,
    glove_tint,
    id,
    front_x,
    front_y,
    if s.hit {
      1.2
    } else {
      0.3
    },
    (if big { 1.15 } else { 1.02 }) * (if s.hit { 1.2 } else { 1.0 }),
    1.0,
  )
}

///|
fn rhino(p : Context, s : Pose, t : Array[String]) -> Unit {
  ear(p, t, -20.0, -16.0, 1.0)
  ear(p, t, 12.0, -18.0, 1.0)
  head(p, t, 27.0, 22.0)
  p.path("M-25 -9L-8 -20L13 -21L23 -12L17 -14L-6 -12Z", t[3])
  p.line("M-20 -6L-14 -3L-14 6L-20 8", t[0], width=2.4)
  eyes(p, s, 3.0, -3.0, 10.0, 1.0, "fighter", bone)
  p.path(
    "M-8 7Q-7 1 7 2L23 2Q36 2 34 13Q32 21 20 21H2Q-12 20 -8 7Z",
    t[1],
    outline=black,
    width=2.3,
  )
  p.path("M-6 7Q2 0 25 4Q33 6 32 11Q10 16 -6 11Z", t[2])
  p.path("M16 4Q26 -6 29 -19Q39 -6 32 6L24 8Z", bone, outline=black, width=2.5)
  p.path("M26 6Q33 -3 30 -15Q36 -5 31 5Z", beasts_gold[2])
  p.ellipse(3.0, 8.0, 2.0, 3.0, t[0])
  p.ellipse(11.0, 7.0, 2.0, 3.0, t[0])
  p.line("M3 15Q12 18 23 14", black, width=1.7)
  p.line(
    if s.flipped {
      "M-7 -18H1V-11H-7"
    } else {
      "M1 -18H-7V-11H1"
    },
    bone,
    width=2.4,
  )
}

///|
fn dragon(p : Context, s : Pose, t : Array[String], id : String) -> Unit {
  for d in [-1.0, 1.0] {
    p.group(
      0.0,
      0.0,
      0.0,
      fn() {
        p.path(
          "M12 -11Q23 -22 26 -31Q32 -18 20 -6Z",
          beasts_gold[2],
          outline=black,
          width=2.5,
        )
        p.path("M16 -10L36 -14L30 -3L19 6Z", t[1], outline=black, width=2.6)
        p.path("M20 -7L32 -11L26 -4Z", t[3])
      },
      sx=d,
      sy=1.0,
    )
  }
  head(p, t, 23.0, 21.0)
  for i = 0.0; i < 3.0; i = i + 1.0 {
    p.group(-13.0 + i * 8.0, -17.0 - 3.0 * (i % 2.0), -0.25, fn() {
      p.path("M-4 1L-2 -9L6 0Z", t[3], outline=black, width=1.7)
    })
  }
  eyes(p, s, 3.0, -1.0, 10.0, 0.95, "fighter", beasts_gold[4])
  p.ellipse(8.0, 11.0, 15.0, 8.0, beasts_gold[3], outline=black, width=2.2)
  p.tile(5.0, 6.0, 2.0, 3.0, t[0])
  p.tile(14.0, 6.0, 2.0, 3.0, t[0])
  p.line("M-5 12Q7 17 20 12", black, width=2.0)
  p.path(
    "M-4 13L2 15L-1 20Z M14 15L20 12L18 19Z",
    bone,
    outline=black,
    width=1.1,
  )
  if id == "cs" {
    p.line("M-8 -14H6M-8 -9H6 M-3 -17L-5 -6 M3 -17L1 -6", bone, width=1.7)
  } else {
    p.line("M-8 -14L5 -17M-8 -10L6 -13M-7 -6L6 -9", bone, width=1.8)
  }
}

///|
fn bird(p : Context, s : Pose, t : Array[String]) -> Unit {
  p.path(
    "M-20 8Q-24 -1 -37 -7L-25 -9L-39 -21L-22 -17L-28 -30L-2 -21Q13 -23 22 -10Q31 3 13 18Q-6 25 -20 8Z",
    t[0],
    outline=black,
    width=2.8,
  )
  p.path(
    "M-19 5L-31 -6L-19 -6L-34 -18L-14 -13L-24 -26L-2 -18Q15 -22 22 -5Q23 8 11 16Q-8 21 -19 5Z",
    t[2],
  )
  p.path("M-20 -24L-3 -17L9 -18L14 -14L-3 -14Z", t[3])
  p.path("M-24 -10L-2 1L11 1L22 -6L20 7L12 16L-6 17L-20 5L-10 5Z", bone)
  eyes(p, s, 6.0, -3.0, 10.0, 0.88, "fighter", bone)
  p.path("M2 5L10 2L26 8L14 14L7 13Z", beasts_gold[2], outline=black, width=2.1)
  p.line("M6 9L22 9", t[0], width=1.3)
}

///|
fn fox(p : Context, s : Pose, t : Array[String]) -> Unit {
  p.path(
    "M-24 0L-31 -25L-11 -17L8 -19L21 -30L24 -2L27 8L22 9L23 14L2 22L-21 15L-27 6L-23 6Z",
    t[0],
    outline=black,
    width=2.7,
  )
  p.path(
    "M-22 3L-29 -23L-11 -16L9 -17L20 -27L22 -2L25 7L17 7L20 12L-1 20L-23 9L-17 6Z",
    t[2],
  )
  p.path("M-28 -22L-14 -15L-21 -5Z M18 -22L14 -15L20 -8Z", "#7936c6")
  p.path("M-16 -6L-10 -16L9 -17L-3 2Z", "#a357ff")
  p.path("M-22 -2L0 6L6 4L23 -2L22 6L12 11L3 19L-16 12Z", bone)
  p.path("M-12 -14L3 -13L-5 -2Z", t[3])
  eyes(p, s, 3.0, 1.0, 10.0, 0.88, "arc", "#ffce12")
  p.path("M-1 8L10 7L5 13Z", black, outline=black, width=1.4)
  p.line("M5 12L2 15L-1 13", black, width=1.5)
}

///|
fn elephant(p : Context, s : Pose, t : Array[String]) -> Unit {
  for d in [-1.0, 1.0] {
    p.group(
      0.0,
      0.0,
      0.05 * s.wave,
      fn() {
        p.ellipse(23.0, -2.0, 17.0, 22.0, t[1], outline=black, width=2.6)
        p.ellipse(25.0, -2.0, 11.0, 16.0, "#ee95bc")
        p.ellipse(24.0, -2.0, 7.0, 13.0, "#c17bc1")
      },
      sx=d,
      sy=1.0,
    )
  }
  head(p, t, 25.0, 23.0)
  p.path(
    "M-11 11Q-15 16 -21 15Q-14 24 -5 18Z M15 11Q21 16 27 11Q25 22 14 19Z",
    bone,
    outline=black,
    width=2.0,
  )
  eyes(p, s, 4.0, -2.0, 10.0, 1.02, "fighter", bone)
  p.group(3.0, 6.0, s.wave * 0.08, fn() {
    p.path(
      "M-6 2Q-4 24 17 20Q31 18 28 9L19 8Q14 17 7 3Q7 -5 -6 2Z",
      t[1],
      outline=black,
      width=2.4,
    )
    p.path("M-4 1Q3 18 19 15Q27 15 27 10L20 10Q10 17 6 2Z", t[2])
    p.ellipse(24.0, 9.0, 5.0, 3.2, t[3], outline=black, width=1.7)
    p.line("M-1 7L5 5 M3 12L8 9", t[0], width=1.6)
  })
  p.line("M-9 -16L-1 -19L6 -18", t[4], width=2.2)
}

///|
fn bat(p : Context, s : Pose, t : Array[String]) -> Unit {
  p.path(
    "M-23 6L-27 -24L-10 -17L8 -17L26 -27L24 7L10 19L-9 19Z",
    t[0],
    outline=black,
    width=2.6,
  )
  p.path("M-21 5L-25 -21L-9 -14L9 -15L24 -24L21 4L7 17L-12 15Z", t[2])
  p.path("M-24 -18L-14 -13L-20 -7Z M22 -19L14 -13L20 -6Z", t[0])
  p.path("M-21 -4Q-14 -11 0 -5Q15 -12 23 -4L20 6L6 17L-9 14Z", "#421c3f")
  eyes(p, s, 3.0, 1.0, 10.0, 0.93, "arc", "#fff193")
  p.path("M-10 -15L-6 -22L6 -22L12 -15L1 -8Z", t[3], outline=black, width=1.8)
  p.path("M-8 -15L-5 -20H4L-2 -15Z", bone)
  p.path("M1 -9L4 -15L10 -15Z", t[0])
  p.path("M-7 8L12 7L9 16L6 11L0 11L-3 16Z", bone)
}

///|
fn cat_mage(p : Context, s : Pose, t : Array[String]) -> Unit {
  head(p, beasts_midnight, 23.0, 20.0)
  p.path(
    "M-22 -7L-24 -22L-9 -12Z M12 -12L22 -23L22 -6Z",
    t[1],
    outline=black,
    width=2.3,
  )
  eyes(p, s, 4.0, 3.0, 10.0, 1.0, "arc", beasts_gold[3])
  p.line(
    "M0 11L5 13L10 10 M-18 6L-27 4 M-17 10L-25 13 M20 9L26 12",
    bone,
    width=1.4,
  )
  p.path(
    "M-31 -11L-19 -16L-11 -30L-19 -37L2 -35L18 -16L30 -11L29 -7L-4 -5L-34 -8Z",
    t[0],
    outline=black,
    width=2.7,
  )
  p.path("M-17 -16L-8 -29L-15 -35L2 -33L16 -15Z", t[2])
  p.path("M-29 -11L-18 -14L18 -13L27 -10L-2 -7Z", t[3])
  p.path("M3 -29Q-3 -19 10 -21Q8 -15 1 -16Q-9 -20 3 -29Z", beasts_gold[3])
  p.tile(-9.0, -24.0, 2.0, 2.0, bone)
}

///|
fn bee(p : Context, s : Pose, t : Array[String]) -> Unit {
  for d in [-1.0, 1.0] {
    p.group(
      0.0,
      0.0,
      s.wave * 0.07,
      fn() {
        p.line("M8 -16Q10 -29 21 -28", black, width=2.8)
        p.ellipse(
          22.0,
          -28.0,
          4.0,
          4.0,
          beasts_gold[2],
          outline=black,
          width=2.1,
        )
      },
      sx=d,
      sy=1.0,
    )
  }
  head(p, t, 24.0, 20.0)
  p.path(
    "M-23 -5Q-22 -21 -3 -20L-9 -6Z M3 -20Q20 -18 23 -8L14 -6Z",
    beasts_midnight[1],
  )
  p.path("M-13 -17L7 -21L1 -14L12 -16L-3 -6L0 -12L-10 -11Z", beasts_gold[4])
  p.path(
    "M-20 -4L4 -6L25 -6L24 6L8 9L-15 8Z",
    beasts_midnight[1],
    outline=black,
    width=2.7,
  )
  eyes(p, s, 4.0, 1.0, 10.0, 0.9, "arc", beasts_jade)
  grin(p, s, 4.0, 12.0, 0.82)
}

///|
fn frog(p : Context, s : Pose, t : Array[String]) -> Unit {
  head(p, t, 25.0, 18.0)
  p.ellipse(-12.0, -12.0, 12.0, 12.0, t[3], outline=black, width=2.6)
  p.ellipse(14.0, -13.0, 11.0, 11.0, t[3], outline=black, width=2.6)
  p.path("M-22 -9L0 -1L21 -9L22 2H-22Z", t[2])
  p.path(
    "M-23 -12L-2 -7L26 -12L26 -1L-2 3L-24 0Z",
    beasts_midnight[1],
    outline=black,
    width=2.2,
  )
  eyes(p, s, 2.0, -7.0, 13.0, 0.86, "arc", bone)
  p.path("M-22 6L-10 2L9 3L23 4L17 13L2 16L-14 13Z", t[4])
  p.line("M-11 7Q2 12 16 5", black, width=2.1)
  p.tile(0.0, 2.0, 2.0, 2.0, t[0])
  p.tile(6.0, 2.0, 2.0, 2.0, t[0])
  p.path(
    "M-24 -4L-36 -17L-21 -11Z M-25 -3L-43 -8L-34 -1Z",
    beasts_ember[2],
    outline=black,
    width=1.6,
  )
}

///|
fn fire(p : Context, s : Pose, t : Array[String]) -> Unit {
  p.group(0.0, 0.0, s.wave * 0.04, fn() {
    p.path(
      "M-21 -15Q-21 -7 -15 -10Q-11 -32 8 -38Q1 -18 14 -12Q23 -7 21 -24Q38 7 19 17Q3 27 -14 19Q-31 13 -21 -15Z",
      t[0],
      outline=black,
      width=2.9,
    )
    p.path(
      "M-20 -9Q-15 -1 -10 -18Q-7 -25 4 -33Q0 -16 12 -10Q19 -4 22 -15Q31 6 16 15Q0 22 -13 14Q-25 9 -20 -9Z",
      t[2],
    )
    p.path("M-15 9Q-10 -11 5 -14Q-4 -2 12 -6Q24 -1 19 9Q8 21 -15 9Z", t[3])
    p.path("M-17 -2Q0 2 22 -4L20 8Q2 16 -14 8Z", beasts_midnight[0])
    p.path("M-3 -19L2 -28L-1 -15Z", t[4])
    eyes(p, s, 4.0, 4.0, 10.0, 0.82, "arc", beasts_jade)
  })
}

///|
fn ram(p : Context, s : Pose, t : Array[String]) -> Unit {
  for d in [-1.0, 1.0] {
    p.group(
      0.0,
      0.0,
      0.0,
      fn() {
        p.ellipse(22.0, -2.0, 16.0, 19.0, t[1], outline=black, width=2.4)
        p.line(
          "M18 -12C36 -20 40 16 22 10C13 7 23 -6 26 4",
          beasts_gold[2],
          width=5.0,
        )
        p.path("M14 -13L33 -27L29 -14Z", t[4], outline=black, width=2.2)
      },
      sx=d,
      sy=1.0,
    )
  }
  head(p, t, 21.0, 20.0)
  for i = -1.0; i <= 1.0; i = i + 1.0 {
    p.ellipse(
      i * 11.0,
      -14.0 - (if i == 0.0 { 4.0 } else { 0.0 }),
      10.0,
      8.0,
      bone,
      outline=black,
      width=2.0,
    )
  }
  p.ellipse(0.0, -11.0, 19.0, 6.0, bone)
  p.ellipse(3.0, 12.0, 13.0, 8.0, bone, outline=black, width=1.8)
  p.line("M1 9L4 11L8 9", black, width=1.8)
  grin(p, s, 5.0, 15.0, 0.75)
  eyes(p, s, 3.0, 0.0, 10.0, 0.85, "fighter", bone)
  p.line(
    if s.flipped {
      "M6 -21L-4 -10 M2 -16L8 -9"
    } else {
      "M-6 -21L4 -10 M-2 -16L-8 -9"
    },
    t[1],
    width=2.3,
  )
}

///|
fn raccoon(p : Context, s : Pose, t : Array[String]) -> Unit {
  ear(p, t, -17.0, -16.0, 1.0)
  ear(p, t, 17.0, -17.0, 1.0)
  p.path(
    "M-24 -4Q-14 -24 8 -18Q24 -14 25 1L31 7L24 8L27 12Q4 24 -20 13L-26 8L-23 6L-31 6Z",
    t[2],
    outline=black,
    width=2.7,
  )
  p.path("M-24 5Q-12 -8 0 0L5 8L12 1L26 5L16 13L-10 14Z", bone)
  p.path(
    "M-24 -1L-14 -7L2 -4L7 -3L20 -9L26 1L21 9L14 10L4 5L-13 10L-21 8Z",
    t[0],
  )
  eyes(p, s, 3.0, 0.0, 11.0, 0.8, "arc", bone)
  p.ellipse(4.0, 8.0, 4.0, 2.5, black)
  grin(p, s, 4.0, 12.0, 0.62)
  p.group(
    0.0,
    0.0,
    0.0,
    fn() {
      p.line("M-5 -9L-5 -16L2 -15L2 -12L-4 -12L3 -9", "#356ff4", width=2.0)
    },
    sx=if s.flipped { -1.0 } else { 1.0 },
    sy=1.0,
  )
}

///|
fn flower(p : Context, s : Pose, t : Array[String]) -> Unit {
  for i = 0.0; i < 8.0; i = i + 1.0 {
    let a = i * @math.PI / 4.0 + s.wave * 0.08
    p.group(0.0, 0.0, a, fn() {
      p.path(
        "M-5 -8Q-19 -24 0 -31Q18 -26 5 -8Z",
        if i % 2.0 != 0.0 {
          t[2]
        } else {
          t[3]
        },
        outline=black,
        width=2.3,
      )
      p.line("M0 -25L0 -16", t[1], width=1.7)
    })
  }
  head(p, beasts_gold, 21.0, 19.0)
  eyes(p, s, 2.0, 1.0, 9.0, 1.0, "dot", bone)
  p.ellipse(-15.0, 6.0, 3.0, 1.8, beasts_blush)
  p.ellipse(17.0, 6.0, 3.0, 1.8, beasts_blush)
  grin(p, s, 3.0, 10.0, 1.0)
  for
    (x, y, col) in [
      (1.0, -21.0, "#92ed53"),
      (-6.0, -13.0, "#ff4161"),
      (8.0, -13.0, "#af72ee"),
    ] {
    p.ellipse(x, y, 5.0, 5.0, col, outline=black, width=1.5)
    p.tile(x - 2.0, y - 3.0, 2.0, 2.0, bone)
  }
}

///|
fn camel(p : Context, s : Pose, t : Array[String]) -> Unit {
  ear(p, t, -16.0, -15.0, 0.84)
  ear(p, t, 14.0, -16.0, 0.8)
  head(p, t, 21.0, 21.0)
  p.path(
    "M-16 -17L-21 -24L-9 -23L-13 -30L1 -23L11 -29L9 -19L0 -14Z",
    t[3],
    outline=black,
    width=2.0,
  )
  eyes(p, s, 4.0, -5.0, 10.0, 0.84, "fighter", bone)
  p.ellipse(10.0, 10.0, 19.0, 12.0, t[3], outline=black, width=2.4)
  p.ellipse(11.0, 10.0, 17.0, 8.0, t[4])
  p.ellipse(8.0, 6.0, 2.0, 2.0, t[0])
  p.ellipse(20.0, 6.0, 2.0, 2.0, t[0])
  p.line("M-3 12Q4 19 13 12Q18 15 24 11", black, width=1.8)
  p.path("M4 15L10 15L9 20H5Z", bone, outline=black, width=1.2)
}

///|
fn terminal(p : Context, s : Pose, t : Array[String]) -> Unit {
  p.line("M-12 -20L-19 -30", black, width=4.0)
  p.ellipse(-20.0, -31.0, 4.0, 4.0, beasts_jade, outline=black, width=2.0)
  p.path(
    "M-29 -13L-22 -21H18L27 -14L29 12L21 19H-21L-29 12Z",
    t[0],
    outline=black,
    width=2.8,
  )
  p.path("M-27 -12L-22 -19H19L26 -12L25 12L20 15H-18L-26 9Z", t[2])
  p.path("M-22 -15L17 -18L20 -14H-21Z", t[4])
  p.path(
    "M-19 -9L-14 -13L21 -13L25 -9V8L20 12H-14L-19 8Z",
    "#092626",
    outline=black,
    width=2.3,
  )
  if s.hurt {
    p.line(
      "M-9 -6L-1 3 M-9 3L-1 -6 M8 -6L16 3 M8 3L16 -6",
      beasts_ember[2],
      width=2.4,
    )
  } else {
    p.line(
      if s.flipped {
        "M15 -7L7 -1L15 6"
      } else {
        "M-10 -7L-2 -1L-10 6"
      },
      "#58ff8b",
      width=3.0,
    )
    if !s.blink {
      p.line(
        if s.flipped {
          "M1 6H-11"
        } else {
          "M4 6H16"
        },
        "#58ff8b",
        width=3.0,
      )
    }
  }
  p.tile(-22.0, 13.0, 4.0, 2.0, beasts_jade)
  p.tile(-15.0, 13.0, 3.0, 2.0, beasts_gold[2])
}
