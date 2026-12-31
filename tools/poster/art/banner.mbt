// The README links this entire title card to the playable game.

///|
extern "js" fn Ctx::fighter(
  self : Ctx,
  id : Int32,
  frame : Int32,
  x : Int32,
  y : Int32,
  size : Double,
  dir : Int32,
) -> Unit =
  #| (c,id,f,x,y,s,d) => globalThis.drawCodeClashFighter(c,id,"idle",f,x,y,s,d)

///|
fn banner(zh : Bool) -> Unit {
  button("play", if zh { "开玩" } else { "PLAY" }, "#c6ff30", "#356c22")
  button("language", if zh { "EN" } else { "中文" }, "#86ffeb", "#125655")
  button("star", "STAR", "#ffe271", "#885219")
  let c = poster("banner-poster", 576, 184)
  let backdrop = canvas(576, 184)
  let scene = backdrop.ctx().scene()
  @scenery.draw(scene, 3.14, 153, 0, true)
  c.draw(backdrop, 0, 0)
  @scenery.shadow(c.scene(), 90, 153, r=54)
  @scenery.shadow(c.scene(), 482, 153, r=47)
  c.fighter(0, 6, 90, 153, 1.15, 1)
  c.fighter(7, 1, 484, 153, 1.17, -1)
  c.logo(126, 17, 324, round=true)
  c.panel(189, 75, 198, 25, "#001b19")
  for x in [197, 379] {
    @scenery.spark(c.scene(), x.to_double(), 88, 3, "#9ff546", true)
  }
  c.label(
    if zh {
      "代 码 擂 台"
    } else {
      "24 LANGUAGES. 1 WINNER."
    },
    288,
    if zh {
      89
    } else {
      88
    },
    if zh {
      18
    } else {
      13
    },
    "#d8ffe7",
    align="center",
  )
  c.panel(218, 108, 140, 37, "#001415")
  c.panel(220, 110, 136, 33, "#438612")
  c.panel(220, 109, 136, 31, "#fcffbb")
  c.panel(220, 111, 136, 29, "#ccff27")
  for i in 0..<6 {
    c.tile(
      (if zh { 241 } else { 237 }) + i * 2,
      118 + i,
      2,
      12 - i * 2,
      "#001b16",
    )
  }
  c.label(
    if zh {
      "开始游戏"
    } else {
      "PLAY NOW"
    },
    299,
    124,
    18,
    "#001b16",
    align="center",
  )
  for
    (x, id, name, accent) in [
      (90, "1P", "RUST", "#cdff34"),
      (484, "2P", "MOONBIT", "#ff5d9a"),
    ] {
    let pos = x - (name.length() * 7 + 22) / 2
    c.tile(pos - 4, 165, 30 + name.length() * 7, 17, "#00191be0")
    c.tile(pos, 167, 17, 12, accent)
    c.label(id, pos + 2, 173, 12, "#001619")
    c.label(name, pos + 22, 173, 12, "#fffde0")
  }
}

///|
extern "js" fn Ctx::icon(self : Ctx, path : String) -> Unit =
  #| (c,d) => {c.save(); c.translate(10,7); c.fill(new Path2D(d),"evenodd"); c.restore()}

///|
extern "js" fn menu_icon(id : String) -> String =
  #| id => document.querySelector("#"+id+" svg path").getAttribute("d")

///|
fn button(key : String, text : String, accent : String, shade : String) -> Unit {
  let c = poster(key + "-poster", 78, 32)
  c.panel(0, 0, 78, 32, "#001a18")
  c.panel(1, 1, 76, 30, shade)
  c.panel(1, 1, 76, 27, accent)
  c.panel(2, 2, 74, 25, "#002724")
  c.fill(accent)
  c.icon(
    match key {
      "play" => menu_icon("mode")
      "language" => menu_icon("language")
      _ =>
        "M7 0H9V2H10V5H16V7H15V8H13V9H12V12H13V15H11V14H9V13H7V14H5V15H3V12H4V9H3V8H1V7H0V5H6V2H7Z"
    },
  )
  c.label(text, 49, 15, 16, accent, align="center")
}
