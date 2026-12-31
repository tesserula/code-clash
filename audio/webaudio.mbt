// Host bindings only. The mixer, cue sheets, scheduling and lifecycle are
// implemented in MoonBit. Both the site and the offline game provide asset
// URLs via the same HTML metadata.

///|
#external
priv type AudioContext

///|
#external
priv type AudioNode

///|
#external
priv type AudioBuffer

///|
#external
priv type ArrayBuffer

///|
#external
pub type MediaStream

///|
extern "js" fn asset(name : String) -> String =
  #| name => document.getElementById('audio-'+name).getAttribute('content')

///|
extern "js" fn hidden() -> Bool = "() => document.hidden"

///|
extern "js" fn wall_clock() -> Double = "() => performance.now()"

///|
/// Fetch accepts both relative HTTP paths and inline data URLs.
extern "js" fn request_bytes(
  uri : String,
  ok : (ArrayBuffer) -> Unit,
  error : () -> Unit,
) -> Unit =
  #| (url, ok, fail) => fetch(url).then(r => r.ok ? r.arrayBuffer() : Promise.reject(r.status)).then(ok, fail)

///|
extern "js" fn open_context() -> AudioContext =
  #| () => { try { return new (window.AudioContext || window.webkitAudioContext)({latencyHint:'interactive'}) } catch { return null } }

///|
extern "js" fn AudioContext::valid(self : AudioContext) -> Bool = "c => !!c"

///|
extern "js" fn AudioContext::state(self : AudioContext) -> String = "c => c.state"

///|
extern "js" fn AudioContext::wake(self : AudioContext) -> Unit =
  #| c => c.resume().catch(() => {})

///|
extern "js" fn AudioContext::suspend(self : AudioContext) -> Unit =
  #| c => c.suspend().catch(() => {})

///|
extern "js" fn AudioContext::time(self : AudioContext) -> Double = "c => c.currentTime"

///|
extern "js" fn AudioContext::decode(
  self : AudioContext,
  data : ArrayBuffer,
  done : (AudioBuffer) -> Unit,
  error : () -> Unit,
) -> Unit =
  #| (c, data, done, fail) => c.decodeAudioData(data).then(done, fail)

///|
extern "js" fn AudioContext::destination(self : AudioContext) -> AudioNode =
  #| c => c.destination

///|
extern "js" fn AudioContext::compressor(self : AudioContext) -> AudioNode =
  #| c => c.createDynamicsCompressor()

///|
extern "js" fn AudioContext::gain(self : AudioContext) -> AudioNode =
  #| c => c.createGain()

///|
extern "js" fn AudioContext::source(self : AudioContext) -> AudioNode =
  #| c => c.createBufferSource()

///|
extern "js" fn AudioContext::has_panner(self : AudioContext) -> Bool =
  #| c => !!c.createStereoPanner

///|
extern "js" fn AudioContext::panner(self : AudioContext) -> AudioNode =
  #| c => c.createStereoPanner()

///|
extern "js" fn AudioContext::has_capture(self : AudioContext) -> Bool =
  #| c => !!c.createMediaStreamDestination

///|
extern "js" fn AudioContext::capture(self : AudioContext) -> AudioNode =
  #| c => c.createMediaStreamDestination()

///|
extern "js" fn AudioNode::stream(self : AudioNode) -> MediaStream =
  #| node => node.stream

///|
extern "js" fn AudioNode::connect(self : AudioNode, output : AudioNode) -> Unit =
  #| (node, output) => node.connect(output)

///|
extern "js" fn AudioNode::disconnect(self : AudioNode) -> Unit =
  #| node => node.disconnect()

///|
extern "js" fn AudioNode::set(
  self : AudioNode,
  parameter : String,
  value : Double,
) -> Unit =
  #| (node, key, value) => { node[key].value = value }

///|
extern "js" fn AudioNode::level(self : AudioNode) -> Double =
  #| node => node.gain.value

///|
extern "js" fn AudioNode::cancel(self : AudioNode, now : Double) -> Unit =
  #| (node, now) => node.gain.cancelScheduledValues(now)

///|
extern "js" fn AudioNode::gain_at(
  self : AudioNode,
  value : Double,
  time : Double,
) -> Unit =
  #| (node, value, time) => node.gain.setValueAtTime(value, time)

///|
extern "js" fn AudioNode::ramp(
  self : AudioNode,
  value : Double,
  time : Double,
) -> Unit =
  #| (node, value, time) => node.gain.linearRampToValueAtTime(value, time)

///|
extern "js" fn AudioNode::target(
  self : AudioNode,
  value : Double,
  time : Double,
  duration : Double,
) -> Unit =
  #| (node, value, time, duration) => node.gain.setTargetAtTime(value, time, duration)

///|
extern "js" fn AudioNode::buffer(self : AudioNode, data : AudioBuffer) -> Unit =
  #| (node, data) => { node.buffer = data }

///|
extern "js" fn AudioNode::looping(self : AudioNode, enabled : Bool) -> Unit =
  #| (node, enabled) => { node.loop = enabled }

///|
extern "js" fn AudioNode::on_ended(self : AudioNode, done : () -> Unit) -> Unit =
  #| (node, done) => { node.onended = done }

///|
extern "js" fn AudioNode::start(self : AudioNode, now : Double) -> Unit =
  #| (node, now) => node.start(now)

///|
extern "js" fn AudioNode::sample(
  self : AudioNode,
  now : Double,
  offset : Double,
  length : Double,
) -> Unit =
  #| (node, now, offset, duration) => node.start(now, offset, duration)

///|
extern "js" fn AudioNode::stop(self : AudioNode, when_ : Double) -> Unit =
  #| (node, when) => node.stop(when)

///|
extern "js" fn offline_context(frames : Int32, rate : Int32) -> AudioContext =
  #| (frames,rate) => { try { return new OfflineAudioContext(2,frames,rate) } catch { return null } }

///|
extern "js" fn AudioContext::suspend_at(
  self : AudioContext,
  time : Double,
  ready : () -> Unit,
  failed : () -> Unit,
) -> Unit =
  #| (ctx, time, ready, failed) => ctx.suspend(time).then(ready).catch(failed)

///|
extern "js" fn AudioContext::resume_render(
  self : AudioContext,
  failed : () -> Unit,
) -> Unit =
  #| (ctx, failed) => ctx.resume().catch(failed)

///|
extern "js" fn AudioContext::render(
  self : AudioContext,
  done : (AudioBuffer) -> Unit,
  failed : () -> Unit,
) -> Unit =
  #| (ctx, done, failed) => ctx.startRendering().then(done).catch(failed)

///|
extern "js" fn AudioBuffer::samples(
  self : AudioBuffer,
  index : Int32,
) -> FixedArray[Float] =
  #| (buf, index) => buf.getChannelData(index)

///|
extern "js" fn AudioContext::supports_suspension(self : AudioContext) -> Bool =
  #| ctx => typeof ctx.suspend === 'function' && typeof ctx.resume === 'function'
