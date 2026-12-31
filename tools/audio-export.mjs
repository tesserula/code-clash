// Re-play the captured game events in a Web Audio offline context. Suspending
// at each event keeps the real panner, mixer, ducking and music fades intact.
export async function replayAudio(seconds) {
  const c = new OfflineAudioContext(2, seconds * 48000, 48000)
  const sound = new game.sound.constructor()
  sound.attach(c)
  await sound.ready
  const ordered = new Map()
  for (const [tick, name, args] of window.audioEvents) {
    if (!ordered.has(tick)) ordered.set(tick, [])
    ordered.get(tick).push([name, args])
  }
  const schedule = async (list) => {
    for (const [fn, args] of list) sound[fn](...args)
    await sound.ready
    if (sound.failed) throw new Error('Failed to decode a game clip')
  }
  if (ordered.has(0)) await schedule(ordered.get(0))
  const moments = []
  for (const [tick, list] of ordered)
    if (tick > 0) {
      moments.push(
        c.suspend(tick / 60).then(async () => {
          await schedule(list)
          await c.resume()
        }),
      )
    }
  const [buffer] = await Promise.all([c.startRendering(), ...moments])
  const [l, r] = [buffer.getChannelData(0), buffer.getChannelData(1)]
  const data = new Float32Array(buffer.length * 2)
  for (let i = 0; i < buffer.length; i++) {
    data[i * 2] = l[i]
    data[i * 2 + 1] = r[i]
  }
  return new Promise((resolve, reject) => {
    const reader = new FileReader()
    reader.onerror = reject
    reader.onload = () => resolve(reader.result.split(',')[1])
    reader.readAsDataURL(new Blob([data]))
  })
}
