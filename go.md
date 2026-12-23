# Go

## Toolchain

- Stable Go, pinned in `go.mod`: the `go` line sets the language version, the `toolchain` line the exact release.
- `go.sum` is committed once there is a dependency. `make lint` fails when `go mod tidy` would change anything.
- `make check` needs `golangci-lint` and `govulncheck`. `make setup` builds them into `.tools` at the versions pinned in the `Makefile`.
- Tests run with the race detector and in random order. Coverage counts statements, also those reached through a binary that a test builds.

## Lints

The template sets these in `.golangci.yml`, and any finding fails `make lint`:

- A fixed list of linters, among them `errcheck`, `govet`, `staticcheck`, `gosec`, `revive`, `gocritic`, `wrapcheck`, `err113`, `exhaustive` and `mnd`
- `gofumpt` and `gci` as formatters
- No package level variables, no `init` functions
- Tests in a `_test` package
- `//nolint` only with the linter named and a reason

`gosec` G204 is off in test files, because they run the built binary.

## Layout

| Size | Layout |
|---|---|
| Tool | `cmd/<name>/main.go` only reads arguments and calls the logic, which sits in packages under `internal/` |
| Application | Packages by feature under `internal/`, tests of the built binary beside `main.go` |
| Product | One module, one directory under `cmd/` per binary, components under `internal/`. A public package only where another module imports it |

A package is named for what it provides, in one lowercase word. No `util`, `common` or `helpers`.

## Errors

- Wrap with `fmt.Errorf` and `%w`, adding what was being done. Callers test with `errors.Is` and `errors.As`.
- A package exports sentinel errors or error types for the cases a caller handles.
- Every returned error is checked, also from `Close` and from writes.
- `panic` is for bugs. `os.Exit` and `log.Fatal` appear only in `main`.

## Concurrency

- Every goroutine has an owner that waits for it: `sync.WaitGroup.Go` or `errgroup`.
- `context.Context` is the first parameter of anything that blocks. It is never stored in a struct.
- Shared state has one owner. The sender closes a channel.
- Tests call `t.Parallel()`, so the race detector sees them run together.

## Preferred packages

The standard library first: `flag` (arguments), `log/slog` (logging), `net/http` (HTTP), `encoding/json` (serialization), `database/sql` (storage), `testing` (fuzzing and benchmarks), `testing/synctest` (time in tests). Beyond it: `golang.org/x/sync/errgroup` (goroutine groups), `modernc.org/sqlite` (local storage without cgo), `github.com/spf13/cobra` (subcommands), `pgregory.net/rapid` (property tests).

## Performance

- Release builds use `make build`: static, without cgo, paths trimmed, symbols stripped.
- Measure with a benchmark and compare runs with `benchstat`. Keep the benchmark in the repository.
- Do not reach for `unsafe` or cgo for speed. Find the hot spot with `pprof` and fix the allocations.

## Release

Static binaries for Linux, macOS and Windows on amd64 and arm64 on the GitHub release, cross compiled in one job. Go has no registry to publish to, so there is no `PUBLISH` step: the tag is the release, and the module proxy serves a public tag.

The version is the tag. `go.mod` carries only the major version, as the `/vN` suffix of the module path from v2 on. The toolchain stamps the tag into the binary, readable with `debug.ReadBuildInfo`, and the release fails unless that stamp equals the tag.
