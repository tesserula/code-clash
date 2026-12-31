///|
priv struct Game {
  menu : @ui.Menu
  screen : Surface
  sound : @audio.Sound
  input : Input
  view : BattleView
  mut v : Layout
  mut bout : @engine.Match?
  mut study : Study?
  mut ladder : Array[Int32]
  mut last : Double
  mut accum : Double
}

///|
fn Game::resize(self : Game) -> Unit {
  self.v = layout(self.screen, self.bout, self.input.touching)
  if self.bout is Some(m) {
    self.hints(m)
    self.input.paint(m)
  }
}

///|
fn Game::blur(self : Game) -> Unit {
  self.input.clear()
  if self.bout is Some(m) && m.phase != "done" {
    self.menu.pause()
  }
}

///|
fn Game::dummy(self : Game) -> Unit {
  if self.bout is Some(m) && m.practice {
    m.dummy = (m.dummy + 1) % 3
    self.hints(m)
    self.sound.play("select")
  }
}

///|
fn Game::act(self : Game, cmd : String) -> Unit {
  let menu = self.menu
  match cmd {
    "clear" => {
      self.input.clear()
      if menu.panel != "guide" {
        self.study = None
      }
    }
    "audio" => {
      self.sound.configure(menu.enabled, menu.music, menu.effects, menu.track)
      save_setting("clash:audio", menu.enabled.to_string())
      let mix : Json = {
        "music": menu.music,
        "effects": menu.effects,
        "track": menu.track,
      }
      save_setting("clash:mix", mix.stringify())
    }
    "language" => {
      save_setting("clash:language", Json::string(@ui.language()).stringify())
      if has_language() {
        update_language(@ui.language())
      }
      labels()
      if self.bout is Some(m) {
        self.hints(m)
        self.view.localize(m)
        self.input.paint(m)
      }
    }
    "mode" => save_setting("clash:difficulty", menu.difficulty.to_string())
    "fullscreen" => fullscreen(fn() { menu.toast(@ui.t("noFullscreen")) })
    "start" => self.start(false)
    "next" => {
      let won = match self.bout {
        Some(m) => m.winner == 0
        _ => false
      }
      if menu.mode == "arcade" && won {
        menu.stage_index += 1
        self.start(menu.stage_index < self.ladder.length())
      } else {
        self.start(true)
      }
    }
    "retry" => self.start(true)
    "menu" => self.go_menu()
    "pause" | "mixer" =>
      self.sound.battle(true, cmd == "pause", menu.battle_stage)
    "resume" => {
      menu.hide()
      self.sound.battle(true, false, menu.battle_stage)
      self.sound.play("select")
      self.last = now()
    }
    "study" => {
      let study = Study::new(profile_canvas(), menu.guide_index)
      self.study = Some(study)
      study.render(0)
    }
    "skill" | "super" =>
      if self.study is Some(study) {
        study.play(cmd == "super", self.sound)
      }
    _ => ()
  }
}

///|
fn ladder(first : Int32, rival : Int32, random : () -> Double) -> Array[Int32] {
  let pool : Array[Int32] = []
  for i in 0..<@engine.roster.length() {
    if i != first && i != rival {
      pool.push(i)
    }
  }
  for i = pool.length() - 1; i > 0; i = i - 1 {
    let j = (random() * (i + 1).to_double()).floor().to_int()
    let x = pool[j]
    pool[j] = pool[i]
    pool[i] = x
  }
  [rival, pool[0], pool[1], pool[2], pool[3]]
}

///|
fn Game::start(self : Game, retry : Bool) -> Unit {
  let menu = self.menu
  let first = menu.picks[0]
  let rival = menu.picks[1]
  if !retry {
    menu.stage_index = 0
    self.ladder = ladder(first, rival, random_number)
  }
  let arcade = menu.mode == "arcade"
  menu.opponent = if arcade { self.ladder[menu.stage_index] } else { rival }
  let m = @engine.Match::new(first, menu.opponent, menu.mode, menu.difficulty)
  m.stage_number = menu.stage_index + 1
  m.stage = if arcade { menu.stage_index } else { menu.stage }
  if retry && self.bout is Some(prev) && prev.practice {
    m.dummy = prev.dummy
  }
  self.bout = Some(m)
  menu.battle_stage = m.stage
  menu.in_match = true
  self.sound.unlock()
  self.sound.play("confirm")
  self.sound.battle(true, false, m.stage)
  by_id("toast").toggle("show", false)
  menu.hide()
  by_id("fight").hide(false)
  by_id("select").hide(true)
  self.accum = 0
  self.resize()
  self.last = now()
  self.advance(m)
}

