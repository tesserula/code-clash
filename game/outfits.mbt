///|
let outfits_gold : Array[String] = [
  "#873e22", "#c47524", "#ffbc21", "#ffdf56", "#fffaad",
]

///|
let outfits_cool : Array[String] = [
  "#131d35", "#263453", "#424f68", "#7995ab", "#d5f1ef",
]

///|
let outfits_pearl : Array[String] = [
  "#736287", "#b69dbe", "#dcd2da", "#fff6eb", "#fff",
]

///|
let outfits_red : Array[String] = [
  "#840e30", "#bc2433", "#ef3c39", "#ff7848", "#ffdb6e",
]

///|
let outfits_a : String = "#54ffdd"

///|
let outfits_y : String = "#ffcb45"

///|
let outfits_v : String = "#ab66ff"

///|
fn silhouette(p : Context, s : Pose, t : Array[String], id : String) -> Unit {
  let f = s.wave
  match id {
    "js" =>
      p.group(-10.0, 8.0, f * 0.08, fn() {
        p.path(
          "M-42 -29L-19 -16L-31 -11L-21 -11L-24 0L-18 -7L-6 -18L-25 -14L-31 -6Z",
          "#45213c",
          outline=black,
          width=1.5,
        )
        p.path("M-42 -29L-26 -19L-34 -19L-29 -11Z", bone)
        if f > 0.4 || s.wind {
          p.line(
            "M-44 -34L-50 -30L-49 -36L-54 -32 M-51 -19L-55 -13H-48",
            outfits_y,
            width=1.7,
          )
          gleam(p, -46.0, -23.0, 0.56, bone)
        }
      })
    "go" => {
      p.group(-15.0, -3.0, 0.14 + f * 0.08, fn() {
        p.path(
          "M-8 -10L1 -15L10 -8L9 13L-9 14L-11 6Z",
          outfits_cool[1],
          outline=black,
          width=2.6,
        )
        p.line("M-7 -7L-8 4L-4 10", outfits_y, width=2.0)
        rivet(p, -5.0, -5.0, armory_steel, 2.0)
      })
      p.group(-12.0, -12.0, 0.06 * f, fn() {
        p.path(
          "M4 3Q-13 -12 -36 -5L-50 -10L-44 -3L-49 3L-31 0L-6 9Z",
          outfits_gold[1],
          outline=black,
          width=2.0,
        )
        p.path("M1 5Q-19 -8 -39 -4L-46 -7L-40 0L-29 -2L-8 7Z", outfits_gold[3])
        p.line("M-32 -5L-30 -1M-37 -5L-35 0", outfits_red[1], width=2.0)
      })
    }
    "cpp" => {
      p.group(-23.0, -2.0, -0.56 + 0.04 * f, fn() {
        p.path("M-3 6V-39H4V6Z", outfits_red[1], outline=black, width=2.2)
        p.line("M-2 -34L4 -31M-2 -28L4 -25", outfits_gold[2], width=1.8)
        jewel(p, 0.5, -40.0, 5.0, 6.0, tint_dart)
        p.path(
          "M-12 -19L0 -15L12 -19L9 -10L0 -8L-9 -10Z",
          outfits_gold[2],
          outline=black,
          width=1.9,
        )
      })
      p.line("M-26 1L-40 8L-49 11", outfits_gold[2], width=1.6)
      p.line("M-28 -9L-37 -8L-45 -6", t[4], width=1.6)
    }
    "ts" =>
      p.group(-14.0, -8.0, 0.07 * f, fn() {
        for i = 0.0; i < 3.0; i = i + 1.0 {
          p.group(-i * 3.0, 0.0, -0.6 - i * 0.25, fn() {
            p.line("M0 4V-35", outfits_cool[4], width=2.0)
            p.path(
              "M-1 -27L-6 -35L0 -33L5 -36L3 -27L0 -24Z",
              t[2],
              outline=black,
              width=1.7,
            )
            p.line("M0 -33L0 -26", outfits_a, width=1.6)
          })
        }
        p.path(
          "M5 -14Q-17 -15 -39 13L-27 10L-30 18L-16 13L-17 19L1 11Z",
          t[0],
          outline=black,
          width=2.1,
        )
        p.line("M-33 9L-20 0M-25 14L-10 5M-15 16L-5 10", t[2], width=2.0)
        p.line("M-33 9L-29 6M-24 13L-19 10", bone, width=1.75)
      })
    "c" =>
      for i = 0.0; i < 2.0; i = i + 1.0 {
        p.group(-23.0 - i * 6.0, 1.0, -0.14 - i * 0.22, fn() {
          p.path(
            "M-5 7L-5 -19L4 -21L5 6Z",
            outfits_cool[2],
            outline=black,
            width=2.0,
          )
          p.path(
            "M-6 -18V-24L4 -26L5 -20Z",
            outfits_cool[3],
            outline=black,
            width=1.65,
          )
          p.line("M-4 -22L3 -23", black, width=2.4)
          p.line("M-3 -16L-3 -10", outfits_cool[4], width=2.0)
          if s.hit || f > 0.7 {
            p.ellipse(0.0, -30.0 - 3.0 * f, 3.0, 2.4, "#c2ffff96")
          }
        })
      }
    "cs" => {
      p.group(-11.0, 7.0, 0.12 * f, fn() {
        p.path(
          "M-40 -11Q-27 -26 -10 -17L-7 -11L-17 -14L-11 -7L-29 -10L-39 -3Z",
          t[1],
          outline=black,
          width=1.8,
        )
        p.line("M-36 -11L-31 -8M-28 -14L-24 -9M-19 -12L-16 -8", t[3], width=2.0)
      })
      p.group(0.0, -7.0, 0.09 * f, fn() {
        p.path(
          "M-11 -5Q-30 -34 -53 -30L-41 -18L-54 -15L-35 -7L-45 -3Q-29 3 -15 8Z",
          t[0],
          outline=black,
          width=2.6,
        )
        p.path("M-18 4L-32 -18L-48 -29L-35 -16L-48 -15L-29 -8L-39 -4Z", t[2])
        p.line("M-46 -28L-25 -13L-20 -4M-45 -14L-28 -9", t[4], width=1.7)
        p.line("M-36 -25L-26 -21", outfits_y, width=2.0)
      })
    }
    "swift" =>
      p.group(-9.0, -11.0, 0.16 * f, fn() {
        p.path(
          "M7 15Q-24 26 -51 6L-26 8Q-51 -1 -56 -14L-35 -7L-48 -24L-27 -13L-33 -31Q-7 -23 0 -5Z",
          t[0],
          outline=black,
          width=2.5,
        )
        p.path("M-4 9L-49 -10L-26 -4L-44 -20L-20 -10L-29 -26L-13 -16Z", t[2])
        p.path(
          "M-10 6L-50 -11L-29 -7L-21 -8Z M-43 -19L-24 -10L-27 -9Z M-30 -26L-21 -14L-13 -12Z",
          bone,
        )
        p.line("M-40 10L-28 13M-21 15L-10 16", outfits_gold[3], width=2.0)
      })
    "kotlin" =>
      p.group(-9.0, 0.0, -0.12 * f, fn() {
        p.path(
          "M-5 5Q-45 5 -48 -25L-57 -37L-40 -33Q-13 -32 -5 5Z",
          "#6f268b",
          outline=black,
          width=2.7,
        )
        p.path("M-8 2Q-39 -2 -51 -33Q-19 -28 -8 2Z", outfits_v)
        p.path("M-52 -33L-35 -28L-40 -24L-31 -18L-41 -16Z", bone)
        p.line("M-35 -14L-21 -6", "#ed98ff", width=2.2)
      })
    "ruby" =>
      for d in [-1.0, 1.0] {
        p.group(
          0.0,
          -7.0,
          0.28 * f,
          fn() {
            p.path(
              "M19 -1L33 -15L34 1L29 -5L21 9Z M36 -15L45 -22L48 -2L43 -8L38 -4Z",
              "#4e1742",
            )
            p.line("M22 -8L35 -19L47 -27M35 -18L36 0", "#ff937d", width=1.5)
            jewel(p, 43.0, -21.0, 3.0, 4.0, tint_ruby)
          },
          sx=d,
          sy=1.0,
        )
      }
    "lua" =>
      p.group(-17.0, 0.0, 0.2 + s.wave * 0.14, fn() {
        p.line("M-13 17L-23 -37", black, width=6.0)
        p.line("M-13 16L-23 -36", outfits_gold[1], width=3.0)
        p.line("M-15 15L-22 -33", outfits_gold[3], width=1.2)
        p.path(
          "M-23 -26Q-43 -31 -29 -46Q-33 -33 -21 -34L-14 -39Q-11 -30 -23 -26Z",
          outfits_gold[2],
          outline=black,
          width=2.0,
        )
        jewel(p, -22.0, -42.0, 6.0, 8.0, tint_ts)
        gleam(p, -24.0, -45.0, 0.7, bone)
      })
    "zig" => {
      p.group(0.0, 0.0, s.wave * 0.25, fn() {
        p.line(
          "M-11 -7L-36 -26L-30 -16L-35 -18M-17 -6L-38 -2L-43 3M-24 -17L-26 -25",
          "#518ac0",
          width=1.7,
        )
        p.line("M-19 -6L-44 2M-21 -13L-35 -25", bone, width=1.7)
      })
      p.path(
        "M-6 4L-41 12L-19 16L-9 12Z",
        outfits_gold[2],
        outline=black,
        width=1.8,
      )
      p.line("M-26 9L-22 14M-18 8L-14 13", black, width=2.2)
    }
    "dart" =>
      p.group(-18.0, -2.0, -0.45 + f * 0.1, fn() {
        p.line("M-9 17V-30", black, width=6.0)
        p.line("M-9 16V-28", outfits_a, width=2.0)
        p.line("M-16 -15H-2", black, width=4.0)
        p.line("M-14 -16H-3", bone, width=1.65)
        p.ellipse(-9.0, -30.0, 4.0, 4.0, black, outline=t[4], width=1.4)
        p.path(
          "M-6 -29L-26 -36L-22 -30L-29 -28L-8 -26Z",
          outfits_red[2],
          outline=black,
          width=1.6,
        )
      })
    "scala" =>
      for d in [-1.0, 1.0] {
        p.group(
          0.0,
          -7.0,
          0.28 * f,
          fn() {
            p.path(
              "M14 -2L20 -20Q27 -36 56 -39L47 -27L56 -28L45 -14L48 -6L37 -11L35 2L27 -10L19 4Z",
              t[0],
              outline=black,
              width=2.0,
            )
            p.path(
              "M19 -4L25 -22L50 -36L36 -22L50 -26L35 -15L35 -5L30 -13Z",
              t[2],
            )
            p.line(
              "M20 -7L29 -22L50 -35M29 -21L32 -13",
              outfits_gold[2],
              width=2.1,
            )
            p.path(
              "M24 -19L21 -31L31 -26Z",
              outfits_gold[3],
              outline=black,
              width=1.7,
            )
          },
          sx=d,
          sy=1.0,
        )
      }
    "elixir" =>
      p.group(-6.0, -4.0, f * 0.12, fn() {
        p.path(
          "M-2 2C-26 16 -45 -8 -40 -23Q-56 -7 -42 8L-53 3Q-44 27 -13 19Z",
          t[0],
          outline=black,
          width=2.6,
        )
        p.path("M-6 6Q-42 13 -41 -17Q-48 0 -35 11L-46 9Q-34 22 -13 15Z", t[2])
        p.path("M-35 11L-26 14L-15 10L-19 16Z", t[4])
        jewel(p, -47.0, -26.0 - 5.0 * f, 3.0, 5.0, tint_elixir)
      })
    "haskell" => {
      p.path(
        "M-9 -12L-28 -17L-40 9L-48 15L-32 12L-36 20L-13 14Z",
        t[0],
        outline=black,
        width=2.4,
      )
      p.line("M-35 9L-27 4L-28 11L-13 6", outfits_gold[2], width=1.8)
    }
    "r" =>
      p.group(-11.0, 7.0, f * 0.12, fn() {
        p.path(
          "M-43 -19L-37 -26L-31 -21L-17 -26L-19 -16L-8 -15L-11 4L-30 4Z",
          t[1],
          outline=black,
          width=2.4,
        )
        p.path(
          "M-42 -16L-35 -23L-31 -19L-21 -21L-25 -14L-16 -13L-20 -4L-34 1Z", bone,
        )
        p.line("M-34 -20L-29 -15L-27 -2 M-21 -15L-19 -5L-16 1", t[0], width=5.0)
      })
    "julia" =>
      for d in [-1.0, 1.0] {
        p.group(
          0.0,
          -6.0,
          d * 0.1 * f,
          fn() {
            p.path(
              "M4 15Q13 -5 31 -8L49 -24Q56 8 21 13L34 18Q10 24 4 15Z",
              t[0],
              outline=black,
              width=2.4,
            )
            p.path("M13 13L33 -3L46 -19Q50 4 13 13Z", t[2])
            p.line(
              "M18 10L40 -6L45 -15M35 -1L45 -3M22 15L29 18",
              t[4],
              width=1.8,
            )
          },
          sx=d,
          sy=1.0,
        )
      }
    "ocaml" =>
      p.group(-22.0, -7.0, -0.12, fn() {
        p.path("M-17 -14L6 -16L11 17L-16 18Z", t[0], outline=black, width=2.4)
        p.path("M-17 -10L4 -13L6 11L-14 12Z", t[1])
        p.line("M-14 -3L1 -5M-10 -11L-8 12", t[3], width=2.0)
        p.path(
          "M-18 -22H5L9 -8L-20 -7Z",
          outfits_red[2],
          outline=black,
          width=2.0,
        )
        p.ellipse(
          -17.0,
          -15.0,
          7.0,
          8.0,
          outfits_red[3],
          outline=black,
          width=2.1,
        )
        p.line(
          "M-18 -9Q-23 -17 -16 -20Q-12 -16 -17 -14",
          outfits_red[0],
          width=1.7,
        )
        p.line("M-5 -21L-3 -9", outfits_gold[3], width=2.5)
      })
    "bash" =>
      p.group(-25.0, -2.0, f * 0.08, fn() {
        p.line("M6 8Q-14 28 -22 13L-29 0L-24 -9", black, width=7.0)
        p.line("M6 8Q-14 28 -22 13L-29 0L-24 -9", t[2], width=3.0)
        p.path(
          "M-31 -4L-30 -15L-23 -18L-18 -13L-20 -6L-26 -2Z",
          t[2],
          outline=black,
          width=2.0,
        )
        p.line("M-27 -14L-24 -10L-21 -14", outfits_a, width=2.0)
      })
    _ => ()
  }
}

