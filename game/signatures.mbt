///|
let signatures_t : Array[String] = tint_rust

///|
let signatures_hot : Array[String] = tint_moonbit

///|
let signatures_brass : Array[String] = [
  "#8b3c1e", "#cc601b", "#ffad28", "#ffdf62", "#ffffbb",
]

///|
let signatures_deep : String = "#29243d"

///|
fn claw_tips(p : Context, closed : Bool) -> Unit {
  if closed {
    p.path("M-14 -1L-8 -4L-5 -1L-3 5L6 6L9 10L3 13L-7 11Z", signatures_t[1])
    p.line("M-10 3L-6 7L0 8", signatures_t[3], width=2.0)
    p.line("M2 -12L6 -7M-4 -13L0 -7", signatures_t[0], width=1.65)
    p.line("M3 -11L7 -7", signatures_t[4], width=1.5)
  } else {
    p.path(
      "M-14 -10L-6 -18L-5 -10L-8 -12L-12 -7Z M9 -17L14 -10L10 -9L8 -11Z",
      signatures_brass[3],
    )
    p.path("M-9 -15L-6 -18L-6 -14Z M9 -16L11 -13L9 -12Z", bone)
    p.path("M-11 8L-7 6L0 9L7 7L11 2L14 3L10 9L1 13L-8 10Z", signatures_t[0])
    p.line("M-9 4L-5 6L-2 6M7 3L12 -4", signatures_t[3], width=1.7)
    p.line("M-12 -6L-10 -4M-13 -2L-10 0", signatures_t[1], width=1.65)
  }
  p.path(
    "M-11 10Q0 15 11 9L8 17Q0 21 -8 17Z",
    signatures_deep,
    outline=black,
    width=2.0,
  )
  p.line("M-7 12L-4 16M-1 14L2 17M5 13L8 15", signatures_brass[3], width=2.4)
  cog(p, -6.0, 7.0, 6.8, armory_brass, 8.0)
}

///|
fn shell(p : Context, s : Pose) -> Unit {
  p.path(
    "M-32 7L-24 10L-14 11L-7 14L6 14L15 11L25 11L27 11L17 16L6 18L-10 18L-22 14Z",
    signatures_t[1],
  )
  p.line("M-15 13L-9 15M11 15L15 14", signatures_t[3], width=1.9)
  for d in [-1.0, 1.0] {
    p.group(
      0.0,
      0.0,
      0.0,
      fn() {
        p.path(
          "M28 -6L36 -8L34 1L39 4L30 9L23 7L27 1Z",
          signatures_t[0],
          outline=black,
          width=1.65,
        )
        p.path("M29 -6L34 -7L32 1L35 3L30 6L26 6Z", signatures_t[1])
        p.line("M29 -4L33 -5", signatures_t[4], width=1.55)
        rivet(p, 31.0, 3.0, signatures_brass, 2.35)
      },
      sx=d,
      sy=1.0,
    )
  }
  p.line("M-21 -7L-18 -10M-18 -5L-14 -9", signatures_t[4], width=1.8)
  p.tile(-24.0, 2.0, 3.0, 2.0, signatures_brass[3])
  p.tile(-21.0, 5.0, 2.0, 2.0, signatures_t[0])
  p.tile(-17.0, 2.0, 2.0, 2.0, signatures_t[0])
  p.line("M-8 14L-6 18M0 15V19M8 14L7 18", signatures_t[0], width=1.45)
  if !s.hurt && s.wave > 0.61 {
    gleam(p, -23.0, -10.0, 0.68, bone)
  }
}

///|
fn jacket(p : Context, _s : Pose) -> Unit {
  p.path(
    "M-16 -10L-9 -13L11 -11L16 -6L13 9L8 14L-14 12L-17 3Z",
    signatures_deep,
    outline=black,
    width=2.0,
  )
  p.path(
    "M-16 -8L-11 -11L-7 -5L-10 11L-15 9Z M12 -8L15 -6L12 8L10 10Z",
    signatures_hot[1],
  )
  p.line("M-9 -6L-13 5M12 -4L10 6", signatures_hot[3], width=1.7)
  p.path("M3 -4Q-4 4 2 7Q7 9 9 3Q9 13 -1 11Q-12 4 3 -4Z", mint)
  gleam(p, 6.0, 2.0, 0.72, bone)
  p.line("M-11 11L-4 13L6 13", signatures_hot[3], width=2.0)
}

///|
fn rabbit_ears(p : Context, s : Pose) -> Unit {
  p.path(
    "M-28 -10Q-40 -4 -54 -11L-47 -7L-40 -6L-45 -1Q-36 0 -27 -5Z",
    signatures_hot[0],
  )
  p.line("M-29 -12L-33 -6 M-32 -13L-37 -7", signatures_hot[4], width=1.65)
  p.line("M-22 -8L-25 -4", signatures_hot[3], width=1.7)
  p.path(
    "M-46 -19L-43 -17L-45 -2L-49 0L-49 -6Z",
    signatures_deep,
    outline=black,
    width=1.0,
  )
  p.line("M-47 -15L-48 -7", mint, width=2.1)
  p.ellipse(-44.0, -1.0, 3.7, 4.0, "", outline=black, width=3.7)
  p.ellipse(-44.0, -1.0, 3.7, 4.0, "", outline=mint, width=1.65)
  if !s.hurt && s.wave > 0.7 {
    gleam(p, -43.0, 1.0, 0.74, bone)
  }
}

