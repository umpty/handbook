# Kotlin

## Toolchain

- Kotlin on the JVM, built by Gradle with the Kotlin DSL. The Gradle wrapper is committed with the checksum of its distribution, and `make audit` compares the wrapper jar with the checksum Gradle publishes for that version.
- The JDK is the current long term support release, 25, pinned in `gradle/gradle-daemon-jvm.properties`. Gradle runs on it, compiles with it and targets it, and downloads it when it is missing, so any Java from 8 on is enough to start the wrapper. CI installs the same version of Temurin. `./gradlew updateDaemonJvm --jvm-version=<n>` moves the pin.
- Versions of plugins and libraries live in the version catalog `gradle/libs.versions.toml` and nowhere else. Every version is exact: no ranges, no snapshots.
- Dependency locking is on in strict mode for every configuration, and `gradle/verification-metadata.xml` holds the SHA-256 of every file Gradle downloads, plugins included. A build fails on a dependency that is not locked and on a checksum that does not match.
- `make lock` writes the lockfiles and the checksums again from the catalog. Because versions are exact, it never moves a dependency that is already locked. Run it after every change to a dependency or plugin.
- Dependabot does not write the checksums. Its pull request fails until `make lock` has run on its branch: check the branch out, run it, read the diff, push.
- Gradle has no setting that holds back a young release. The seven day cooldown comes from Dependabot alone.
- `make setup` downloads `osv-scanner` into `.tools`, at the version and checksums pinned in the `Makefile`.

## Lints

The standard lives in the convention plugins under `build-logic`, which are managed files. A build file applies one of them and sets none of this itself:

- `explicitApi()`: every public declaration states its visibility and its return type
- `allWarningsAsErrors`, `extraWarnings` and `progressiveMode` for the compiler. A warning in a build script is an error too
- ktlint with its official code style formats and checks sources and build scripts. Lines end at 120 characters, set in `.editorconfig`
- detekt with type resolution, where every finding fails. `detekt.yml` adds to the default rules: a documentation comment on every public declaration, the coroutine rules, casts and null checks that hide a bug, `TODO()`, and `exitProcess` outside `main`
- The dependency analysis plugin fails on a dependency that is unused, declared in the wrong configuration, or used but only present through another one

A suppression is `@Suppress` with the rule name on the smallest scope, with a comment that gives the reason. There are no baseline files.

detekt runs at a 2.0 alpha, because its last stable release cannot read current Kotlin. It moves to the stable release when there is one.

## Layout

| Size | Layout |
|---|---|
| Tool or library | One module at the root: `src/main/kotlin/umpty/<name>/` and `src/test/kotlin/umpty/<name>/`. `Main.kt` only reads arguments and calls the logic. A library deletes it |
| Application | The same module, with packages by feature under `umpty.<name>` |
| Product | One module per component: `core`, further modules, and one module per program. `settings.gradle.kts` includes them. The root `build.gradle.kts` holds `group` and `version` and nothing else |

- A module applies one convention plugin: `umpty.kotlin-application` for a program, `umpty.kotlin-library` for a library whose jar is released, `umpty.kotlin` for a module that is only used inside the build. Its build file then lists its dependencies and, for a program, the main class.
- Every module takes `group` and `version` from the root project, and has its own `gradle.lockfile` and its own coverage floor.
- The package is `umpty.<name>` with the name in its flat form, and the directories match the package.
- A project that needs build logic of its own adds a convention plugin beside the managed ones. It does not edit them.

## Errors and null safety

- A nullable type means absence, never failure. `!!` fails `make lint` outside tests: use `?:`, `requireNotNull` or `checkNotNull` with a message.
- `require` checks arguments, `check` checks state, `error` marks what cannot happen. All three are for bugs, never for input from outside.
- A failure the caller handles is a sealed result type or a specific exception type per case. A library defines its own.
- Catch the specific type. `Exception` and `Throwable` are caught once, in `main`, which writes the message to standard error and exits with a nonzero status. `exitProcess` appears nowhere else.
- No `runCatching` around suspending code: it also catches cancellation.
- A value that comes from Java gets an explicit Kotlin type where it enters, so no platform type spreads.
- Everything closeable is held in `use`. `lateinit` only where a framework forces it.

## Coroutines and concurrency

