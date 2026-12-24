# C++

## Toolchain

- C++23 without compiler extensions. CMake 4.2 or newer with the presets in `CMakePresets.json`, and Ninja. Scanning for C++20 modules is off; a project that uses modules sets `CMAKE_CXX_SCAN_FOR_MODULES`.
- Clang is the reference compiler: LLVM 22, the major version is pinned in the `Makefile`. It is the newest LLVM in Ubuntu 26.04, which gives it security fixes, and is installed on the default runner. It moves when the default runner has a newer one.
- Every platform is tested with the compiler and standard library it ships with:

| Platform | Compiler | Standard library | Pinned |
|---|---|---|---|
| Linux | Clang 22 with lld | libc++ 22, static in a release | Major version |
| macOS | Apple Clang | libc++ of the system | No, the Xcode of the runner |
| Windows | MSVC | Microsoft STL, static in a release | No, the Visual Studio of the runner |

- GCC 15 builds the `release` preset from source, and `cmake/strict.cmake` has a warning set for it. CI does not run it.
- `release` and `release-msvc` do not turn warnings into errors, so a newer compiler never breaks a build from source.
- `make setup` installs LLVM 22 through apt or Homebrew and downloads `osv-scanner` into `build/tools` at the version and checksum pinned in the `Makefile`.
- A system library goes into `PACKAGES` in `project.mk`, as the name of its apt package. `make setup` installs it on Linux, on a laptop, in CI and in the release build, so the name has to exist in Ubuntu 26.04 and in 22.04. On macOS and Windows a system library has to come with Xcode or the Windows SDK.

## Lints

`cmake/strict.cmake` applies these to every target of the project, without a line in the `CMakeLists.txt` of that target. Dependencies are left out. Any finding fails `make lint`:

- Clang: `-Wall -Wextra -Wpedantic`, all conversion, cast and shadowing warnings, `-Wnull-dereference`, `-Wformat=2`, `-Wthread-safety`, `-Wfunction-effects`, `-Wunreachable-code-aggressive`, `-Wmissing-prototypes` and the rest of the list in the file. GCC gets the common part and its own additions
- MSVC: `/W4 /permissive- /sdl`, the matching conversion warnings, and the static analysis of `/analyze`
- clang-tidy with every check of `bugprone`, `cert`, `clang-analyzer`, `concurrency`, `cppcoreguidelines`, `misc`, `modernize`, `performance`, `portability` and `readability`, and eight checks of `google` and `hicpp` that have no equal there
- Six checks are off: `bugprone-easily-swappable-parameters` and `readability-identifier-length` report more noise than defects, `modernize-use-trailing-return-type` is a matter of taste, `portability-avoid-pragma-once` because headers use `#pragma once`, and `cppcoreguidelines-pro-bounds-avoid-unchecked-container-access` and `cppcoreguidelines-pro-bounds-constant-array-index` because they refuse an ordinary index, also on `std::span`, which has no `at()`, while the hardened standard library already stops an index out of range. Tests may also use literal numbers
- `misc-include-cleaner` is the unused dependency check: a file includes exactly what it uses. It runs on headers too. It does not look at the headers of nlohmann/json, fmt and spdlog: their main header passes on what other headers of the library declare, so `#include <nlohmann/json.hpp>` is enough, and an unused include of these three is not reported
- Names: types in `CamelCase`, everything else in `lower_case`, private members with a trailing underscore, macros in `UPPER_CASE`

Every source file and header in the repository belongs to a target, or the configure step fails. Headers are listed in a `FILE_SET`. Each is compiled on its own, so it includes what it needs and its functions count for coverage even when nothing includes it. A file that only another platform builds is named once with `built_elsewhere(src/device_windows.cpp)`.

`// NOLINT` only with the name of the check and a reason: `// NOLINTNEXTLINE(cppcoreguidelines-pro-type-const-cast): the C interface takes no const`. `make lint` refuses any other form.

On Windows `make lint` compiles with `/analyze` only. Formatting and clang-tidy run on Linux and macOS.

## Hardening

All of it is in `cmake/strict.cmake` and applies to dependencies built in the project too. What only makes sense with the optimizer is on in release builds alone:

