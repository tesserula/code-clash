///|
/// Small images are new DOM nodes. The renderer may, for example, copy
/// pre-rendered portrait canvases without exposing its sprite cache.
pub(all) struct Hooks {
  action : (String) -> Unit
  cue : (String, Double) -> Unit
  portrait : (Int32, Int32, Bool) -> Element
  bitmap : (String, String, String) -> Element
  logo : (Bool) -> Element
  cover : (Int32, Bool) -> Element
}

///|
/// The current selection survives a fight, including the original opponent
/// selected for the first arcade stage. The current rival is stored separately.
pub(all) struct Menu {
  hooks : Hooks
  picks : Array[Int32]
  anim : Array[Double]
  mut side : Int32
  mut page : Int32
  mut mode : String
  mut stage : Int32
  mut difficulty : Int32
  mut panel : String
  mut guide_index : Int32
  mut detail : Bool
  mut in_match : Bool
  mut opponent : Int32
  mut stage_index : Int32
  mut round : Int32
  mut battle_stage : Int32
  mut time : Double
  mut enabled : Bool
  mut track : Int32
  mut music : Int32
  mut effects : Int32
  mut toast_timer : Int32
  mut keyboard : Bool
}

///|
pub fn Menu::new(hooks : Hooks) -> Menu {
  {
    hooks,
    picks: [0, 7],
    anim: [-1.0, -1.0],
    side: 0,
    page: 0,
    mode: "cpu",
    stage: 0,
    difficulty: 1,
    panel: "",
    guide_index: 0,
    detail: false,
    in_match: false,
    opponent: 7,
    stage_index: 0,
    round: 1,
    battle_stage: 0,
    time: 0.0,
    enabled: true,
    track: -1,
    music: 72,
    effects: 90,
    toast_timer: 0,
    keyboard: false,
  }
}

///|
fn wrap(index : Int32, count : Int32) -> Int32 {
  (index % count + count) % count
}

///|
fn Menu::play(self : Menu, cue : String, rate~ : Double = 1.0) -> Unit {
  (self.hooks.cue)(cue, rate)
}

///|
fn Menu::emit(self : Menu, cmd : String) -> Unit {
  (self.hooks.action)(cmd)
}

///|
fn Menu::tag(self : Menu, side : Int32) -> String {
  if side == 0 {
    "1P"
  } else if self.mode == "versus" {
    "2P"
  } else {
    "CPU"
  }
}

///|
pub fn Menu::toast(self : Menu, message : String) -> Unit {
  let toast = by_id("toast")
  toast.text(message)
  toast.attr("class", "show")
  cancel_timer(self.toast_timer)
  self.toast_timer = later(fn() { toast.attr("class", "") }, 1500)
}

///|
pub fn Menu::fullscreen_label(_self : Menu) -> Unit {
  let full = fullscreen()
  let label = t(if full { "exitFullscreen" } else { "fullscreen" })
  let button = by_id("full")
  button.html(icon(if full { "exit" } else { "full" }))
  button.attr("aria-label", label)
  button.attr("title", label + " (F)")
}

///|
fn Menu::sound_label(self : Menu) -> Unit {
  let button = by_id("sound")
  button.html(
    icon(if self.enabled { "sound" } else { "mute" }) + "<span>BGM</span>",
  )
  button.pressed(self.enabled)
}
