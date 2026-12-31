// Replay the opening Rust vs MoonBit duel using the actual keyboard handlers.
// The choreography mirrors the first fight in tools/record/inputs.mbt.

///|
fn input(frame : Int32) -> Unit {
  match frame {
    0 => {
      send_key("keydown", "KeyD")
      send_key("keydown", "ArrowLeft")
    }
    15 => {
      send_key("keyup", "KeyD")
      send_key("keyup", "ArrowLeft")
      send_key("keydown", "Digit3")
    }
    16 | 266 => send_key("keyup", "Digit3")
    62 | 333 => send_key("keydown", "KeyL")
    63 | 334 => send_key("keyup", "KeyL")
    104 => {
      send_key("keydown", "KeyD")
      send_key("keydown", "ArrowLeft")
    }
    119 => {
      send_key("keyup", "KeyD")
      send_key("keyup", "ArrowLeft")
      send_key("keydown", "ArrowDown")
    }
    141 => {
      send_key("keyup", "ArrowDown")
      send_key("keydown", "KeyJ")
    }
    152 => send_key("keydown", "Digit2")
    160 => {
      send_key("keyup", "KeyJ")
      send_key("keyup", "Digit2")
    }
    190 => send_key("keydown", "ArrowLeft")
    220 => {
      send_key("keyup", "ArrowLeft")
      send_key("keydown", "Digit1")
    }
    225 => send_key("keydown", "KeyS")
    241 => {
      send_key("keyup", "KeyS")
      send_key("keyup", "Digit1")
    }
    265 => send_key("keydown", "Digit3")
    374 | 554 => send_key("keydown", "KeyD")
    398 => {
      send_key("keyup", "KeyD")
      send_key("keydown", "KeyJ")
      send_key("keydown", "ArrowLeft")
    }
    424 => {
      send_key("keyup", "ArrowLeft")
      send_key("keydown", "Digit1")
    }
    430 => {
      send_key("keyup", "KeyJ")
      send_key("keyup", "Digit1")
    }
    436 => send_key("keydown", "KeyI")
    437 => send_key("keyup", "KeyI")
    599 => {
      send_key("keyup", "KeyD")
      send_key("keydown", "Digit4")
    }
    607 => {
      send_key("keyup", "Digit4")
      send_key("keydown", "KeyS")
    }
    649 => send_key("keyup", "KeyS")
    _ => ()
  }
}

// A small regular pixel grid makes it possible to compare the two renderers
// without calling getImageData on the canvas during the timed replay.

///|
fn sample_scene() -> FixedArray[Double] {
  let sheet = scene()
  let w = sheet.width()
  let h = sheet.height()
  let rgba = sheet.read()
  FixedArray::makei(80 * 45 * 3, fn(i) {
    let pixel = i / 3
    let x = (pixel % 80 * 2 + 1) * w / 160
    let y = (pixel / 80 * 2 + 1) * h / 90
    rgba.at((y * w + x) * 4 + i % 3).to_double()
  })
}

///|
fn main {
  if !is_file() {
    return
  }
  store("clash:audio", "false")
  let native = native_frames()
  let mut next : ((Double) -> Unit)? = None
  let mut requested = false
  let mut ticket = 0
  let mut ready = 0.0
  let mut first = 0.0
  let mut initial_draw = 0.0
  // Resolve the callback and re-arm the slot outside the measurement.
  fn measure(timestamp : Double) -> Double {
    let callback = next.unwrap()
    next = None
    let begin = clock()
    callback(timestamp)
    clock() - begin
  }
  fn batch(start : Int32, count : Int32) -> FixedArray[Double] {
    match start {
      -1 => [ready, first, initial_draw]
      -2 => {
        // Reset the application's wall-clock baseline after starting a fight.
        // Every measured callback then receives exactly one simulation tick.
        ignore(measure(0.0))
        []
      }
      -3 => sample_scene()
      _ =>
        FixedArray::makei(count, fn(offset) {
          let frame = start + offset
          input(frame)
          // Round just above a tick boundary to avoid losing a tick to subtraction.
          measure((frame + 1).to_double() * (1000.0 / 60.0 + 0.000001))
        })
    }
  }
  hook(fn(callback) {
    if !requested && !mounted() {
      return native(callback)
    }
    next = Some(callback)
    if !requested {
      requested = true
      ready = clock()
      ignore(
        native(fn(_) {
          // Only the first screen waits for a real browser animation frame.
          // A zero timestamp keeps decorative animation deterministic thereafter.
          initial_draw = measure(0.0)
          first = clock()
          publish(batch)
          // Optional third pass. Schedule one replay step per actual RAF.
          // Keep the simulation clock fixed even if the browser misses a frame.
          publish_live(fn(count, done) {
            let gaps = FixedArray::make(count, 0.0)
            let mut previous = 0.0
            let mut index = 0
            fn advance(t : Double) -> Unit {
              if index > 0 {
                gaps[index - 1] = t - previous
              }
              if index == count {
                done(gaps)
                return
              }
              previous = t
              ignore(batch(index, 1))
              index += 1
              ignore(native(advance))
            }
            ignore(native(advance))
          })
        }),
      )
    }
    ticket += 1
    ticket
  })
}
