///|
/// The same actions support keyboard and gamepad navigation. A guide
/// selection navigates fighters, while other dialogs move the focus ring.
fn buttons() -> FixedArray[Element] {
  all("#modal button:not(.close),#modal input[type=range]")
}

///|
pub fn Menu::modal_step(self : Menu, step : Int32) -> Unit {
  if self.panel == "guide" {
    self.guide_pick(self.guide_index + step)
    return
  }
  let list = buttons()
  if list.length() == 0 {
    return
  }
  let current = active()
  let mut target = if step > 0 { 0 } else { list.length() - 1 }
  for i, item in list {
    if item.same(current) {
      target = wrap(i + step, list.length())
      break
    }
  }
  self.keyboard = true
  list[target].focus()
  self.play("select")
}

///|
pub fn Menu::modal_enter(self : Menu) -> Unit {
  let current = active()
  if current.matches("#modal .close") {
    self.back()
  } else if self.panel == "guide" &&
    !current.closest(".assign,[data-preview],[data-browse],#zoomGuide") {
    self.assign(self.side)
  } else if current.matches("#modal input[type=range]") {
    self.modal_step(1)
  } else if current.matches("#modal button") {
    current.click()
  } else if self.panel == "modes" {
    query("#modal [data-cmd=apply]").click()
  } else {
    let list = buttons()
    if list.length() == 0 {
      self.back()
    } else {
      list[0].click()
    }
  }
}

///|
/// Step a focused volume slider by the requested percentage. A controller
/// can use e.g. +/-5 here, then fall back to modal_step when false.
pub fn Menu::adjust_slider(self : Menu, delta : Int32) -> Bool {
  let slider = active()
  if self.panel != "mixer" || !slider.matches("#modal input[type=range]") {
    return false
  }
  let id = slider.attr_value("data-level")
  self.set_volume(id, (slider.read_value() + delta).clamp(min=0, max=100))
  if id == "effects" {
    self.play("punch")
  }
  true
}

///|
fn Menu::dialog_key(self : Menu, code : String) -> Unit {
  match (self.panel, code) {
    (_, "Escape")
    | ("mixer", "KeyN")
    | ("guide", "KeyB")
    | ("pause", "KeyP")
    | ("help", "KeyH") => self.back()
    (_, "Enter" | "Space" | "NumpadEnter") => self.modal_enter()
    ("help", "ArrowUp" | "PageUp") => by_id("modal").scroll(-100)
    ("help", "ArrowDown" | "PageDown") => by_id("modal").scroll(100)
    ("guide", "KeyZ") => self.zoom_guide()
    ("guide", "KeyL") => self.emit("skill")
    ("guide", "KeyI") => self.emit("super")
    ("guide", "ArrowUp" | "KeyW") =>
      self.modal_step(if self.detail { -1 } else { -6 })
    ("guide", "ArrowDown" | "KeyS") =>
      self.modal_step(if self.detail { 1 } else { 6 })
    ("guide", "Digit1") => self.assign(0)
    ("guide", "Digit2") => self.assign(1)
    ("mixer", "ArrowLeft") => if !self.adjust_slider(-1) { self.modal_step(-1) }
    ("mixer", "ArrowRight") => if !self.adjust_slider(1) { self.modal_step(1) }
    ("mixer", "Home") => ignore(self.adjust_slider(-100))
    ("mixer", "End") => ignore(self.adjust_slider(100))
    (_, "ArrowUp" | "ArrowLeft" | "KeyW" | "KeyA") => self.modal_step(-1)
    (_, "ArrowDown" | "ArrowRight" | "KeyS" | "KeyD") => self.modal_step(1)
    _ => ()
  }
}

///|
fn Menu::selection_key(self : Menu, code : String) -> Bool {
  match code {
    "KeyA" => self.cycle(0, -1)
    "KeyD" => self.cycle(0, 1)
    "ArrowLeft" => self.cycle(1, -1)
    "ArrowRight" => self.cycle(1, 1)
    "KeyQ" | "PageUp" => self.turn(-1)
    "KeyE" | "PageDown" => self.turn(1)
    "KeyR" => self.random()
    "KeyH" | "Slash" => self.help()
    "KeyV" => self.modes()
    "KeyB" => self.guide()
    "Enter" | "Space" | "NumpadEnter" =>
      if self.keyboard &&
        active().matches("#select :is(button, a[href]):focus-visible") {
        active().click()
      } else {
        self.emit("start")
      }
    _ => {
      let digits = [
        "Digit1", "Digit2", "Digit3", "Digit4", "Digit5", "Digit6", "Digit7", "Digit8",
      ]
      guard digits.search(code) is Some(slot) else { return false }
      self.pick(self.side, self.page * PAGE_SIZE + slot)
    }
  }
  true
}

///|
/// Returns true for actions consumed here. The host suppresses the browser
/// default for these events and routes only unhandled keys to combat.
pub fn Menu::key(self : Menu, code : String) -> Bool {
  if code == "Tab" {
    self.keyboard = true
    return false
  }
  if code == "KeyG" &&
    ((!self.in_match && self.panel == "") || self.panel == "pause") {
    self.toggle_language()
  } else if code == "KeyM" {
    self.toggle_audio()
  } else if code == "KeyN" && (self.panel == "" || self.panel == "pause") {
    self.mixer()
  } else if code == "KeyF" {
    self.emit("fullscreen")
  } else if self.panel != "" {
    self.dialog_key(code)
  } else if self.in_match {
    match code {
      "Escape" | "KeyP" => self.pause()
      "KeyH" => {
        self.pause()
        self.help()
      }
      _ => return false
    }
  } else {
    return self.selection_key(code)
  }
  true
}
