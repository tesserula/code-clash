// Only the Gamepad API is simulated. Polling, button edges and actions still
// run through the production game loop.

///|
#external
priv type Gamepad

///|
#external
priv type Button

///|
extern "js" fn button() -> Button =
  #| () => ({pressed:false})

///|
extern "js" fn Button::set_pressed(self : Button, value : Bool) -> Unit =
  #| (button,value) => button.pressed=value

///|
extern "js" fn gamepad(buttons : FixedArray[Button]) -> Gamepad =
  #| buttons => ({buttons,axes:[0,0]})

///|
extern "js" fn install_pad(poll : () -> FixedArray[Gamepad]) -> Unit =
  #| poll => Object.defineProperty(navigator,"getGamepads",{configurable:true,value:poll})

///|
extern "js" fn install_input(set : (Int32) -> Unit) -> Unit =
  #| set => globalThis.holdPadButton=set

///|
fn virtual_pad() -> Unit {
  let buttons = FixedArray::makei(16, _ => button())
  let devices : FixedArray[Gamepad] = [gamepad(buttons)]
  install_pad(() => devices)
  install_input(fn(index) {
    for i, b in buttons {
      b.set_pressed(i == index)
    }
  })
}
