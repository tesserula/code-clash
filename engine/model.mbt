///|
/// Input masks are shared by both players, regardless of input device.
pub const LEFT : Int32 = 1

///|
pub const RIGHT : Int32 = 2

///|
pub const JUMP : Int32 = 4

///|
pub const GUARD : Int32 = 8

///|
pub const LIGHT : Int32 = 16

///|
pub const HEAVY : Int32 = 32

///|
pub const SKILL : Int32 = 64

///|
pub const SUPER : Int32 = 128

///|
pub const ARENA_WIDTH : Double = 480.0

///|
pub const ROUND_FRAMES : Int32 = 3600

///|
pub(all) struct Stats {
  mut hits : Int32
  mut damage : Int32
  mut combo : Int32
  mut parries : Int32
  mut supers : Int32
  mut blocks : Int32
}

///|
fn Stats::new() -> Stats {
  { hits: 0, damage: 0, combo: 0, parries: 0, supers: 0, blocks: 0, }
}

///|
pub(all) struct Bot {
  mut mask : Int32
  mut think : Int32
  mut wait : Int32
}

///|
/// The timer fields are in simulation frames. Coordinates and velocities
/// are in logical pixels, with positive Y measured up from the ground.
pub(all) struct Player {
  id : Int32
  side : Int32
  mut x : Double
  mut y : Double
  mut vx : Double
  mut vy : Double
  mut dir : Int32
  max : Int32
  mut hp : Int32
  mut damage_bar : Double
  mut meter : Double
  mut cool : Int32
  mut cool_max : Int32
  mut grit : Double
  mut attack : Move?
  mut stun : Int32
  mut blockstun : Int32
  mut parry : Int32
  mut parry_cool : Int32
  mut inv : Int32
  mut guarding : Bool
  mut flash : Int32
  mut armor : Int32
  mut walk : Int32
  mut dash : Int32
  mut dash_cool : Int32
  mut last_tap : Int32
  mut last_dir : Int32
  mut chain : Int32
  mut chain_time : Int32
  mut combo : Int32
  mut combo_time : Int32
  mut combo_damage : Int32
  mut hit_ago : Int32
  mut down : Int32
  mut previous : Int32
  mut buffer : Int32
  mut buf_time : Int32
  mut air_act : Bool
  mut riposte : Int32
  mut launched : Bool
  mut wall : Bool
  mut finish_move : Move?
  mut finish_pose : String
  bot : Bot
}

///|
fn Player::new(id : Int32, side : Int32) -> Player {
  let max_hp = (120.0 * roster[id].life).round().to_int()
  {
    id,
    side,
    x: if side == 0 {
      124.0
    } else {
      356.0
    },
    y: 0.0,
    vx: 0.0,
    vy: 0.0,
    dir: if side == 0 {
      1
    } else {
      -1
    },
    max: max_hp,
    hp: max_hp,
    damage_bar: max_hp.to_double(),
    meter: 0.0,
    cool: 0,
    cool_max: 1,
    grit: 100.0,
    attack: None,
    stun: 0,
    blockstun: 0,
    parry: 0,
    parry_cool: 0,
    inv: 0,
    guarding: false,
    flash: 0,
    armor: 0,
    walk: 0,
    dash: 0,
    dash_cool: 0,
    last_tap: -100,
    last_dir: 0,
    chain: 0,
    chain_time: 0,
    combo: 0,
    combo_time: 0,
    combo_damage: 0,
    hit_ago: 100,
    down: 0,
    previous: 0,
    buffer: 0,
    buf_time: 0,
    air_act: false,
    riposte: 0,
    launched: false,
    wall: false,
    finish_pose: "idle",
    finish_move: None,
    bot: { mask: 0, think: 0, wait: 0, },
  }
}

///|
pub(all) struct Move {
  kind : String
  style : String
  ultimate : Bool
  start : Int32
  active : Int32
  total : Int32
  reach : Double
  power : Double
  lift : Double
  drive : Double
  cool : Int32
  pursuit : Bool
  mut f : Int32
  mut hit : Bool
  mut struck : Bool
  mut count : Int32
  mut hit_frame : Int32
}

///|
pub(all) struct Bolt {
  owner : Int32
  ex : Bool
  style : String
  mut x : Double
  mut y : Double
  mut vx : Double
  mut vy : Double
  ay : Double
  dir : Int32
  mut age : Int32
  mut delay : Int32
  ttl : Int32
  r : Double
  h : Double
  mut power : Double
  lift : Double
  pierce : Bool
  mut can_hit : Int32
  mut tag : Int32
  mut returning : Bool
  source : Double
}

