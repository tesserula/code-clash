///|
/// Expose the same sprite, portrait and logo renderers as the game, only on
/// the local studio page. A detached canvas leaves the replay view intact.
extern "js" fn bind_artwork(
  atlas : (String, Int32, Int32, Double) -> Surface,
  proof : (FixedArray[Int32]) -> Surface,
) -> Unit =
  #| (atlas, proof) => { window.clashArtwork = { atlas, proof } }

///|
fn install_artwork() -> Unit {
  bind_artwork(sprite_sheet, character_proof)
}

///|
fn enlarged(img : Surface, scale : Double) -> Surface {
  if scale == 1 {
    return img
  }
  let w = px(img.width().to_double() * scale).to_int().max(1)
  let h = px(img.height().to_double() * scale).to_int().max(1)
  let result = surface(w, h)
  result.ctx().blit(img, 0, 0, w.to_double(), h.to_double())
  result
}

///|
fn sprite_sheet(
  action : String,
  frame : Int32,
  dir : Int32,
  scale : Double,
) -> Surface {
  let cols = 6
  let rows = (@engine.roster.length() + cols - 1) / cols
  let (cw, ch) = if action == "portrait" { (98, 80) } else { (164, 125) }
  let img = surface(cw * cols, ch * rows)
  let c = img.ctx()
  let w = cw.to_double()
  let h = ch.to_double()
  for i, fighter_info in @engine.roster {
    c.save()
    c.translate((i % cols).to_double() * w, (i / cols).to_double() * h)
    box(c, 0, 0, w, h, "#031917")
    box(c, 1, 1, w - 2, h - 2, "#15504b")
    if action == "portrait" {
      c.draw(portrait(i, dir, false), 9, 3)
    } else {
      box(c, 4, h - 19, w - 8, 1, "#549879")
      fighter(c, i, action, frame, w / 2, h - 19, dir~)
    }
    box(c, 1, h - 16, w - 2, 15, "#072725")
    letters(
      c,
      fighter_info.name,
      w / 2,
      h - 12,
      1,
      fighter_info.color,
      align="center",
    )
    c.restore()
  }
  enlarged(img, scale)
}

///|
/// Extra rows allow an arbitrary roster selection without clipping the feet.
fn character_proof(ids : FixedArray[Int32]) -> Surface {
  let h = 380 + ((ids.length() + 1) / 2 - 3).max(0) * 106
  let img = surface(448, h)
  let c = img.ctx()
  box(c, 0, 0, 448, h.to_double(), "#06332d")
  c.draw(make_logo(), 70, 4)
  c.draw(make_vs(), 330, 1)
  if ids.is_empty() {
    let rust = @engine.roster.search_by(f => f.id == "rust").unwrap()
    let moonbit = @engine.roster.search_by(f => f.id == "moonbit").unwrap()
    for i, action in ["idle", "punch", "hurt"] {
      let y = (154 + i * 104).to_double()
      fighter(c, rust, action, 0, 109, y)
      fighter(c, moonbit, action, 0, 334, y, dir=-1)
    }
  } else {
    for i, id in ids {
      let x = (105 + i % 2 * 224).to_double()
      let y = (i / 2 * 106 + 159).to_double()
      fighter(c, id, "idle", 0, x, y)
      letters(c, @engine.roster[id].id, x - 71, y - 90, 1, "#cfff26")
    }
  }
  enlarged(img, 3)
}