///|
fn clasp(
  p : Context,
  x : Double,
  yy : Double,
  width : Double,
  t : Array[String],
  button : Array[String],
) -> Unit {
  p.group(
    x,
    yy,
    0.0,
    fn() {
      p.path(
        "M-14 -3Q1 0 14 -3L13 3Q1 8 -14 3Z",
        t[0],
        outline=black,
        width=1.8,
      )
      p.line("M-12 -1Q2 2 12 -1", t[2], width=2.0)
      jewel(p, 2.0, 1.0, 4.2, 4.6, button)
    },
    sx=width / 28.0,
    sy=1.0,
  )
}

///|
fn costume(p : Context, _s : Pose, t : Array[String], id : String) -> Unit {
  let edge = if id == "scala" { outfits_red } else { t }
  match id {
    "js" | "ts" => {
      p.line("M-12 -10L-14 -2L-11 7L-6 10 M13 -11L16 -6L16 4", t[2], width=2.5)
      p.line("M-13 -3L-10 0M-10 3L-7 6", t[4], width=1.6)
      p.path("M-7 10L15 7L12 13L-5 14Z", t[0], outline=black, width=1.2)
      p.line(
        "M-4 11L9 10",
        if id == "js" {
          outfits_gold[3]
        } else {
          outfits_a
        },
        width=1.7,
      )
    }
    "go" => {
      p.path(
        "M-12 -12L-6 -11L-11 3L8 11L5 15L-15 7Z",
        outfits_cool[1],
        outline=black,
        width=1.5,
      )
      p.line("M-11 -7L-13 4L4 13", outfits_cool[3], width=1.6)
      p.path(
        "M-13 -4L-7 -6L2 -1L14 -6L11 -1L3 4Z",
        outfits_gold[2],
        outline=black,
        width=1.6,
      )
      rivet(p, -5.0, 7.0, outfits_gold, 3.3)
    }
    "cpp" | "c" | "bash" => {
      p.line(
        "M-14 -5L2 1L15 -5 M-11 7L2 12L12 7",
        if id == "c" {
          outfits_gold[2]
        } else {
          t[3]
        },
        width=1.7,
      )
      p.line("M-12 10L1 15L11 11", black, width=2.0)
      if id == "bash" {
        p.path(
          "M-11 -3L-6 -6H13L15 4L9 9H-12Z",
          outfits_cool[1],
          outline=black,
          width=1.8,
        )
        p.tile(-8.0, -2.0, 19.0, 8.0, black)
        for i = 0.0; i < 5.0; i = i + 1.0 {
          p.tile(
            -6.0 + i * 3.5,
            4.0 - [2.0, 4.0, 6.0, 4.0, 2.0][i.to_int()],
            2.0,
            [2.0, 4.0, 6.0, 4.0, 2.0][i.to_int()],
            if i == 4.0 {
              outfits_y
            } else {
              outfits_a
            },
          )
        }
      } else {
        jewel(
          p,
          3.0,
          3.0,
          5.3,
          5.0,
          if id == "c" {
            outfits_gold
          } else {
            tint_dart
          },
        )
        rivet(p, -10.0, 2.0, t, 2.0)
        rivet(p, 12.0, 1.0, t, 2.0)
      }
    }
    "java" => {
      p.path(
        "M-16 -7Q0 0 17 -7L14 6L0 10L-15 4Z",
        outfits_cool[0],
        outline=black,
        width=1.0,
      )
      p.path("M-12 -7L0 4L12 -6L6 5L1 7L-7 2Z", outfits_red[2])
      clasp(p, 0.5, 7.0, 31.0, outfits_red, outfits_gold)
    }
    "cs" | "scala" => {
      p.path(
        "M-15 -8L4 -2L15 -7L10 8L4 14L-8 8Z",
        outfits_gold[1],
        outline=black,
        width=2.0,
      )
      p.path("M-10 -4L4 1L13 -5L7 9L4 11L-6 6Z", outfits_gold[3])
      p.line("M-6 1L4 5L10 1M-3 6L4 9L9 6", outfits_gold[0], width=1.5)
      p.line("M-11 -8L-16 1L-12 8 M15 -8L14 2L11 8", edge[3], width=2.6)
      jewel(p, 2.0, -1.0, 4.3, 5.0, t)
    }
    "swift" => {
      p.path(
        "M-16 -13L-6 -7L1 1L17 -9L9 8L4 13L-3 8L-3 12L-12 4L-9 4Z",
        bone,
        outline=black,
        width=1.9,
      )
      p.path("M-11 -8L0 4L10 1L4 7L-4 5Z", outfits_gold[1])
      p.line("M-5 -5L1 2L10 -2", outfits_y, width=2.6)
    }
    "kotlin" => {
      p.path(
        "M-16 -10L-5 -6L12 5L17 14L5 11L-9 14L-17 10Z",
        outfits_cool[0],
        outline=black,
        width=2.0,
      )
      p.path("M-12 -7L8 4L-4 11L-16 9Z", outfits_v)
      p.path("M13 -8L-9 4L-12 10L14 3Z", t[3], outline=black, width=1.7)
      clasp(p, 0.0, 7.0, 30.0, tint_lua, t)
    }
    "php" => {
      p.path(
        "M-15 -9L1 -3L16 -7L14 9L0 14L-11 9Z",
        tint_lua[0],
        outline=black,
        width=1.6,
      )
      p.line("M-13 -3L2 6L15 -2 M-10 5L1 12L11 5", outfits_gold[2], width=2.2)
      jewel(p, 0.0, 3.0, 5.0, 6.0, tint_elixir)
    }
    "ruby" => {
      p.path(
        "M-14 12L-13 -4L-22 -16L3 -5L20 -15L15 -4L15 10L5 15Z",
        outfits_cool[0],
        outline=black,
        width=2.0,
      )
      p.path("M-9 -2L2 13L12 -2L4 3Z", bone)
      p.line("M-13 -7L2 1L16 -8 M-9 9L-4 13", outfits_gold[2], width=1.9)
      jewel(p, 2.0, 2.0, 5.8, 6.0, t)
    }
    "lua" | "haskell" | "elixir" => {
      p.path(
        "M-14 -7Q0 1 13 -7L16 5L23 16L12 14L5 19L-5 15L-16 18L-24 13L-18 6Z",
        t[0],
        outline=black,
        width=2.4,
      )
      p.path("M-9 -6L2 0L12 -7L16 11L4 14L-7 11L-17 13Z", t[1])
      p.path("M-6 -5L2 0L12 -8L6 7L1 13Z", t[2])
      p.line(
        "M-18 11L-7 9L3 15L13 10L18 12",
        if id == "elixir" {
          outfits_a
        } else {
          outfits_y
        },
        width=1.8,
      )
      jewel(
        p,
        2.0,
        1.0,
        5.0,
        6.7,
        if id == "elixir" {
          tint_dart
        } else {
          outfits_gold
        },
      )
      if id == "elixir" {
        p.path(
          "M-14 8L1 14L15 7Q20 20 1 26L6 19Q-5 23 -14 8Z",
          t[1],
          outline=black,
          width=2.0,
        )
        p.line("M-7 14L-1 17L9 14", t[4], width=2.5)
      }
    }
    "zig" => {
      p.path(
        "M-14 -7L12 -4L15 4L1 13L-14 7Z",
        outfits_cool[1],
        outline=black,
        width=1.8,
      )
      p.path(
        "M-13 -5L14 -2L10 2L-12 -1Z M-10 3L10 6L2 10L-7 8Z",
        outfits_gold[2],
      )
      p.path("M-3 -4H8L3 0H7L-2 7L0 2H-6Z", bone, outline=black, width=1.0)
    }
    "dart" => {
      p.line("M-12 -5L7 10M14 -7L-8 9", outfits_cool[3], width=3.0)
      p.path(
        "M0 -5L4 -1L10 -3L7 2L10 8L4 6L-2 9L0 3L-5 -1L1 0Z",
        t[3],
        outline=black,
        width=1.45,
      )
      p.ellipse(3.0, 2.0, 2.0, 2.0, black)
      p.line("M-12 9L0 13L12 9", outfits_red[2], width=3.0)
    }
    "r" => {
      p.path(
        "M-17 10L-14 -11L-7 -9L4 3L10 -11L15 -8L19 10L9 15L1 12L-9 15Z",
        outfits_pearl[2],
        outline=black,
        width=2.0,
      )
      p.path("M-12 -7L-4 -4L1 9L-9 2L-6 0Z M11 -8L5 6L15 -1L10 -1Z", bone)
      p.path(
        "M-2 -7L8 -6L3 -1L5 5L2 12L-2 6L1 1Z",
        tint_ts[2],
        outline=black,
        width=1.4,
      )
      p.tile(9.0, 3.0, 6.0, 6.0, outfits_cool[1])
      p.tile(10.0, 6.0, 1.0, 2.0, outfits_a)
      p.tile(12.0, 5.0, 1.0, 3.0, outfits_a)
      p.tile(14.0, 3.0, 1.0, 5.0, outfits_a)
    }
    "julia" => {
      for i = -1.0; i <= 1.0; i = i + 1.0 {
        p.group(0.0, -3.0, -i * 0.9, fn() {
          p.path(
            "M0 1Q-15 10 0 22Q16 10 0 1Z",
            t[if i != 0 { 2 } else { 3 }],
            outline=black,
            width=1.8,
          )
          p.line("M0 8V18", t[1], width=1.6)
        })
      }
      jewel(p, 3.0, 0.0, 5.0, 5.0, tint_ruby)
    }
    "ocaml" => {
      p.path(
        "M-16 -9L12 -4L17 6L5 13L-13 9Z",
        outfits_red[0],
        outline=black,
        width=1.8,
      )
      p.path("M-12 -7L4 -1L15 -5L8 6L-8 3Z", outfits_red[2])
      p.line("M-13 -8L7 8", outfits_cool[1], width=5.0)
      p.line("M-12 -8L10 9", outfits_gold[2], width=1.5)
      clasp(p, 0.0, 8.0, 30.0, outfits_gold, tint_dart)
    }
    _ => ()
  }
}

