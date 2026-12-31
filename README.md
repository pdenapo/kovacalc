# kova_calc

A small terminal calculator written in [Kova](https://github.com/kovalang-org/kova).

It evaluates expressions with **exact decimal arithmetic** using [libmpdec](https://www.bytereef.org/mpdecimal/) (no floating-point), so results like `0.1 + 0.2` are exact. The interactive REPL is powered by [linenoise](https://github.com/antirez/linenoise) for line editing and history.

## Features

- Exact decimal calculations (libmpdec), not binary floating point.
- Recursive-descent expression parser with standard operator precedence.
- Variables with assignment syntax: `x := 2`, `x := x + 1` (assignment returns the new value).
- Built-in functions: `abs`, `sqrt`, `ln`, `log` (natural log), `log10`, `exp`, `sin`, `cos`, `tan`.
- Interactive REPL with line editing and persistent history (`.kova_calc_history`), pari/gp-style numbered results (`#1`, `#2`, ...) that can be reused (`#` = last result).
- One-shot evaluation from the command line with `-e`.
- Locale-aware number mode (decimal/thousands separators from libc locale), with an Argentine shortcut (`-a` / `\a`).
- Supported operators: `+`, `-`, `*`, `/`, `%` (remainder/mod), `^` (power), unary `+`/`-`, and parentheses.
- Clear error messages for invalid input and evaluation errors (e.g. division by zero).

## Requirements

- [Kova](https://github.com/kovalang-org/kova) `0.4.x`
- `libmpdec` installed on the system (library and headers; e.g. provides `mpdecimal.h` and `-lmpdec`)
- A C toolchain Kova can use for C interop (see Kova docs; on Linux, `clang`/`cc` as appropriate)

`linenoise` is vendored in `vendor/linenoise/` and compiled as part of the build on Linux and macOS.

## Build and run

From the repository root:

```sh
# Run the interactive calculator
kova run

# Or build a binary
kova build
./kova-out/dev/kova_calc
```

Other useful commands:

```sh
kova check   # type/check the project
kova test    # run tests
```

## Usage

### Command line

Evaluate an expression directly:

```sh
kova_calc -e "1+2"
# 3

kova_calc -a -e "0,1+0,2"
# 0,3

kova_calc -l es_AR.UTF-8 -e "1234567,89"
# 1.234.567,89

kova_calc -h
```

Options:

- `-e "<expr>"` — evaluate an expression and print the result
- `-l [locale]` — use numeric separators from a libc locale (e.g. `es_AR.UTF-8`); with no argument uses the system locale
- `-a` — Argentine mode shortcut (equivalent to `-l es_AR.UTF-8`)
- `-h`, `--help` — show help

### Interactive REPL

Start the calculator with `kova run`, then type expressions at the `?` prompt. Each result is numbered (`#1`, `#2`, ...) and can be reused in later expressions:

```text
kova_calc (decimal, libmpdec). Type 'help' for help, Ctrl-D to quit.
? 1+2
#1 = 3
? #1+3
#2 = 6
? #1*5
#3 = 15
? 0.1 + 0.2
#4 = 0.3
? x := 2
#5 = 2
? (x + #1) ^ 3
#6 = 125
? 6 % 5
#7 = 1
? quit
```

REPL commands:

- `help` — show help
- `\a` — toggle Argentine number mode on/off
- `\l <locale>` — set numeric locale (e.g. `es_AR.UTF-8`); `\l` uses the system locale; `\l off` restores default
- `quit` / `exit` — exit
- `Ctrl-D` — exit

## Expression grammar / precedence

From lowest to highest precedence:

1. `+`, `-` — addition/subtraction (left-associative)
2. `*`, `/`, `%` — multiplication/division/remainder (left-associative)
3. `^` — power (right-associative, so `2^3^2` is `2^(3^2)`)
4. unary `+`, `-`
5. number literals and parenthesized expressions `( ... )`

Numbers are parsed as decimals (e.g. `0.1`, `42`, `.5`-style forms are not required; use `0.5`).

## Project structure

```text
c.h                 C declarations used by Kova (mpdecimal/linenoise)
kova.toml           package + C link/source config
src/main.kova       REPL and command handling
src/line.*.kova     line input per platform: linenoise on Linux and macOS, plain lines on Windows
src/decimal.kova    libmpdec-backed decimal type and operations
src/parser.kova     recursive-descent parser and evaluation
vendor/linenoise/   vendored linenoise C library
```

## Notes

- Calculations use libmpdec with a default context precision of 50 significant digits and traps disabled (errors are reported instead).
- This project intentionally avoids floating-point arithmetic for expression evaluation.
- Locale mode affects number parsing and formatting (decimal/thousands separators come from libc `localeconv()`); the default mode uses `.` as decimal separator with no thousands grouping.

# LICENSE

(C) 2027 Pablo De Nápoli - GPL v3 
