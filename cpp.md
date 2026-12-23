# C++

## Toolchain

- C++23 without compiler extensions. CMake 4.2 or newer with the presets in `CMakePresets.json`, and Ninja.
- Clang is the reference compiler: LLVM 22, pinned in the `Makefile`. It is the newest LLVM in Ubuntu 26.04 and is installed on the default runner. Lint and tests use it on Linux.
- macOS builds with Apple Clang and Windows with MSVC, so every platform is tested with the compiler and standard library it ships with. clang-format and clang-tidy are those of LLVM 22 on Linux and macOS.
- The `dev` preset is a debug build with warnings as errors, AddressSanitizer, UndefinedBehaviorSanitizer and coverage. `dev-msvc` is the same with what MSVC has: AddressSanitizer. `release` and `release-msvc` build optimized without warnings as errors, so a newer compiler never breaks a build from source.
- `make setup` installs LLVM 22 through apt or Homebrew and downloads `osv-scanner` into `build/tools` at the version and checksum pinned in the `Makefile`.
- Tests use GoogleTest and run through CTest. Coverage is the source based coverage of LLVM. It counts the lines outside `tests/`, also those reached through the binary that a test runs.
- On Windows `make lint` compiles only and `make test` has no coverage floor. Formatting, clang-tidy and coverage are checked on Linux and macOS.

## Lints

The template sets these, and any finding fails `make lint`:

- `-Wall -Wextra -Wpedantic -Wconversion -Wsign-conversion -Wshadow -Wold-style-cast -Wcast-align -Wcast-qual -Wnon-virtual-dtor -Woverloaded-virtual -Wnull-dereference -Wdouble-promotion -Wformat=2 -Wimplicit-fallthrough -Wundef -Wextra-semi`. On MSVC `/W4 /permissive-` and the matching conversion warnings
- clang-tidy with every check of `bugprone`, `cert`, `clang-analyzer`, `concurrency`, `cppcoreguidelines`, `misc`, `modernize`, `performance`, `portability` and `readability`
- Four checks are off: `bugprone-easily-swappable-parameters` and `readability-identifier-length` report more noise than defects, `modernize-use-trailing-return-type` is a matter of taste, and `portability-avoid-pragma-once` because headers use `#pragma once`
- `misc-include-cleaner` is the unused dependency check: a file includes exactly what it uses
- Names: types in `CamelCase`, everything else in `lower_case`, private members with a trailing underscore, macros in `UPPER_CASE`
- The checked modes of the standard library in every build, release too: `_GLIBCXX_ASSERTIONS`, the libc++ hardening mode and `_MSVC_STL_HARDENING`. An index out of range stops the program instead of corrupting memory

Targets get all of this by linking the `strict` interface library. `// NOLINT` only with the name of the check and a reason.

## Layout

| Size | Layout |
|---|---|
| Tool | A library target with the logic: `include/<name>/` for its headers, `src/` for the rest. `src/main.cpp` only reads arguments and calls it. `tests/` holds the unit tests and the tests that run the built binary |
| Application | Library targets by feature, each a directory with its own `CMakeLists.txt`, `include/`, `src/` and `tests/`. One executable target on top |
| Product | `libs/<name>-core` without I/O, further libraries per component, `apps/<name>` per binary. Dependencies between targets point inward and are `PRIVATE` unless a header exposes them |

One namespace per library, named like the project. Headers use `#pragma once`. No `using namespace` in a header.

## Errors

- A failure the caller can handle is a value: `std::expected<T, Error>`, with one error type per boundary. `std::optional` is for absence, not for failure.
- An exception from the standard library or a dependency is caught where it is thrown and turned into such a value.
- An exception that reaches `main` is a bug. `main` does not catch it: the program terminates and the crash report shows where it was thrown.
- Nothing throws out of a destructor, a move operation, a `noexcept` function or across a C interface. clang-tidy checks the first three.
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
- Every test runs under the sanitizers. A parser of untrusted input is fuzzed with libFuzzer under the same sanitizers.

## Concurrency and real time code

- `std::jthread` with a `std::stop_token`. A thread is never detached.
- Locks through `std::scoped_lock`, never `lock` and `unlock` by hand. A mutex lives next to the data it guards, in the same class.
- Shared state has one owner. Prefer a queue between threads over shared objects.
- A project with threads adds a preset with `-fsanitize=thread` and runs its tests under it in CI.

Code on an audio or render thread follows [architecture.md](architecture.md#real-time-code). In C++ that means:

- Functions on that thread are declared `[[clang::nonblocking]]`. `-Wfunction-effects` then rejects a call to anything that is not.
- Their tests run under RealtimeSanitizer, `-fsanitize=realtime`, in a preset of their own. It fails on an allocation, a lock or a blocking system call inside such a function. It needs Clang from LLVM, so it runs on Linux.
- No exceptions, no `std::function`, no `std::shared_ptr` that could release there, no `std::mutex`. Atomics and a preallocated single producer single consumer queue cross the thread boundary.
- Denormals are flushed to zero by a guard object for the length of the callback.

## Dependencies

- Dependencies are fetched by CMake `FetchContent` from a git repository at a full commit hash, with `SYSTEM` and `EXCLUDE_FROM_ALL`. Never a branch, a tag or an archive.
- They build inside the project with its compiler, flags and sanitizers. That is why there is no package manager: a library built elsewhere without the sanitizers gives false reports and missed ones.
- There is no lockfile. The hashes in the CMake files are the lock, and `make lock` does nothing.
- `make audit` hands the commits that were checked out to `osv-scanner`, which fails on a known vulnerability. OSV records vulnerabilities in C and C++ code by upstream commit, so this is a real check, limited to the projects OSV has commit ranges for.
- Dependabot has no ecosystem for `FetchContent`. It updates the actions only. Dependencies are updated by hand: change the hash, read the changes in between, run `make check`. Do it in the dependencies pass before each release.
- No tool checks licenses. Check against the allow list in [dependencies.md](dependencies.md#licenses) when adding one.
- This is the one exception to "no git dependencies" there: C++ has no public registry to take them from.
- A library of the platform comes through `find_package`. On Linux its package goes into the `packages` input of the workflow.

## Preferred libraries

The standard library first: `std::format` and `std::print` (output), `std::expected` (errors), `std::filesystem` (paths), `std::chrono` (time), `std::from_chars` (number parsing). Beyond it: GoogleTest (tests), Google Benchmark (benchmarks), libFuzzer (fuzzing, part of LLVM), CLI11 (arguments), spdlog (logging), nlohmann/json (JSON).

## Performance

- Release builds use the `release` preset: full optimization with link time optimization, and the checked standard library stays on.
- Measure with Google Benchmark before and after. Keep the benchmark in the repository.
- No `-ffast-math`. It changes results and removes the handling of NaN and infinity.
- Pass views and small types by value, move into sinks, reserve what will be filled. Fix the algorithm before reaching for intrinsics.

## Release

Optimized binaries for Linux on x86-64, macOS on arm64 and Windows on x86-64 on the GitHub release, each built on its own platform and tested there before it is uploaded: with Clang on Linux, Apple Clang on macOS, and MSVC with the static runtime on Windows. The archive is what `cmake --install` produces, so a project that ships more files adds `install` rules.

C++ has no registry, so there is no `PUBLISH` step.

The version is the `VERSION` of `project()` in `CMakeLists.txt`. The release fails unless it equals the tag.
