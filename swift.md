# Swift

## Toolchain

- The exact version is pinned in `.swift-version`. It moves in the template and reaches a project through the sync. The static Linux SDK in the `Makefile` is built for that one version, so its checksum moves with it.
- `make toolchain` provides that version in CI. On Linux it uses the Swift of the runner image when that is the pinned one, and otherwise installs it with [swiftly](https://www.swift.org/swiftly/), which verifies the signature: a download of 1.1 GB, about 45 seconds per run. On macOS it selects the Xcode that carries the version and fails when the image has none. An installation there would cost a larger download at ten times the price per minute.
- On a laptop the pin is followed by swiftly, and not by Xcode. Any newer Swift works for `make check`. `make build` on Linux needs the pinned one.
- The first line of `Package.swift` names the oldest toolchain that builds the package. It is the minor version of the pin, because that is the one CI runs. Raising it is a minor version at least.
- Swift Package Manager builds everything except application bundles. `Package.resolved` is committed, for libraries too. `make lint` fails when it lacks a dependency, no longer fits the requirements, or holds one that is gone. A package without dependencies has none.
- CI runs on Linux, so the logic of a project builds there. A project that needs Apple frameworks keeps only the line `xcode-27` in `.github/platforms`. `macos-latest` still carries Xcode 26 and with it an older Swift.
- `swift format`, which ships with the toolchain, formats and lints every Swift file in the repository. `.swift-format` lists every rule, because a rule that is left out is off.
- `make check` needs `jq`, `curl` and `openssl`. `make setup` downloads `osv-scanner` into `.build/tools`. Its version and checksum are pinned in the `Makefile`, where Dependabot does not look, so they are moved by hand, to a release that is at least seven days old.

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
- A program writes its results with `FileDescriptor.standardOutput.writeAll` from `swift-system`. `print` ignores a failed write, so a full disk would look like success. A closed pipe ends the program without a message: by the signal, or with 0 where the signal is ignored.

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

- `make audit` runs `osv-scanner` on `Package.resolved` and fails on a known vulnerability.
- SwiftPM knows no licenses, so `make audit` compares every dependency that ships, and what it brings along, with a record against the list in [dependencies.md](dependencies.md#licenses). Read the license of a new dependency and record it in `.github/licenses.json`, with the hash that `make audit` prints. An update with the same license text passes by itself. A changed text, a license that is not on the list and an entry that is no longer needed fail.
- A dependency can hold code of others whose license stands only in a source file. `make audit` reads the sources of every package that ships and fails on such a text unless `NOTICES` gets it already: put it, with its copyright line, in `.github/notices/<name>.txt`, named for that software. The records for the preferred packages are managed files.
- `make lint` fails on a package that no target uses. It does not see a product that a target declares and never imports.
- A dependency is declared by URL and `from:` a version. Never a branch or a revision.
- SwiftPM cannot hold back a release that is less than seven days old. The cooldown comes from Dependabot, so upgrades arrive through its pull requests and `swift package update` is not run by hand, except for a security fix. `make lock` keeps every locked version. Look at the date when adding a dependency.
- Macros and build plugins run on the build machine. Look at them when adding a dependency.
- The template depends on two packages, both from Apple and without dependencies of their own: `swift-argument-parser`, because help, usage errors and completions are too much to write by hand, and `swift-system`, for output that reports its errors. Only the command line target uses them. A library deletes that target and both.

## Preferred packages

The standard library and Foundation first. Beyond them: `swift-argument-parser` (arguments), `swift-system` (files and descriptors), `swift-log` (logging, `os.Logger` in an Apple only application), `swift-collections` and `swift-algorithms` (data structures), `swift-async-algorithms` (async sequences), `swift-nio` (network servers), `async-http-client` (HTTP on Linux, `URLSession` on Apple platforms), `swift-crypto` (cryptography), `swift-subprocess` (running processes), `GRDB.swift` (local storage), `swift-snapshot-testing` (snapshots), `package-benchmark` (benchmarks).

## Tests

- Swift Testing, with `try #require` to unwrap. XCTest only for what it lacks: performance measurement and interface tests.
- `make test` fails when no test target depends on a library or executable target, because its files would be missing from the coverage.
- Coverage counts every line of those targets, also in a file that no test touches, and also what is reached through the executable that a test runs.
- A test finds the built executable next to its own bundle, as the sample does. It sends output to files, because a program blocks when it fills a pipe that nobody reads.

## Performance

- Measure release builds only: `make build`. Keep the benchmark in the repository.
- Structs and enums by default. A class only for identity or shared ownership, and then `final`.
- Generics and `some` in hot paths. `any` boxes the value and dispatches at run time.
- Do not copy to satisfy the compiler in a hot path. Fix the ownership with `borrowing`, `consuming` or `inout`.
- Find the hot spot with Instruments or `perf` before changing anything.

## Release

One archive per platform on the GitHub release, for macOS (one binary for ARM64 and x86-64) and Linux (x86-64 and ARM64), named as in [templates.md](templates.md#releaseyml). Each holds every executable product. Only those are installed, so a command line tool embeds its resources in the code instead of in a bundle. `make build` puts them in `dist/bin`. A package without an executable product ships the bill of materials only. The checks run on Linux and macOS before the build.

- **Linux.** Built with the static Linux SDK, on musl, so the binary runs on any distribution. Linked against the C library of the runner instead, it would refuse to start on every older system. A project that needs a system library cannot use this SDK: it lists the packages in `.github/packages` and sets `TARGET := --static-swift-stdlib` in `project.mk`. The release then builds on Ubuntu 24.04, and the binary needs glibc 2.38 or newer.
- **Size.** About 19 MB on Linux, most of it the Swift runtime, and 4 MB on macOS, where the runtime is part of the system. Debug information is stripped, symbols stay. `import Foundation` in code that ships adds more than 40 MB on Linux. Use `FoundationEssentials` where it is available, or do without, as the template does. Tests may use all of it.
- **macOS on Intel.** Built as long as the deployment target in `Package.swift` is below macOS 27, which runs on Apple silicon only.
- **Windows.** Not shipped. Static linking is not finished there, so a program needs the Swift runtime next to it. Choose another stack when Windows matters.

SwiftPM has no registry to publish to, so there is no `PUBLISH` step: the tag is the release, and a consumer depends on the repository URL and the version.

`Package.swift` carries no version. The version is the string an executable prints for `--version`, set in `Sources/<Name>CLI/Command.swift`, together with the test that checks it. The release fails unless every built executable prints the tag. A package without an executable changes no file.

`make sbom` uses the generator of SwiftPM and removes what only the tests use.

## Applications

The template is a package. An application for macOS or iOS adds:

- **Xcode project.** `<Name>.xcodeproj` with the application target: the `@main` type, assets, `Info.plist`, entitlements and the privacy manifest, nothing else. The package of the template becomes its local dependency. The shared scheme is committed. Build settings live in `.xcconfig` files with the same strictness: Swift 6 language mode, `SWIFT_TREAT_WARNINGS_AS_ERRORS`, `SWIFT_STRICT_MEMORY_SAFETY`, the upcoming features.
- **Version.** `MARKETING_VERSION` is the version the tag is checked against. `CURRENT_PROJECT_VERSION` goes up with every upload to the store.
- **Checks.** `make lint` and `make test` keep running on the package. `project.mk` adds `xcodebuild test` for what needs the application. The coverage floor follows [testing.md](testing.md#coverage).
- **macOS runners.** `.github/platforms` holds only `xcode-27`, and check and release both follow it. `release.yml` is taken over for signing and notarization, and is then listed in `.github/unmanaged`. A macOS minute costs ten times a Linux minute on a private repository, so whatever does not import an Apple framework stays in a package that is checked on Linux.
- **Signing.** A Developer ID certificate for distribution outside the App Store, an Apple Distribution certificate for the store. The certificate and an App Store Connect API key are secrets only the `release` environment can read, imported into a temporary keychain that the job deletes. Entitlements are the minimum. Hardened runtime is on, because notarization requires it. App Sandbox is on: the Mac App Store requires it, and outside the store leaving it off needs a reason in `docs/decisions/`.
- **Notarization.** Everything distributed outside the App Store is signed with a secure timestamp and notarized with `xcrun notarytool submit --wait`. Read the log also when it succeeds. `xcrun stapler staple` works on an application, a disk image and an installer package. It does not work on a zip archive or a bare executable: staple the application before it is packed, and ship a command line tool notarized but not stapled, or in an installer package.
- **Command line tools.** The binaries of the template carry no identity: the ARM64 half has the ad hoc signature of the linker, which the system demands, and the Intel half has none. They run when they arrive through `curl` or a package manager. macOS blocks the same file downloaded with a browser until it is signed and notarized.
- **Privacy manifest.** `PrivacyInfo.xcprivacy` in the application target declares the data that is collected and a reason for every required reason API that is used, `UserDefaults` and file timestamps among them. App Store Connect refuses an iOS, iPadOS, tvOS, visionOS or watchOS application that uses one without declaring it. A package that uses such an API carries its own manifest as a resource: the one of the application does not cover it.
- **Store.** An upload has to be built with the SDK Apple names in its [upcoming requirements](https://developer.apple.com/news/upcoming-requirements/), at present that of iOS 26. The page changes every spring: read it before planning a release. The privacy answers, the age rating and the trader status for the European Union are filled in at App Store Connect before the first review.
