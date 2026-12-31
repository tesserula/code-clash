///|
/// Offsets and lengths are seconds within each local effects bank.
priv struct Cue {
  offset : Double
  duration : Double
  gain : Double
  speed : Double
  bank : Int32
}

///|
let cues : Map[String, Cue] = {
  "swing": { offset: 0.103, duration: 0.35, gain: 1.07, speed: 1.55, bank: 0, },
  "punch": { offset: 1.197, duration: 0.18, gain: 1.08, speed: 1, bank: 0, },
  "hook": { offset: 2.397, duration: 0.18, gain: 1.13, speed: 1, bank: 0, },
  "jump": { offset: 3.596, duration: 0.48, gain: 0.69, speed: 1.26, bank: 0, },
  "heavy": { offset: 5.996, duration: 0.49, gain: 0.9, speed: 0.96, bank: 0, },
  "skill": { offset: 7.196, duration: 0.36, gain: 0.48, speed: 0.86, bank: 0, },
  "select": { offset: 7.195, duration: 0.18, gain: 0.34, speed: 1.72, bank: 0, },
  "confirm": { offset: 8.396, duration: 0.59, gain: 0.9, speed: 1.12, bank: 0, },
  "land": { offset: 9.595, duration: 0.37, gain: 0.89, speed: 1.1, bank: 0, },
  "guard": { offset: 10.795, duration: 0.54, gain: 1.17, speed: 1.16, bank: 0, },
  "start": { offset: 10.795, duration: 0.85, gain: 1.17, speed: 0.86, bank: 0, },
  "break": { offset: 11.996, duration: 0.51, gain: 0.64, speed: 0.95, bank: 0, },
  "ko": { offset: 13.194, duration: 0.55, gain: 0.8, speed: 0.83, bank: 0, },
  "whip": { offset: 0.157, duration: 0.26, gain: 0.82, speed: 1.1, bank: 1, },
  "snap": { offset: 1.195, duration: 0.125, gain: 1.22, speed: 1.12, bank: 1, },
  "crack": { offset: 2.396, duration: 0.133, gain: 1.24, speed: 0.95, bank: 1, },
  "clap": { offset: 3.595, duration: 0.135, gain: 1.14, speed: 0.92, bank: 1, },
  "thud": { offset: 4.795, duration: 0.575, gain: 0.85, speed: 1.12, bank: 1, },
  "jab": { offset: 5.996, duration: 0.132, gain: 1.15, speed: 1, bank: 1, },
  "slam": { offset: 7.205, duration: 0.61, gain: 0.87, speed: 0.93, bank: 1, },
  "metal": { offset: 8.411, duration: 0.8, gain: 0.93, speed: 1.08, bank: 1, },
  "shatter": {
    offset: 8.416,
    duration: 0.61,
    gain: 0.88,
    speed: 0.87,
    bank: 1,
  },
  "blast": { offset: 10.794, duration: 1.18, gain: 0.84, speed: 0.99, bank: 1, },
  "grit": { offset: 11.994, duration: 0.71, gain: 1.42, speed: 1.08, bank: 1, },
}

///|
/// Keep the bass near the center and pan the transient toward the contact.
priv struct Layer {
  name : String
  rate : Double
  gain : Double
  delay : Double
  pan : Double
}

///|
priv struct Mix {
  layers : Array[Layer]
  pan : Double
  mut ducking : (Double, Double)?
}

///|
fn Mix::layer(
  self : Mix,
  name : String,
  rate : Double,
  gain : Double,
  delay~ : Double = 0.0,
  bass~ : Bool = false,
) -> Unit {
  self.layers.push({
    name,
    rate,
    gain,
    delay,
    pan: if bass {
      self.pan * 0.31
    } else {
      self.pan
    },
  })
}

