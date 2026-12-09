# Vyron

**Vyron** is a next-generation native programming language combining Lua-like
simplicity with aggressive compiler optimization and low-level binary execution.

```text
fn main() -> i32 {
    let player = Player {
        name: "Vyron",
        health: 100
    }
    print("Hello from " + player.name)
    return 0
}

struct Player {
    name: string,
    health: i32
}
```

One `cc` compile, zero dependencies, two execution backends:

- **`vyron` VM** — the compiler embeds a stack-machine VM; `.vex` binaries are
  portable, load instantly and carry debug metadata.
- **`vyron --target native`** — the compiler emits self-contained C and invokes
  your system compiler to produce a real machine-code executable (`.vex` on
  Unix, `.vex`/`.exe` where the platform permits). No interpreter in the loop.

## Status

Vyron is young but real: everything listed as *Implemented* below ships with
tests, and every claim in this README is reproducible with
`sh tests/run_tests.sh` and `sh benchmarks/run_benchmarks.sh`.

| Area | Status |
| --- | --- |
| Lexer, parser, AST | Implemented |
| Static typing + type inference | Implemented (i32/i64/f64/bool/string, arrays, maps, structs, enums, fn types) |
| Bytecode compiler + embedded VM | Implemented |
| Constant folding + dead-code elimination | Implemented (always on) |
| `.vex` binary format with debug line info | Implemented |
| Native backend (C emission + system cc) | Implemented |
| Modules, imports, `pub` exports | Implemented |
| Closures (non-capturing lambdas, first-class fns) | Implemented |
| Method-call sugar on arrays/strings/maps | Implemented |
| std/vec, std/sort | Implemented |
| Capturing closures, generics, traits | Planned (see docs/ROADMAP.md) |
| SIMD, threads, async networking | Planned |
| `unsafe` / C FFI | Planned |
| Garbage collection (beyond arena reset) | Planned |

## Quickstart

```sh
git clone https://github.com/NoXDev-rblx/vyron
cd vyron
./build.sh          # produces ./vyron  (needs any C compiler + python3)
./vyron version
```

Try it:

```sh
./vyron run examples/hello.vyr
./vyron run examples/fib.vyr
./vyron build examples/fib.vyr --target native -o fib && ./fib
```

## The CLI

```text
vyron build main.vyr [--release|--debug|--optimize] [-o out] [--target native]
vyron run main.vyr            # compile + execute (VM)
vyron run main.vex            # execute a compiled binary directly
vyron compile main.vyr -o game.vex
vyron build game.vyr --target native -o game.vex   # machine-code build
vyron check main.vyr          # type-check only, no output file
vyron clean                   # remove .vex artifacts
vyron version
vyron help
```

## Language tour

```vyron
import vec

struct Player {
    name: string,
    health: i32,
    pos: vec.Vec2
}

enum State { Idle, Running = 5, Dead }

fn heal(p: Player, amount: i32) -> Player {
    p.health = min(100, p.health + amount)
    return p
}

fn main() -> i32 {
    let hero = Player { name: "Aria", health: 80, pos: vec.v2(0.0, 0.0) }
    hero = heal(hero, 30)

    // arrays and dictionaries
    let inventory: [string] = ["sword", "potion"]
    inventory.push("shield")
    let stats = ["str": 12, "dex": 17]
    stats["luck"] = 9

    // closures are first-class values
    let damage = fn(base: i32, mult: f64) -> i32 { return int(float(base) * mult) }

    // for-in over ranges, arrays and map keys
    for i in 0..3 {
        print(hero.name, "tick", i, "hp", hero.health)
    }
    for item in inventory { print("- " + item) }
    for key in stats.keys() { print(key + "=", str(stats[key])) }

    if hero.health <= 0 {
        print(hero.name, "is", State.Dead)
    } else {
        print(hero.name, "is", State.Running)
    }
    return 0
}
```

More in [examples/](examples/) and the full grammar in
[docs/LANGUAGE_SPEC.md](docs/LANGUAGE_SPEC.md).

## Performance

Everything below was produced by `sh benchmarks/run_benchmarks.sh` inside a
CI-class Linux container (2 vCPU). Your numbers will differ; what matters is
the VM-to-native ratio on identical source.

| Benchmark | VM | native | speedup |
| --- | ---: | ---: | ---: |
| fib(30) — recursion, calls | ~195 ms | ~6 ms | ~32x |
| 5M-iteration integer loop | ~640 ms | ~19 ms | ~34x |
| 1000 bodies x 1000 steps (structs) | ~230 ms | ~4 ms | ~57x |

The native path wins because the hot loop becomes straight machine code: no
dispatch loop, no tag checks for same-type arithmetic, and the host compiler
gets to optimize it (`-O2`, `-O3` with `--release`).

Honesty notes: the VM is an interpreter — the ratio above is interpreter vs
compiled code, which is the expected gap at this stage. Benchmark scripts and
sources are in [benchmarks/](benchmarks/); run them yourself and compare.

## Standard library

Ships as Vyron modules in [std/](std/) (imported with `import vec`, resolved
next to the source file, then `$VYRON_STD`, then the repo `std/`):

- `std/vec` — Vec2/Vec3 arithmetic, dot/cross/normalize for game math
- `std/sort` — quicksort with a comparator closure

Builtins (no import needed): `print str int float len push pop keys has remove
assert panic sqrt pow floor ceil abs min max rand srand now_ms read_file
write_file exists upper lower trim contains split replace substring index_of`.

## Testing

```sh
sh tests/run_tests.sh        # 14 programs x {vm, vex, native} + 9 diagnostics
```

Every example in the repo also runs in CI on Linux, macOS and Windows.

## Documentation

- [Language specification](docs/LANGUAGE_SPEC.md)
- [Binary format (.vex)](docs/BINARY_FORMAT.md)
- [Compiler architecture](docs/ARCHITECTURE.md)
- [Roadmap](docs/ROADMAP.md)

## License

Vyron is released under the **GNU General Public License v3.0** — see
[LICENSE](LICENSE).

This is a strict copyleft license. In plain terms:

- You are free to use, study, modify and redistribute Vyron.
- Any modified version you distribute — including works that link or embed the
  compiler — must be licensed under GPL-3.0 with complete corresponding source.
- There is no permissive escape hatch: proprietary derivatives are not allowed.
- Commercial use is fine, but only inside the same copyleft terms.

For the exact legal text, read [LICENSE](LICENSE).
