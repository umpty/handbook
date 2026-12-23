# Game

## Stack

Rust for native games, with an engine crate or directly on a graphics layer for small ones. TypeScript on canvas or WebGL for browser games. C# or C++ when an existing engine is the right tool.

## Shape

```
input -> simulation (fixed step) -> render (interpolated)
```

- **Simulation.** The rules of the game, advanced in fixed time steps, deterministic for the same inputs. No rendering, no audio, no wall clock.
- **Render.** Draws the latest state, interpolated between steps. Never changes simulation state.
- **Data, not code.** Levels, items, tuning values and text live in data files that load at runtime and reload while running.
- **Assets.** Loaded through one pipeline with stable identifiers, off the main thread.

## First slice

One screen where one thing moves under player control at a steady frame rate, with the fixed step loop, input mapping and a packaged build in place.

## Hard parts

- **The loop.** Fixed simulation step, variable render rate. Getting this wrong shows up as stutter and as behaviour that differs per machine.
- **Feel.** Input latency, camera, animation timing and feedback are the product. Build the core interaction first and tune it before adding content.
- **Scope.** Games fail by size. Make one complete level before designing ten.
- **Frame budget.** 16 ms, or 8. Measure every frame, track the worst frame, and allocate nothing in the loop.
- **Save data.** Versioned, written atomically, never corrupts on a crash.
- **Networking.** If multiplayer is planned it shapes the simulation from the first day: determinism or an authoritative server. It cannot be added later.
- **Content pipeline.** Artists and designers change data without touching code, and see the change in seconds.
- **Original content.** Names, characters, art, music and levels are our own. See [dependencies.md](../dependencies.md#provenance).

## Tests

The simulation runs headless: scripted inputs, asserted state, replays kept as regression tests. Determinism is tested by running the same replay twice. Performance is tested by a scripted run that fails when the worst frame exceeds the budget.

## Finished when

- The core interaction is satisfying with placeholder art.
- Holds the frame budget on the minimum hardware it names.
- Input responds within one frame.
- A new player understands what to do without reading anything.
- Starts in seconds and can be quit and resumed at any point.
