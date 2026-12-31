// Short, silent matches for the two READMEs. Reuse the recorded inputs and
// capture the game's pixel buffer before the browser scales it to the window.

///|
#module("node:fs")
extern "js" fn scratch_dir(prefix : String) -> String = "mkdtempSync"

///|
#module("node:fs")
extern "js" fn remove_frames(dir : String, options : DirectoryOptions) -> Unit = "rmSync"

///|
async fn highlights(page : @driver.Page, out : String, tmp : String) -> Unit {
  let frames = scratch_dir(tmp + "/highlights-")
  defer remove_frames(frames, recursive())
  let stride = 3
  let args = ["-loop", "0", "-d", (1000 * stride / FPS).to_string()]
  let mut start = 0
  // Go vs Python, JavaScript vs TypeScript, Rust vs MoonBit.
  for (index, stage, duration) in [(3, 1, 93), (1, 4, 87), (0, 0, 123)] {
    let track = tracks[index]
    send_cue(page, start, "fight", track.first, track.second, stage).wait()
    for (t, a, b) in track.pads {
      if t >= duration {
        break
      }
      send_cue(page, start + t, "pad", a, b, 0).wait()
    }
    let clip = "\{frames}/\{start}-"
    let count = duration / stride
    for i in 1..<=count {
      let t = i * stride
      let frame = start + t
      ignore(advance(page, frame).wait())
      write("\{clip}\{i}.png", decode_base64(page.canvas_png("#scene")))
    }
    // Share a palette within each arena to avoid flicker. Drop only the
    // unused floor below the fighters and double pixels without smoothing.
    exec("ffmpeg", [
      "-v",
      "error",
      "-start_number",
      "1",
      "-i",
      clip + "%d.png",
      "-filter_complex",
      "crop=iw:ih-40:0:0,split[a][b];" +
      "[b]palettegen=reserve_transparent=0[p];" +
      "[a][p]paletteuse=dither=none,format=rgb24,scale=iw*2:ih*2:flags=neighbor",
      "-pix_fmt",
      "rgb24",
      clip + "pixel%d.png",
    ])
    for i in 1..<=count {
      args.push("\{clip}pixel\{i}.png")
    }
    start += duration
  }
  let path = out + "/highlights.webp"
  args.append(["-o", path])
  exec("img2webp", FixedArray::from_array(args))
  println("Rendered " + path)
}
