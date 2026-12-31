///|
let armory_night : Array[String] = [
  "#0a1425", "#202039", "#35354f", "#5b5e85", "#97abd9",
]

///|
let armory_brass : Array[String] = [
  "#78371e", "#c46419", "#ffb01c", "#ffe265", "#fffec8",
]

///|
let armory_steel : Array[String] = [
  "#233248", "#5b718b", "#89acb6", "#cde4ea", "#f5ffed",
]

///|
let armory_fire : Array[String] = [
  "#7c2031", "#b72437", "#f64036", "#ff8653", "#ffe9a7",
]

///|
let armory_aqua : String = "#50ffda"

///|
let armory_gilt : String = "#ffcd43"

///|
let armory_arms : Map[String, String] = {
  "cpp": "plate",
  "c": "plate",
  "cs": "scale",
  "php": "plate",
  "zig": "plate",
  "bash": "plate",
  "kotlin": "paw",
  "js": "paw",
  "r": "paw",
  "swift": "talon",
  "scala": "scale",
  "ruby": "gem",
  "elixir": "gem",
  "julia": "petal",
  "haskell": "rune",
  "dart": "wrap",
  "lua": "rune",
  "ts": "wrap",
}

///|
fn gleam(p : Context, x : Double, y : Double, s : Double, c : String) -> Unit {
  p.group(
    x,
    y,
    0.0,
    fn() { p.path("M-6 0L-1 -1L0 -7L1 -1L6 0L1 1L0 6L-1 1Z", c) },
    sx=s,
    sy=s,
  )
}

///|
fn jewel(
  p : Context,
  x : Double,
  y : Double,
  w : Double,
  h : Double,
  t : Array[String],
) -> Unit {
  p.group(
    x,
    y,
    0.0,
    fn() {
      p.path("M0 -6L5 -1L4 3L0 6L-5 1L-4 -3Z", t[0], outline=black, width=1.25)
      p.path("M0 -5L4 -1L0 4L-4 0Z", t[2])
      p.path("M-4 0L0 -5L1 -1Z", t[4])
      p.path("M1 -1L4 -1L0 4Z", t[1])
      p.tile(-1.0, -2.0, 2.0, 2.0, "#fff")
    },
    sx=w / 5.0,
    sy=h / 6.0,
  )
}

///|
fn rivet(
  p : Context,
  x : Double,
  y : Double,
  t : Array[String],
  r : Double,
) -> Unit {
  p.ellipse(x, y, r, r, t[1], outline=black, width=1.0)
  p.tile(x - r * 0.73, y - r * 0.8, r * 1.1, r, t[4])
}

///|
fn cog(
  p : Context,
  x : Double,
  y : Double,
  r : Double,
  t : Array[String],
  n : Double,
) -> Unit {
  p.group(
    x,
    y,
    0.0,
    fn() {
      for j = 0.0; j < n; j = j + 1.0 {
        p.group(0.0, 0.0, @math.PI * 2.0 * j / n, fn() {
          p.tile(-1.7, -10.0, 3.4, 4.0, black)
          p.tile(-1.0, -9.0, 2.0, 3.0, t[3])
        })
      }
      p.ellipse(0.0, 0.0, 7.0, 7.0, t[1], outline=black, width=1.6)
      p.ellipse(-0.6, -0.9, 6.0, 5.6, t[3])
      p.ellipse(0.0, 0.0, 3.8, 3.8, black)
      p.line("M-5 -4L-3 -5", t[4], width=1.7)
    },
    sx=r / 10.0,
    sy=r / 10.0,
  )
}

///|
fn cuff(p : Context, t : Array[String], detail : String) -> Unit {
  p.path("M-8 4L8 5L9 12L3 15L-9 12Z", t[0], outline=black, width=2.3)
  p.path("M-8 7L8 8L8 11L3 13L-8 10Z", t[2])
  p.line("M-6 8L1 10L6 10", if detail == "" { t[4] } else { detail }, width=1.6)
}

///|
fn plate(p : Context, t : Array[String], id : String, _side : Double) -> Unit {
  let trim = if id == "c" {
    armory_brass
  } else if id == "php" {
    armory_brass
  } else if id == "zig" {
    tint_zig
  } else {
    armory_steel
  }
  cuff(p, trim, "")
  p.path(
    "M-12 2L-11 -7L-6 -12H6L12 -6L11 3L7 9L-7 9Z",
    t[0],
    outline=black,
    width=2.6,
  )
  p.path("M-10 -5L-6 -11H6L11 -6L8 3L-6 6L-10 2Z", t[2])
  p.path("M-10 -5L-5 -11H6L9 -8L-4 -7L-9 -1Z", t[3])
  p.line("M-8 -7L-5 -10H0", t[4], width=1.8)
  p.path("M-8 5L-6 -1L3 -4L10 -1L8 5L-3 8Z", t[1], outline=black, width=1.5)
  p.line("M-6 1L2 -2L8 0", trim[3], width=1.5)
  p.line("M-1 6L0 1 M4 5L5 1", t[0], width=1.6)
  if id == "cpp" || id == "php" {
    jewel(
      p,
      -2.0,
      -4.0,
      3.9,
      5.0,
      if id == "cpp" {
        tint_dart
      } else {
        tint_lua
      },
    )
  }
  if id == "c" {
    p.line("M-6 -5L-2 -7 M-2 -4L2 -6", armory_gilt, width=2.0)
    rivet(p, 7.0, -5.0, armory_steel, 1.7)
  }
  if id == "zig" {
    p.line("M-9 -3L-3 -7L-3 -4L4 -7", armory_gilt, width=2.2)
  }
  if id == "bash" {
    p.path("M-8 -5L-4 -8H7L8 -4L-8 -2Z", black)
    p.line("M-5 -5H1", armory_aqua, width=2.0)
    p.tile(4.0, -7.0, 2.0, 2.0, armory_fire[2])
  }
}

