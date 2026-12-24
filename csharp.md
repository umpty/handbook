# C#

## Toolchain

- .NET 11 with the C# version that belongs to it. It is supported until November 2028, the same day as .NET 10, so the long term release has no advantage today.
- `global.json` pins the exact SDK without roll forward, because the SDK takes part in the restore and a lockfile only holds with the SDK it was made with. The pin moves in the template and reaches a project through the sync. `make setup` installs that SDK into `.dotnet` when the machine does not have it. On Windows it is installed by hand.
- `Directory.Build.props`, `Directory.Build.targets`, `.editorconfig`, `global.json` and `nuget.config` belong to the template. `Project.props` belongs to the project: version, description, addresses, target framework and the platforms a release builds for. `Directory.Packages.props` holds the package versions, `.config/dotnet-tools.json` the versions of the two command line tools. Dependabot moves both.
- `packages.lock.json` is committed for every project. Every make target except `make lock` restores in locked mode.
- `nuget.config` allows nuget.org as the only source and maps every package to it. `dotnet package add` and `dotnet package update` do not pick a version that is less than seven days old. A version written by hand is not checked, a floating version is refused.
- `make lint` builds the Release configuration, `make test` the Debug configuration, both with every warning as an error. `dotnet format` checks what the build does not: line endings, final newlines, encoding.
- `ReferenceTrimmer` fails the build on a package or project reference that nothing uses. It skips a package that ships build files, unless the package is listed as `ReferenceTrimmerIgnorePackageBuildFiles`.

Signature checks on packages stay at the default of the SDK: on for Linux and Windows, off on macOS, where Microsoft advises against them. The lockfile holds the hash of every package on every platform. Requiring the certificate of nuget.org would add nothing to that and would stop every restore on the day it is replaced.

## Audit

