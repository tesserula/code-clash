///|
/// Run from the project root: moon run tools/bench --target js --release
/// The host compiles both engines in a separate build directory so that it
/// can run under moon without contending with its own build lock.
fn compile(target : String, suffix : String) -> String {
  let dir = ".cache/bench"
  ignore(
    exec("moon", [
      "build", "tools/bench/workload", "--release", "--target", target, "--target-dir",
      dir, "--quiet", "--deny-warn",
    ]),
  )
  "\{dir}/\{target}/release/build/tools/bench/workload/workload.\{suffix}"
}

///|
/// The seven columns are summed from the existing seeded engine tests.
/// The checksum also verifies the *order* of each round's results.
let expected : ReadOnlyArray[Int32] = [
  1528448, 102100, 176042, 174121, 872, 853, 3,
]

///|
fn measure(engine : Backend) -> Double raise {
  let t = millis()
  let checksum = engine.simulate()
  let dt = millis() - t
  assert_eq(checksum, -1128708099, msg="Ordered replay mismatch")
  for i, value in expected {
    assert_eq(
      engine.result(i),
      value,
      msg="Replay result mismatch in column \{i}",
    )
  }
  dt
}

///|
fn rounded(n : Double) -> Double {
  (n * 1000.0 + 0.5).floor() / 1000.0
}

///|
fn report(label : String, times : Array[Double]) -> Double {
  let raw = times.map(t => rounded(t).to_string()).join(", ")
  times.sort()
  let mid = times.length() / 2
  let median = (times[mid - 1] + times[mid]) / 2.0
  let micros = median * 1000.0 / expected[0].to_double()
  println("\{label} ms [\{raw}]")
  println("Median \{rounded(median)} ms, \{rounded(micros)} us/simulated frame")
  median
}

///|
async fn main {
  let js_path = compile("js", "js")
  let wasm_path = compile("wasm-gc", "wasm")
  let js = load_js(file_url(js_path)).wait()
  let wasm = load_wasm(read(wasm_path))
  let backends = [js, wasm]
  let times : Array[Array[Double]] = [[], []]
  let warmup = 3
  let pairs = 10
  println(
    "Node/V8 \{host()} · release · \{warmup} warm-ups, \{pairs} timed pairs",
  )
  // Alternate AB and BA, with equal first and second positions per backend.
  for i in 0..<(warmup + pairs) {
    for j in 0..<2 {
      let index = (i + j) % 2
      let elapsed = measure(backends[index])
      if i >= warmup {
        times[index].push(elapsed)
      }
    }
  }
  println(
    "Verified every sweep: 1,728 rounds · \{expected[0]} frames · \{expected[1]} events",
  )
  println(
    "Damage \{expected[2]}/\{expected[3]} · wins \{expected[4]}/\{expected[5]} · draws \{expected[6]}",
  )
  let a = report("JS", times[0])
  let b = report("Wasm GC", times[1])
  println(
    "Median JS/Wasm GC time ratio \{rounded(a / b)} · time saved \{rounded(100.0 * (1 - b / a))}%",
  )
}
