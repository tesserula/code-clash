///|
/// Record mixer inputs on the simulation clock, independent of the time the
/// browser spends encoding each frame. The live mixer remains untouched.
priv enum Action {
  Battle(Bool, Bool, Int32)
  Play(Voice)
  Duck(Double, Double)
}

///|
priv struct Tape {
  mut tick : Int32
  mut record : Bool
  timeline : Map[Int32, Array[Action]]
}

///|
fn Tape::append(self : Tape, action : Action) -> Unit {
  if !self.record && !(action is Battle(_, _, _)) {
    return
  }
  match self.timeline.get(self.tick) {
    Some(list) => list.push(action)
    None => self.timeline[self.tick] = [action]
  }
}

///|
pub fn Sound::capture(self : Sound) -> Unit {
  self.suspend()
  self.tape = Some({ tick: 0, record: true, timeline: {}, })
}

///|
/// Stage changes still count while advancing through a skipped scene.
pub fn Sound::timestamp(self : Sound, tick : Int32, record : Bool) -> Unit {
  guard self.tape is Some(tape) else { return }
  tape.tick = tick
  tape.record = record
}

///|
fn Sound::apply_actions(
  self : Sound,
  m : Mixer,
  actions : Array[Action],
) -> Unit {
  for action in actions {
    match action {
      Battle(active, paused, stage) => self.battle(active, paused, stage)
      Duck(to, duration) => self.duck(to, duration)
      Play(voice) =>
        if m.banks[voice.cue.bank].buffer is Some(buffer) {
          m.trigger(buffer, voice)
        }
    }
  }
}

///|
/// Stereo interleaved little-endian float32 for ffmpeg's f32le input.
fn pcm(left : FixedArray[Float], right : FixedArray[Float]) -> String {
  let bytes = @buffer.Buffer(capacity=left.length() * 8)
  for i in 0..<left.length() {
    bytes.write_float_le(left[i])
    bytes.write_float_le(right[i])
  }
  @base64.encode(bytes.to_bytes()[:])
}

///|
/// Suspend at each frame containing sounds. This preserves Web Audio's
/// interpolated gain at the moment a new crossfade or impact duck starts.
fn Tape::render(
  self : Tape,
  sound : Sound,
  m : Mixer,
  seconds : Int32,
  done : (String) -> Unit,
) -> Unit {
  let fail = fn() { done("") }
  sound.sync()
  for tick, actions in self.timeline {
    if tick == 0 {
      sound.apply_actions(m, actions)
    } else if tick > 0 && tick < seconds * 60 {
      m.ctx.suspend_at(
        tick.to_double() / 60.0,
        fn() {
          sound.apply_actions(m, actions)
          m.ctx.resume_render(fail)
        },
        fail,
      )
    }
  }
  m.ctx.render(
    fn(buffer) { done(pcm(buffer.samples(0), buffer.samples(1))) },
    fail,
  )
}

///|
/// Decode once, then replay the recorded events through the gameplay mixer.
/// The result is a Base64-encoded 48 kHz soundtrack, or "" if rendering fails.
pub fn Sound::export_mix(
  self : Sound,
  seconds : Int32,
  on_done : (String) -> Unit,
) -> Unit {
  guard self.tape is Some(tape) && seconds > 0 else { return on_done("") }
  let ctx = offline_context(seconds * 48000, 48000)
  if !ctx.valid() || !ctx.supports_suspension() {
    return on_done("")
  }
  let m = Mixer::new(ctx)
  let sound = Sound::new(true, self.music, self.effects, self.track)
  sound.mixer = Some(m)
  let needed = Array::make(tracks.length(), false)
  needed[sound.current()] = true
  if sound.track < 0 {
    for _, actions in tape.timeline {
      for action in actions {
        if action is Battle(true, _, stage) {
          needed[stage + 1] = true
        }
      }
    }
  }
  let mut finished = false
  let done = fn(result : String) {
    if !finished {
      finished = true
      on_done(result)
    }
  }
  let mut pending = 2 + needed.filter(x => x).length()
  let ready = fn() {
    pending -= 1
    if pending == 0 && !finished {
      tape.render(sound, m, seconds, done)
    }
  }
  for i, name in ["arcade", "strikes"] {
    ctx.load(name, fn(buffer) {
      if buffer is None {
        return done("")
      }
      m.banks[i].buffer = buffer
      ready()
    })
  }
  for i, load in needed {
    if load {
      ctx.load(tracks[i].0, fn(result) {
        guard result is Some(buffer) else { return done("") }
        m.cache.push((i, buffer))
        ready()
      })
    }
  }
}