///|
/// Hitboxes enqueue contacts before resolving damage, so simultaneous
/// strikes are possible even when the first one interrupts the other.
pub(all) struct Hit {
  damage : Double
  lift : Double
  knock : Double
  stun : Int32
  skill : Bool
  ex : Bool
  dir : Int32
  light : Bool
  attack : Move?
  projectile : Bool
}

///|
/// A single notification stream drives sound, particles, and camera motion.
pub(all) struct Event {
  name : String
  side : Int32
  x : Double
  y : Double
  dir : Int32
  kind : String
  style : String
  reason : String
  speed : Double
  slam : Bool
  ex : Bool
  armor : Bool
  projectile : Bool
  skill : Bool
  light : Bool
  finisher : Bool
  lift : Double
  damage : Int32
  combo : Int32
  seconds : Int32
}

///|
/// A charge of -1 means neither player is in a super cut-in. A winner of -1
/// means an undecided round or a draw. Wins and stats persist across rounds.
pub(all) struct Match {
  mode : String
  practice : Bool
  goal : Int32
  mut dummy : Int32
  level : Int32
  random : () -> Double
  picks : Array[Int32]
  wins : Array[Int32]
  stats : Array[Stats]
  mut round : Int32
  mut frame : Int32
  mut events : Array[Event]
  mut players : Array[Player]
  mut bolts : Array[Bolt]
  contacts : Array[(Player, Player, Hit)]
  mut left : Int32
  mut freeze : Int32
  mut end_frame : Int32
  mut winner : Int32
  mut reason : String
  mut phase : String
  mut countdown : Int32
  mut charge : Int32
  mut charge_time : Int32
  mut stage : Int32
  mut stage_number : Int32
  mut training_target : Bool
}

///|
pub fn Match::new(
  first : Int32,
  second : Int32,
  mode : String,
  level : Int32,
  skip_intro~ : Bool = false,
  random~ : () -> Double = fn() { @random.double() },
) -> Match {
  let game : Match = {
    mode,
    practice: mode == "training",
    goal: if mode == "arcade" {
      1
    } else {
      2
    },
    dummy: 0,
    level: level.clamp(min=0, max=2),
    random,
    picks: [first, second],
    wins: [0, 0],
    stats: [Stats::new(), Stats::new()],
    round: 0,
    frame: 0,
    events: [],
    players: [],
    bolts: [],
    contacts: [],
    left: ROUND_FRAMES,
    freeze: 0,
    end_frame: 0,
    winner: -1,
    reason: "",
    phase: "intro",
    countdown: 0,
    charge: -1,
    charge_time: 0,
    stage: 0,
    stage_number: 1,
    training_target: false,
  }
  game.new_round(skip_intro)
  game
}

///|
fn Match::new_round(self : Match, skip_intro : Bool) -> Unit {
  self.round += 1
  self.players = [Player::new(self.picks[0], 0), Player::new(self.picks[1], 1)]
  if self.practice {
    for p in self.players {
      p.meter = 100.0
    }
  }
  self.bolts.clear()
  self.contacts.clear()
  self.left = ROUND_FRAMES
  self.freeze = 0
  self.end_frame = 0
  self.winner = -1
  self.reason = ""
  self.phase = if skip_intro { "fight" } else { "intro" }
  self.countdown = if self.practice { 42 } else { 99 }
  self.charge = -1
  self.charge_time = 0
  self.tell("ready", self.players[0])
}

///|
fn Match::tell(
  self : Match,
  name : String,
  p : Player,
  x~ : Double = p.x,
  y~ : Double = p.y + 31.0,
  dir~ : Int32 = p.dir,
  kind~ : String = "",
  style~ : String = "",
  reason~ : String = "",
  speed~ : Double = 0.0,
  slam~ : Bool = false,
  ex~ : Bool = false,
  armor~ : Bool = false,
  projectile~ : Bool = false,
  skill~ : Bool = false,
  light~ : Bool = false,
  finisher~ : Bool = false,
  lift~ : Double = 0.0,
  damage~ : Int32 = 0,
  combo~ : Int32 = 0,
  seconds~ : Int32 = 0,
) -> Unit {
  self.events.push({
    name,
    side: p.side,
    x,
    y,
    dir,
    kind,
    style,
    reason,
    speed,
    slam,
    ex,
    armor,
    projectile,
    skill,
    light,
    finisher,
    lift,
    damage,
    combo,
    seconds,
  })
}

///|
pub fn Match::drain(self : Match) -> Array[Event] {
  let result = self.events
  self.events = []
  result
}

///|
pub fn Match::skip_intro(self : Match) -> Unit {
  if self.phase != "intro" {
    return
  }
  self.phase = "fight"
  self.countdown = 0
  self.tell("start", self.players[0])
}
