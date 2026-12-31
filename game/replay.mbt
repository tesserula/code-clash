///|
/// The studio page exposes only cue insertion, forward stepping, and the
/// completed stereo mix. The host never edits players, damage or match events.
extern "js" fn bind_replay(
  enqueue : (Int32, String, Int32, Int32, Int32) -> Unit,
  advance : (Int32) -> String,
  mix : ((String) -> Unit) -> Unit,
) -> Unit =
  #| (enqueue,advance,mix) => { window.clashReplay = {enqueue,advance,mix} }

///|
priv struct Replay {
  game : Game
  cues : Array[(Int32, String, Int32, Int32, Int32)]
  scores : Array[String]
  mut frame : Int32
  mut next : Int32
  mut left : Int32
  mut right : Int32
}

///|
fn install_replay(game : Game) -> Unit {
  game.sound.capture()
  let replay : Replay = {
    game,
    cues: [],
    scores: [],
    frame: 0,
    next: 0,
    left: 0,
    right: 0,
  }
  bind_replay(
    (frame, key, a, b, stage) => replay.cues.push((frame, key, a, b, stage)),
    target => replay.to_frame(target),
    done => game.sound.export_mix(replay.frame / 60, done),
  )
}

///|
/// Use an absolute frame index for both screenshots and streamed capture.
/// Rendering intermediate frames preserves camera easing, hit stop and poses.
fn Replay::to_frame(self : Replay, target : Int32) -> String {
  if target < self.frame {
    abort("Replay cannot seek backwards")
  }
  while self.frame < target {
    self.game.sound.timestamp(self.frame, true)
    while self.next < self.cues.length() {
      let (frame, key, a, b, stage) = self.cues[self.next]
      if frame > self.frame {
        break
      }
      if frame < self.frame {
        abort("Out of order replay cue")
      }
      self.command(key, a, b, stage)
      self.next += 1
    }
    self.step()
    self.frame += 1
  }
  self.scores.join("\n")
}

///|
fn Replay::step(self : Replay) -> Unit {
  let game = self.game
  let dt = 1.0 / 60
  if game.menu.panel == "" {
    game.menu.time += dt
    if game.bout is Some(m) {
      m.tick(self.left, self.right)
      game.advance(m)
    }
  } else if game.menu.panel == "guide" && game.study is Some(study) {
    study.update(dt, game.sound)
  }
  game.paint()
}

///|
fn Replay::command(
  self : Replay,
  key : String,
  a : Int32,
  b : Int32,
  stage : Int32,
) -> Unit {
  let game = self.game
  let menu = game.menu
  match key {
    "guide" => menu.guide()
    "pick" => menu.guide_pick(a)
    "zoom" => {
      game.sound.timestamp(self.frame, false)
      menu.zoom_guide()
      game.sound.timestamp(self.frame, true)
    }
    "skill" | "super" => game.study.unwrap().play(key == "super", game.sound)
    "back" => menu.back()
    "intro" | "fight" => {
      menu.mode = "versus"
      menu.stage = stage
      menu.picks[0] = a
      menu.picks[1] = b
      self.left = 0
      self.right = 0
      game.start(false)
      if key == "fight" {
        game.bout.unwrap().skip_intro()
      }
    }
    "skip" => game.bout.unwrap().skip_intro()
    "pad" => {
      self.left = a
      self.right = b
    }
    "advance" =>
      for _ in 0..<a {
        self.step()
      }
    "mute" | "unmute" => game.sound.timestamp(self.frame, key == "unmute")
    "score" | "ko" => {
      let m = game.bout.unwrap()
      if !m.stats.any(stat => stat.damage > 0) {
        abort("No damage before cut at frame \{self.frame}")
      }
      if key == "ko" && m.phase != "ko" {
        abort("Replay did not reach the knockout")
      }
      self.scores.push(
        "Frame \{self.frame} · \{m.players[0].hp} HP / \{m.players[1].hp} HP · \{m.phase}",
      )
    }
    "menu" => {
      menu.mode = "cpu"
      menu.stage = 0
      game.go_menu()
    }
    _ => abort("Unknown replay cue \{key}")
  }
}
