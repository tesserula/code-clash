// Taps are stored independently from held buttons. A down/up pair between
// two simulation steps must still be delivered for exactly one step.

///|
priv struct Input {
  mut touching : Bool
  held : Map[String, (Int32, Int32)]
  pointers : Map[Int32, String]
  buttons : Map[String, (Int32, Int32)]
  taps : Array[Int32]
  pad : Array[Int32]
  previous : Array[Int32]
  ignored : Array[Int32]
  mut pads : FixedArray[Pad]
}

///|
fn Input::new(touching : Bool) -> Input {
  {
    touching,
    held: {},
    pointers: {},
    buttons: {},
    taps: [0, 0],
    pad: [0, 0],
    previous: [0, 0],
    ignored: [0, 0],
    pads: [],
  }
}

///|
fn Input::clear(self : Input) -> Unit {
  self.held.clear()
  for name in self.pointers.values() {
    if name != "" {
      by_id(name).toggle("press", false)
    }
  }
  self.pointers.clear()
  for i in 0..<2 {
    self.taps[i] = 0
    self.pad[i] = 0
    self.ignored[i] = self.previous[i]
  }
}

///|
fn binding(key : String) -> (Int32, Int32)? {
  match key {
    "KeyA" => Some((0, @engine.LEFT))
    "KeyD" => Some((0, @engine.RIGHT))
    "KeyW" => Some((0, @engine.JUMP))
    "KeyS" => Some((0, @engine.GUARD))
    "KeyJ" => Some((0, @engine.LIGHT))
    "KeyK" => Some((0, @engine.HEAVY))
    "KeyL" => Some((0, @engine.SKILL))
    "KeyI" | "Space" => Some((0, @engine.SUPER))
    "ArrowLeft" => Some((1, @engine.LEFT))
    "ArrowRight" => Some((1, @engine.RIGHT))
    "ArrowUp" => Some((1, @engine.JUMP))
    "ArrowDown" => Some((1, @engine.GUARD))
    "Digit1" | "Numpad1" => Some((1, @engine.LIGHT))
    "Digit2" | "Numpad2" => Some((1, @engine.HEAVY))
    "Digit3" | "Numpad3" => Some((1, @engine.SKILL))
    "Digit4" | "Numpad4" | "Numpad0" => Some((1, @engine.SUPER))
    _ => None
  }
}

///|
fn Input::press(self : Input, key : String) -> Bool {
  guard binding(key) is Some((side, mask)) else { return false }
  self.held[key] = (side, mask)
  self.taps[side] = self.taps[side] | mask
  true
}

///|
fn Input::sample(self : Input) -> (Int32, Int32) {
  let masks = [self.pad[0] | self.taps[0], self.pad[1] | self.taps[1]]
  for pair in self.held.values() {
    masks[pair.0] = masks[pair.0] | pair.1
  }
  for name in self.pointers.values() {
    if self.buttons.get(name) is Some((side, mask)) {
      masks[side] = masks[side] | mask
    }
  }
  self.taps[0] = 0
  self.taps[1] = 0
  (masks[0], masks[1])
}

///|
fn Game::key(self : Game, e : BrowserEvent) -> Unit {
  if e.modified() {
    return
  }
  let k = e.code()
  if self.menu.panel == "mixer" &&
    e.slider() &&
    k is ("ArrowLeft" | "ArrowRight" | "Home" | "End") {
    return
  }
  if k
    is ("ArrowLeft"
    | "ArrowRight"
    | "ArrowUp"
    | "ArrowDown"
    | "Space"
    | "Enter"
    | "PageUp"
    | "PageDown") {
    e.cancel()
  }
  if e.repeat_key() {
    return
  }
  self.sound.unlock()
  if self.menu.key(k) {
    e.cancel()
    return
  }
  if self.bout is Some(m) && self.menu.panel == "" {
    if k == "KeyT" && m.practice {
      self.dummy()
    } else if k == "Enter" && m.phase == "intro" {
      m.skip_intro()
    } else if self.input.press(k) {
      e.cancel()
    }
  }
}

