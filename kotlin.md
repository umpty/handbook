# Kotlin

## Toolchain

- Kotlin on the JVM, built by Gradle with the Kotlin DSL. The Gradle wrapper is committed with the checksum of its distribution.
- The JDK is the current long term support release, 25, pinned in `gradle/gradle-daemon-jvm.properties`. Gradle runs on it, compiles with it and targets it, and downloads it when it is missing, so any Java from 8 on is enough to start the wrapper. CI installs the same version of Temurin. `./gradlew updateDaemonJvm --jvm-version=<n>` moves the pin.
- There are two version catalogs. `build-logic/gradle/libs.versions.toml` is managed and holds Kotlin, the plugins and the tools behind `make lint`. They move in the template and reach a project through the sync. `gradle/libs.versions.toml` belongs to the project and holds its libraries. A build file reads the first as `tools` and the second as `libs`, so `kotlin("plugin.serialization") version tools.versions.kotlin` adds a compiler plugin of the right version. Only the toolchain resolver in `settings.gradle.kts` has its version in place, because a catalog does not exist there yet.
- Every version is exact. A range, a `latest` or a snapshot in a build file fails the build.
- Dependency locking is strict, and `gradle/verification-metadata.xml` holds the SHA-256 of every file Gradle downloads, plugins included. A checksum that does not match fails the build. Gradle alone accepts a lockfile that is ahead of the build files, so `make lint` also resolves everything again without the lockfiles and fails on any difference.
- `make lock` writes the lockfiles and the checksums again. It runs no tests, so it also works while the code does not compile yet. Because versions are exact it moves nothing that is already locked, except where a library itself asks for a range. Run it after every change to a dependency, a plugin or the wrapper, and after a sync that changes one of these. Read the diff: the checksums are of what was downloaded just then.
- Dependabot does not write the checksums. Its pull request stays red until a person has run `make lock` on its branch, and `CONTRIBUTING.md` has the commands. No workflow does this: it would have to run the new code with the right to push.
- Gradle has no setting that holds back a young release. The seven day cooldown comes from Dependabot alone, so look at the release date when setting a version by hand. The scanner in the `Makefile` is such a version. A security fix does not wait: set the version and run `make lock`.
- The Gradle wrapper runs before anything can check it, so `make setup` and `make audit` first compare its jar with the checksum Gradle publishes for that version.
- `make setup` downloads `osv-scanner` into `.tools`, at the version and checksums pinned in the `Makefile`.

## Lints

The standard lives in the convention plugins under `build-logic`, which are managed files. A build file applies one of them and sets none of this itself:

- `explicitApi()`: every public declaration states its visibility and its return type
- `allWarningsAsErrors`, `extraWarnings` and `progressiveMode` for the compiler. A warning in a build script or a convention plugin is an error too
- ktlint with its official code style formats and checks sources, build scripts and convention plugins. Lines end at 120 characters, set in `.editorconfig`
- detekt with type resolution, where every finding fails. `detekt.yml` adds to the default rules: a documentation comment on every public declaration, the coroutine rules, casts and null checks that hide a bug, `TODO()`, and `exitProcess` outside `main`. It runs on every source set, benchmarks included. An early return at the start of a function does not count against `ReturnCount`
- The dependency analysis plugin fails on a dependency that is unused, declared in the wrong configuration, or used but only present through another one

A suppression is `@Suppress` with the rule name on the smallest scope, with a comment that gives the reason. There are no baseline files.

ktlint and detekt skip what is generated into `build`.

