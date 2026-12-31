///|
let shots : ReadOnlyArray[(Int32, String)] = [
  (18, "title"),
  (121, "fighters"),
  (196, "skill"),
  (604, "duel"),
]

///|
fn env(key : String, fallback : String) -> String {
  match @env.get_env_var(key) {
    Some(value) if value != "" => value
    _ => fallback
  }
}

///|
async fn stills(page : @driver.Page, out : String) -> Unit {
  for (frame, name) in shots {
    ignore(advance(page, frame + 1).wait())
    page.screenshot("\{out}/\{name}.png")
  }
  println("Rendered four screenshots to " + out)
}

///|
async fn video(
  page : @driver.Page,
  out : String,
  tmp : String,
  encoder : Encoder,
) -> Unit {
  defer encoder.close()
  for frame in 0..<FRAMES {
    let scores = advance(page, frame + 1).wait()
    let png = screenshot(page).wait()
    encoder.send(png).wait()
    for (n, name) in shots {
      if n == frame {
        write("\{out}/\{name}.png", png)
      }
    }
    if frame >= 598 && frame <= 610 {
      write("\{tmp}/strike\{frame}.png", png)
    }
    if frame % 300 == 0 {
      println("Rendered \{frame/FPS} s")
    }
    if frame == FRAMES - 1 {
      println(scores)
    }
  }
}

///|
fn start_encoder(tmp : String) -> Encoder {
  let encoder = spawn(
    "ffmpeg",
    [
      "-hide_banner",
      "-loglevel",
      "error",
      "-y",
      "-f",
      "image2pipe",
      "-vcodec",
      "png",
      "-framerate",
      FPS.to_string(),
      "-i",
      "-",
      "-c:v",
      "libx264",
      "-pix_fmt",
      "yuv420p",
      "-crf",
      "17",
      "-preset",
      "fast",
      "-tune",
      "animation",
      "-an",
      tmp + "/demo.mp4",
    ],
    pipe_options(),
  )
  encoder.on_error(msg => println("FFmpeg input failed · " + msg))
  encoder
}

///|
/// Write the final mux beside its destination so the last rename is atomic,
/// including when RECORD_TMP is on a different filesystem.
fn mux(out : String, tmp : String) -> Unit {
  let fade = (FRAMES / FPS).to_double() - 1.1
  let dest = out + "/Code-Clash.mp4"
  let pending = out + "/.Code-Clash-pending.mp4"
  exec("ffmpeg", [
    "-v",
    "error",
    "-y",
    "-i",
    tmp + "/demo.mp4",
    "-f",
    "f32le",
    "-ar",
    "48000",
    "-ac",
    "2",
    "-i",
    tmp + "/mix.f32",
    "-c:v",
    "copy",
    "-af",
    "afade=t=out:st=\{fade}:d=1.1,volume=3dB,alimiter=limit=0.95:level=0:latency=1",
    "-c:a",
    "aac",
    "-b:a",
    "192k",
    "-movflags",
    "+faststart",
    pending,
  ])
  rename(pending, dest)
  println("Wrote " + dest)
}

///|
async fn main {
  let lang = if env("GAME_LANG", "zh") == "en" { "en" } else { "zh" }
  let out = env("OUT", if lang == "zh" { "preview" } else { "preview/en" })
  let tmp = env("RECORD_TMP", ".cache")
  let args = @env.args()
  let shots_only = args.contains("stills") || args.contains("--stills")
  let sound_only = env("AUDIO_ONLY", "") != ""
  let studio = "_build/studio.html"
  assert_true(
    @driver.exists(studio),
    msg="Build the studio page first with npm run studio",
  )
  mkdir(out, recursive())
  mkdir(tmp, recursive())
  let browser = @driver.launch()
  defer @async.protect_from_cancel(() => browser.close())
  let page = browser.new_page(locale=lang, width=1280, height=720, offline=true)
  let errors : Array[String] = []
  page.on_error(error => errors.push(error))
  page.go(file_url(studio).href() + "?lang=" + lang)
  page.ready_fonts()
  freeze_transitions(page).wait()
  assert_true(errors.is_empty(), msg=errors.join("\n"))
  if args.contains("highlights") {
    highlights(page, out, tmp)
    assert_true(errors.is_empty(), msg=errors.join("\n"))
    return
  }
  for cue in timeline() {
    send_cue(page, cue.frame, cue.action, cue.a, cue.b, cue.stage).wait()
  }
  if shots_only {
    stills(page, out)
  } else {
    if sound_only {
      println(advance(page, FRAMES).wait())
    } else {
      let encoder = start_encoder(tmp)
      let status = encoder.exited()
      video(page, out, tmp, encoder)
      assert_eq(status.wait(), 0, msg="FFmpeg failed to encode the video")
    }
    let audio = decode_base64(soundtrack(page).wait())
    assert_eq(
      audio.length(),
      FRAMES / FPS * 48000 * 2 * 4,
      msg="Studio audio export was incomplete",
    )
    write(tmp + "/mix.f32", audio)
    if !sound_only {
      mux(out, tmp)
    }
  }
  assert_true(errors.is_empty(), msg=errors.join("\n"))
}
