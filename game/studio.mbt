// Only the local recording template opts into manual frame control.

///|
extern "js" fn provide_profile(f : (Surface, Int32, Double) -> Unit) -> Unit = "f=>globalThis.drawCodeClashProfile=f"

///|
extern "js" fn provide_character(
  f : (Context, Int32, String, Int32, Double, Double, Double, Int32) -> Unit,
) -> Unit = "f=>globalThis.drawCodeClashFighter=f"

///|
fn install_poster() -> Unit {
  provide_profile(fn(img, id, t) { Study::new(img, id).render(t) })
  provide_character(fn(c, id, a, f, x, y, size, dir) {
    fighter(c, id, a, f, x, y, size~, dir~)
  })
}

///|
/// Local tools use a manually stepped clock. The release entry point never
/// references these bindings, so the compiler drops all capture code.
pub fn studio() -> Unit {
  let app = initialize()
  install_poster()
  install_artwork()
  install_replay(app)
  bind_gallery((key, n) => app.review(key, n))
}
