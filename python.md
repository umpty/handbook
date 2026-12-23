# Python

## Toolchain

- uv for environments, dependencies and builds. `uv.lock` is committed.
- Python 3.12 or newer, pinned in `.python-version`.
- ruff formats and lints, mypy checks types in strict mode, pytest runs tests with a coverage floor.

## Types

- Every function is fully annotated, tests included. mypy strict passes without `type: ignore`.
- A `type: ignore` is allowed only with an error code and a reason on the same line.
- No `Any` in public interfaces.
- Data that crosses a boundary (files, network, user input) is parsed into typed objects at the boundary: dataclasses for internal data, a validating model for untrusted data.

## Layout

| Size | Layout |
|---|---|
| Tool | One package directory, `cli.py` for the entry point, logic in its own modules |
| Application | Sub packages by feature, `tests/` mirrors the package |

The package ships `py.typed`. Entry points are declared in `[project.scripts]`.

## Idioms

- `pathlib` for paths, `subprocess.run` with a list and never `shell=True`, `datetime` always with a timezone.
- Context managers for everything that must be closed.
- Exceptions: raise specific types, catch specific types. Never a bare `except`, never `except Exception: pass`.
- No mutable default arguments, no module level state, no work at import time.
- Standard library first. A dependency has to earn its place.

## Preferred packages

`argparse` or `typer` (arguments), `httpx` (HTTP), `pydantic` (validation of untrusted data), `structlog` or `logging` (logging), `hypothesis` (property tests).

## Performance

Python is chosen where speed is not the point. If a profile shows a hot spot, fix the algorithm first. If that is not enough, that part belongs in Rust.

## Release

A wheel and a source distribution on the GitHub release. With `PUBLISH` set, they go to PyPI.