- The checked modes of the standard library, release included: the libc++ hardening mode, `_GLIBCXX_ASSERTIONS` and `_MSVC_STL_HARDENING`. An index out of range stops the program instead of corrupting memory.
- Linux and macOS: the options of the [OpenSSF compiler guide](https://best.openssf.org/Compiler-Hardening-Guides/Compiler-Options-Hardening-Guide-for-C-and-C++.html) that the platform supports. Left out is `-Wl,-z,nodlopen`, because a plugin has to be loadable.
- Windows: `/guard:cf`, and on x86-64 `/guard:ehcont` and `/CETCOMPAT`.

An option that a measured hot path cannot afford is turned off for that target, with the number in `CONTRIBUTING.md`.

## Layout

| Size | Layout |
|---|---|
| Tool | A library target with the logic: `include/<name>/` for its headers, listed in a `FILE_SET`, `src/` for the rest. `src/main.cpp` only reads arguments and calls it. `tests/` holds the unit tests and the tests that run the built binary |
| Application | Library targets by feature, each a directory with its own `CMakeLists.txt`, `include/`, `src/` and `tests/`. One executable target on top |
| Product | `libs/<name>-core` without I/O, further libraries per component, `apps/<name>` per binary. Dependencies between targets point inward and are `PRIVATE` unless a header exposes them |

A library removes `src/main.cpp`, its executable target and the tests that run it. Everything else stays, and the release ships the bill of materials only. Users fetch it by commit, so its tests are off when it is not the top level project.

One namespace per library, named like the project. Headers use `#pragma once`. No `using namespace` in a header.

## Errors

- A failure the caller can handle is a value: `std::expected<T, Error>`, with one error type per boundary. `std::optional` is for absence, not for failure.
- An exception from the standard library or a dependency is caught where it is thrown and turned into such a value.
- An exception that reaches `main` is a bug. `main` does not catch it: the program terminates and the crash report shows where it was thrown.
- Nothing throws out of a destructor, a move operation, a `noexcept` function or across a C interface. clang-tidy checks the first three.
- Output goes through `std::print` to a stream that `main` flushes and checks at the end, as in the template. Without a stream `std::print` throws when the output is closed, and a full disk goes unnoticed. A closed pipe ends the program through `SIGPIPE`, quietly.
- Every `[[nodiscard]]` result is used. Functions that return a value or an error are `[[nodiscard]]`.

## Memory and ownership

C++ has no `unsafe` to forbid, so these rules carry the weight. See [security.md](security.md#memory-safety).

- No `new`, `delete`, `malloc` or `free`. Values first, then `std::unique_ptr`. `std::shared_ptr` only where ownership is really shared.
- Raw pointers and references never own. `std::span` and `std::string_view` are parameters, not members: a view must not outlive what it points into.
- Rule of zero. A class that manages a resource does only that, and defines or deletes all five special members.
- No C arrays, no pointer arithmetic, no C style casts, no `const_cast`. `std::array`, `std::span` and `std::bit_cast` cover it.
- `reinterpret_cast` and calls into C interfaces live in one module named for what it wraps, behind a safe interface, with a comment on each use stating why it is valid.
- Integer conversions are explicit and checked: `std::in_range`, `std::cmp_less`, or a narrowing function that fails.
- No global mutable state and no static objects with constructors that depend on each other.
- Every test runs under AddressSanitizer and UndefinedBehaviorSanitizer, on Windows under AddressSanitizer. A parser of untrusted input is fuzzed. See [Tests](#tests).

## Concurrency and real time code

- `std::jthread` with a `std::stop_token`. A thread is never detached.
- Locks through `std::scoped_lock`, never `lock` and `unlock` by hand. A mutex lives next to the data it guards, in the same class.
- Shared state has one owner. Prefer a queue between threads over shared objects.
- A project with threads runs its tests under ThreadSanitizer too: `make test-thread`. With `test: test-thread` in `project.mk` it is part of `make check` and of CI. It does nothing on Windows.
- A class with a mutex annotates what the mutex guards, and `-Wthread-safety` checks it.

Code on an audio or render thread follows [architecture.md](architecture.md#real-time-code). In C++ that means:

- Functions on that thread are declared `noexcept [[clang::nonblocking]]`. `-Wfunction-effects` then rejects a call to anything that may block, at compile time.
- Their tests run under RealtimeSanitizer: `make test-realtime`, on in CI with `test: test-realtime` in `project.mk`. It fails on an allocation, a lock or a blocking system call inside such a function, also in code the compiler could not see. It uses Clang of LLVM on Linux and macOS and does nothing on Windows.
- No exceptions, no `std::function`, no `std::shared_ptr` that could release there, no `std::mutex`. Atomics and a preallocated single producer single consumer queue cross the thread boundary.
- Denormals are flushed to zero by a guard object for the length of the callback.

## Dependencies

- Dependencies are fetched by CMake `FetchContent` from a git repository at a full commit hash, with `SYSTEM` and `EXCLUDE_FROM_ALL`. The configure step refuses a branch, a tag or an archive, also in a dependency of a dependency. Declare that one in the project first, at a commit.
- They build inside the project with its compiler, flags and sanitizers. That is why there is no package manager: a library built elsewhere without the sanitizers gives false reports and missed ones.
- There is no lockfile. The hashes in the CMake files are the lock: git verifies the content against them, and `make lock` does nothing.
- Turn off the tests, tools and install rules of a dependency with its own options, before `FetchContent_MakeAvailable`.
- `make audit` hands every commit that was checked out, submodules included, to `osv-scanner`, which fails on a known vulnerability. OSV records vulnerabilities in C and C++ code by upstream commit, so this is a real check, limited to the projects OSV has commit ranges for. It does not see code copied into a dependency or libraries of the system.
- A vulnerability without a fixed release that does not reach the project goes into `osv-scanner.toml` with `id`, `reason` and an `ignoreUntil` date at most three months away.
- Dependabot has no ecosystem for `FetchContent`. Dependencies are updated by hand: change the hash to a release that is at least seven days old, read the changes in between, run `make check`. Do it in the dependencies pass before each release. GoogleTest is pinned in `cmake/testing.cmake` and moves with the template, like the tools and the actions.
- `make audit` compares every dependency that ships, submodules included, with a record against the list in [dependencies.md](dependencies.md#licenses). Read the license of a new dependency and record it in `.github/licenses.json`, with the hash that `make audit` prints. An update with the same license text passes by itself. A changed text, a license that is not on the list and an entry that is no longer needed fail. Code that was copied into a dependency is not seen: look for it when adding one.
- C++ has no public registry, so this is an exception to "no git dependencies" there, as in Swift.
- A library of the platform comes through `find_package`, and its package goes into `PACKAGES`.

## Preferred libraries

The standard library first: `std::format` and `std::print` (output), `std::expected` (errors), `std::filesystem` (paths), `std::chrono` (time), `std::from_chars` (number parsing). Beyond it: GoogleTest (tests), Google Benchmark (benchmarks), libFuzzer (fuzzing, part of LLVM), CLI11 (arguments), spdlog (logging), nlohmann/json (JSON).

## Tests

- GoogleTest, run through CTest. `make test` uses the `dev` preset: a debug build with the sanitizers and coverage.
- Coverage is the source based coverage of LLVM over every object file of the project outside `tests/`, `fuzz/` and `benchmarks/`, so a file no test touches counts as uncovered. A template that nothing instantiates has no code and does not count. On Windows there is no coverage floor.
- A parser gets a fuzz target. Create `fuzz/<name>.cpp` with `LLVMFuzzerTestOneInput`, a directory `fuzz/corpus/<name>` with a few valid inputs, and `fuzz/CMakeLists.txt`, added next to `tests` in `CMakeLists.txt`:

```cmake
add_fuzz_test(parse_fuzz SOURCES parse_fuzz.cpp LIBRARIES example_core CORPUS corpus/parse_fuzz)
```

- `make fuzz` runs every target for `FUZZ_SECONDS`, 60 by default, and leaves a failing input in `build/fuzz`. Add that input to the corpus with the fix: `make test` replays the corpus on Linux. The harness uses the result of the call, or the optimizer removes the bug with the call.
- In a local Docker container ThreadSanitizer only starts with `--security-opt seccomp=unconfined`.

## Performance

- Release builds use the `release` preset: full optimization with link time optimization, and the checked standard library stays on.
- Measure with Google Benchmark before and after. Keep the benchmark in the repository.
- No `-ffast-math`. It changes results and removes the handling of NaN and infinity.
- Pass views and small types by value, move into sinks, reserve what will be filled. Fix the algorithm before reaching for intrinsics.

## Release

Archives for Linux (x86-64 and ARM64), macOS (universal) and Windows (x86-64 and ARM64) on the GitHub release, named `<name>-<tag>-<os>-<arch>`, for example `template-cpp-v0.1.0-macos-universal.tar.gz`. Each is built on its own platform and tested there before it is uploaded. The archive holds what `cmake --install` produces, with the executables at the top, so a project that ships more files adds `install` rules. A project without an executable ships no archive. The checks run on Linux, macOS and Windows before the build.

| Platform | Oldest system |
|---|---|
| Linux | glibc 2.35: Ubuntu 22.04, Debian 12, Fedora 36, RHEL 10. Built in an Ubuntu 22.04 container with libc++ linked statically, so only the C library of the system is used |
| macOS | 15, set by `CMAKE_OSX_DEPLOYMENT_TARGET` in `CMakeLists.txt` |
| Windows | 10, with the runtime linked statically |

The C library is not linked statically: it is LGPL, and a static program cannot load plugins or audio drivers. The binaries do not run on musl distributions such as Alpine.

`make sbom` lists the dependencies that a build without tests fetches, submodules included, with their exact commits. It names no licenses, and marks itself incomplete because CMake does not know the compiler runtime, libraries of the system or code copied into a dependency.

C++ has no registry, so there is no `PUBLISH` step.

The version is the `VERSION` of `project()` in `CMakeLists.txt`. The release fails unless it equals the tag up to the first hyphen.
