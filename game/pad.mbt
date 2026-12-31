///|
#external
priv type Pad

///|
extern "js" fn controllers() -> FixedArray[Pad] = "()=>{try{return Array.from(navigator.getGamepads()).filter(Boolean)}catch{return []}}"

///|
extern "js" fn Pad::axis(self : Pad, i : Int32) -> Double = "(p,i)=>p.axes[i]||0"

///|
extern "js" fn Pad::pressed(self : Pad, i : Int32) -> Bool = "(p,i)=>!!p.buttons[i]?.pressed"

///|
extern "js" fn Pad::rumble(
  self : Pad,
  ms : Double,
  weak : Double,
  strong : Double,
) -> Unit =
  #|(p,d,w,s)=>{try{p.vibrationActuator?.playEffect('dual-rumble',{duration:d,startDelay:0,weakMagnitude:w,strongMagnitude:s})?.catch(()=>{})}catch{}}

///|
fn Input::feedback(self : Input, m : @engine.Match, e : @engine.Event) -> Unit {
  if self.pads.length() == 0 ||
    !(e.slam || e.name is ("hit" | "parry" | "block" | "wall")) ||
    still() {
    return
  }
  let force = weight(e)
  if force <= 0 {
    return
  }
  let count = if m.mode == "versus" { 2 } else { 1 }
  for i in 0..<self.pads.length().min(count) {
    let received = if e.name == "hit" { e.side != i } else { e.side == i }
    let strength = force * (if received { 1.0 } else { 0.58 })
    self.pads[i].rumble(
      px(19 + force * 53),
      (0.2 + 0.53 * strength).min(0.92),
      (@math.pow(strength, 1.7) * 0.66).min(0.92),
    )
  }
}

///|
fn Pad::mask(self : Pad) -> Int32 {
  let mut mask = 0
  if self.pressed(14) || self.axis(0) < -0.43 {
    mask = mask | @engine.LEFT
  }
  if self.pressed(15) || self.axis(0) > 0.43 {
    mask = mask | @engine.RIGHT
  }
  if self.pressed(12) || self.axis(1) < -0.52 {
    mask = mask | @engine.JUMP
  }
  if self.pressed(13) || self.axis(1) > 0.54 || self.pressed(4) {
    mask = mask | @engine.GUARD
  }
  for j in 0..<4 {
    if self.pressed(j) {
      mask = mask | (16 << j)
    }
  }
  if self.pressed(9) {
    mask = mask | 256
  }
  if self.pressed(5) {
    mask = mask | 512
  }
  if self.pressed(8) {
    mask = mask | 1024
  }
  mask
}

///|
fn Game::poll(self : Game) -> Unit {
  let input = self.input
  let menu = self.menu
  input.pads = controllers()
  for i in 0..<2 {
    let mask = if i < input.pads.length() { input.pads[i].mask() } else { 0 }
    let pressed = mask & input.previous[i].lnot()
    input.previous[i] = mask
    input.ignored[i] = input.ignored[i] & mask
    input.pad[i] = mask & 255 & input.ignored[i].lnot()
    if pressed == 0 {
      continue
    }
    self.sound.unlock()
    let has = fn(b : Int32) { (b & pressed) != 0 }
    if menu.panel != "" {
      if menu.panel == "guide" {
        if has(512) {
          menu.zoom_guide()
          continue
        }
        if has(@engine.SKILL | @engine.SUPER) {
          self.act(if has(@engine.SUPER) { "super" } else { "skill" })
          continue
        }
        if has(@engine.JUMP | @engine.GUARD) {
          menu.modal_step(
            (if has(@engine.JUMP) { -1 } else { 1 }) *
            (if menu.detail { 1 } else { 6 }),
          )
          continue
        }
      }
      if menu.panel == "mixer" &&
        has(@engine.LEFT | @engine.RIGHT) &&
        menu.adjust_slider(if has(@engine.LEFT) { -5 } else { 5 }) {
        continue
      }
      if has(@engine.JUMP | @engine.LEFT) {
        menu.modal_step(-1)
      } else if has(@engine.GUARD | @engine.RIGHT) {
        menu.modal_step(1)
      } else if has(@engine.LIGHT | 256) {
        menu.modal_enter()
      } else if has(@engine.HEAVY) {
        menu.back()
      }
    } else if menu.in_match {
      if has(256) {
        menu.pause()
      } else {
        input.taps[i] = input.taps[i] | (pressed & 255)
      }
    } else {
      let side = if i == 1 || input.pads[i].pressed(4) { 1 } else { 0 }
      if has(@engine.LEFT) {
        menu.cycle(side, -1)
      }
      if has(@engine.RIGHT) {
        menu.cycle(side, 1)
      }
      if has(512) {
        menu.turn(1)
      }
      if has(@engine.SKILL) {
        menu.random()
      }
      if has(1024) {
        menu.guide()
      }
      if has(@engine.SUPER) {
        menu.modes()
      }
      if has(@engine.LIGHT | 256) {
        self.start(false)
      }
    }
  }
}
