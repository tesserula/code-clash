///|
/// JS builds use the minified bundle. The Wasm command compiles the player
/// itself. Both benchmark artifacts stay outside the release directories.
fn main {
  match @env.args().get(2) {
    Some("offline") => build("index.html", pages=false, studio=false)
    Some("pages") => build("dist/index.html", pages=true, studio=false)
    Some("studio") => build("_build/studio.html", pages=false, studio=true)
    Some("dev") => build("_build/dev.html", pages=false, studio=false)
    Some("wasm") => compile_wasm()
    Some("baseline") =>
      build(wasm_dir + "/baseline.html", pages=false, studio=false)
    Some("bundle") => bundle()
    _ => {
      println(
        "moon run tools/pack --target js --release -- offline|pages|studio|dev|wasm|baseline|bundle",
      )
      @env.exit(2)
    }
  }
}

///|
let sounds : ReadOnlyArray[String] = [
  "lobby", "versus", "neon", "pier", "ice", "magma", "arcade", "strikes",
]

///|
let fonts = "node_modules/@fontsource/fusion-pixel-12px-proportional-sc/"

///|
fn report(output : String) -> Unit {
  let hundredths = (lstat(output).size() * 100.0 / 1048576.0 + 0.5)
    .floor()
    .to_int()
  let frac = (hundredths % 100).to_string().pad_start(2, '0')
  println("CODE CLASH | \{output} | \{hundredths / 100}.\{frac} MiB")
}

///|
/// Pages URLs are relative so that forks also work under a repository subpath.
/// The offline game uses the same URLs and loader, with embedded bytes.
fn asset(path : String, name : String, mime : String, pages~ : Bool) -> String {
  if pages {
    copy(path, "dist/assets/" + name)
    "./assets/" + name
  } else {
    let encoded = @base64.encode(read_bytes(path)[:])
    "data:\{mime};base64,\{encoded}"
  }
}

///|
fn font(lang : String, pages~ : Bool) -> String {
  let path = fonts +
    "files/fusion-pixel-12px-proportional-sc-\{lang}-400-normal.woff2"
  asset(path, "pixel-\{lang}.woff2", "font/woff2", pages~)
}

///|
fn build(
  output : String,
  pages~ : Bool,
  studio~ : Bool,
  wasm_tag~ : String = "",
) -> Unit {
  let program = if wasm_tag != "" {
    wasm_dir + "/host.js"
  } else if output == "_build/dev.html" {
    "_build/js/release/build/game/client/client.js"
  } else if studio {
    "_build/studio.min.js"
  } else {
    "_build/game.min.js"
  }
  let script = read_text(program, "utf8").replace_all(
    old="</script>",
    new="<\\/script>",
  )
  let template = read_text("src/screen.html", "utf8")
  let license = read_text(fonts + "LICENSE", "utf8")
  if pages {
    remove("dist", recursive())
    mkdir("dist")
    mkdir("dist/assets")
  }
  let styles = read_text("src/style.css", "utf8")
    .replace(old="/*LATIN*/", new=font("latin", pages~))
    .replace(old="/*HAN*/", new=font("extra", pages~))
  let head : Array[String] = []
  if studio {
    head.push("<meta id=\"studio\">")
  }
  for key in sounds {
    let url = asset("assets/\{key}.mp3", "\{key}.mp3", "audio/mpeg", pages~)
    head.push("<meta id=\"audio-\{key}\" content=\"\{url}\">")
  }
  if wasm_tag != "" {
    head.push(wasm_tag)
  }
  head.push("<!--\n\{license}\n-->\n</head>")
  let html = template
    .replace(old="/*STYLES*/", new=styles)
    .replace(old="/*SCRIPT*/", new=script)
    .replace(old="</head>", new=head.join("\n"))
  write(output, html)
  report(output)
}
