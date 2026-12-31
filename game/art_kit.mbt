///|
let black : String = "#080e15"

///|
let bone : String = "#fff9df"

///|
let rust : Array[String] = [
  "#bf2f17", "#eb4610", "#ff7216", "#ffad37", "#ffec99",
]

///|
let pink : Array[String] = [
  "#9f0850", "#cf075d", "#fa187f", "#ff55a2", "#ffb5d5",
]

///|
let mint : String = "#caff32"

///|
let tint_rust : Array[String] = rust

///|
let tint_moonbit : Array[String] = pink

///|
let tint_python : Array[String] = [
  "#123883", "#1c57bd", "#2b8ce6", "#51c5fb", "#b5f9ff",
]

///|
let tint_go : Array[String] = [
  "#00617e", "#069cb6", "#18d6e5", "#66f4fc", "#c3fff5",
]

///|
let tint_js : Array[String] = [
  "#c26009", "#ef990b", "#ffda21", "#ffec54", "#fffdb0",
]

///|
let tint_cpp : Array[String] = [
  "#372474", "#653abf", "#9264fb", "#b498ff", "#ede4ff",
]

///|
let tint_java : Array[String] = [
  "#97799a", "#c79c9b", "#ffead0", "#fff4eb", "#ffffff",
]

///|
let tint_ruby : Array[String] = [
  "#8a1238", "#c40d3e", "#f52645", "#ff6161", "#ffc7bc",
]

///|
let tint_ts : Array[String] = [
  "#10275b", "#174596", "#2878d7", "#4eabff", "#c1eaff",
]

///|
let tint_c : Array[String] = [
  "#39516a", "#607da0", "#90b1d0", "#c4e4ec", "#f6fffa",
]

///|
let tint_cs : Array[String] = [
  "#074b54", "#0a9178", "#24d886", "#68f790", "#ceffbd",
]

///|
let tint_swift : Array[String] = [
  "#9e1e1a", "#da331b", "#ff5426", "#ff9343", "#ffe57c",
]

///|
let tint_kotlin : Array[String] = [
  "#7a156d", "#be267a", "#f14b7c", "#fe9173", "#ffdc9c",
]

///|
let tint_php : Array[String] = [
  "#474376", "#6f73b4", "#98a1e3", "#c3c9fa", "#ffebff",
]

///|
let tint_lua : Array[String] = [
  "#171655", "#32339c", "#504bde", "#727fff", "#b1cfff",
]

///|
let tint_zig : Array[String] = [
  "#a2440e", "#e78010", "#ffbb1a", "#ffe064", "#ffffbe",
]

///|
let tint_dart : Array[String] = [
  "#014560", "#03778a", "#0abdb3", "#53f3cb", "#ddffbd",
]

///|
let tint_scala : Array[String] = [
  "#831832", "#ac1d2d", "#ed3037", "#ff633a", "#ffbc6e",
]

///|
let tint_elixir : Array[String] = [
  "#481167", "#7627b4", "#b452f6", "#d988ff", "#ffe1ff",
]

///|
let tint_haskell : Array[String] = [
  "#43236c", "#694d97", "#8c62bc", "#b391de", "#f6dafa",
]

///|
let tint_r : Array[String] = [
  "#222d52", "#424f71", "#738aae", "#a6bfd5", "#f6f6ec",
]

///|
let tint_julia : Array[String] = [
  "#065039", "#0f7838", "#42b647", "#83f463", "#dfff88",
]

///|
let tint_ocaml : Array[String] = [
  "#8b4026", "#b46926", "#e69b3d", "#ffca68", "#fff0b7",
]

///|
let tint_bash : Array[String] = [
  "#102738", "#223b46", "#355759", "#55827b", "#92bdaa",
]

///|
fn joint(
  p : Context,
  path : String,
  palette : Array[String],
  width : Double,
) -> Unit {
  p.line(path, black, width=width + 5.0)
  p.line(path, palette[0], width~)
  p.line(path, palette[2], width=width - 2.2)
}

///|
fn glove(
  p : Context,
  pal : Array[String],
  x : Double,
  y : Double,
  angle : Double,
  sz : Double,
) -> Unit {
  p.group(
    x,
    y,
    angle,
    fn() {
      p.path("M-8 5L3 4L4 11L-6 13Z", pal[0], outline=black, width=2.0)
      p.path(
        "M-10 4Q-14 -5 -7 -9Q-1 -13 5 -11Q13 -8 10 -2L11 2Q10 9 2 9L-5 8Z",
        pal[0],
        outline=black,
        width=2.5,
      )
      p.path("M-10 2Q-11 -6 -5 -9Q3 -13 8 -7Q11 -3 8 1Q3 6 -6 5Z", pal[2])
      p.path("M-9 -1Q-8 -10 1 -10L4 -7Q-3 -8 -7 0Z", pal[3])
      p.line("M-7 -5L-3 -8", pal[4], width=2.5)
      p.line("M-2 5L-3 1L2 -1L5 2L9 0", pal[0], width=2.0)
      p.tile(1.0, -5.0, 2.0, 2.0, pal[1])
    },
    sx=sz,
    sy=sz,
  )
}

///|
fn boot(
  p : Context,
  pal : Array[String],
  x : Double,
  y : Double,
  angle : Double,
  sx : Double,
) -> Unit {
  p.group(
    x,
    y,
    angle,
    fn() {
      p.path(
        "M-8 0L-6 -6Q-5 -12 3 -11L5 -8Q13 -7 13 -1Q12 2 7 2H-7Z",
        pal[0],
        outline=black,
        width=2.4,
      )
      p.path("M-7 -2L-4 -9L1 -10L4 -7Q10 -6 11 -2Z", pal[2])
      p.path("M2 -6L7 -5L9 -3H4Z", pal[3])
    },
    sx~,
    sy=1.0,
  )
}
