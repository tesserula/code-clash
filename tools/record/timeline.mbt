///|
const FPS = 60

///|
const FRAMES = 2760

///|
priv struct Cue {
  frame : Int32
  action : String
  a : Int32
  b : Int32
  stage : Int32
}

///|
fn cue(
  frame : Int32,
  action : String,
  a~ : Int32 = 0,
  b~ : Int32 = 0,
  stage~ : Int32 = 0,
) -> Cue {
  { frame, action, a, b, stage, }
}

///|
/// Feed a segment from a recorded match. The final segment returns to the
/// opening match after four other arenas. Fast-forward the off-screen part
/// through the real simulation, keeping its sound effects out of the mix.
fn segment(
  cues : Array[Cue],
  stage : Int32,
  start : Int32,
  end : Int32,
  skip~ : Int32 = 0,
  opening~ : Bool = false,
) -> Unit {
  let track = tracks[stage]
  let cut = if opening { 480 } else { start }
  if skip > 0 {
    cues.push(cue(cut, "mute"))
  }
  cues.push(
    cue(
      cut,
      if opening {
        "intro"
      } else {
        "fight"
      },
      a=track.first,
      b=track.second,
      stage~,
    ),
  )
  if opening {
    cues.push(cue(cut, "advance", a=9))
    cues.push(cue(start - 1, "skip"))
    cues.push(cue(start, "skip"))
  }
  if skip > 0 {
    let mut pos = 0
    for (time, a, b) in track.pads {
      if time >= skip {
        break
      }
      if time > pos {
        cues.push(cue(cut, "advance", a=time - pos))
      }
      cues.push(cue(cut, "pad", a~, b~))
      pos = time
    }
    if skip > pos {
      cues.push(cue(cut, "advance", a=skip - pos))
    }
    cues.push(cue(cut, "unmute"))
  }
  for (time, a, b) in track.pads {
    if time < skip {
      continue
    }
    let at = start + time - skip
    if at >= end {
      break
    }
    cues.push(cue(at, "pad", a~, b~))
  }
  cues.push(cue(end, if skip > 0 { "ko" } else { "score" }))
}

///|
fn timeline() -> Array[Cue] {
  let cues = [
    cue(96, "guide"),
    cue(145, "pick", a=7),
    cue(145, "zoom"),
    cue(170, "skill"),
    cue(272, "pick", a=4),
    cue(299, "super"),
    cue(412, "zoom"),
    cue(412, "pick", a=23),
    cue(441, "pick", a=5),
    cue(480, "back"),
  ]
  segment(cues, 0, 570, 750, opening=true)
  segment(cues, 1, 750, 1050)
  segment(cues, 2, 1050, 1350)
  segment(cues, 3, 1350, 1608)
  segment(cues, 4, 1608, 1908)
  segment(cues, 0, 1908, 2652, skip=180)
  cues.push(cue(2652, "menu"))
  cues
}