///|
fn Game::finish(self : Game, m : @engine.Match) -> Unit {
  self.sound.play("confirm", rate=if m.winner == 0 { 1 } else { 0.77 })
  self.sound.battle(true, true, m.stage)
  let i = self.menu.stage_index + 1
  let next_id = if i < self.ladder.length() { self.ladder[i] } else { -1 }
  self.menu.result(
    m.winner,
    m.wins,
    m.stats.map(s => s.combo),
    m.stats.map(s => s.damage),
    m.stats.map(s => s.parries),
    next_id,
  )
}

///|
fn Game::go_menu(self : Game) -> Unit {
  self.menu.hide()
  self.bout = None
  self.menu.in_match = false
  self.sound.battle(false, false, 0)
  self.sound.play("select", rate=0.81)
  by_id("fight").hide(true)
  by_id("select").hide(false)
  self.menu.refresh()
  self.resize()
}

///|
fn Game::paint(self : Game) -> Unit {
  let c = self.screen.ctx()
  match self.bout {
    Some(m) => {
      self.view.draw(c, self.v, m, self.menu.time)
      if self.input.touching {
        self.input.paint(m)
      }
    }
    None => selection(c, self.menu, self.v)
  }
}

///|
fn Game::frame(self : Game, t : Double) -> Unit {
  let dt = ((t - self.last) / 1000).max(0).min(0.11)
  self.last = t
  self.poll()
  if self.menu.panel == "" {
    self.menu.time += dt
    if self.bout is Some(m) {
      self.accum += dt
      while self.accum >= 1.0 / 60 {
        self.accum -= 1.0 / 60
        // Hold tapped buttons across hit stop until the first actionable tick.
        let (a, b) = if m.freeze > 0 { (0, 0) } else { self.input.sample() }
        m.tick(a, b)
        self.advance(m)
        if m.phase == "done" {
          self.finish(m)
          break
        }
      }
    }
  } else if self.menu.panel == "guide" && self.study is Some(study) {
    study.update(dt, self.sound)
  }
  self.paint()
}

///|
fn Game::animate(self : Game) -> Unit {
  next_frame(fn(t) {
    self.frame(t)
    self.animate()
  })
}

///|
fn initialize() -> Game {
  let game : Ref[Game?] = Ref(None)
  let menu = @ui.Menu::new({
    action: cmd => game.val.unwrap().act(cmd),
    cue: (key, rate) => game.val.unwrap().sound.play(key, rate~),
    portrait: (id, dir, alt) => copy_image(portrait(id, dir, alt)).as_element(),
    bitmap: (key, color, shadow) => bitmap(key, color, shadow).as_element(),
    logo: vs => (if vs { make_vs() } else { make_logo() }).as_element(),
    cover,
  })
  restore(menu)
  let screen = canvas("scene")
  let sound = @audio.Sound::new(
    menu.enabled,
    menu.music,
    menu.effects,
    menu.track,
  )
  let input = Input::new(touch_device())
  let app : Game = {
    menu,
    screen,
    sound,
    input,
    view: BattleView::new(),
    v: layout(screen, None, input.touching),
    bout: None,
    study: None,
    ladder: [],
    last: now(),
    accum: 0,
  }
  game.val = Some(app)
  menu.mount()
  app.bind_inputs()
  on_window("resize", _ => app.resize())
  on_document("fullscreenchange", fn() {
    menu.fullscreen_label()
    app.resize()
  })
  on_window("blur", _ => app.blur())
  on_document("visibilitychange", fn() {
    if inactive() {
      app.blur()
      sound.suspend()
    } else {
      app.last = now()
      sound.unlock()
    }
  })
  on_font(fn() { headings.clear() })
  app
}

///|
/// Browser entry point for both the self-contained file and GitHub Pages.
pub fn run() -> Unit {
  initialize().animate()
}
