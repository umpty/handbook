# Swift

## Toolchain

- The current stable Swift: from Xcode on macOS, from [swift.org](https://www.swift.org/install) elsewhere. The first line of `Package.swift` names the oldest toolchain that builds the package. The template sets it to 6.3, which the default Xcode of `macos-latest` still carries. Raising it is a minor version at least.
- There is no exact pin. A hosted runner carries one Swift, and installing another costs a download of about a gigabyte on every run. CI uses the Swift of the runner image.
- Swift Package Manager builds everything except application bundles. `Package.resolved` is committed, for libraries too, and every build uses it and fails when it is out of date. A package without dependencies has none.
- CI runs on Linux, so the logic of a project builds there. A project that needs Apple frameworks passes `os: '["macos-latest"]'` to the workflow.
- `swift format`, which ships with the toolchain, formats and lints. `.swift-format` lists every rule, because a rule that is left out is off.
- `make check` needs `jq` and `curl`. `make setup` downloads `osv-scanner` into `.build/tools` at the version and checksum pinned in the `Makefile`.

## Lints

The template sets these in `Package.swift` for every target:

- Swift 6 language mode, in which a possible data race is an error
- `treatAllWarnings(as: .error)`. SwiftPM drops it when the package is built as a dependency, so it never breaks a consumer
- `strictMemorySafety()`
- Every upcoming feature of the next language mode: `ExistentialAny`, `ImmutableWeakCaptures`, `InferIsolatedConformances`, `InternalImportsByDefault`, `MemberImportVisibility`, `NonisolatedNonsendingByDefault`

`.swift-format` adds to the default rules: no force unwrap, no `try!`, no implicitly unwrapped optionals, a documentation comment on every public declaration, early exits, no leading underscores.

The compiler settings can only live in `Package.swift`, which belongs to the project. A project that removes one says why in `CONTRIBUTING.md`.

## Layout

| Size | Layout |
|---|---|
| Package | One library target `Sources/<Name>` with tests in `Tests/<Name>Tests`. The command line target of the template is deleted |
| Tool | The library target holds the logic. The executable target `Sources/<Name>CLI` only parses arguments and calls it. `Tests/<Name>CLITests` runs the built executable |
| Application | An Xcode project with a thin application target that depends on a local package. The package holds the logic and the views, split into library targets by feature |
| Product | One package with a library target per component, and one executable or application on top. Shared code never lives in the application target |

The library product carries the Pascal case name, the executable product the kebab case name. The sample imports its own module with `import func` and `@testable import`, which sort apart from plain imports, and `Package.swift` puts every name on its own line. So neither the order nor the length of a name changes what the formatter wants.

## Errors

- A function that can fail throws. A library defines its own error enums, with a description that states what went wrong and with which input. Typed throws where the caller is expected to handle every case.
- An optional means absence, not failure. `try?` only where absence is the right meaning of the error.
- `fatalError` and `precondition` are for bugs, with the proof in the message. Never on input from outside.
- A command line tool throws from `run()`. The entry point of the template exits with 1 on failure and with 2 on wrong usage, where `swift-argument-parser` alone would exit with 64.

## Unsafe

`strictMemorySafety()` reports every unsafe construct, and the report is an error. A project that needs one (C interop, audio callbacks) does this:

- Keeps it in one target, named for what it wraps, behind a safe interface.
- Marks every use with `unsafe` and a `// SAFETY:` comment stating why the invariants hold.
- Never uses `@unchecked Sendable` or `nonisolated(unsafe)` without the same comment.

## Concurrency

- Strict concurrency is complete. A diagnostic is fixed by changing who owns the state, not by silencing it.
- Structured concurrency first: `async let` and task groups. An unstructured `Task` only at the edge, where synchronous code starts asynchronous work. `Task.detached` needs a reason.
- Shared mutable state lives in an actor. `Mutex` from `Synchronization` for a short critical section without suspension. No dispatch queues, semaphores or locks from Foundation in new code.
- Values that cross an isolation boundary are `Sendable` value types.
- Interface targets set `defaultIsolation(MainActor.self)`. Library targets stay nonisolated. Long work leaves the main actor through a `@concurrent` function.
- No blocking calls inside async code. Long loops check for cancellation.

## Dependencies

- `make audit` runs `osv-scanner` on `Package.resolved` and fails on a known vulnerability. Nothing checks licenses or sources: look at both when adding a dependency.
- A dependency is declared by URL and `from:` a version. Never a branch or a revision.
- SwiftPM cannot hold back a release that is less than seven days old. The cooldown comes from Dependabot, so upgrades arrive through its pull requests and `swift package update` is not run by hand. `make lock` keeps every locked version.
- Macros and build plugins run on the build machine. Look at them when adding a dependency.

## Preferred packages

The standard library and Foundation first. Beyond them: `swift-argument-parser` (arguments), `swift-log` (logging, `os.Logger` in an Apple only application), `swift-collections` and `swift-algorithms` (data structures), `swift-async-algorithms` (async sequences), `swift-nio` (network servers), `async-http-client` (HTTP on Linux, `URLSession` on Apple platforms), `swift-crypto` (cryptography), `swift-subprocess` (running processes), `GRDB.swift` (local storage), `swift-snapshot-testing` (snapshots), `package-benchmark` (benchmarks).

## Tests

- Swift Testing, with `try #require` to unwrap. XCTest only for what it lacks: performance measurement and interface tests.
- `make test` fails when no test target depends on a library or executable target, because its files would be missing from the coverage.
- Coverage counts the lines under `Sources/`, also those reached through the executable that a test runs.
- A test finds the built executable next to its own bundle, as the sample does.

## Performance

- Measure release builds only: `make build`. Keep the benchmark in the repository.
- Structs and enums by default. A class only for identity or shared ownership, and then `final`.
- Generics and `some` in hot paths. `any` boxes the value and dispatches at run time.
- Do not copy to satisfy the compiler in a hot path. Fix the ownership with `borrowing`, `consuming` or `inout`.
- Find the hot spot with Instruments or `perf` before changing anything.

## Release

One archive per platform on the GitHub release, for macOS on arm64 and Linux on x86_64, holding every executable product. `make build` is the release build. On Linux it links the Swift runtime statically, so the executable runs without a toolchain. A package without an executable product gets the release and its notes only.

SwiftPM has no registry to publish to, so there is no `PUBLISH` step: the tag is the release, and a consumer depends on the repository URL and the version.

`Package.swift` carries no version. The version is the string an executable prints for `--version`, set in `Sources/<Name>CLI/Command.swift`, and the release fails unless every built executable prints the tag. The release runs the checks on Linux and on macOS, because it ships for both.

## Applications

The template is a package. An application for macOS or iOS adds:

- **Xcode project.** `<Name>.xcodeproj` with the application target: the `@main` type, assets, `Info.plist` and entitlements, nothing else. The package of the template becomes its local dependency. The shared scheme is committed. Build settings live in `.xcconfig` files with the same strictness: Swift 6 language mode, `SWIFT_TREAT_WARNINGS_AS_ERRORS`, the upcoming features.
- **Version.** `MARKETING_VERSION` is the version the tag is checked against.
- **Checks.** `make lint` and `make test` keep running on the package. `project.mk` adds `xcodebuild test` for what needs the application. The coverage floor follows [testing.md](testing.md#coverage).
- **macOS runners.** `ci.yml` passes `os: '["macos-latest"]'`, the release builds on macOS only, and both workflows are listed in `.github/unmanaged`. A macOS minute costs ten times a Linux minute on a private repository, so whatever does not import an Apple framework stays in a package that is checked on Linux.
- **Signing.** A Developer ID certificate for distribution outside the App Store, an App Store Connect key for the store. Both are secrets of a `release` environment, imported into a temporary keychain that the job deletes. Hardened runtime and App Sandbox are on, entitlements are the minimum.
- **Notarization.** Everything distributed outside the App Store is notarized with `xcrun notarytool submit --wait` and stapled with `xcrun stapler staple`. The release artifact is the stapled disk image or archive. The same holds for a command line tool once it is distributed to others.