- NuGet audit checks direct and transitive packages at every severity. A finding is a warning in every restore and an error in `make audit`.
- `make audit` then checks the license of every package that ships, against the list in [dependencies.md](dependencies.md#licenses). It needs `jq`. Packages used only to build or test are left out, which is why a test project sets `IsTestProject`.
- NuGet knows the license of a package only when its author wrote an SPDX expression. A package with a license file, an old license address or nothing at all fails, and so does one that offers a choice when one of the choices is not on the list.
- Read the license of such a package, then record it in `.github/licenses.json` under the exact version. An update of the package asks for a new look. The recorded license is checked against the same list, and an entry that is not needed fails:
  ```json
  {"SQLite@3.53.4": "blessing"}
  ```
- The .NET runtime inside a self contained program is not a package in the lockfile. Neither the audit nor the bill of materials lists it. Its version follows from the SDK in `global.json`, so staying in sync with the template is what keeps it patched.

## Analyzers and nullability

The template sets these in `Directory.Build.props` and `.editorconfig`:

- `Nullable` enabled, the `strict` compiler feature, `TreatWarningsAsErrors`, and the same for warnings from MSBuild itself
- `AnalysisLevel` at `latest-all`: every rule of the .NET analyzers
- `EnforceCodeStyleInBuild` with every style rule as a warning, naming rules included
- `CheckForOverflowUnderflow`: integer overflow throws. Code that wants it to wrap, such as a hash, says so with `unchecked`
- `DisableTransitiveProjectReferences`: a project names every project it uses
- Documentation files generated, so a public member without a doc comment fails the build

A library sets `IsAotCompatible`, so `make lint` reports code that would break in a trimmed program. A library that cannot meet that, such as one for a Windows toolkit, leaves it out.

Off: IDE0058 (unused expression values) and CA1303 (literals as localized text). CA2007 applies to libraries only. Test projects drop CA1515 and CS1591, because xunit needs public test classes.

- The null forgiving `!` appears only in tests that pass null on purpose. Elsewhere, check and throw.
- A suppression is a `SuppressMessage` attribute with a `Justification`, on the smallest scope. No `#pragma warning disable` and no `#nullable disable`. `make lint` refuses both, and a `SuppressMessage` without a `Justification` on the same line.
- The entry point is an explicit `Program.Main`. Coverage does not count top level statements.
- No `unsafe` in the code of the project: `make lint` refuses the keyword. Native calls go through `LibraryImport`. A project that has one sets `AllowUnsafeBlocks`, because the code that `LibraryImport` generates needs it.

`make lint` asks MSBuild for `Nullable`, `EnableNETAnalyzers`, `AnalysisLevel`, `EnforceCodeStyleInBuild`, `CheckForOverflowUnderflow` and `TreatWarningsAsErrors` of every project, as the Release build sees them, and fails when one differs from what `Directory.Build.props` sets. Test projects are no exception. It also refuses `WarningLevel` and `CodeAnalysisRuleSet` in a project file.

## Layout

| Size | Layout |
|---|---|
| Tool or library | One solution: `src/<Name>` holds the logic, `src/<Name>.Cli` only reads arguments and calls it, `tests/<Name>.Tests` tests both |
| Application | Further projects under `src/` by component, each with its test project under `tests/` |
| Product | The same, with one executable project per program. A project is public only where another solution consumes its package |

- Settings shared by all projects live in `Directory.Build.props` and `Project.props`. A project file holds only what differs.
- An executable project keeps its own assembly name and sets `ToolCommandName` to the name of the command. The build gives the published file that name. An assembly named after the command would clash with the library as soon as the project name is one word.
- Central package management: versions are set in `Directory.Packages.props` only, with transitive pinning on.
- The platforms a release builds for are listed in `RuntimeIdentifiers` in `Project.props`, so the lockfiles cover them.
- Namespaces are file scoped and match the folder. Types are `internal` and `sealed` until something needs more.

## Errors

- Exceptions carry failures. Throw the most specific type, and define an exception type for each case a caller handles.
- Public methods validate their arguments first, with `ArgumentNullException.ThrowIfNull` and its relatives.
- A failure that is expected, such as input that does not parse, is a `Try` method that returns `false`. It is not an exception.
- The entry point catches what a user can cause, such as a file that cannot be written, prints the message to standard error and returns 1. Wrong usage returns 2. An exception nobody expected is not caught: it is a bug, and it ends the program with a stack trace.
- `System.CommandLine` takes an unknown option as the value of an argument that still has room, and ends wrong usage with 1. The template refuses the first and returns 2. Keep both when the arguments change.
- .NET ignores a closed pipe: writing to it succeeds and the output is lost. A program ends quietly without extra code, but one that produces a lot of output runs to its end.
- Everything disposable is held in a `using` declaration.

## Async and concurrency

- Async all the way down. No `.Result`, `.Wait()` or `GetAwaiter().GetResult()`, and no `async void`. `Microsoft.VisualStudio.Threading.Analyzers` enforces it: of its rules only VSTHRD002, VSTHRD100 and VSTHRD101 fail the build. The others are written for the main thread of Visual Studio, repeat a rule of the SDK or are a matter of taste.
- Every async method takes a `CancellationToken` as its last parameter and passes it on.
- Library code awaits with `ConfigureAwait(false)`. The analyzer enforces it.
- I/O is awaited. Work that is bound by the processor uses `Parallel.ForEachAsync`, not a task per item.
- Shared state has one owner. Prefer `System.Threading.Channels` over locks. Where a lock is needed, it is a private `Lock` field.
- Time comes from `TimeProvider`, so tests control it and never sleep.

## Preferred packages

The base class library first: `System.Text.Json` with source generation (serialization), `HttpClient` (HTTP), `Microsoft.Extensions.Logging` (logging), `System.Threading.Channels` (message passing). Beyond it: `System.CommandLine` (arguments), `Microsoft.Extensions.Hosting` (services), `Microsoft.Data.Sqlite` (local storage), `FsCheck` (property tests), `Verify` (snapshots), `BenchmarkDotNet` (benchmarks).

## Performance

- Measure with `BenchmarkDotNet` and its memory diagnoser before and after. Keep the benchmark in the repository.
- In a hot path, allocation is the cost to look at first: `Span<T>` and `ReadOnlySpan<T>` instead of substrings and copies, `stackalloc` for small buffers, `ArrayPool<T>` for large ones, no LINQ.
- Use the source generators for JSON, logging and regular expressions. They avoid reflection at run time, which also keeps trimming possible.
- A command line program is trimmed and compiled ahead of time to ready to run code. That takes the template from 84 MB to 19 MB and starts it in about 30 ms. A Windows Forms or WPF program cannot be trimmed and removes `PublishTrimmed`.
- Trimming needs `Microsoft.NET.ILLink.Tasks`. It is listed in `Directory.Packages.props`, because otherwise its version follows the SDK and every SDK update breaks the lockfiles.
- Native AOT is smaller and starts faster, but does not cross compile. A project that needs it replaces the build job with one runner per platform. Its compiler package follows the SDK, so such a project runs `make lock` with every SDK update.
- In a program that ships as a single file, use `AppContext.BaseDirectory`, never `Assembly.Location`. The analyzer reports it.

## Tests

- Tests run on xunit.v3 through Microsoft.Testing.Platform. coverlet measures coverage, also in a program that a test starts as a process.
- `make test` merges the coverage of all test projects, and prints it per class when it is under the floor. It also fails when no test project references a project under `src/`, because coverage does not see that one.

## Release

Every executable of the project as a self contained single file, in one archive per platform on the GitHub release: Linux, macOS and Windows, each for x86-64 and ARM64, named as in [templates.md](templates.md#releaseyml). A library without an executable ships no archive. Every project with `IsPackable` ships a NuGet package. All of it is built in one job on Linux, after the checks have run on Linux, macOS and Windows.

- The Linux binaries need glibc and do not run on Alpine. A project that has to run there adds `linux-musl-x64` to `RuntimeIdentifiers`.
- Native libraries are packed into the program and unpacked on the first start: under `~/.net`, on Windows under `%TEMP%\.net`. The template has none. A program that has one, `Microsoft.Data.Sqlite` for example, does not start for a user without a home directory it can write to, such as `nobody` or a container with a read only file system: .NET ends it with exit code 159 before any code of the program runs. Whoever runs it that way sets `DOTNET_BUNDLE_EXTRACT_BASE_DIR` to a directory that user can write and that allows execution, and the README of such a program says so. The library stays inside the program: next to it, the installer and the formula would install it as a program, a second program with the same library would be refused, and an image that copies the program would miss it.
- The macOS binaries carry an ad hoc signature only.
- With `PUBLISH` set to `true` the packages go to nuget.org, and only the packages. That also needs the variable `NUGET_USER`: the name of the nuget.org account that made the trusted publishing policy. It is not a secret, but nuget.org refuses the request without it.

The version is `Version` in `Project.props`. The executable sets `InvariantGlobalization`, so the Linux binary runs without ICU and output does not depend on the culture of the machine. A program that formats for a locale turns it off.