detekt runs at a 2.0 alpha. Its last stable release, 1.23.8, was built for Kotlin 2.0 and cannot read what the current compiler writes. The alpha is built and tested against exactly the Kotlin and the Gradle of the template, and ktlint, the alternative, checks style only. The three move together: the [compatibility table](https://detekt.dev/docs/introduction/compatibility/) says which belong to each other.

## Layout

| Size | Layout |
|---|---|
| Tool or library | One module at the root: `src/main/kotlin/umpty/<name>/` and `src/test/kotlin/umpty/<name>/`. `Main.kt` only reads arguments and calls the logic. A library deletes it with its test, applies `umpty.kotlin-library` and removes the `application` block |
| Application | The same module, with packages by feature under `umpty.<name>` |
| Product | One module per component: `core`, further modules, and one module per program. `settings.gradle.kts` includes them. The root `build.gradle.kts` applies `umpty.kotlin`, which checks the scripts there, and holds `group` and `version` |

- A module applies one convention plugin: `umpty.kotlin-application` for a program, `umpty.kotlin-library` for a library whose jar is released, `umpty.kotlin` for a module that is only used inside the build. Its build file then lists its dependencies and, for a program, the main class. The module of a program carries the name of the command.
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
- `System.out` never throws: a write that fails only sets a flag. A program asks `System.out.checkError()` before it ends, and in every loop that writes a lot, and exits with 1 when it is set. A closed pipe then ends it quietly, and a full disk is not reported as success.
- Exit codes follow [interface.md](interface.md#command-line). The JVM itself ends with 143 on a termination signal and 130 on Ctrl-C, and the start script passes every code on. An exception nobody caught ends it with 1 and a stack trace.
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
- `make audit` checks the license of everything on a runtime classpath, as the bill of materials states it, against the list in [dependencies.md](dependencies.md#licenses). A package with several licenses offers a choice, as the Maven documentation defines it.
- A package without a license, or with one that is only a free text, fails too. Look the license up at its source and record it in `gradle/licenses.json` as `"group:name:version": "SPDX expression"`. An entry holds for one version, is checked against the same list, and fails when it is not needed.
- logback, the usual logging backend, is under EPL and LGPL and fails. JUnit is under EPL and is only used in tests.

## Preferred libraries

The standard library and the JDK first: `java.nio.file` (files), `java.net.http.HttpClient` (HTTP requests), `kotlin.time` (time). Beyond them: `kotlinx-coroutines` (concurrency), `kotlinx-serialization` (serialization), `clikt` (arguments), `ktor` (HTTP services), `kotlin-logging` on `slf4j` with `log4j-slf4j2-impl` (logging), `sqlite-jdbc` with `sqldelight` (local storage), `kotest-property` (property tests), `kotlinx-coroutines-test` (coroutines in tests), `jazzer` (fuzzing), `kotlinx-benchmark` (benchmarks).

## Tests

- `kotlin.test` on JUnit. A test name is a sentence in backticks.
- `make test` runs every test, then Kover fails each module whose line coverage is under `COVERAGE`. A file no test touches counts as uncovered, and a module without tests has 0 percent.
- The test of the entry point starts `main` in a JVM of its own and hands it the coverage agent of the test JVM, so that code is measured too.
- Coroutine tests use `runTest` and its virtual time. They never sleep.

## Performance

- Measure with `kotlinx-benchmark`, which runs JMH: warmed up, in a forked JVM. A loop around `measureTime` measures the compiler warming up. Keep the benchmark in the repository.
- Find the hot spot with Java Flight Recorder before changing anything.
- In a hot path, allocation is the cost to look at first: `IntArray` instead of `List<Int>`, value classes for typed wrappers, `inline` for functions that take a lambda, sequences for long chains over large collections.
- Start time and memory are the price of the JVM. Where a budget rules them out, that decides the stack. See [stack.md](stack.md).

## Release

`make build` puts what a release ships into `build/dist`:

- For a program `<name>.tar.gz` and `<name>.zip`, with its jars and start scripts for Unix and Windows. They run on every system, so they carry neither a system nor a version in their name, and the address of the latest one never changes. The commands in the README unpack it, and running them again is the update. The install script and Homebrew expect a single file per system and do not serve these archives.
- For a library the jar and the sources jar, with the version in their name.

Both need Java 25 or newer on the machine of the user. The start script for Unix says so when it finds an older one. On Windows Java itself refuses, with `UnsupportedClassVersionError`. They carry no JVM. The checks run on every system in `.github/platforms` before the build, which itself runs once, on Linux. The same source gives the same bytes, whatever machine built them.

`make sbom` adds `<name>.cdx.json` for each of them.

The version is `version` in the root `build.gradle.kts`, and the release fails unless the tag equals it. It is also in the manifest of the jar, where a program reads it for `--version` with `Package.getImplementationVersion()`.

There is no `PUBLISH` step. Maven Central documents no trusted publishing: an upload needs a portal token and a PGP key stored as secrets, which [security.md](security.md#supply-chain) rules out. A library is consumed from the jar on the GitHub release until that changes.

## Android

The template builds for the JVM. An Android application adds:

- **Plugins.** The Android Gradle plugin as a dependency of `build-logic`, and `google()` as a second repository in both settings files. A project that does this takes over the files in `build-logic` it changes. Kotlin support is part of the Android plugin since 9.0, which uses the Kotlin of the template because that is newer than its own. The application gets a convention plugin of its own, `umpty.android-application`, which sets the same compiler flags, ktlint, detekt, locking and coverage floor.
- **Modules.** The application module holds the manifest, resources and screens. Everything else stays in plain Kotlin modules on `umpty.kotlin`, where `make check` runs on the JVM without a device. They compile against the whole JDK, and Android has only a part of it: `java.net.http`, for one, is missing.
- **SDK.** `compileSdk` and `targetSdk` at the current API level. `minSdk` is a decision in the brief. Google Play sets a lower limit for `targetSdk` that rises every August. The SDK comes from `android sdk install`, which replaces the deprecated `sdkmanager`, and the Linux runner carries it.
- **Checks.** Android Lint with `warningsAsErrors` and `checkDependencies`, added to `lint` as a prerequisite in `project.mk`. Unit tests run on the JVM, with Robolectric where a framework class is needed. Tests on a device run on a Gradle managed device, on demand. The coverage floor follows [testing.md](testing.md#coverage).
- **Release.** `make build` produces the app bundle, and an APK where the application is distributed outside the store, both unsigned. R8 shrinks and obfuscates. `versionName` is the version the tag is checked against, and `versionCode` rises with every release.
- **Signing.** A job of its own in the `release` environment signs what the build job made and runs no project code: `jarsigner` for the bundle, `zipalign` and `apksigner` for the APK. The upload key is a secret of that environment, written to a temporary keystore that the job deletes. Play App Signing holds the signing key. No key is ever in the repository.
