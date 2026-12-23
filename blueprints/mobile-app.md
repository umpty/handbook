# Mobile application

## Stack

| Choice | When |
|---|---|
| Swift with the native interface framework on iOS, Kotlin with the native one on Android, no shared code | The logic is small or differs per platform |
| The same, over a shared Kotlin Multiplatform core | Real logic to share and no other consumer of it |
| The same, over a shared Rust core with generated bindings | The core also serves a desktop or server product, or is performance critical |
| A web application | The browser can do the job. See [web-app.md](web-app.md) |

The templates build packages, not applications. The application is an Xcode project and an Android Gradle module that hold only the interface. Logic lives in a package that tests on a development machine. A Rust core needs the unsafe exception in [rust.md](../rust.md#unsafe) for its bindings.

## Shape

- **Core.** Rules and data, independent of the interface framework, tested on a development machine without a device.
- **State.** One direction: state produces the screen, events produce new state.
- **Storage.** Local first. The application is useful without a connection and synchronizes when there is one.
- **Interface.** Platform components and platform navigation. Follows [interface.md](../interface.md#graphical-interfaces).

## First slice

One screen with real data that survives a process kill, on a real device of each platform, from a signed build delivered through the test channel of the platform. With a shared core, the data crosses the binding on both.

## Hard parts

- **Lifecycle.** The system suspends and kills the application at any moment. User data is written as it changes. Interface state small enough for the saved state of the platform (ids, scroll position, drafts) is restored exactly. Test by killing the process in the background, on both platforms, on every screen.
- **Navigation.** Every screen has an address. Deep links, the back gesture and restoration after a kill all lead to the same place.
- **Offline and sync.** Decide the conflict rule early. Every request can fail, repeat or arrive late.
- **Data.** A database with migrations tested against real old files. Secrets in the keychain or keystore. Decide what the system backup includes.
- **Battery and data.** No background work the user did not ask for. No polling: use push, and the scheduler of the platform for deferred work. Expect the system to delay or drop it.
- **Screen sizes and settings.** Small phones, tablets, foldables, rotation, split screen, largest text, dark mode, right to left, content under system bars. Large screens ignore an orientation lock.
- **Permissions.** Prefer the system picker, which needs no permission. Otherwise ask at the moment of need, with the feature still usable when refused.
- **Start time.** The first frame is fast and shows real content, not a spinner.
- **Crash reports.** No telemetry library. Use the reports the platform collects from users who opted in.
- **Review and release.** Open the developer accounts before the first slice: identity checks and mandatory test periods take weeks. Both stores raise the required SDK and target level every year, so plan one update a year for that alone. Declare privacy truthfully in the forms and manifests each store requires.

## Tests

The core is tested off device. Interface tests cover the main flows on the smallest and largest supported screens. Every release is used by hand on real devices, including the oldest supported one.

## Distribution

The test channel and the store of each platform. For Android also a signed package on the GitHub release. The upload and signing keys are backed up offline: a lost key ends all updates. A store release cannot be rolled back, so roll out in stages and keep the server compatible with every version still installed.

## Finished when

- Cold start to content in under a second on the oldest supported device, named in `docs/architecture.md`, measured from a release build.
- Fully usable offline for everything that does not need the network.
- Killing it at any moment loses nothing.
- Every flow works with the screen reader of each platform, and at the largest text size without clipped text.
- Requests no permission it can work without.
