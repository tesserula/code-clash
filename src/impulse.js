// Hit stop belongs to the simulation. These are the much shorter directional
// impulses superimposed on the tracking camera and on the gamepad motors.
export function weight(e) {
  if (e.type === 'wall') return 0.47
  if (e.type === 'land') return e.slam ? 0.58 : 0
  if (e.type === 'parry') return 0.72
  if (e.type === 'block') return 0.28
  if (e.type === 'break') return 1.18
  if (e.final) return 1.72
  if (e.armor) return 0.43
  if (e.ex) return 1.36
  if (e.light) return e.kind === 'hook' ? 0.46 : 0.36
  if (e.kind === 'finish') return 1.03
  if (e.projectile && e.damage <= 8) return 0.53
  return e.skill ? 0.93 : 1
}

export function impulse(e, tick) {
  const force = weight(e)
  if (!force) return null
  const vertical = e.type === 'land',
    deflect = e.type === 'parry' ? -1 : 1
  return {
    tick,
    force,
    vertical,
    x: e.x,
    y: e.y,
    dir: e.dir * deflect,
    lift: Math.min(1, Math.max(0, (e.lift || 0) / 6)),
    life: e.final ? 29 : e.ex ? 23 : force < 0.5 ? 10 : 17,
    focus: !!e.final,
    flash: e.type === 'hit' && !e.armor,
    target: 1 - e.side,
    armor: e.armor,
  }
}

const relax = { dx: 0, dy: 0, zoom: 0, flash: 0, burst: 0, offset: 0, age: 99 }
export function response(p, tick, still) {
  if (!p) return relax
  const t = tick - p.tick
  if (t < 0 || t >= p.life) return relax
  const q = t / p.life
  const strength = p.force * (1 - q) ** 2
  const swing = t === 0 ? 0.52 : Math.sin(t * 1.47) * Math.exp(-t * 0.069)
  const up = p.lift * 0.63
  const flash = p.flash && (t <= 3 || t === 5) ? (t < 2 ? 0.84 : t === 2 ? 0.49 : 0.22) : 0
  if (still) return { ...relax, age: t, flash: flash * 0.42, target: p.target }
  const zoom = p.vertical ? 0 : 0.045 * p.force * (1 - q) ** 1.6 * (t === 0 ? 0.62 : 1)
  const v = p.vertical ? 6 : 1.9 + up * 2.25
  return {
    dx: p.vertical ? 0 : Math.round(p.dir * strength * (3.9 - up) * swing),
    dy: Math.round(strength * v * (p.vertical ? 1 : -1) * (Math.cos(t * 1.93) * 0.63 + 0.37 * swing)),
    zoom,
    flash,
    target: p.target,
    age: t,
    offset:
      p.vertical || p.armor ? 0 : Math.round(p.dir * strength * 2.4 * Math.sin(Math.min(t + 1, 5) * 0.62)),
    burst: p.focus ? Math.max(0, 1 - q * 1.35) : p.force > 1.29 ? 0.43 * (1 - q) ** 2 : 0,
  }
}
export function vibrate(pad, force, received = false) {
  const motor = pad?.vibrationActuator
  if (!motor?.playEffect || !force) return
  try {
    const strength = force * (received ? 1 : 0.58)
    const task = motor.playEffect('dual-rumble', {
      duration: Math.round(19 + force * 53),
      startDelay: 0,
      weakMagnitude: Math.min(0.92, 0.2 + 0.53 * strength),
      strongMagnitude: Math.min(0.92, strength ** 1.7 * 0.66),
    })
    task?.catch(() => {})
  } catch {
    // Browser and controller support vary. Feedback is always optional.
  }
}