///|
fn claws(p : Context, t : Array[String], id : String) -> Unit {
  cuff(p, armory_brass, "")
  p.path(
    "M-9 5Q-16 -6 -6 -10L-1 -9L2 -12L7 -9Q16 -7 9 4L3 10Z",
    t[0],
    outline=black,
    width=2.3,
  )
  p.path("M-10 2Q-11 -8 -7 -9L-1 -7L2 -10L8 -6L9 1L2 6Z", t[2])
  for i = 0.0; i < 3.0; i = i + 1.0 {
    p.group(-7.0 + i * 6.0, if i == 1.0 { -8.0 } else { -5.0 }, 0.23, fn() {
      p.path(
        "M-3 4L-3 -1L3 -6L2 4L-1 6Z",
        if id == "swift" {
          armory_brass[2]
        } else {
          bone
        },
        outline=black,
        width=1.6,
      )
      p.path(
        "M-2 2L-2 -1L2 -4L0 2Z",
        if id == "swift" {
          armory_brass[4]
        } else {
          t[3]
        },
      )
    })
  }
  p.line("M-6 4L2 6L7 3", t[3], width=1.7)
}

///|
fn hand(
  p : Context,
  _s : Pose,
  t : Array[String],
  id : String,
  x : Double,
  y : Double,
  angle : Double,
  size : Double,
  side : Double,
) -> Unit {
  let style = armory_arms.get(id).unwrap_or("")
  let tint = if id == "kotlin" && side < 0.0 {
    tint_elixir
  } else if id == "r" {
    armory_night
  } else {
    t
  }
  p.group(
    x,
    y,
    angle,
    fn() {
      if style == "plate" {
        return plate(p, tint, id, side)
      }
      if style == "scale" || style == "talon" {
        return claws(p, t, id)
      }
      if (style == "gem" || style == "petal") || style == "rune" {
        if id == "julia" {
          for n = 0.0; n < 5.0; n = n + 1.0 {
            p.group(0.0, 0.0, n * 1.256, fn() {
              p.path(
                "M-6 -3Q-8 -11 0 -13Q6 -10 5 -2Z",
                t[(if n % 2.0 != 0.0 { 3.0 } else { 2.0 }).to_int()],
                outline=black,
                width=1.7,
              )
            })
          }
          p.ellipse(
            0.0,
            0.0,
            6.0,
            6.0,
            armory_brass[2],
            outline=black,
            width=1.5,
          )
          p.ellipse(-1.0, -1.0, 3.7, 3.7, armory_brass[3])
          p.tile(-3.0, -4.0, 3.0, 2.0, bone)
          return
        }
        if style == "gem" {
          if id == "elixir" {
            p.path(
              "M-6 5Q-14 2 -15 -8L-9 -4L-5 -15L-2 -10L6 -16L8 -5L13 -9L10 3Z",
              t[2],
              outline=black,
              width=2.0,
            )
          }
          cuff(p, if id == "elixir" { armory_night } else { armory_brass }, "")
          p.path(
            "M-12 -3L-7 -10L5 -12L12 -6L10 2L1 10L-9 6Z",
            t[0],
            outline=black,
            width=2.5,
          )
          p.path("M-11 -3L-6 -9L5 -10L10 -6L9 1L1 8L-7 5Z", t[1])
          p.path("M-10 -3L-4 -8L5 -10L2 -4L8 1L2 7Z", t[3])
          p.path("M-2 -4L6 -9L10 -5L7 0Z M-9 -1L1 6L-7 4Z", t[2])
          p.path("M-9 -4L-5 -9L1 -9L-4 -4Z", t[4])
          gleam(p, -4.0, -5.0, 0.57, bone)
          return
        }
        glove(p, t, 0.0, 0.0, 0.0, 0.96)
        p.path(
          "M-9 -1Q-2 -7 8 -3L7 5L1 7L-7 4Z",
          armory_night[1],
          outline=t[3],
          width=1.6,
        )
        if id == "lua" {
          p.path("M2 -3Q-1 2 5 2Q1 7 -4 2Q-6 -2 2 -3Z", armory_brass[3])
        } else {
          p.line("M-4 4L0 -3L4 4M-1 0L-3 -3", armory_brass[3], width=1.9)
        }
        return
      }
      if style == "paw" {
        cuff(
          p,
          if id == "r" {
            tint_ts
          } else {
            armory_night
          },
          if id == "js" {
            armory_gilt
          } else {
            bone
          },
        )
        p.path(
          "M-10 4Q-14 -6 -7 -8L-3 -8Q2 -15 6 -9Q14 -9 11 1L8 7L2 10L-6 8Z",
          tint[0],
          outline=black,
          width=2.4,
        )
        p.path(
          "M-10 1Q-12 -7 -6 -7L-3 -6Q2 -14 5 -7Q12 -7 9 1Q5 7 -3 5Z",
          tint[2],
        )
        p.line("M-9 -3L-6 -5M-2 -6L1 -9L3 -8M7 -5L8 -5", tint[4], width=2.0)
        p.line("M-4 -6L-4 -3 M5 -7L5 -4", tint[1], width=1.7)
        p.path(
          "M-4 3L0 -1L5 1L6 4L2 7L-2 6Z",
          if id == "js" {
            armory_night[1]
          } else if id == "r" {
            tint_ts[2]
          } else {
            bone
          },
        )
        if id == "js" {
          p.line("M1 0L-1 3H3L1 6", armory_brass[3], width=1.3)
        }
        return
      }
      cuff(
        p,
        if id == "java" || id == "moonbit" {
          armory_night
        } else {
          armory_steel
        },
        if id == "moonbit" {
          "#caff34"
        } else {
          bone
        },
      )
      glove(p, t, 0.0, -1.0, 0.0, 1.0)
      if style == "wrap" {
        p.line(
          "M-8 -1L5 -7M-6 3L8 -4M-2 5L9 0",
          if id == "dart" {
            armory_steel[3]
          } else {
            "#96d6ff"
          },
          width=1.6,
        )
        if id == "dart" {
          p.path("M-7 4L2 -7L5 3Z", "#19f4eb", outline=black, width=1.3)
        }
      } else {
        p.line("M-7 7L6 8", black, width=1.5)
        p.line(
          "M-6 9L4 10",
          if id == "moonbit" {
            "#caff32"
          } else {
            bone
          },
          width=1.9,
        )
        if id == "go" {
          p.line("M-5 1L-1 -3L2 0L6 -4", bone, width=2.0)
        }
        if id == "java" {
          p.path("M-6 0L-5 -4L2 -2L1 2Z", bone)
        }
        if id == "moonbit" {
          gleam(p, -5.0, -4.0, 0.68, bone)
        }
      }
    },
    sx=size,
    sy=size,
  )
}

