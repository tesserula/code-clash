// Local art review commands. A scene is paused at a particular simulation
// step so it can be inspected at several viewport sizes without losing a pose.

///|
extern "js" fn bind_gallery(cb : (String, Int32) -> Unit) -> Unit = "f=>globalThis.clashGallery=f"

///|
fn Game::pose_at(
  self : Game,
  n : Int32,
  left~ : Int32 = 0,
  right~ : Int32 = 0,
) -> Unit {
  let m = self.bout.unwrap()
  for _ in 0..<n {
    m.tick(left, right)
    self.advance(m)
    self.menu.time += 1.0 / 60
  }
}

///|
fn Game::arrange(
  self : Game,
  x : Double,
  y : Double,
  first~ : Int32 = 0,
  second~ : Int32 = 7,
  touch~ : Bool = false,
  mode~ : String = "versus",
  stage~ : Int32 = 0,
) -> @engine.Match {
  self.menu.mode = mode
  self.menu.picks[0] = first
  self.menu.picks[1] = second
  self.menu.stage = stage
  self.input.touching = touch
  self.start(false)
  let m = self.bout.unwrap()
  m.skip_intro()
  m.players[0].x = x
  m.players[1].x = y
  self.pose_at(45)
  m
}

///|
fn Game::review(self : Game, key : String, n : Int32) -> Unit {
  let menu = self.menu
  match key {
    "home" => menu.time = 0.45
    "p2" => menu.turn(1)
    "p3" => {
      menu.turn(1)
      menu.pick(0, 21)
      menu.pick(1, 23)
      menu.time = 2.3
    }
    "mode" => {
      menu.pick(1, 7)
      menu.pick(0, 0)
      menu.time = 4.1
      menu.modes()
    }
    "help" => {
      menu.back()
      menu.help()
    }
    "punch" => {
      let m = self.arrange(130, 350, mode="training")
      m.players[1].x = 215
      self.pose_at(11, left=@engine.HEAVY)
      self.pose_at(4)
    }
    "wheel" => {
      ignore(self.arrange(114, 337, mode="training"))
      self.pose_at(29, left=@engine.SKILL)
    }
    "wheelhit" => self.pose_at(15)
    "kick" => {
      ignore(self.arrange(111, 296))
      self.pose_at(17, right=@engine.SKILL)
      self.pose_at(5)
    }
    "super" => {
      let m = self.arrange(111, 296)
      m.players[1].meter = 100
      self.pose_at(8, right=@engine.SUPER)
    }
    "ko" => {
      let m = self.arrange(111, 296)
      m.players[0].hp = 5
      self.pose_at(74, right=@engine.SKILL)
    }
    "pause" => menu.pause()
    "next" => {
      self.act("resume")
      self.pose_at(104)
      let m = self.bout.unwrap()
      m.players[1].hp = 0
      m.skip_intro()
      self.pose_at(74)
    }
    "touch" => ignore(self.arrange(32, 120, touch=true, mode="cpu"))
    "dual" => ignore(self.arrange(102, 314, touch=true, first=4, second=10))
    "map" => {
      let (first, second) = [(0, 7), (2, 6), (4, 14), (18, 3), (22, 15)][n]
      ignore(self.arrange(123, 357, first~, second~, stage=n))
    }
    "skill" => {
      let frames = [
        23, 30, 39, 33, 16, 15, 26, 17, 23, 31, 15, 16, 30, 28, 22, 19, 24, 25, 25,
        27, 30, 29, 36, 25,
      ]
      ignore(self.arrange(117, 286, first=n, second=(n + 1) % frames.length()))
      self.pose_at(frames[n], left=@engine.SKILL)
    }
    _ => ()
  }
  self.resize()
  self.paint()
}