///|
let controls : ReadOnlyArray[String] = [
  "left", "right", "jump", "guard", "light", "heavy", "skill", "super",
]

///|
let control_labels : ReadOnlyArray[String] = [
  "", "", "touchJump", "touchGuard", "touchLight", "touchHeavy", "touchSkill", "touchSuper",
]

///|
fn labels() -> Unit {
  for i in 0..<2 {
    for j, act in controls {
      let b = by_id("p\{i}\{act}")
      b.attr("aria-label", "\{i+1}P " + @ui.t(act))
      b
      .child(0)
      .text(
        if j == 0 {
          "◀"
        } else if j == 1 {
          "▶"
        } else {
          @ui.t(control_labels[j])
        },
      )
    }
  }
}

///|
fn Input::paint(self : Input, m : @engine.Match) -> Unit {
  let root = by_id("game")
  root.toggle("touching", self.touching)
  root.toggle("dual", m.mode == "versus")
  if !self.touching {
    return
  }
  for i, p in m.players {
    by_id("p\{i}super").toggle("full", p.meter == 100)
    let skill = by_id("p\{i}skill")
    skill.toggle("cool", p.cool > 0)
    let label = if p.cool > 0 {
      numbered("seconds", (p.cool + 59) / 60)
    } else {
      @ui.t("touchSkill")
    }
    if skill.child(0).content() != label {
      skill.child(0).text(label)
    }
  }
}

///|
fn Input::change(self : Input, id : Int32, name : String) -> Unit {
  let prev = self.pointers.get(id).unwrap_or("")
  if prev == name {
    return
  }
  self.pointers[id] = name
  if prev != "" && !self.pointers.values().any(other => other == prev) {
    by_id(prev).toggle("press", false)
  }
  if self.buttons.get(name) is Some((side, mask)) {
    by_id(name).toggle("press", true)
    self.taps[side] = self.taps[side] | mask
  }
}

///|
fn Game::bind_inputs(self : Game) -> Unit {
  let input = self.input
  let touch = by_id("touch")
  let mut body = ""
  for i in 0..<2 {
    body += "<div class=\"touchRow p\{i}\"><div class=\"pad directions\">"
    for j, act in controls {
      if j == 4 {
        body += "</div><div class=\"pad hits\">"
      }
      let name = "p\{i}\{act}"
      body += "<button data-act=\"\{act}\" data-player=\"\{i}\" id=\"\{name}\"><span></span></button>"
      input.buttons[name] = (i, 1 << j)
    }
    body += "</div></div>"
  }
  touch.html(body)
  labels()
  touch.on("pointerdown", fn(e) {
    let b = e.button()
    if b == "" {
      return
    }
    e.cancel()
    touch.capture(e.pointer())
    input.change(e.pointer(), b)
  })
  touch.on("pointermove", fn(e) {
    if input.pointers.contains(e.pointer()) {
      input.change(e.pointer(), e.under())
    }
  })
  for action in ["pointerup", "pointercancel", "lostpointercapture"] {
    touch.on(action, fn(e) {
      input.change(e.pointer(), "")
      input.pointers.remove(e.pointer())
    })
  }
  on_window(
    "pointerdown",
    fn(e) {
      self.menu.keyboard = false
      self.sound.unlock()
      if e.touched() && !input.touching {
        input.touching = true
        if self.menu.in_match {
          self.resize()
        }
      }
    },
    capture=true,
  )
  for name in ["pointerup", "touchend"] {
    on_window(name, _ => self.sound.unlock(), capture=true)
  }
  on_window("contextmenu", fn(e) { if self.menu.in_match { e.cancel() } })
  on_window("keydown", e => self.key(e))
  on_window("keyup", e => input.held.remove(e.code()))
}
