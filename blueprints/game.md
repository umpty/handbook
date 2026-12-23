# Game

## Stack

Decide the target platforms first. They decide the engine.

- Rust on an engine crate, or directly on a graphics layer for small games: desktop and web. Rust engines are young and break with every release. Pin the version and budget a migration per release. No console path.
- An open source engine with an editor, scripted in its own language or C#: when designers need an editor.
- TypeScript on canvas, WebGL or WebGPU: browser games. Keep a WebGL path.
- Engines under a proprietary or source available license are not used. See [dependencies.md](../dependencies.md#licenses).

## Shape

```
input -> simulation (fixed step) -> render (interpolated)
```

- **Simulation.** The rules of the game, advanced in fixed time steps. Deterministic for the same inputs on one build. No rendering, no audio, no wall clock, a seeded random generator, no iteration over unordered maps, a fixed order of systems.
- **Render.** Draws the latest state, interpolated between steps. Never changes simulation state.
- **Data, not code.** Levels, items, tuning values and text live in data files that load at runtime, and reload while running in development builds.
- **Assets.** Loaded through one pipeline with stable identifiers, off the main thread.

## First slice

One screen where one thing moves under player control from keyboard and gamepad, with one sound, the fixed step loop, a headless replay test, and a packaged build running on the weakest target platform. For a multiplayer game: two clients.

## Hard parts

- **The loop.** Fixed simulation step, variable render rate. Getting this wrong shows up as stutter and as behaviour that differs per machine. Cap the number of catch up steps so a slow frame cannot snowball.
- **Feel.** Input latency, camera, animation timing and feedback are the product. Build the core interaction first and tune it before adding content.
- **Scope.** Games fail by size. Make one complete level before designing ten.
- **Frame budget.** 16.7 ms at 60 Hz, 8.3 ms at 120 Hz, for simulation, render and the graphics card together. Track the 99.9th percentile and the worst frame. No allocation in the steady state of the loop.
- **Shader stutter.** Compile pipelines during loading, never on first use during play.
- **Input devices.** Keyboard by physical key position, mouse, gamepads with hot plug, dead zones and rebinding. Every prompt shows the device in use.
- **Audio.** Its own thread, under the rules for real time code. Volume per category. A sound starts within a frame of its cause.
- **Display.** Windowed, borderless and fullscreen, any aspect ratio, vsync on and off, a frame limiter. Losing focus pauses.
- **Save data.** Versioned, written atomically, never corrupts on a crash. A damaged save falls back to the previous one.
- **Networking.** If multiplayer is planned it shapes the simulation from the first day. Lockstep and rollback need identical results on every platform: fixed point or a software math library, proven in CI. Otherwise an authoritative server. It cannot be added later.
- **Content pipeline.** Source assets and built assets are separate. Textures and audio are compressed per platform at build time. Large binaries live in Git LFS. Designers change data without touching code, and see the change in seconds.
- **Accessibility.** Remapping, subtitles, no information by colour alone, and switches for screen shake and flashing.
- **Localization.** All text in data from the start, fonts that cover the target languages, layout that survives longer text.
- **Original content.** Names, characters, art, music and levels are our own, and every asset has its license recorded. See [dependencies.md](../dependencies.md#provenance).

## Tests

The simulation runs headless: scripted inputs, asserted state, replays kept as regression tests. Determinism is tested by hashing the state after every step of a replay and comparing the hashes between two processes, and between platforms when the game needs it. The cost of a simulation step is a benchmark. Frame times are captured by a scripted run on the minimum hardware before each release, not on shared CI machines.

## Distribution

A browser game is published as in [web.md](../web.md): saves can be exported, sound starts after the first input, and it works offline once loaded. A native game ships signed builds per platform on the GitHub release, as in [desktop-app.md](desktop-app.md#distribution). Store builds add the tooling of the store as an optional build feature. A store kit is never committed.

## Finished when

- The core interaction is satisfying with placeholder art.
- Playtests with people who have never seen it: most finish the first level without help and choose to continue.
- Holds the frame budget at the 99.9th percentile on the minimum hardware it names.
- Input read in a frame is used by the simulation step of that frame. Button to pixel latency has a budget in `docs/architecture.md` and is measured on the minimum hardware.
- Launch to playable in under ten seconds on that hardware.
- No crash and no growth in memory in a four hour scripted run.
- Quitting at any moment loses at most the current checkpoint.
- Fully playable with keyboard alone and with gamepad alone, with rebinding.
- A full playthrough from an empty save is done by hand for every release.
