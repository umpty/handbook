# Desktop application

## Stack

| Choice | When | Cost |
|---|---|---|
| Rust core, Rust interface drawn on the GPU | Custom drawn, performance critical interfaces: editors, audio and graphics tools | Text input, input methods, accessibility, menus and dialogs are your work |
| Rust core, web view front end in TypeScript | Form and document style applications | A different browser engine on each platform to test. The Linux one is the weakest |
| Swift | macOS only applications that should feel fully native | No path to other platforms |
| C# | Windows first applications | The native Windows toolkit has no path to macOS |

The core is a library with no knowledge of the interface in every case.

Rust interface toolkits are young and break between releases. Choose one that exposes an accessibility tree and handles input method composition. Check its license and the license of its bundled fonts against the allow list. Record the choice in `docs/decisions/`.

## Shape

```
interface -> application state -> commands -> core -> storage
```

- **Core.** The document model and every operation on it. No windows, no threads of its own, fully testable without a screen.
- **Commands.** Every change to a document is a command value. Undo restores the earlier state from an inverse or from a snapshot of what the command touched. Pick one and use it everywhere. A drag or a run of typing is one undo step. Undo, redo, macros, scripting and tests use the same commands.
- **Application state.** What is open, what is selected, what is in progress. One owner.
- **Interface.** Draws state and turns input into commands. Holds no rules.
- **Workers.** Anything slower than a frame runs off the interface thread and reports progress.

A product of this kind is a workspace. See [architecture.md](../architecture.md#product).

## First slice

A window that opens a real file, shows it, changes one thing through a command, undoes it, and saves it back, on every supported platform, from a packaged build. It has one text field that accepts input method composition and one control a screen reader announces.

## Hard parts

- **Responsiveness.** The interface thread never blocks. Every frame is on budget, including with the largest document you support.
- **Undo.** Designed in from the first command. It cannot be added later.
- **Saving.** Atomic writes: a temporary file in the same directory, sync, rename, sync the directory. On Windows a replace can fail while another program holds the file, so retry. Crash recovery from a journal of commands, not from periodic full saves. A versioned format. A file from a newer release is refused with a clear message or opened with unknown parts preserved, never silently stripped.
- **Large documents.** Decide the scale target early. Virtualize lists, load lazily, never do work proportional to the document on every frame.
- **Text.** Shaping, fallback fonts, right to left and input method composition. Test with a Japanese input method and a dead key layout.
- **Platform conventions.** Menus, shortcuts, dialogs, file associations, window restoration, drag and drop, high pixel density, multiple displays. Each platform has its own and users notice.
- **Accessibility and keyboard.** Custom drawn interfaces get neither for free. Budget for both.
- **Localization.** Every string goes through one lookup from the first screen, with plural rules. Layout survives text half again as long.
- **Idle.** Nothing redraws when nothing changes. An idle window uses no processor time.
- **Crash reports.** No telemetry. A crash writes a report to disk. The next start offers to show it and open an issue. Debug symbols of every release are kept.
- **Sandboxing.** Decide per platform whether the application runs in the sandbox the platform offers. File access then goes through system dialogs and saved permissions.
- **Packaging.** macOS: a signed, notarized and stapled application bundle in a disk image, hardened runtime on. Windows: a signed installer. Linux: AppImage or Flatpak, plus a tarball. macOS blocks software that is not notarized. Windows warns until the signed publisher has reputation. Signing needs a paid Apple developer membership and a Windows signing identity, both tied to a verified legal identity. Both are arranged once for the organization by its owner, before the first desktop project. Until they exist a project stays below 1.0: it ships packages that are signed ad hoc or not at all, and the README says how to open them. Updating then means downloading the next one, and the application does not offer to update itself. State the oldest supported version of each operating system, and ship a universal macOS binary while Intel machines are in range.
- **Updates.** Checked only when the user opted in, verified against the update key, never a downgrade, and tested from the previous release.

## Tests

The core and the commands are tested without a window, including a property test that undo after any command restores the previous state. Old files of every format version are kept as fixtures. Interface tests drive the application through its accessibility tree, which also proves the tree exists. CI installs and starts the packaged build on every platform.

## Distribution

Signed artifacts per platform on the GitHub release. The release workflow of `template-rust` builds plain archives: those are the packages for Linux and Windows of a 0.x version. When `project.mk` has a `bundle` target, the workflow also runs `make bundle VERSION=<version>` on every platform, after the binaries are built, and ships what it leaves in `dist/`. No workflow has to be taken over for it, as long as nothing is signed with a real identity.

`skeleton/desktop/` holds that target for macOS: a universal application bundle, signed ad hoc, in a disk image. Copy `project.mk`, put `Info.plist` and an `icon.icns` into `packaging/`, and replace the example names. On a Mac `make bundle VERSION=0.1.0` builds the same disk image for the first slice. An installer for Windows is added to the same target. Signing with a real identity and notarizing are not: the build runs project code and must not see the keys. They are a job of their own after `build`, in the `release` environment, which runs no project code. The project then takes over `release.yml`.

- Signing identities belong to the organization, not to a repository. They are organization secrets limited to the repositories that ship applications, and only a protected `release` environment on `v*` tags can read them.
- macOS: one Developer ID certificate for all projects and an API key for notarization.
- Windows: the private key cannot be a stored secret. It must live in a hardware module. Sign through a cloud signing service with short lived credentials from the workflow identity.
- Updates carry a signature from a separate update key, and the application verifies it before installing. Update checks are opt in. See [security.md](../security.md#defaults).

## Finished when

- Cold start to a usable window in under a second on the reference machine in `docs/architecture.md`.
- Every frame within 16.7 ms, or 8.3 ms on a 120 Hz display, with the largest supported document.
- No processor use when idle. Memory stays within its budget after an hour of use.
- A crash at any moment loses at most a few seconds of work.
- Passes a written checklist of platform conventions on each platform it supports.
- Usable with the screen reader of each platform.
- Every action is reachable from the keyboard, and every change to a document can be undone.
- Every file written by an earlier release opens.
