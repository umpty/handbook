# Rust

## Toolchain

- Stable Rust through rustup, pinned in `rust-toolchain.toml`. Edition 2024.
- `Cargo.lock` is committed, for libraries too.
- `make check` needs `cargo-deny` and `cargo-llvm-cov`.

## Lints

The template sets these in `Cargo.toml`, and CI denies every warning:

- `unsafe_code = "forbid"`
- `clippy::all` and `clippy::pedantic`
- `unwrap_used`, `dbg_macro`, `todo`, `unimplemented`

In a workspace they move to `[workspace.lints]` and every crate sets `lints.workspace = true`.

## Layout

| Size | Layout |
|---|---|
| Tool | `src/lib.rs` holds the logic, `src/main.rs` only parses arguments and calls it |
| Application | Modules by feature under `src/`, integration tests under `tests/` |
| Product | Workspace: `crates/<name>-core`, further crates per component, one binary crate. Shared dependencies in `[workspace.dependencies]` |

## Errors

- Libraries define their own error enum with `thiserror`. Binaries may use `anyhow` at the top level.
- `unwrap` and `expect` are for tests and for cases that are provably impossible, with the proof in the message.
- No `panic!` on input from outside.

## Unsafe

Forbidden by default. A project that needs it (FFI, audio callbacks, SIMD) does this:

- Lowers the lint to `deny` in exactly one crate or module, named for what it wraps.
- Wraps every unsafe block in a safe interface.
- Puts a `// SAFETY:` comment on every block stating why the invariants hold.
- Runs the tests of that module under Miri in CI.

## Concurrency

- Threads and channels first. An async runtime only when the program is dominated by network I/O, and then `tokio`.
- No blocking calls inside async code.
- Shared state goes behind one owner. Prefer message passing over `Arc<Mutex<_>>`.

## Preferred crates

Use these before looking further: `clap` (arguments), `serde` (serialization), `thiserror` and `anyhow` (errors), `tracing` (logging), `tokio` (async), `reqwest` with rustls (HTTP), `rusqlite` (local storage), `proptest` (property tests), `criterion` (benchmarks), `insta` (snapshots).

## Performance

- Release builds use the profile from the template.
- Measure with `criterion` before and after. Keep the benchmark in the repository.
- Do not clone to satisfy the borrow checker in a hot path. Fix the ownership.

## Release

Binaries for Linux, macOS and Windows on the GitHub release. With `PUBLISH` set, the crate goes to crates.io.