///|
fn shoe(
  p : Context,
  t : Array[String],
  id : String,
  x : Double,
  y : Double,
  tilt : Double,
  side : Double,
) -> Unit {
  let mech = ["c", "cpp", "bash", "php", "haskell"].contains(id)
  let inner = (((id == "moonbit" || id == "zig") || id == "go") || id == "js") ||
    id == "kotlin"
  if mech {
    let edge = if id == "bash" {
      armory_aqua
    } else if id == "c" || id == "php" {
      armory_gilt
    } else {
      t[4]
    }
    p.group(
      x,
      y,
      tilt,
      fn() {
        p.path(
          "M-9 2V-11L-6 -14H5L8 -9L14 -5L15 0L11 3H-7Z",
          t[0],
          outline=black,
          width=2.3,
        )
        p.path("M-8 -3V-10L-5 -12H5L6 -7L13 -5L12 -2Z", t[2])
        p.path("M-6 -3L2 -8L11 -6L13 -3Z", t[3])
        p.line("M-8 -1H13", black, width=1.8)
        p.line("M-7 -9H3", edge, width=1.8)
        p.tile(-1.0, 0.0, 4.0, 2.0, t[1])
      },
      sx=side,
      sy=1.0,
    )
  } else {
    boot(p, t, x, y, tilt, side)
    let accent = match id {
      "go" => "#ecffff"
      "js" => "#ffdb2c"
      "zig" => armory_brass[3]
      "kotlin" => bone
      "moonbit" => "#d5ff39"
      "swift" => armory_brass[3]
      _ => ""
    }
    p.group(
      x,
      y,
      tilt,
      fn() {
        if inner {
          p.line("M-6 -1H10", accent, width=2.0)
          p.path("M-6 -10L3 -8L-2 -5L-8 -6Z", armory_night[1])
          p.line("M-3 -9L1 -8M-3 -6L1 -5", bone, width=1.25)
          if id == "go" || id == "moonbit" {
            p.path(
              "M-7 -7L-16 -11L-13 -6L-16 -5L-8 -3Z",
              if id == "go" {
                bone
              } else {
                accent
              },
              outline=black,
              width=1.3,
            )
          }
        } else if ["swift", "cs", "scala", "dart", "julia"].contains(id) {
          p.line(
            "M2 -2L3 -5 M7 -2L7 -4",
            if accent == "" {
              bone
            } else {
              accent
            },
            width=1.7,
          )
        } else {
          p.line(
            "M-6 -1H10",
            if id == "lua" || id == "ocaml" {
              armory_gilt
            } else {
              t[3]
            },
            width=1.5,
          )
        }
      },
      sx=side,
      sy=1.0,
    )
  }
}