///|
/// The same cue sheet drives matches and quieter fighter previews.
fn mix_event(e : @engine.Event) -> Mix {
  let mix : Mix = {
    layers: [],
    pan: ((e.x - 240.0) / 332.0).clamp(min=-0.67, max=0.67),
    ducking: None,
  }
  match e.name {
    "swing" => {
      let rate = match e.kind {
        "heavy" => 0.85
        "hook" => 1.23
        _ => 1.0
      }
      mix.layer("swing", rate, if e.kind == "heavy" { 1.23 } else { 0.78 })
    }
    "dash" => mix.layer("swing", 1.3, 0.66)
    "jump" => mix.layer("jump", 1.0, 1.0)
    "land" =>
      if e.slam {
        mix.layer("land", 0.7, 1.47)
        mix.layer("thud", 0.86, 0.7, bass=true)
        mix.layer("grit", 0.87, 0.85, delay=0.025)
      } else {
        mix.layer("land", 1.0, 0.84)
      }
    "wall" => {
      mix.layer("heavy", 0.76, 0.7)
      mix.layer("grit", 1.2, 1.3)
    }
    "bell" => mix.layer("guard", 1.1, 1.0)
    "start" => mix.layer("start", 1.0, 1.0)
    "cast" => {
      mix.layer(
        "skill",
        if e.ex {
          0.78
        } else {
          1.0
        },
        if e.ex {
          1.14
        } else {
          0.79
        },
      )
      match e.style {
        "dash" | "zig" | "ram" | "blink" | "upper" | "slash" =>
          mix.layer("whip", 1.2, 0.6)
        _ => ()
      }
    }
    "super" => {
      mix.layer("confirm", 0.91, 1.17)
      mix.layer("swing", 0.55, 1.4, delay=0.039)
      mix.ducking = Some((0.49, 0.21))
    }
    "release" => mix.layer("break", 1.0, 1.0)
    "hit" => mix.hit(e)
    "block" => {
      mix.layer("guard", 1.13, 1.04)
      mix.layer("jab", 0.86, 0.59, delay=0.009)
    }
    "parry" => {
      mix.layer("guard", 1.72, 1.2)
      mix.layer("metal", 1.27, 1.16)
      mix.ducking = Some((0.64, 0.11))
    }
    "break" => {
      mix.layer("shatter", 1.0, 1.2)
      mix.layer("break", 1.33, 0.52, delay=0.018)
    }
    "ko" =>
      if e.reason == "timeout" {
        mix.layer("start", 0.72, 1.0)
      } else {
        mix.layer("ko", 0.84, 0.92, delay=0.25)
      }
    _ => ()
  }
  mix
}

///|
fn Mix::hit(self : Mix, e : @engine.Event) -> Unit {
  if e.armor {
    self.layer("metal", 0.83, 1.16)
    self.layer("heavy", 1.15, 0.63)
    return
  }
  if e.light && !e.finisher {
    if e.kind == "hook" {
      self.layer("crack", 1.0, 1.0)
      self.layer("hook", 1.0, 0.92, delay=0.005)
    } else {
      self.layer("snap", 1.0, 0.94)
      self.layer("punch", 1.0, 0.92, delay=0.005)
    }
    self.layer("thud", 1.5, 0.38, delay=0.011, bass=true)
    self.ducking = Some((0.89, 0.06))
    return
  }
  let scale = if e.damage < 9 && !e.finisher { 0.68 } else { 1.0 }
  let transient = if e.projectile {
    "clap"
  } else if e.combo % 2 != 0 {
    "crack"
  } else {
    "jab"
  }
  self.layer(transient, if e.ex { 0.85 } else { 1.0 }, scale)
  let bass = if e.ex || e.skill || e.finisher { "slam" } else { "thud" }
  self.layer(
    bass,
    if e.finisher {
      0.84
    } else {
      1.0
    },
    scale,
    delay=0.007,
    bass=true,
  )
  self.layer(
    "heavy",
    if e.kind == "finish" {
      1.15
    } else {
      0.89
    },
    0.72 * scale,
    delay=0.014,
  )
  if e.finisher {
    self.layer("blast", 1.0, 1.0, delay=0.043, bass=true)
    self.ducking = Some((0.18, 0.45))
  } else if e.ex {
    self.layer("ko", 1.18, 0.6, delay=0.048)
    self.ducking = Some((0.32, 0.26))
  } else {
    self.ducking = Some((0.59, 0.15))
  }
}

///|
pub fn Sound::event(
  self : Sound,
  e : @engine.Event,
  strength~ : Double = 1.0,
) -> Unit {
  if !self.enabled || self.effects == 0 {
    return
  }
  let mix = mix_event(e)
  for layer in mix.layers {
    self.play(
      layer.name,
      rate=layer.rate,
      level=layer.gain * strength,
      pan=layer.pan,
      delay=layer.delay,
    )
  }
  if mix.ducking is Some((to, duration)) {
    self.duck(1.0 - (1.0 - to) * strength, duration)
  }
}
