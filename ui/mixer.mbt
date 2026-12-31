///|
let tracks : Array[String] = [
  "introTrack", "forestTrack", "neonTrack", "pierTrack", "iceTrack", "magmaTrack",
]

///|
let faders : Array[String] = ["music", "effects"]

///|
let bars : String =
  #|<i class="eq" aria-hidden="true"><i></i><i></i><i></i><i></i></i>

///|
pub fn Menu::toggle_audio(self : Menu) -> Unit {
  self.enabled = !self.enabled
  self.send_mix()
  self.play("select")
  self.toast(t(if self.enabled { "soundOn" } else { "soundOff" }))
}

///|
fn Menu::send_mix(self : Menu) -> Unit {
  self.emit("audio")
  self.sound_label()
  if self.panel == "mixer" {
    self.refresh_mixer()
  }
}

///|
fn Menu::set_volume(self : Menu, name : String, value : Int32) -> Unit {
  if name == "music" {
    self.music = value
  } else {
    self.effects = value
  }
  self.send_mix()
}

///|
pub fn Menu::mixer(self : Menu) -> Unit {
  if self.in_match {
    if self.panel == "" {
      self.pause()
    }
    self.emit("mixer")
  }
  self.play("select")
  let sliders : Array[String] = []
  for name in faders {
    let fader =
      $|<label class="fader" for="mix-\{name}"><span>\{t(name)}</span>
      $|<input id="mix-\{name}" type="range" min="0" max="100" step="1" data-level="\{name}">
      $|<output id="amount-\{name}" for="mix-\{name}"></output></label>
    sliders.push(fader)
  }
  let records : Array[String] = []
  for i, title in tracks {
    let place = if i == 0 { "lobby" } else { stages[i - 1] }
    let song =
      $|<button data-cmd="song" data-song="\{i}"><span>\{t(title)}<small>\{t(place)}</small></span><b aria-hidden="true"></b></button>
    records.push(song)
  }
  let body =
    $|<div class="console"><div class="master"><span id="playing" aria-live="polite"></span><button data-cmd="mute" id="mute"></button></div>
    $|\{sliders.join("")}</div>
    $|<div class="playMode"><span>\{t("songs")} <small> / BGM</small></span><button data-cmd="auto" id="autoMusic"></button></div>
    $|<div class="records">\{records.join("")}</div>
    $|<div class="mixFoot"><button data-cmd="reset">\{t("reset")}</button><button class="primary" data-cmd="back">\{t("done")}</button></div>
  self.dialog("mixer", t("audio"), body)
  by_id("mute").on_click(fn() { self.toggle_audio() })
  by_id("autoMusic").on_click(fn() {
    self.track = -1
    self.send_mix()
    self.play("select")
  })
  query("#modal [data-cmd=reset]").on_click(fn() {
    self.enabled = true
    self.music = 72
    self.effects = 90
    self.track = -1
    self.send_mix()
    self.play("select")
  })
  for i, button in all("#modal [data-song]") {
    button.prepend((self.hooks.cover)(i, true))
    button.on_click(fn() {
      self.track = i
      self.send_mix()
    })
  }
  for name in faders {
    let slider = by_id("mix-" + name)
    slider.on("input", fn(_) { self.set_volume(name, slider.read_value()) })
    if name == "effects" {
      slider.on("change", fn(_) { self.play("punch") })
    }
  }
  self.refresh_mixer()
}

///|
pub fn Menu::refresh_mixer(self : Menu) -> Unit {
  let audible = self.enabled && self.music > 0
  let auto = self.track == -1
  let current = if !auto {
    self.track
  } else if self.in_match {
    self.battle_stage + 1
  } else {
    0
  }
  by_id("modal").toggle("quiet", !audible)
  let title = if audible {
    tracks[current]
  } else if self.enabled {
    "zeroVolume"
  } else {
    "muted"
  }
  by_id("playing").html(bars + t(title))
  let mute = by_id("mute")
  mute.pressed(self.enabled)
  let label = if self.enabled {
    icon("sound") + t("mute")
  } else {
    icon("mute") + t("unmute")
  }
  mute.html(label + " <kbd>M</kbd>")
  let button = by_id("autoMusic")
  button.pressed(auto)
  button.html(if auto { icon("check") + t("auto") } else { t("auto") })
  for i, record in all("#modal [data-song]") {
    record.pressed(i == self.track)
    record.toggle("playing", i == current)
    record
    .find("b")
    .html(
      if i != current {
        icon("play")
      } else if audible {
        bars
      } else {
        icon("mute")
      },
    )
  }
  for name in faders {
    let level = if name == "music" { self.music } else { self.effects }
    let amount = "\{level}%"
    by_id("mix-" + name).set_value(level)
    by_id("mix-" + name).style("--amount", amount)
    by_id("amount-" + name).text(amount)
  }
}