///|
fn rabbit_face(p : Context, s : Pose) -> Unit {
  p.line("M-19 7L-16 10M-14 8L-11 11", signatures_hot[4], width=1.9)
  p.line("M17 -12L19 -10", signatures_hot[3], width=2.0)
  p.path(
    "M-23 -3L-24 3L-31 0L-30 -5Z",
    signatures_deep,
    outline=black,
    width=1.8,
  )
  rivet(p, -27.0, -1.0, tint_cs, 2.6)
  p.path("M-16 12L-12 15L-23 18Z", mint, outline=black, width=1.25)
  if !s.hurt && s.wave < -0.65 {
    gleam(p, 24.0, -9.0, 0.95, bone)
  }
}

///|
fn flying_shoe(p : Context) -> Unit {
  p.path(
    "M44 -38L52 -38L54 -24L45 -25Z",
    signatures_deep,
    outline=black,
    width=1.45,
  )
  p.line("M46 -35L51 -35 M47 -31L51 -31", mint, width=1.6)
  p.path("M55 -26L66 -27L70 -32L71 -27L66 -23L57 -22Z", mint)
  p.line("M59 -39L57 -34 M64 -40L62 -35", signatures_hot[0], width=1.6)
  p.line("M26 -31L37 -32L33 -29L42 -30", signatures_hot[4], width=1.55)
}

///|
fn cobra_hood(p : Context, _s : Pose, t : Array[String]) -> Unit {
  p.path(
    "M-19 23Q-39 15 -43 -7Q-47 -31 -22 -29Q-4 -27 4 -16L0 12Z",
    t[0],
    outline=black,
    width=2.5,
  )
  p.path("M-19 20Q-37 11 -41 -9Q-42 -29 -22 -27L-11 -21Z", signatures_brass[1])
  p.path("M-24 15Q-38 7 -39 -12Q-37 -27 -22 -25L-17 -17Z", signatures_brass[3])
  p.path(
    "M-21 11L-35 -10L-29 -7L-32 -21L-19 -11Z",
    t[1],
    outline=black,
    width=1.7,
  )
  p.line("M-29 -17L-24 -10 M-35 -3L-25 7", t[3], width=1.6)
  p.line("M-36 -14L-31 -21L-26 -22", bone, width=2.0)
}

///|
fn cobra_crown(p : Context, s : Pose, t : Array[String]) -> Unit {
  p.path(
    "M-24 -1L-23 -11L-13 -20L1 -22L20 -14L12 -11L4 -13L-5 -11L-14 -14Z",
    t[0],
    outline=black,
    width=1.7,
  )
  p.line("M-21 -7L-13 -16L-3 -13L4 -17L16 -13", signatures_brass[2], width=3.0)
  p.line("M-21 -9L-14 -16L-8 -16", signatures_brass[4], width=1.4)
  jewel(p, 0.0, -17.0, 6.0, 7.0, tint_dart)
  p.line("M-17 -1L-20 3L-16 6M-11 2L-13 5", t[3], width=2.0)
  p.line("M-9 7L-3 7M20 14L14 17", signatures_brass[4], width=1.5)
  if !s.hurt && s.wave > 0.55 {
    gleam(p, -2.0, -20.0, 0.8, bone)
  }
}

///|
fn scales(
  p : Context,
  _s : Pose,
  t : Array[String],
  _x : Double,
  _top : Double,
) -> Unit {
  for i = 0.0; i < 5.0; i = i + 1.0 {
    p.group(-36.0 + i * 13.0, -10.0 + i % 2.0 * 1.25, -0.18, fn() {
      p.path("M-3 -2L2 -4L6 -1L2 2Z", if i % 2.0 != 0.0 { t[0] } else { t[3] })
      p.line("M-1 -2L2 -3", t[4], width=1.3)
    })
  }
  p.line("M-34 -7L-26 -5M10 -6L17 -6M26 -11L29 -12", t[3], width=1.6)
  p.line(
    "M-27 -21L-20 -23M4 -19L13 -20M20 -22L28 -23",
    signatures_brass[4],
    width=1.8,
  )
  p.path(
    "M-24 -20L-17 -24L-12 -18L-20 -17Z M13 -18L16 -24L22 -23L20 -18Z",
    t[1],
  )
}

///|
fn snake_pendant(
  p : Context,
  x : Double,
  top : Double,
  s : Pose,
  _t : Array[String],
) -> Unit {
  let dx = x * 0.48 - 10.0
  p.group(dx, top + 20.0, s.tilt * 0.4, fn() {
    p.path(
      "M-10 -3L0 1L11 -2L9 2L2 8L-8 6Z",
      signatures_brass[1],
      outline=black,
      width=1.8,
    )
    p.line("M-9 0L1 4L10 -1", signatures_brass[3], width=2.0)
    jewel(p, 3.0, 5.0, 5.6, 6.0, tint_dart)
  })
}
