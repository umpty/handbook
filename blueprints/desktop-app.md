# Desktop application

## Stack

| Choice | When |
|---|---|
| Rust core with a native Rust interface | Custom drawn, performance critical interfaces: editors, audio and graphics tools |
| Rust core with a web view front end in TypeScript | Form and document style applications where web layout is an advantage |
| Swift | macOS only applications that should feel fully native |

The core is a library with no knowledge of the interface in every case.

## Shape

```
interface -> application state -> commands -> core -> storage
```

- **Core.** The document model and every operation on it. No windows, no threads of its own, fully testable without a screen.
- **Commands.** Every change to a document is a command value with an inverse. Undo, redo, macros, scripting and tests all use the same commands.
- **Application state.** What is open, what is selected, what is in progress. One owner.
- **Interface.** Draws state and turns input into commands. Holds no rules.
- **Workers.** Anything slower than a frame runs off the interface thread and reports progress.

A product of this kind is a workspace. See [architecture.md](../architecture.md#product).

## First slice

A window that opens a real file, shows it, changes one thing through a command, undoes it, and saves it back, on every supported platform, from a packaged build.

## Hard parts

- **Responsiveness.** The interface thread never blocks. Every frame is on budget, including with the largest document you support.
- **Undo.** Designed in from the first command. It cannot be added later.
- **Saving.** Atomic writes, autosave, crash recovery, a versioned format that old and new releases handle predictably.
- **Large documents.** Decide the scale target early. Virtualize lists, load lazily, never do work proportional to the document on every frame.
- **Platform conventions.** Menus, shortcuts, dialogs, file associations, window restoration, drag and drop, high pixel density, multiple displays. Each platform has its own and users notice.
- **Accessibility and keyboard.** Custom drawn interfaces get neither for free. Budget for both.
- **Packaging.** Installers, code signing, notarization on macOS, updates that verify signatures. Unsigned builds are blocked by the operating system. Set this up with the first slice.

## Tests

The core and the commands are tested without a window, including a property test that undo after any command restores the previous state. Old files of every format version are kept as fixtures. The interface gets a small number of end to end tests on real platforms.

## Distribution

Signed installers per platform on the GitHub release. Signing keys live in the CI secret store of the repository and are used only by the release workflow.

## Finished when

- Cold start to a usable window in under a second.
- Input never waits on work. Nothing freezes with the largest supported document.
- A crash at any moment loses at most a few seconds of work.
- Feels native on each platform it claims to support.
- Every action is reachable from the keyboard and can be undone.
