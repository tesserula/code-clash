///|
#derive(ToJson)
priv struct Trial {
  backend : String
  run : Int32
  ready_ms : Double
  first_ms : Double
  draw_ms : Double
  frames_ms : Array[Double]
}

///|
fn fixed(value : Double) -> String {
  let sign = if value < 0 { "-" } else { "" }
  let n = (value.abs() * 1000 + 0.5).floor().to_int()
  let fraction = (n % 1000).to_string().pad_start(3, '0')
  "\{sign}\{n/1000}.\{fraction}"
}

// Median of a sorted sample, averaging both middle points for even N.

///|
fn median(sorted : Array[Double]) -> Double {
  let n = sorted.length()
  (sorted[(n - 1) / 2] + sorted[n / 2]) / 2
}

///|
fn p95(sorted : Array[Double]) -> Double {
  sorted[(sorted.length() * 95 + 99) / 100 - 1]
}

///|
fn average(data : Array[Double]) -> Double {
  data.fold(init=0.0, (a, b) => a + b) / data.length().to_double()
}

///|
fn print_summary(label : String, trials : Array[Trial]) -> Unit {
  let first = trials.map(t => t.first_ms)
  let ready = trials.map(t => t.ready_ms)
  let drawing = trials.map(t => t.draw_ms)
  first.sort()
  ready.sort()
  drawing.sort()
  let frames : Array[Double] = []
  for t in trials {
    frames.append(t.frames_ms)
  }
  frames.sort()
  let slow = frames.filter(x => x > 1000.0 / 60.0).length()
  let count = frames.length()
  let pct = fixed(100.0 * slow.to_double() / count.to_double())
  println(
    "\{label}   \{fixed(median(ready))}  \{fixed(median(first))}  \{fixed(median(drawing))}  \{fixed(median(frames))}  \{fixed(p95(frames))}  \{fixed(average(frames))}  \{slow}/\{count} (\{pct}%)",
  )
}

///|
fn report(all : Array[Trial], smoke : Bool) -> Unit {
  println(
    "All times in ms. Startup columns report medians. Frame percentiles pool measured callbacks only.",
  )
  println(
    "Backend/round   RAF-ready  First screen  First draw  Frame p50  p95  mean  >16.67ms",
  )
  for result in all {
    print_summary("\{result.backend} #\{result.run}", [result])
  }
  if smoke {
    return
  }
  let js = all.filter(t => t.backend == "JS")
  let wasm = all.filter(t => t.backend == "Wasm-GC")
  print_summary("JS pooled", js)
  print_summary("Wasm-GC pooled", wasm)
  let paired : Array[Double] = []
  for i, before in js {
    let a = average(before.frames_ms)
    let b = average(wasm[i].frames_ms)
    paired.push(100.0 * (b - a) / a)
  }
  paired.sort()
  println(
    "Median paired change in mean callback time (Wasm-GC versus JS)  \{fixed(median(paired))}%",
  )
  println(
    "Callback times include simulation and Canvas commands. GPU presentation and display refresh are outside the timer.",
  )
}

///|
test "frame summary keeps an even median and uses nearest rank for p95" {
  let values = Array::makei(20, i => (i + 1).to_double())
  assert_eq(median(values), 10.5)
  assert_eq(median([1.0, 5.0, 7.0]), 5.0)
  assert_eq(p95(values), 19.0)
  assert_eq(average(values), 10.5)
  assert_eq(fixed(-3.1296), "-3.130")
}
