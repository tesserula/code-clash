///|
/// Physics and hit stop live in the match. These short, directional responses
/// drive only the camera and the image of the fighter receiving a blow.
priv struct Impulse {
  tick : Int32
  force : Double
  vertical : Bool
  x : Double
  y : Double
  dir : Double
  lift : Double
  life : Int32
  focus : Bool
  flash : Bool
  target : Int32
  armor : Bool
}

///|
priv struct Response {
  dx : Double
  dy : Double
  zoom : Double
  flash : Double
  burst : Double
  offset : Double
  target : Int32
}

///|
let fx_rest : Response = {
  dx: 0,
  dy: 0,
  zoom: 0,
  flash: 0,
  burst: 0,
  offset: 0,
  target: -1,
}

///|
fn weight(e : @engine.Event) -> Double {
  match e.name {
    "wall" => 0.47
    "land" => if e.slam { 0.58 } else { 0 }
    "parry" => 0.72
    "block" => 0.28
    "break" => 1.18
    _ if e.finisher => 1.72
    _ if e.armor => 0.43
    _ if e.ex => 1.36
    _ if e.light => if e.kind == "hook" { 0.46 } else { 0.36 }
    _ if e.kind == "finish" => 1.03
    _ if e.projectile && e.damage <= 8 => 0.53
    _ if e.skill => 0.93
    _ => 1
  }
}

///|
fn Impulse::new(e : @engine.Event, tick : Int32) -> Impulse {
  let force = weight(e)
  {
    tick,
    force,
    vertical: e.name == "land",
    x: e.x,
    y: e.y,
    dir: if e.name == "parry" {
      -e.dir.to_double()
    } else {
      e.dir.to_double()
    },
    lift: (e.lift / 6).clamp(min=0, max=1),
    life: if e.finisher {
      29
    } else if e.ex {
      23
    } else if force < 0.5 {
      10
    } else {
      17
    },
    focus: e.finisher,
    flash: e.name == "hit" && !e.armor,
    target: 1 - e.side,
    armor: e.armor,
  }
}

///|
/// Even when motion is reduced a faint contact flash identifies the target.
fn Effects::camera(self : Effects, still : Bool) -> Response {
  guard self.pulse is Some(p) else { return fx_rest }
  let age = self.tick - p.tick
  guard age >= 0 && age < p.life else { return fx_rest }
  let t = age.to_double()
  let flash = if p.flash {
    match age {
      0 | 1 => 0.84
      2 => 0.49
      3 | 5 => 0.22
      _ => 0.0
    }
  } else {
    0.0
  }
  if still {
    return { ..fx_rest, target: p.target, flash: flash * 0.42, }
  }
  let q = t / p.life.to_double()
  let fade = (1.0 - q) * (1.0 - q)
  let strength = p.force * fade
  let swing = if age == 0 {
    0.52
  } else {
    @math.sin(t * 1.47) * @math.exp(-t * 0.069)
  }
  let up = p.lift * 0.63
  let vertical = if p.vertical { 6.0 } else { -(1.9 + up * 2.25) }
  {
    dx: if p.vertical {
      0
    } else {
      px(p.dir * strength * (3.9 - up) * swing)
    },
    dy: px(strength * vertical * (@math.cos(t * 1.93) * 0.63 + 0.37 * swing)),
    zoom: if p.vertical {
      0
    } else {
      0.045 *
      p.force *
      @math.pow(1.0 - q, 1.6) *
      (if age == 0 { 0.62 } else { 1.0 })
    },
    flash,
    target: p.target,
    offset: if p.vertical || p.armor {
      0
    } else {
      px(p.dir * strength * 2.4 * @math.sin((t + 1).min(5) * 0.62))
    },
    burst: if p.focus {
      (1.0 - q * 1.35).max(0)
    } else if p.force > 1.29 {
      0.43 * fade
    } else {
      0
    },
  }
}
