# Go

## Toolchain

- Stable Go. `.go-version` pins the exact release, for `make` and for CI. It moves in the template and reaches a project through the sync. Dependabot does not know it, so in the template it is moved by hand.
- The `go` line in `go.mod` is the oldest Go that builds the module, and belongs to the project. A `toolchain` line is a second pin, and `make lint` rejects it.
- `go.sum` is committed once there is a dependency. `make lint` fails when `go mod tidy` would change anything, which also finds an unused dependency.
- `make setup` builds `golangci-lint`, `govulncheck` and `cyclonedx-gomod` into `.tools` at the versions pinned in the `Makefile`. `make check` also needs `jq`.
- The `Makefile` ignores the Go settings of the machine. Modules come from `proxy.golang.org` only, never straight from a repository, and are checked against `sum.golang.org`. No make target but `make lock` changes `go.mod` or `go.sum`.
- Tests run with the race detector and in random order. Coverage counts statements in every package, also in one without a test, and also those reached through a binary that a test builds.

## Lints

The template sets these in `.golangci.yml`, and any finding fails `make lint`:

- A fixed list of linters, among them `errcheck`, `govet`, `staticcheck`, `gosec`, `revive`, `gocritic`, `wrapcheck`, `err113`, `exhaustive` and `mnd`
- `gofumpt` and `gci` as formatters
- No package level variables, no `init` functions
- Tests in a `_test` package that call `t.Parallel()`
- No `TODO` comments
- `//nolint` only with the linter named and a reason

`make lint` fails when a package that a command imports has cgo code for a platform in `PLATFORMS`: the release is built without cgo, and such a package then ships a stub or loses a function. A package that works without cgo is named in `WITHOUT_CGO` in `project.mk`, after a build with `CGO_ENABLED=0` ran what uses it, as in `WITHOUT_CGO := github.com/prometheus/client_golang/prometheus`. What it loses goes into `CONTRIBUTING.md`.

Vet and the linters run once for Linux, macOS and Windows each, so a file for another system is checked too. The systems follow from `PLATFORMS` in the `Makefile`, which a project can set in `project.mk`.

`gosec` G204 is off in test files, because they run the built binary.

## Layout

| Size | Layout |
|---|---|
| Tool | `cmd/<name>/main.go` only reads arguments and calls the logic, which sits in packages under `internal/` |
| Application | Packages by feature under `internal/`, tests of the built binary beside `main.go` |
| Product | One module, one directory under `cmd/` per binary, components under `internal/`. A public package only where another module imports it |

A repository holds one module. `./...` stops at a second `go.mod`, so nothing would check the code below it: `make lint` fails on one without its own `Makefile`. With one, it is a second stack, see [templates.md](templates.md#two-stacks-in-one-repository). The tag of the repository is not the version of such a module.

A package is named for what it provides, in one lowercase word. No `util`, `common` or `helpers`.

## Errors

- Wrap with `fmt.Errorf` and `%w`, adding what was being done. Callers test with `errors.Is` and `errors.As`.
- A package exports sentinel errors or error types for the cases a caller handles.
- Every returned error is checked, also from `Close` and from writes.
- `panic` is for bugs. `os.Exit` and `log.Fatal` appear only in `main`.
- Tests that start the built program start one at a time, through `run` in the sample. Every copy writes its coverage to the same file, and on Windows two at once fail.
- On Unix, Go ends a program that writes to a closed stdout with SIGPIPE, which is what a shell expects. On Windows the write returns an error, and `closedPipe` in the template turns it into a quiet end.
- The `flag` package exits by itself and writes help to stderr. Use a `FlagSet` with `ContinueOnError`, as the template does, to get the streams and exit codes of [interface.md](interface.md#command-line).

## Concurrency

- Every goroutine has an owner that waits for it: `sync.WaitGroup.Go` or `errgroup`.
- `context.Context` is the first parameter of anything that blocks. It is never stored in a struct.
- Shared state has one owner. The sender closes a channel.
- Tests call `t.Parallel()`, so the race detector sees them run together.

## Dependencies

- Add one with `go get <module>@<version>` and then `make lock`. Go has no setting that holds back a young release, so `make lock` fails on a version that is less than seven days old. Go knows the date of the commit, not of the release: a new tag on an old commit passes. A fix that cannot wait goes in with `make lock COOLDOWN=0`.
- CI does not repeat that check, because a security update must be able to merge on its first day. Dependabot waits seven days for every other update.
- `make audit` fails when a package that is imported, tests and the standard library included, has a known vulnerability, whether or not the vulnerable function is called. When there is no fixed version and the function is not called, `SCAN := symbol` in `project.mk` limits the check to what is called. The reason goes into `CONTRIBUTING.md`.
- `make audit` also reads the license of every module that ships from its files, and fails when it is not on the list or cannot be read. It reports one license per module, the best match: look at the files of a module that has more than one, because a short GPL notice beside a full MIT text reads as MIT. A module whose license cannot be read is recorded after reading it at the source, in `.github/licenses.json` under the exact version, as in `{"example.com/name@v1.2.3": "MIT"}`. The record is checked against the same list, an update asks for a new look, and an entry that is not needed fails.
- `replace` is rejected.

## Preferred packages

The standard library first: `flag` (arguments), `log/slog` (logging), `net/http` (HTTP), `encoding/json` (serialization), `database/sql` (storage), `testing` (fuzzing and benchmarks), `testing/synctest` (time in tests). Beyond it: `golang.org/x/sync/errgroup` (goroutine groups), `modernc.org/sqlite` (local storage without cgo), `github.com/spf13/cobra` (subcommands), `pgregory.net/rapid` (property tests).

## Performance

- Release builds use `make build`: static, without cgo, paths trimmed, symbols stripped.
- Measure with a benchmark and compare runs with `benchstat`. Keep the benchmark in the repository.
- Do not reach for `unsafe` or cgo for speed. Find the hot spot with `pprof` and fix the allocations.

## Release

One archive per platform on the GitHub release, for Linux, macOS and Windows on x86-64 and ARM64, named as in [templates.md](templates.md#releaseyml). Each holds every command under `cmd/`, static and without cgo. All are cross compiled in one job, after the checks ran on Linux, macOS and Windows. A library without `cmd/` ships the bill of materials only.

The version is the tag, and `go.mod` carries only the major version, as the `/vN` suffix of the module path from v2 on. A release changes no file. It fails when the tag is not a full version such as `v1.2.3` or `v1.2.3-rc.1`, when its major version does not fit the module path, or when the version that Go stamped into a binary is not the tag. `--version` prints that stamp.

Go has no registry to publish to, so there is no `PUBLISH` step: the module proxy serves a public tag, and keeps it for good.