- Coroutines when the program waits on I/O or keeps an interface responsive. A tool that works through its input stays sequential.
- Structured concurrency: every coroutine is launched in a scope that something owns and cancels. No `GlobalScope`.
- A suspend function finishes its work before it returns. For parallel work it opens `coroutineScope`. It does not take a scope as a parameter or receiver.
- Dispatchers are passed in, never named inline, so a test runs the code on the test dispatcher. Blocking calls run inside `withContext` on `Dispatchers.IO`. `runBlocking` appears only in `main` and in tests.
- `CancellationException` is always rethrown. Clean up in `finally`, and suspend there only inside `withContext(NonCancellable)`.
- Shared state has one owner: one coroutine that others reach through a `Channel` or read as a `StateFlow`. `Mutex` for a short critical section. A function that returns a `Flow` is not a suspend function.
- A library offers suspend functions and flows and does not start coroutines of its own.

## Dependencies

- `make audit` runs `osv-scanner` over every lockfile, so the plugins and the tools behind `make lint` are audited as well as what ships.
- A finding in a dependency of a tool is fixed with a constraint or a substitution that names the advisory. Those for the tools of the template are in the convention plugins and are removed when the tool no longer needs them.
- Libraries come from Maven Central, plugins from the Gradle plugin portal. A repository declared in a module fails the build.
- No tool checks licenses here: the license data for Maven packages is too incomplete to enforce. Check [dependencies.md](dependencies.md#licenses) by hand when adding one. logback, the usual logging backend, is not on the list.

## Preferred libraries

The standard library and the JDK first: `java.nio.file` (files), `java.net.http.HttpClient` (HTTP requests), `kotlin.time` (time). Beyond them: `kotlinx-coroutines` (concurrency), `kotlinx-serialization` (serialization), `clikt` (arguments), `ktor` (HTTP services), `kotlin-logging` on `slf4j` with `log4j-slf4j2-impl` (logging), `sqlite-jdbc` with `sqldelight` (local storage), `kotest-property` (property tests), `kotlinx-coroutines-test` (coroutines in tests), `jazzer` (fuzzing), `kotlinx-benchmark` (benchmarks).

## Tests

- `kotlin.test` on JUnit. A test name is a sentence in backticks.
- `make test` runs every test, then Kover fails each module whose line coverage is under `COVERAGE`.
- The test of the entry point starts `main` in a JVM of its own and hands it the coverage agent of the test JVM, so that code is measured too.
- Coroutine tests use `runTest` and its virtual time. They never sleep.

## Performance

- Measure with `kotlinx-benchmark`, which runs JMH: warmed up, in a forked JVM. A loop around `measureTime` measures the compiler warming up. Keep the benchmark in the repository.
- Find the hot spot with Java Flight Recorder before changing anything.
- In a hot path, allocation is the cost to look at first: `IntArray` instead of `List<Int>`, value classes for typed wrappers, `inline` for functions that take a lambda, sequences for long chains over large collections.
- Start time and memory are the price of the JVM. Where a budget rules them out, that decides the stack. See [stack.md](stack.md).

## Release

`make build` puts what a release ships into `build/dist`. For a program that is a zip and a tar.gz with its jars and start scripts for Unix and Windows. For a library it is the jar and the sources jar. Both need Java 25 or newer on the machine of the user. They carry no JVM.

The version is `version` in the root `build.gradle.kts`, and the release fails unless the tag equals it.

There is no `PUBLISH` step. Maven Central has no trusted publishing: an upload needs a portal token and a PGP key stored as secrets, which [security.md](security.md#supply-chain) rules out. A library is consumed from the jar on the GitHub release until that changes.

## Android

The template builds for the JVM. An Android application adds:

- **Plugins.** The Android Gradle plugin in the version catalog, and `google()` as a second repository in both settings files. Kotlin support is part of that plugin, so the application gets a convention plugin of its own, `umpty.android-application`, which sets the same compiler flags, ktlint, detekt, locking and coverage floor.
- **Modules.** The application module holds the manifest, resources and screens. Everything else stays in plain Kotlin modules on `umpty.kotlin`, where `make check` runs on the JVM without a device.
- **SDK.** `compileSdk` and `targetSdk` at the current API level. `minSdk` is a decision in the brief. The SDK comes from `sdkmanager`, and the Linux runner carries it.
- **Checks.** Android Lint with `warningsAsErrors` and `checkDependencies`, added to `lint` as a prerequisite in `project.mk`. Unit tests run on the JVM, with Robolectric where a framework class is needed. Tests on a device run on a Gradle managed device, on demand. The coverage floor follows [testing.md](testing.md#coverage).
- **Release.** `make build` produces the signed app bundle, and an APK where the application is distributed outside the store. R8 shrinks and obfuscates. `versionName` is the version the tag is checked against, and `versionCode` rises with every release.
- **Signing.** The upload key is a secret of the `release` environment, written to a temporary keystore that the job deletes. Play App Signing holds the signing key. No key is ever in the repository.
