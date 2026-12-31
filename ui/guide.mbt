///|
pub fn Menu::guide(self : Menu) -> Unit {
  self.play("select")
  let entries : Array[String] = []
  for i, fighter in @engine.roster {
    let card =
      $|<button type="button" data-cmd="read" data-index="\{i}" aria-label="\{fighter.name}"><i></i><span>\{fighter.name}</span></button>
    entries.push(card)
  }
  let header =
    $|<button id="zoomGuide" title="\{t("zoom")}"></button>
  let body =
    $|<div id="directory"><div id="guideGrid">\{entries.join("")}</div><section id="profile"></section></div>
    $|<div class="assign">
    $|<button data-cmd="pick" data-side="0">\{fmt("assign","{side}",self.tag(0))}</button>
    $|<button data-cmd="pick" data-side="1">\{fmt("assign","{side}",self.tag(1))}</button>
    $|</div>
  self.dialog(
    "guide",
    t("guideTitle") + " · " + @engine.roster.length().to_string(),
    body,
    header~,
  )
  by_id("zoomGuide").on_click(fn() { self.zoom_guide() })
  self.guide_label()
  for i, button in all("#guideGrid button") {
    let fighter = @engine.roster[i]
    button.find("i").append((self.hooks.portrait)(i, 1, false))
    button.style("--id", fighter.color)
    button.style("--inked", fighter.color + "35")
    button.style("--glint", fighter.color + "14")
    button.on_click(fn() { self.guide_pick(i) })
    for j in 0..<2 {
      if self.picks[j] == i {
        let badge = element("b")
        badge.text(self.tag(j))
        badge.attr("class", "team\{j}")
        button.append(badge)
      }
    }
  }
  for side, button in all("#modal .assign button") {
    button.on_click(fn() { self.assign(side) })
  }
  self.guide_pick(self.picks[self.side], silent=true)
}

///|
fn Menu::assign(self : Menu, side : Int32) -> Unit {
  self.pick(side, self.guide_index)
  self.hide()
}

///|
fn Menu::guide_label(self : Menu) -> Unit {
  let button = by_id("zoomGuide")
  button.pressed(self.detail)
  let label = if self.detail {
    icon("book") + t("grid")
  } else {
    icon("full") + t("closeUp")
  }
  button.html(label + "<kbd>Z</kbd>")
}

///|
pub fn Menu::zoom_guide(self : Menu) -> Unit {
  self.detail = !self.detail
  by_id("modal").toggle("detail", self.detail)
  self.guide_label()
  self.play("select", rate=if self.detail { 1.25 } else { 0.8 })
}

///|
fn gauge(name : String, stat : Double) -> String {
  let size = (4 + ((stat - 1.0) * 18.0).round().to_int()).clamp(min=1, max=7)
  let bars : Array[String] = []
  for i in 0..<7 {
    bars.push(if i < size { "<b class=\"on\"></b>" } else { "<b></b>" })
  }
  "<div><span>" + t(name) + "</span><i>" + bars.join("") + "</i></div>"
}

///|
/// Recreate only the right-hand panel. The selected fighter is separate
/// from the two saved choices until the user assigns it to a side.
pub fn Menu::guide_pick(
  self : Menu,
  id : Int32,
  silent~ : Bool = false,
) -> Unit {
  let idx = wrap(id, @engine.roster.length())
  self.guide_index = idx
  if !silent {
    self.play("select", rate=1.05)
  }
  for i, button in all("#guideGrid button") {
    button.toggle("selected", idx == i)
    button.pressed(idx == i)
  }
  let panel = by_id("profile")
  let f = @engine.roster[idx]
  let info = bio(idx)
  let body =
    $|<canvas width="216" height="122" role="img" aria-label="\{fmt("portrait","{name}",f.name)}"></canvas>
    $|<div class="bio"><div class="heroName">
    $|<button aria-label="\{t("prevFighter")}" data-browse="-1">\{icon("left")}</button>
    $|<h2>\{f.name}</h2>
    $|<button aria-label="\{t("nextFighter")}" data-browse="1">\{icon("right")}</button>
    $|</div><small>\{info.title}</small><div class="syntax"></div>
    $|<div class="bars">\{gauge("speed",f.speed)}\{gauge("power",f.power)}\{gauge("life",f.life)}</div></div>
    $|<div class="moves">
    $|<button type="button" data-preview="skill" aria-label="\{fmt("preview","{move}",info.special)}">
    $|<span><kbd>L</kbd>\{info.special}</span><em>\{icon("play")}\{t("demo")}</em></button>
    $|<p>\{info.tip}</p>
    $|<button type="button" data-preview="ex" aria-label="\{fmt("previewSuper","{move}",info.super_name)}">
    $|<span><kbd>I</kbd>\{info.super_name}</span><em>\{icon("play")}\{t("ex")}</em></button></div>
  panel.style("--id", f.color)
  panel.style("--inked", f.color + "35")
  panel.remove_attr("data-move")
  panel.html(body)
  panel.find(".syntax").text(f.code)
  let art = panel.find("canvas")
  art.attr("title", t("zoom"))
  let mut start : Double? = None
  art.on("pointerdown", fn(event) {
    start = Some(event.x())
    art.capture(event)
  })
  art.on("pointerup", fn(event) {
    if start is Some(x) {
      start = None
      let distance = event.x() - x
      if distance.abs() > 30.0 {
        self.guide_pick(idx + (if distance > 0.0 { -1 } else { 1 }))
      } else {
        self.zoom_guide()
      }
    }
  })
  art.on("pointercancel", _ => start = None)
  panel.find("[data-browse='-1']").on_click(fn() { self.guide_pick(idx - 1) })
  panel.find("[data-browse='1']").on_click(fn() { self.guide_pick(idx + 1) })
  panel.find("[data-preview=skill]").on_click(fn() { self.emit("skill") })
  panel.find("[data-preview=ex]").on_click(fn() { self.emit("super") })
  self.emit("study")
}
