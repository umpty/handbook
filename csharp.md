# C#

## Toolchain

- .NET 10, the current long term support release, with the C# version that belongs to it. `global.json` sets the oldest accepted SDK and rolls forward within 10.0, so CI and releases build with the latest patch.
- `packages.lock.json` is committed for every project. Every make target restores in locked mode, and `nuget.config` allows nuget.org as the only source.
- `make lint` builds the Release configuration, `make test` the Debug configuration, both with every warning as an error. `dotnet format` checks what the build does not: line endings, final newlines, encoding.
- Tests run on xunit.v3 through Microsoft.Testing.Platform. coverlet measures coverage, also in a program that a test starts as a process. `make test` ends with exit code 14 when the tests pass but coverage is under the floor.
- NuGet audit checks direct and transitive packages at every severity on each restore, and a finding is an error. `make audit` forces a fresh restore.
- `ReferenceTrimmer` fails the build on a package or project reference that nothing uses.

## Analyzers and nullability

The template sets these in `Directory.Build.props` and `.editorconfig`:

- `Nullable` enabled, `TreatWarningsAsErrors`, and the same for warnings from MSBuild itself
- `AnalysisLevel` at `latest-all`: every rule of the .NET analyzers
- `EnforceCodeStyleInBuild` with every style rule as a warning, naming rules included
- Documentation files generated, so a public member without a doc comment fails the build

Off: IDE0058 (unused expression values) and CA1303 (literals as localized text). CA2007 applies to libraries only. Test projects drop CA1515 and CS1591, because xunit needs public test classes.

- The null forgiving `!` appears only in tests that pass null on purpose. Elsewhere, check and throw.
- A suppression is a `SuppressMessage` attribute with a `Justification`, on the smallest scope. No `#pragma warning disable`.
- The entry point is an explicit `Program.Main`. Coverage does not count top level statements.
- `unsafe` stays off. Native calls go through `LibraryImport`.

## Layout

| Size | Layout |
|---|---|
| Tool or library | One solution: `src/<Name>` holds the logic, `src/<Name>.Cli` only reads arguments and calls it, `tests/<Name>.Tests` tests both |
| Application | Further projects under `src/` by component, each with its test project under `tests/` |
| Product | The same, with one executable project per program. A project is public only where another solution consumes its package |

- Settings shared by all projects live in `Directory.Build.props`. A project file holds only what differs.
- Central package management: versions are set in `Directory.Packages.props` only, with transitive pinning on.
- The platforms a release builds for are listed in `RuntimeIdentifiers`, so the lock files cover them.
- Namespaces are file scoped and match the folder. Types are `internal` and `sealed` until something needs more.

## Errors

- Exceptions carry failures. Throw the most specific type, and define an exception type for each case a caller handles.
- Public methods validate their arguments first, with `ArgumentNullException.ThrowIfNull` and its relatives.
- A failure that is expected, such as input that does not parse, is a `Try` method that returns `false`. It is not an exception.
- Never catch `Exception`, except once in `Main`, which writes the message to standard error and returns a nonzero exit code.
- Everything disposable is held in a `using` declaration.

## Async and concurrency

- Async all the way down. No `.Result`, `.Wait()` or `GetAwaiter().GetResult()`, and no `async void`.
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
- Trimming and native AOT fit command line tools where size and start time matter. A project opts in with `PublishTrimmed` or `PublishAot`, and sets `IsAotCompatible` on its libraries so the analyzers run in every build. Both add packages to the lock file whose version follows the SDK, so such a project pins the exact SDK in `global.json` and runs `make lock` with every SDK update. Native AOT does not cross compile, so its release job needs a runner per platform.
- The single file analyzer is off for the same reason. In a program that ships as a single file, use `AppContext.BaseDirectory`, never `Assembly.Location`.

## Release

Self contained single file binaries for Linux x64, macOS arm64 and Windows x64 on the GitHub release, built in one job, plus the NuGet package of the library. With `PUBLISH` set, the package goes to nuget.org. That also needs the variable `NUGET_USER`: the nuget.org account that holds the trusted publishing policy.

The version is `Version` in `Directory.Build.props`. The executable sets `InvariantGlobalization`, so the Linux binary runs without ICU and output does not depend on the culture of the machine. A program that formats for a locale turns it off.
