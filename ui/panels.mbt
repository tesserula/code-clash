///|
/// A modal replaces the previous modal and blocks both keyboard and pointer
/// input to the game underneath. Reusing the shell keeps focus targets local.
fn Menu::dialog(
  self : Menu,
  kind : String,
  title : String,
  body : String,
  header~ : String = "",
  footer~ : String = "",
) -> Unit {
  self.panel = kind
  self.detail = false
  by_id("curtain").hide(false)
  by_id("select").inert(true)
  by_id("fight").inert(true)
  let modal = by_id("modal")
  modal.attr("class", kind)
  let closer =
    $|<button data-cmd="back" class="close" aria-label="\{t("close")}">\{icon("close")}</button>
  let content =
    $|<header class="dialogTitle"><span id="modal-title">\{title}</span>\{header}\{if kind == "result" { "" } else { closer }}</header>
    $|<div class="dialogBody">\{body}</div>
  let foot =
    $|<div class="dialogFoot">\{footer}</div>
  modal.html(if footer == "" { content } else { content + foot })
  modal.top()
  for b in all("#modal [data-cmd=back]") {
    b.on_click(fn() { self.back() })
  }
  self.emit("clear")
}

///|
pub fn Menu::hide(self : Menu) -> Unit {
  by_id("curtain").hide(true)
  by_id("modal").html("")
  by_id("select").inert(false)
  by_id("fight").inert(false)
  self.panel = ""
  self.detail = false
  self.emit("clear")
}

///|
pub fn Menu::back(self : Menu) -> Unit {
  if self.panel == "result" {
    self.emit("menu")
  } else if self.in_match {
    match self.panel {
      "mixer" => {
        self.emit("pause")
        self.pause_panel()
      }
      "help" => self.pause_panel()
      _ => self.emit("resume")
    }
  } else {
    self.hide()
    self.play("select", rate=0.78)
  }
}

///|
let stages : Array[String] = ["forest", "neon", "pier", "ice", "magma"]

///|
let modes : Array[String] = ["cpu", "versus", "arcade", "training"]

///|
let levels : Array[String] = ["easy", "normal", "hard"]

///|
pub fn Menu::modes(self : Menu) -> Unit {
  self.play("select")
  self.modes_panel(self.mode, self.difficulty, self.stage)
}

///|
/// Mode, difficulty and stage are drafts until Confirm. Escape discards
/// all three without changing the active match settings.
fn Menu::modes_panel(
  self : Menu,
  mode : String,
  level : Int32,
  stage : Int32,
) -> Unit {
  let items : Array[String] = []
  for i, key in modes {
    let choice =
      $|<button class="choice\{if mode == key { " chosen" } else { "" }}" data-cmd="mode" data-key="\{key}" aria-pressed="\{mode == key}">
      $|<i>0\{i+1}</i><span>\{t(key)}</span><small>\{t(key+"Info")}</small>\{if mode == key { icon("check") } else { "" }}</button>
    items.push(choice)
  }
  if mode != "versus" {
    items.push("<div class=\"levels\"><span>" + t("difficulty") + "</span>")
    for i, name in levels {
      let item =
        $|<button data-cmd="level" class="\{if i == level { "chosen" } else { "" }}" data-level="\{i}" aria-pressed="\{i == level}">\{t(name)}</button>
      items.push(item)
    }
    items.push("</div>")
  }
  if mode == "arcade" {
    items.push("<p class=\"tour\">" + t("tour") + "</p>")
  } else {
    let location =
      $|<div class="locations">
      $|<button type="button" data-cmd="prev" aria-label="\{t("prevStage")}">\{icon("left")}</button>
      $|<canvas id="map" width="144" height="60"></canvas>
      $|<div><small>\{t("stage")} \{stage+1} / \{stages.length()}</small><span>\{t(stages[stage])}</span></div>
      $|<button type="button" data-cmd="next" aria-label="\{t("nextStage")}">\{icon("right")}</button></div>
    items.push(location)
  }
  let footer =
    $|<button class="primary" data-cmd="apply">\{t("confirm")}</button>
  self.dialog("modes", t("modes"), items.join(""), footer~)
  fn keep(selector : String) {
    self.play("select")
    if self.keyboard {
      query(selector).focus()
    }
  }
  for i, b in all("#modal [data-cmd=mode]") {
    let key = modes[i]
    b.on_click(fn() {
      self.modes_panel(key, level, stage)
      keep("#modal [data-key=" + key + "]")
    })
  }
  for i, b in all("#modal [data-cmd=level]") {
    b.on_click(fn() {
      self.modes_panel(mode, i, stage)
      keep("#modal [data-level='\{i}']")
    })
  }
  if mode != "arcade" {
    let map = (self.hooks.cover)(stage, false)
    by_id("map").replace(map)
    map.attr("id", "map")
    for cmd in ["prev", "next"] {
      let selector = "#modal [data-cmd=" + cmd + "]"
      let step = if cmd == "prev" { -1 } else { 1 }
      query(selector).on_click(fn() {
        self.modes_panel(mode, level, wrap(stage + step, stages.length()))
        keep(selector)
      })
    }
  }
  query("#modal [data-cmd=apply]").on_click(fn() {
    self.mode = mode
    self.difficulty = level
    self.stage = stage
    self.emit("mode")
    self.play("confirm", rate=1.34)
    self.hide()
    self.refresh()
  })
}

///|
fn Menu::fighters(self : Menu) -> Array[Int32] {
  if self.in_match {
    [self.picks[0], self.opponent]
  } else {
    self.picks
  }
}

