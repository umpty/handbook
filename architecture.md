# Architecture

The shape for a specific kind of software is in the [blueprints](blueprints/README.md). These rules hold for all of them.

## Rules for every size

- **Core and edges.** Logic that decides things is separate from code that talks to the outside: files, network, clock, screen, audio device. The core takes values and returns values. The edges are thin.
- **Dependencies point inward.** The core does not know about the command line, the user interface or the database. They know about the core.
- **Group by feature.** A directory holds what changes together, not everything of one technical kind.
- **Small public surface.** Everything is private until something outside needs it. A public item is a promise.
- **One owner for each piece of state.** No global mutable state. State is passed in.
- **Explicit configuration.** One typed configuration structure, loaded and validated once at startup, with safe defaults.
- **Errors are part of the interface.** Each boundary defines which errors it returns. Errors are never swallowed and never used for normal control flow.
- **One concurrency model.** Chosen once, written down, used everywhere.
- **Time and randomness are inputs.** They are passed in so behaviour can be tested.

## Tool

`docs/brief.md` and a README are enough. The layout is the template layout. Split into modules when a file passes about 500 lines or holds two unrelated ideas.

## Application

`docs/architecture.md` exists before the first feature and stays current. It is short and contains:

1. **Context.** What the program talks to: users, files, services, devices.
2. **Components.** The main parts, what each is responsible for, and which may depend on which.
3. **Data.** What is stored, where, in which format, and how the format is versioned.
4. **Flows.** The two or three paths that matter most, step by step.
5. **Threats.** See [security.md](security.md#threat-model).
6. **Constraints.** Platforms, performance budgets, limits.

## Product

Everything above, plus:

- **A workspace.** The repository is split into components with one direction of dependency. In Rust this is a Cargo workspace under `crates/`. Typical cut: a core with no I/O, an engine, a storage layer, the user interface, and a thin binary that wires them together.
- **`docs/roadmap.md`.** Milestones in order. Each milestone is a usable program, states what it adds, and states what it leaves out.
- **`docs/decisions/`.** One file per decision that is expensive to reverse, named `0001-short-title.md`: context, decision, consequences. Decisions are added, not edited. A reversal is a new file, and only the status line of the old one changes, to name it.
- **Budgets.** Startup time, frame time, audio latency, memory and binary size have numbers in `docs/architecture.md` and benchmarks that hold them. See [testing.md](testing.md#benchmarks).
- **Versioned formats.** Every file the product writes carries a format version. Old versions keep loading. A migration has tests with real old files.
- **Crash safety.** User data is written atomically: write to a temporary file, sync, rename. A crash never corrupts a saved project.
- **Undo is designed in.** Every user action that changes a document is a command that can be reversed. This is decided at the start, not added later.
- **Extension boundaries.** Plugins and scripts run behind a defined, versioned interface and never get more access than that interface gives.
- **Platform matrix.** Supported operating systems are listed, and CI runs on each of them.

### Real time code

Audio threads are hard real time. A missed deadline is a defect.

- No allocation or deallocation, no locks that can block, no file or network access, no logging that can block, no waiting on another thread.
- Communication with other threads goes through atomics or bounded, preallocated single producer single consumer queues.
- Buffers are sized up front. The worst case is bounded and measured.
- These paths are isolated in their own module so the rules can be reviewed in one place.

Render and simulation loops are soft real time. They hold a frame budget: no blocking calls, no file or network access, and no allocation in the steady state.