///|
fn facewear(p : Context, s : Pose, t : Array[String], id : String) -> Unit {
  let light = s.victory || s.wave > 0.6
  match id {
    "go" => {
      p.path(
        "M-27 -9L-24 -19L-12 -24L10 -24L24 -19L26 -11L18 -14L-20 -14Z",
        outfits_gold[1],
        outline=black,
        width=2.0,
      )
      p.line(
        "M-24 -15L-19 -17 M2 -18H7M20 -17L24 -15",
        outfits_gold[3],
        width=3.0,
      )
      for x in [-8.0, 12.0] {
        p.group(x, -20.0, if x > 0.0 { 0.15 } else { -0.19 }, fn() {
          p.ellipse(
            0.0,
            0.0,
            10.5,
            7.6,
            outfits_gold[2],
            outline=black,
            width=2.0,
          )
          p.ellipse(
            0.0,
            0.0,
            8.0,
            5.7,
            outfits_cool[0],
            outline=black,
            width=1.3,
          )
          p.path("M-7 2Q-9 -4 -2 -5L6 -3L-2 -2L-4 3Z", t[1])
          p.path("M-6 0L-3 -4H0L-4 1Z M0 2L4 -3L6 -2L2 2Z", t[4])
        })
      }
      p.ellipse(
        -23.0,
        -4.0,
        3.6,
        6.0,
        outfits_gold[2],
        outline=black,
        width=2.0,
      )
      p.line("M-25 -6L-22 -7", bone, width=1.4)
      p.tile(-16.0, 4.0, 2.0, 2.0, t[0])
      p.tile(-20.0, 5.0, 2.0, 2.0, t[0])
      if light {
        gleam(p, -12.0, -24.0, 0.87, bone)
      }
    }
    "js" => {
      p.path("M-23 -21L-14 -15L-23 -10Z M21 -23L13 -16L20 -11Z", "#87363c")
      p.line("M-21 -18L-19 -15M18 -19L17 -15", "#ff8a54", width=1.8)
      p.path("M-6 -16L8 -17L2 -12L9 -12L-2 -6L0 -10H-7Z", black)
      p.path("M-4 -15H4L-2 -11H-4Z", outfits_gold[3])
      p.path(
        "M-25 1L-16 4L-23 5Z M-24 7L-18 10L-23 11Z M24 2L19 5L24 6Z",
        outfits_cool[1],
      )
      p.line("M-15 10L-11 12M16 11L19 9", outfits_gold[0], width=1.4)
      p.path(
        "M-26 -16L-31 -18L-30 -10L-26 -9Z",
        outfits_gold[3],
        outline=black,
        width=1.5,
      )
      p.line("M-29 -9V-6L-33 -2H-28L-31 2", outfits_y, width=1.9)
      if light {
        gleam(p, -25.0, -15.0, 0.68, bone)
      }
    }
    "cpp" => {
      p.path(
        "M-40 -22L-30 -33L-19 -35L-31 -29Z M-32 -27L-22 -32L-16 -30L-22 -30Z",
        outfits_gold[2],
      )
      p.line("M-28 -20L-22 -27L-16 -27", outfits_red[2], width=1.65)
      p.line("M-23 -7L-17 -12L-9 -15M-21 -12L-12 -18", t[4], width=1.4)
      p.line("M-14 -5L4 0L24 -7", outfits_gold[2], width=1.7)
      p.line("M-26 12L-17 14M22 8L25 3", t[3], width=2.0)
      rivet(p, -23.0, -3.0, t, 2.2)
      rivet(p, -16.0, 6.0, outfits_gold, 2.0)
      jewel(p, 0.0, -23.0, 3.8, 5.0, tint_dart)
      if light {
        gleam(p, 0.0, -25.0, 0.67, bone)
      }
    }
    "java" => {
      p.line(
        "M-5 -21Q-14 -29 -5 -35M6 -23Q6 -29 13 -32",
        outfits_gold[3],
        width=2.0,
      )
      p.path("M-21 -10Q-4 -5 20 -10L25 -12L23 -9Q0 -3 -19 -8Z", outfits_gold[1])
      p.line(
        "M-14 -13Q-9 -19 6 -16Q14 -15 4 -13L-3 -14",
        outfits_gold[3],
        width=1.55,
      )
      p.line("M-15 11Q1 23 17 11", outfits_red[2], width=1.8)
      p.tile(-18.0, 2.0, 3.0, 2.0, outfits_red[3])
      p.tile(19.0, 4.0, 3.0, 2.0, outfits_red[3])
      rivet(p, -29.0, 7.0, outfits_gold, 2.55)
      p.line("M-16 -7L-16 -3", bone, width=2.0)
      if light {
        gleam(p, 18.0, -19.0, 0.65, bone)
      }
    }
    "ts" => {
      p.path(
        "M-25 -11L-32 -17L-20 -14L-8 -11L-15 -7Z M15 -9L29 -17L24 -8L19 -6Z",
        t[3],
        outline=black,
        width=1.5,
      )
      for x in [-8.0, 15.0] {
        p.ellipse(x, 1.0, 11.0, 11.0, "", outline=outfits_gold[2], width=1.2)
        p.line("M\{(x - 9.0)} -2l4 -5l4 -1", bone, width=1.65)
      }
      p.path("M-23 6L-16 13L-9 18L-18 16L-17 19L-24 14Z", t[3])
      p.line("M-3 15L4 19L11 15", t[1], width=1.7)
      p.line("M-23 -17L-17 -13M19 -15L23 -19", outfits_a, width=2.3)
      if light {
        gleam(p, 19.0, -8.0, 0.85, bone)
      }
    }
    "c" => {
      p.path(
        "M-26 -5L-22 -16L-12 -21L-9 -11L-16 -2L-17 12L-25 9Z",
        outfits_cool[1],
        outline=black,
        width=2.0,
      )
      p.path(
        "M-25 -7L-22 -14L-12 -19L-11 -13L-18 -5L-20 8L-24 6Z",
        outfits_cool[3],
      )
      p.line("M-23 -8L-14 -15", bone, width=1.6)
      rivet(p, -21.0, 4.0, outfits_cool, 3.0)
      p.path(
        "M-11 -21L-4 -26L6 -24L12 -19L8 -10L-8 -10Z",
        outfits_cool[1],
        outline=black,
        width=1.5,
      )
      p.line(
        if s.flipped {
          "M-6 -19L2 -19V-13H-6"
        } else {
          "M4 -19H-4V-13H4"
        },
        bone,
        width=2.2,
      )
      p.line("M20 2L29 5M24 -4L31 0", outfits_gold[0], width=1.5)
      p.line("M-14 12L-9 17L2 20", outfits_cool[3], width=1.7)
      p.tile(-9.0, 8.0, 4.0, 2.0, outfits_y)
      p.tile(-7.0, 11.0, 4.0, 2.0, outfits_y)
    }
    "cs" => {
      for d in [-1.0, 1.0] {
        p.group(
          0.0,
          0.0,
          0.0,
          fn() {
            p.path(
              "M21 -6L33 -19L40 -20L31 -8L40 -8L29 -1L35 2L23 5Z",
              t[1],
              outline=black,
              width=1.8,
            )
            p.line("M23 -3L33 -13M25 0L34 -5", t[4], width=1.7)
            p.line("M19 -18L24 -15M22 -22L26 -20", outfits_gold[0], width=1.6)
          },
          sx=d,
          sy=1.0,
        )
      }
      p.line("M-16 6L-10 9L-17 11", t[4], width=1.7)
      jewel(p, -25.0, 6.0, 3.6, 5.1, outfits_gold)
      p.path("M-15 -11L-21 -15L-20 -8L-15 -6Z", t[3])
    }
    "swift" => {
      p.path(
        "M-31 -17L-10 -12L-4 -9L-16 -9Z M-19 -24L-5 -19L1 -14L-9 -15Z",
        outfits_gold[3],
      )
      p.line("M-26 -12L-16 -9M-6 -16L7 -15", bone, width=1.8)
      p.path("M-23 1L-10 3L-17 4L-11 7L-23 6Z", t[1])
      p.path("M5 6L11 4L21 7L10 7Z", outfits_gold[4])
      p.line("M-12 -4L-19 -5M-10 0L-16 0", t[0], width=1.7)
      p.path(
        "M-13 12L-7 10L-4 15L-7 20L-14 16Z",
        outfits_gold[2],
        outline=black,
        width=1.3,
      )
    }
    "kotlin" => {
      p.path("M-26 -17L-16 -12L-23 -9Z M19 -23L14 -15L18 -11Z", "#ffb2ba")
      p.line("M-16 -10L-11 -15L1 -15M5 -10L13 -17", "#ffc2cd", width=1.7)
      p.line("M-19 1L-14 5L-19 6M22 2L17 5", outfits_red[2], width=1.9)
      p.line("M-26 -11L-26 0L-29 7", outfits_gold[2], width=2.0)
      jewel(p, -29.0, 10.0, 3.6, 6.0, tint_elixir)
      if light {
        gleam(p, -28.0, 8.0, 0.71, bone)
      }
    }
    "php" => {
      for d in [-1.0, 1.0] {
        p.group(
          0.0,
          0.0,
          0.05 * s.wave,
          fn() {
            p.line("M28 -15Q37 -8 34 7", outfits_pearl[3], width=1.9)
            p.line("M31 -6L29 3L26 6", t[0], width=1.65)
            p.line("M34 7Q43 12 34 16L30 13", outfits_gold[3], width=2.1)
          },
          sx=d,
          sy=1.0,
        )
      }
      p.path(
        "M-24 -12L-18 -21L-2 -26L15 -22L23 -13L10 -16L1 -9L-11 -15Z",
        outfits_gold[1],
        outline=black,
        width=2.0,
      )
      p.line(
        "M-20 -16L-11 -19L-1 -14L13 -18L20 -15",
        outfits_gold[3],
        width=2.5,
      )
      jewel(p, 0.0, -20.0, 7.0, 8.0, tint_elixir)
      p.line("M10 24L14 19M15 25L20 20", outfits_gold[3], width=1.7)
      p.tile(-17.0, 5.0, 3.0, 2.0, "#f7acd2")
    }
    "ruby" => {
      p.path("M-20 -16L-15 -13L-19 -8Z M21 -21L17 -13L20 -8Z", "#ff94ae")
      p.line("M-17 -10L-12 -8L-9 -5M14 -7L21 -12", outfits_gold[2], width=1.75)
      p.path("M-19 6L-8 10L-14 11L-13 15Z M15 8L21 5L17 14L13 13Z", t[3])
      p.line("M-5 -21L-2 -15L2 -10L5 -15L2 -21M-7 -15H9", t[0], width=1.4)
      p.line("M-5 -20H5", bone, width=1.8)
      gleam(p, -5.0, -20.0, if light { 0.85 } else { 0.48 }, bone)
      p.ellipse(-24.0, -5.0, 3.2, 3.8, "", outline=outfits_gold[3], width=1.8)
    }
    "lua" => {
      p.path(
        "M-18 -16L-15 -22L3 -21L16 -19L18 -15L-1 -14Z",
        outfits_cool[0],
        outline=black,
        width=1.3,
      )
      p.line("M-18 -16L-7 -15L16 -16", outfits_gold[2], width=1.7)
      jewel(p, -11.0, -18.0, 4.0, 4.0, tint_dart)
      p.path("M-27 -10L-14 -12L-13 -10L6 -9L0 -8Z", t[4])
      gleam(p, -7.0, -28.0, 0.55, bone)
      p.line("M-29 -10L-32 -3L-32 3", outfits_gold[2], width=1.35)
      gleam(p, -32.0, 4.0, 0.85, if light { bone } else { outfits_y })
      p.line("M-12 10L-9 12M11 13L15 10", "#bb7afa", width=1.65)
    }
    "zig" => {
      p.path(
        "M-23 -13L-28 -9L-27 4L-21 10L-16 7L-17 -9Z",
        outfits_cool[2],
        outline=black,
        width=2.0,
      )
      p.ellipse(-23.0, -1.0, 5.0, 7.0, t[1], outline=black, width=1.7)
      p.line("M-24 -5L-22 2L-25 4", t[4], width=1.9)
      p.path("M-16 -5H-10L-16 1Z M16 -6L22 -5L19 -1L13 -1Z", "#7da4bd")
      p.line("M-13 7L4 9L21 6", t[4], width=1.6)
      p.line("M-9 12L-5 15M13 12L10 15", t[0], width=1.6)
    }
    "dart" => {
      p.path("M-16 -17Q-15 -23 -8 -20L-7 -17Z M10 -18L15 -21L19 -17Z", bone)
      p.path(
        "M-14 -11L0 -17L13 -11L7 -8L-3 -7Z",
        outfits_cool[1],
        outline=black,
        width=1.7,
      )
      p.path("M-7 -12L3 -16L6 -10L-4 -10Z", outfits_a, outline=black, width=1.4)
      p.tile(-17.0, 4.0, 3.0, 2.0, t[0])
      p.tile(-14.0, 1.0, 2.0, 2.0, t[1])
      p.tile(19.0, 1.0, 2.0, 2.0, t[0])
      p.line("M-14 9L-10 11M14 10L18 8", t[2], width=1.65)
    }
    "scala" => {
      for d in [-1.0, 1.0] {
        p.group(
          0.0,
          0.0,
          0.0,
          fn() {
            p.path(
              "M17 -14L25 -29L34 -35L31 -21L42 -24L38 -14L24 -9Z",
              outfits_gold[0],
              outline=black,
              width=2.0,
            )
            p.path(
              "M20 -15L28 -29L32 -32L28 -19L39 -22L27 -14Z",
              outfits_gold[3],
            )
            p.line("M22 -22L28 -18M23 -17L26 -15", outfits_red[0], width=2.0)
            p.path(
              "M19 2L33 -2L27 5L30 10L18 8Z",
              t[2],
              outline=black,
              width=1.45,
            )
          },
          sx=d,
          sy=1.0,
        )
      }
      p.path(
        "M-14 -15L-20 -26L-9 -23L0 -35L9 -23L16 -26L11 -16L-1 -20Z",
        t[1],
        outline=black,
        width=1.6,
      )
      p.path("M-8 -21L1 -31L3 -23L9 -20L-2 -21Z", t[3])
      p.line("M-13 3L-9 7M14 5L18 3", outfits_gold[2], width=1.75)
    }
    "elixir" => {
      p.path(
        "M-22 -1Q-31 -5 -28 -18L-21 -11L-22 -24L-11 -13L-18 -10L-12 -7Z",
        t[1],
        outline=black,
        width=2.0,
      )
      p.path("M-24 -8L-25 -14L-19 -9L-19 -17L-14 -13Z", t[3])
      p.line("M-8 -15L-4 -22L1 -27 M15 -11L18 -9L21 -6", t[4], width=2.0)
      p.path("M-10 11Q-3 18 12 11L8 16H-4Z", t[4])
      jewel(p, 3.0, -6.0, 4.6, 6.3, tint_dart)
      p.ellipse(
        21.0,
        -28.0 + 4.0 * s.wave,
        3.0,
        5.0,
        t[3],
        outline=black,
        width=1.4,
        angle=0.35,
      )
      gleam(p, 20.0, -30.0 + 4.0 * s.wave, 0.44, bone)
    }
    "haskell" => {
      for d in [-1.0, 1.0] {
        p.group(
          0.0,
          0.0,
          0.0,
          fn() {
            p.line(
              "M20 -12C33 -22 41 4 30 11Q22 16 20 7",
              outfits_gold[1],
              width=6.0,
            )
            p.line(
              "M21 -13C33 -21 40 4 29 9Q24 13 21 6",
              outfits_gold[3],
              width=3.0,
            )
            p.line(
              "M24 -18L26 -11 M32 -13L28 -9 M36 -5L30 -4 M36 4L31 3 M30 12L28 7",
              outfits_gold[0],
              width=1.75,
            )
            p.line("M17 -15L23 -19", bone, width=2.0)
          },
          sx=d,
          sy=1.0,
        )
      }
      p.path(
        "M-10 16L3 21L12 17L9 23L5 24L3 28L-3 23L-7 24Z",
        outfits_pearl[2],
        outline=black,
        width=1.8,
      )
      p.line("M-2 21L3 25L6 22", bone, width=1.8)
      p.line(
        "M-15 -12L-9 -10L-4 -13M10 -10L16 -12",
        outfits_pearl[1],
        width=1.55,
      )
    }
    "r" => {
      p.line(
        "M-22 -7L-14 -14L-8 -15M-22 -9L-23 -14",
        outfits_cool[4],
        width=1.9,
      )
      p.path(
        "M-24 5L-33 2L-25 10L-30 10L-16 15L-9 11Z",
        outfits_pearl[2],
        outline=black,
        width=1.6,
      )
      p.ellipse(-8.0, 1.0, 10.0, 9.0, "", outline=black, width=3.0)
      p.ellipse(-8.0, 1.0, 10.0, 9.0, "#00bfff22", outline="#76daff", width=1.8)
      p.line("M-14 -2L-9 -6M-17 4L-18 12L-23 14", "#ffd052", width=1.5)
      p.line("M10 9L16 11L21 9", outfits_cool[3], width=1.4)
      gleam(p, -13.0, -5.0, 0.55, bone)
    }
    "julia" => {
      for i = 0.0; i < 8.0; i = i + 1.0 {
        p.group(0.0, 0.0, i * @math.PI / 4.0 + s.wave * 0.08, fn() {
          p.path(
            "M-6 -21Q-6 -27 0 -29L5 -24L2 -26L0 -22L-3 -25Z",
            if i % 2.0 != 0.0 {
              bone
            } else {
              t[4]
            },
          )
          p.line("M-3 -23L0 -21L3 -23", t[1], width=1.1)
        })
      }
      for (x, col) in [(-13.0, outfits_red[2]), (16.0, outfits_v)] {
        p.line("M\{x} 5l2 3 M\{(x + 4.0)} 5l2 3", col, width=1.4)
      }
      gleam(p, -8.0, -16.0, if light { 0.85 } else { 0.53 }, bone)
    }
    "ocaml" => {
      p.path(
        "M-24 -4Q-30 -20 -16 -27Q0 -34 16 -21L21 -10L14 -12L1 -15L-15 -11L-17 -2Z",
        outfits_red[0],
        outline=black,
        width=2.5,
      )
      p.path(
        "M-22 -7Q-27 -19 -14 -25L1 -26L13 -19L-8 -18L-20 -8Z",
        outfits_red[2],
      )
      p.path("M-20 -20L-12 -25L12 -20L18 -12L4 -15L-3 -18Z", outfits_red[3])
      p.line("M-23 -14L-5 -21L11 -15", outfits_gold[3], width=2.6)
      p.line("M-18 -10L-7 -14L5 -16", outfits_gold[1], width=1.9)
      jewel(p, 3.0, -18.0, 5.0, 6.0, tint_dart)
      p.line("M-20 -9L-22 0L-26 5", outfits_y, width=2.0)
      p.path(
        "M-27 1L-21 6L-28 13L-31 10Z",
        tint_dart[2],
        outline=black,
        width=1.55,
      )
      p.ellipse(24.0, 8.0, 3.3, 3.4, "", outline=outfits_gold[1], width=1.65)
    }
    "bash" => {
      p.path(
        "M-36 -10L-27 -16L-24 -9L-24 8L-29 13L-36 8Z",
        t[1],
        outline=black,
        width=2.0,
      )
      p.line("M-33 -7L-28 -9M-33 -2L-28 -4M-33 3L-28 1", t[4], width=1.6)
      p.line("M-14 -10H10 M-15 8H-8", t[2], width=1.35)
      for i = 0.0; i < 5.0; i = i + 1.0 {
        p.tile(-16.0, -7.0 + i * 3.0, 38.0, 1.0, "#43ff941b")
      }
      p.path("M-16 -9L-9 -11L-12 -6L-17 -4Z", "#acfff979")
      for x in [-22.0, -17.0, -12.0] {
        p.tile(
          x,
          -18.0,
          2.0,
          2.0,
          if x == -22.0 {
            outfits_red[2]
          } else if x == -17.0 {
            outfits_y
          } else {
            outfits_a
          },
        )
      }
      rivet(p, 21.0, -15.0, outfits_cool, 2.0)
      rivet(p, 20.0, 14.0, outfits_cool, 2.0)
      if light {
        gleam(p, -20.0, -31.0, 0.86, outfits_a)
      }
    }
    _ => ()
  }
}
