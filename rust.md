# Rust

## Toolchain

- Rust through rustup, with its directory first on the `PATH`: a Rust from another package manager ignores the pinned version. The exact version is pinned in `rust-toolchain.toml`. It moves in the template and reaches a project through the sync. Edition 2024.
- `rust-version` in `Cargo.toml` states the oldest Rust the project builds with. Raising it is a minor version at least.
- `Cargo.lock` is committed, for libraries too.
- `make setup` installs `cargo-deny`, `cargo-llvm-cov` and `cargo-machete`.
- `.cargo/config.toml` keeps cargo from locking a release that is less than seven days old.

## Lints

The template sets these in `Cargo.toml`, and `make lint` denies every warning, cargo's own included:

- `unsafe_code = "deny"`, plus `#![forbid(unsafe_code)]` at the top of every crate that has none.
- `clippy::all` and `clippy::pedantic`, also on public items.
- `unwrap_used`, `get_unwrap`, `unwrap_in_result`, `panic_in_result_fn`, `dbg_macro`, `todo`, `unimplemented`, `mem_forget`, `rc_mutex`.
- `allow_attributes` and `allow_attributes_without_reason`: a suppression is `#[expect(..., reason = "...")]`.
- `undocumented_unsafe_blocks`, `unreachable_pub`, `unused_qualifications`, `unused_lifetimes`, `trivial_numeric_casts`, `non_ascii_idents`.
- `print_stdout` and `print_stderr`: a program writes through a handle, see Errors. Tests and build scripts may print, an example writes through a handle too.

`clippy.toml` refuses a `reqwest` client with certificate or hostname checks switched off.

In a workspace the tables move to `[workspace.lints]` and every crate sets `[lints] workspace = true`. A crate that forgets fails `make lint`.

## Layout

| Size | Layout |
|---|---|
| Tool | `src/lib.rs` holds the logic, `src/main.rs` only parses arguments and calls it |
| Application | Modules by feature under `src/`, integration tests under `tests/` |
| Product | Workspace: `crates/<name>-core`, further crates per component, one binary crate. The version is set once in `[workspace.package]`, shared dependencies in `[workspace.dependencies]`. `scripts/new-project` creates it for a `product` |

A path dependency on a crate that is published also carries its `version`. A crate that is not published sets `publish = false`.

## Errors

- Libraries define their own error enum with `thiserror`. Binaries may use `anyhow` at the top level.
- `unwrap` and `expect` are for tests and for cases that are provably impossible, with the proof in the message. The linter allows `unwrap` in a test function only: a helper in `tests/` uses `expect`.
- No `panic!` on input from outside.
- A program writes to stdout through a locked handle and treats a broken pipe as the end of output. `println!` panics on it.

## Unsafe

Denied by default. A project that needs it (FFI, audio callbacks, SIMD) does this:

- Keeps it in one crate or one module, named for what it wraps, and marks that module `#[expect(unsafe_code, reason = "...")]`. Every other crate keeps `#![forbid(unsafe_code)]`.
- Wraps every unsafe block in a safe interface.
- Puts a `// SAFETY:` comment on every block stating why the invariants hold.
- Runs the tests of pure Rust unsafe code under Miri in CI, on nightly. Miri cannot call foreign functions: wrappers around foreign code are tested against the real library under AddressSanitizer: `RUSTFLAGS=-Zsanitizer=address cargo +nightly test --target <host>`. Neither toolchain is there by itself: the target starts with `rustup toolchain install nightly --profile minimal --component miri,rust-src`. Both go into `project.mk` as targets of their own that `test` depends on, as in `test: test-miri`, so CI runs them without a change to a workflow.

## Concurrency

- Threads and channels first. An async runtime only when the program is dominated by network I/O, and then `tokio`.
- No blocking calls inside async code. No lock held across an await.
- Shared state goes behind one owner. Prefer message passing over `Arc<Mutex<_>>`.
- A library does not choose a runtime for its caller.

## Dependencies

- `make audit` runs `cargo deny` with every feature on: advisories, the license list, wildcard versions and unknown sources. For a crate that states no license it reads the license file. When it cannot tell, read the license and record it: the project takes over `deny.toml` in `.github/unmanaged` and adds a `[[licenses.clarify]]` entry with the crate, its version, the expression and the hash of the file, so a changed text asks for a new look.
- Build scripts and proc macros run on the build machine. Look at them when adding a dependency.
- Optional features are additive. Turning one on never removes or changes anything.

## Preferred crates

Use these before looking further: `clap` (arguments), `serde` (serialization), `thiserror` and `anyhow` (errors), `tracing` (logging), `tokio` (async), `reqwest` with rustls (HTTP), `rusqlite` (local storage), `proptest` (property tests), `criterion` (benchmarks), `insta` (snapshots).

## Tests

- `make test` runs unit and integration tests under coverage, then the documentation tests.
- Code that cannot run without hardware or a screen is named in `UNCOVERED` in `project.mk`, a pattern over file names: `UNCOVERED := crates/example-audio/src/device\.rs$$`. See [testing.md](testing.md#coverage).
- Tests that compute a lot, such as signal processing, are optimized: `[profile.dev.package.<crate>]` with `opt-level = 3`, and `[profile.dev.package."*"]` with `opt-level = 2`.
- All integration tests live in one crate, `tests/cli/main.rs`, with a module per subject. Every further crate links the whole program again and warns about helpers it does not use.
- Fuzz targets live in a `fuzz/` crate outside the workspace and run with `cargo-fuzz` on nightly.
- A published library checks its interface for breaking changes with `cargo-semver-checks` before a release.

## Performance

- Release builds use the profile from the template.
- Measure with `criterion` before and after. Keep the benchmark in the repository.
- Do not clone to satisfy the borrow checker in a hot path. Fix the ownership.

## Release

Archives with every binary of the project for Linux (x86-64 and ARM64, statically linked), macOS (ARM64 and x86-64) and Windows (x86-64 and ARM64) on the GitHub release. A library without a binary ships no archive. A program that links a system library, such as audio, names its packages in `.github/packages`. Its Linux archives are then linked dynamically on the oldest supported runner, so they need glibc 2.39 or newer and that library on the machine of the user. A dependency with C++ code takes the same route: the static build has a C compiler and no C++ compiler, so the project puts `g++` in `.github/packages`, and its Linux archives then also need `libstdc++` on the machine of the user. Without it the check on Linux fails, because it also checks the program for the musl target. `make sbom` lists what the program is built from on the eight release targets: the same crates as `NOTICES`, without build dependencies and proc macros. The checks run on Linux, macOS and Windows before the build.

With `PUBLISH` set to `true`, every crate that is not marked `publish = false` goes to crates.io. The first version of each crate is published by hand. See [releases.md](releases.md#publishing-to-a-registry).
