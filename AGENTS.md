# AGENTS.md

Guidance for agents working on this repository.

## Project overview

`kova_calc` is a small terminal calculator written in [Kova](https://github.com/kovalang-org/kova). It evaluates arithmetic expressions using **exact decimal arithmetic** (no floating point) via `libmpdec`, and provides an interactive REPL via `linenoise`.

- Language/toolchain: Kova (`kova 0.4.x`)
- Package manifest: `kova.toml`
- Platform: Linux (links against system `libmpdec`)

## Repository layout

```text
.
├── AGENTS.md
├── README.md
├── c.h                         # C header imported by Kova as `import c` (mpdecimal + linenoise + helpers)
├── kova.toml                   # package manifest and C build/link config
├── src/
│   ├── main.kova               # REPL entry point (command loop)
│   ├── line.linux.macos.kova   # line input and history with linenoise
│   ├── line.windows.kova       # plain line input, no history file
│   ├── decimal.kova            # libmpdec wrapper (DecCtx, Decimal handle, arithmetic, math funcs)
│   ├── symbols.kova            # symbol table for variables
│   ├── parser.kova             # recursive-descent parser + CalcError + eval_expr
│   ├── calc.test.kova          # calculator/parser tests
│   └── main.test.kova          # basic test
└── vendor/
    └── linenoise/              # vendored linenoise (C source compiled via kova.toml)
```

## Build, run, test

Run from the repository root:

```sh
kova check          # type/check (also applies safe auto-edits in dev mode)
kova test           # compile and run tests
kova run            # run the interactive calculator
kova build          # build binary to kova-out/dev/kova_calc
```

Notes:
- `kova check/test/run/build` discover the package by walking up to `kova.toml`.
- Dev-mode check may auto-fill obvious `own`/type/`->`/`mut` marks; review such edits.
- Use `--release` to optimize and treat warnings as errors (no auto-edits).

## Kova/module conventions

- All `.kova` files directly under `src/` form **one module** (a single shared namespace). They can reference each other's top-level declarations without imports. There is no file-private scope inside `src/`.
- Put imports at the top of each file; imports apply only to that file.
- `String`, `List<T>`, `Map<K, V>`, `Set<T>` are built in (no import). Root `std` types like `std::Io`/`std::Error` require `import std`.
- Prefer Kova idioms: `try f()` to propagate `T!E` (only on calls, not bound names), `if x == null { ... }`/error checks for narrowing, `for` as the only loop form, explicit `own` for moves.
- Arithmetic on non-builtin types is not overloaded by name; this project uses explicit methods (`add/sub/mul/div/pow/neg`).

## C interop (important)

C interop is declared through `c.h` and configured in `kova.toml`:

- `c.h` includes `<mpdecimal.h>` and `"vendor/linenoise/linenoise.h"`. It also defines a small `static inline` helper `mpd_free_str(char*)` because `mpd_free` is a C global function pointer (C globals are not directly reachable from Kova).
- `kova.toml`:
  - `libs = ["mpdec", "m"]` (linked as `-lmpdec -lm`)
  - `sources = ["vendor/linenoise/linenoise.c"]` in `[c.linux]` and `[c.macos]` (compiled with the program there)
- Kova code accesses C symbols via `import c` and `c::name` (e.g. `c::mpd_qadd`, `c::linenoise`).
- A function/test whose body reaches a `c::...`/`ptr::call` needs a C call mark (`#c(never_blocks)`, `#c(blocks)`, or `#c(thread_bound)`). The decimal/linenoise wrappers use `#c(never_blocks)`.
- C strings: convert Kova `String` to `ptr::CString` for `const char*` params; read C `char*` results with `ptr::read_string` and free them with the appropriate C free function (`c::mpd_free_str` for mpdec strings, `c::linenoiseFree` for linenoise).

## Decimal model

- `DecCtx` (in `src/decimal.kova`) holds a `c::mpd_context_t` initialized with `mpd_defaultcontext`, precision set to 50 digits, and traps cleared (`status` is checked per operation).
- `Decimal` is a handle owning a `Ptr<c::mpd_t>` allocated by mpdec; it implements `std::Cleanup` and frees with `mpd_del`.
- Operations return `?Decimal` (`null` on allocation/operation error, e.g. division by zero or invalid mpdec status). The parser maps these to `CalcError.Eval`.
- **Do not use floats** for calculator values; keep all numeric evaluation in mpdec.

## Parser / symbols

`eval_expr` (in `src/parser.kova`) parses and evaluates a `String` expression into `Decimal!CalcError` using a recursive-descent parser, with a mutable `SymTable` (`src/symbols.kova`) for variables:

1. Top-level assignment: `name := expr` (stores a copy in the symbol table, returns the assigned value)
2. `parse_expr`  : `+` / `-` (lowest precedence, left-associative)
3. `parse_term`  : `*` / `/` (left-associative)
4. `parse_power` : `^` (right-associative, e.g. `2^3^2 == 2^(3^2)`)
5. `parse_unary` : unary `+` / `-`
6. `parse_primary`: number literal, variable, function call `name(expr)`, or parenthesized expression

Built-in functions are dispatched by name in `dec_apply_func` (`src/decimal.kova`): `abs`, `sqrt`, `ln`/`log`, `log10`, `exp`, `sin`, `cos`, `tan` (trig uses decimal Taylor series with range reduction).

`CalcError` implements `std::Error` and `std::Format` for user-facing messages.

## When changing behavior

- Keep evaluation exact-decimal (libmpdec) end-to-end.
- If you add operators/functions, update precedence in the parser, add formatting/help text in `src/main.kova`, and add/adjust tests.
- If you add C dependencies or symbols, update both `c.h` and the `[c]` section in `kova.toml`.
- Prefer small, verifiable changes; run `kova check` and `kova test` before finishing.