///|
fn Menu::add_portraits(self : Menu, selector : String) -> Unit {
  let fighters = self.fighters()
  for i, node in all(selector) {
    node.append(
      (self.hooks.portrait)(fighters[i], if i == 0 { 1 } else { -1 }, false),
    )
  }
}

///|
pub fn Menu::help(self : Menu) -> Unit {
  self.play("select")
  let controls = [
    ("moveBoth", ["A", "D"], ["←", "→"]),
    ("jump", ["W"], ["↑"]),
    ("guard", ["S"], ["↓"]),
    ("light", ["J"], ["1"]),
    ("heavy", ["K"], ["2"]),
    ("skill", ["L"], ["3"]),
    ("super", ["I"], ["4"]),
  ]
  let rows : Array[String] = []
  for control in controls {
    let (name, a, b) = control
    rows.push(
      "<div><span>" + t(name) + "</span>" + keys(a) + keys(b) + "</div>",
    )
  }
  let cards : Array[String] = []
  for fighter in self.fighters() {
    let f = @engine.roster[fighter]
    let info = bio(fighter)
    let card =
      $|<div class="moveCard"><i></i><section><h3>\{f.name} · \{info.special}</h3><p>\{info.tip}</p><b>\{t("ex")} · \{info.super_name}</b></section></div>
    cards.push(card)
  }
  let body =
    $|<div class="manual"><div class="keyGuide">
    $|<div><b>\{t("action")}</b><b>1P</b><b>2P</b></div>\{rows.join("")}
    $|</div><div class="notes">
    $|<h3>\{t("picking")}</h3><p>\{t("pickingInfo")}</p>
    $|<h3>\{t("combos")}</h3><p>\{t("combosInfo")}</p><p>\{t("defenseInfo")}</p>
    $|<h3>\{t("meter")}</h3><p>\{t("meterInfo")}</p>
    $|</div></div><div class="moveCards">\{cards.join("")}</div>
    $|<div class="footNote">\{t("shortcuts")}<br>\{t("gamepad")}</div>
  self.dialog("help", t("controls"), body)
  self.add_portraits("#modal .moveCard i")
}

///|
pub fn Menu::pause(self : Menu) -> Unit {
  if self.panel != "" || !self.in_match {
    return
  }
  self.play("select", rate=0.8)
  self.emit("pause")
  self.pause_panel()
}

///|
fn Menu::pause_panel(self : Menu) -> Unit {
  let header = match self.mode {
    "arcade" => count_label("stageNumber", self.stage_index + 1)
    "training" => t("training")
    _ => count_label("round", self.round)
  }
  let retry = t(if self.mode == "training" { "resetTraining" } else { "retry" })
  let language_control = icon("globe") + language_switch(false) + "<kbd>G</kbd>"
  let body =
    $|<p class="subheading">\{header}</p>
    $|<div class="stack">
    $|<button class="primary" data-cmd="resume">\{t("resume")}</button>
    $|<button class="secondary" data-cmd="retry">\{retry}</button>
    $|<button class="secondary" data-cmd="help">\{t("controls")}</button>
    $|<button class="secondary" data-cmd="audio">\{t("audio")}</button>
    $|<button class="secondary" data-cmd="language" aria-label="\{t("language")}">\{language_control}</button>
    $|<button class="secondary" data-cmd="menu">\{t("menu")}</button>
    $|</div>
  self.dialog("pause", t("paused"), body)
  for b in all("#modal .stack button") {
    let key = b.attr_value("data-cmd")
    b.on_click(fn() {
      match key {
        "language" => self.toggle_language()
        "help" => self.help()
        "audio" => self.mixer()
        _ => self.emit(key)
      }
    })
  }
}

///|
pub fn Menu::result(
  self : Menu,
  winner : Int32,
  wins : Array[Int32],
  combo : Array[Int32],
  damage : Array[Int32],
  parries : Array[Int32],
  next_id : Int32,
) -> Unit {
  let arcade = self.mode == "arcade"
  let won = winner == 0
  let next_stage = arcade && won && next_id >= 0
  let champion = arcade && won && !next_stage
  let name = @engine.roster[self.fighters()[winner]].name
  let (title, line, again) = if champion {
    (t("champion"), fmt("cleared", "{name}", name), t("replay"))
  } else if next_stage {
    (
      t("stageWin"),
      fmt("nextOpponent", "{name}", @engine.roster[next_id].name),
      t("advance"),
    )
  } else if arcade {
    (
      t("stageLoss"),
      count_label("stageNumber", self.stage_index + 1),
      t("retryStage"),
    )
  } else {
    let title = if self.mode == "versus" {
      fmt("winner", "{name}", "\{winner+1}P")
    } else if won {
      t("victory")
    } else {
      t("defeat")
    }
    (title, fmt("winner", "{name}", name), t("rematch"))
  }
  fn stat(key : String, values : Array[Int32]) -> String {
    "<p><b>\{values[0]}</b>\{t(key)}<b>\{values[1]}</b></p>"
  }
  let body =
    $|<div id="scores"><i></i><strong>\{wins[0]} - \{wins[1]}</strong><i></i></div>
    $|<p class="subheading">\{line}</p>
    $|<div id="stats">\{stat("combo",combo)}\{stat("damage",damage)}\{stat("parries",parries)}</div>
    $|<div class="stack">
    $|<button data-cmd="next" class="primary">\{again}</button>
    $|<button data-cmd="menu" class="secondary">\{t("menu")}</button>
    $|</div>
  self.dialog("result", title, body)
  self.add_portraits("#scores i")
  query("#modal [data-cmd=next]").on_click(fn() { self.emit("next") })
  query("#modal [data-cmd=menu]").on_click(fn() { self.emit("menu") })
}
