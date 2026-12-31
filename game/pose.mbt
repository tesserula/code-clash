// Shared joint positions are expressed in the fighter's local coordinates.

///|
priv struct Pose {
  wave : Double
  step : Double
  mut breath : Double
  mut x : Double
  mut y : Double
  mut tilt : Double
  mut reach : Double
  mut up : Double
  mut back : Double
  mut guarding : Bool
  mut air : Bool
  mut hurt : Bool
  mut hit : Bool
  mut wind : Bool
  mut victory : Bool
  mut dead : Bool
  blink : Bool
  mut skill : Bool
  mut flipped : Bool
}
