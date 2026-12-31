// This module is installed by Playwright before the offline page's scripts.
// Its only interfaces to the game are animation frames and DOM events.

///|
extern "js" fn is_file() -> Bool = "() => location.protocol === 'file:'"

///|
extern "js" fn store(key : String, value : String) -> Unit =
  #| (key,value) => localStorage.setItem(key,value)

///|
extern "js" fn clock() -> Double = "() => performance.now()"

///|
extern "js" fn native_frames() -> ((Double) -> Unit) -> Int32 =
  #| () => window.requestAnimationFrame.bind(window)

///|
extern "js" fn hook(register : ((Double) -> Unit) -> Int32) -> Unit =
  #| register => window.requestAnimationFrame = register

///|
extern "js" fn mounted() -> Bool =
  #| () => document.querySelectorAll("#portraits .face").length === 8

///|
extern "js" fn publish(step : (Int32, Int32) -> FixedArray[Double]) -> Unit =
  #| step => window.codeClashFrameBatch = step

///|
extern "js" fn publish_live(
  run : (Int32, (FixedArray[Double]) -> Unit) -> Unit,
) -> Unit =
  #| run => window.codeClashLive = run

///|
extern "js" fn send_key(kind : String, code : String) -> Unit =
  #| (kind,code) => window.dispatchEvent(new KeyboardEvent(kind,{code,bubbles:true,cancelable:true}))

///|
#external
priv type Surface

///|
#external
priv type RGBA

///|
extern "js" fn scene() -> Surface =
  #| () => document.getElementById("scene")

///|
extern "js" fn Surface::width(self : Surface) -> Int32 = "s => s.width"

///|
extern "js" fn Surface::height(self : Surface) -> Int32 = "s => s.height"

///|
extern "js" fn Surface::read(self : Surface) -> RGBA =
  #| s => s.getContext("2d").getImageData(0,0,s.width,s.height).data

///|
extern "js" fn RGBA::at(self : RGBA, index : Int32) -> Int32 = "(p,i) => p[i]"
