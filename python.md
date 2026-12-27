# Python

## Toolchain

- uv 0.13.7 or newer, the version Dependabot runs, for environments, dependencies and builds. `uv.lock` is committed, and uv does not lock a release that is less than seven days old.
- The newest Python with bugfix support, pinned in `.python-version`. `requires-python` names the same version, because that is the one CI runs.
- ruff formats and lints, mypy checks types, pytest runs tests with a coverage floor, deptry finds unused and undeclared dependencies, pip-audit checks for vulnerabilities.
- `make audit` also checks the license of everything that ships. It reads what the package says about itself, so look at the license when adding one. A package without a license in its data, or with one that is only free text, fails. Read it at the source, then record it in `.github/licenses.json` under the exact version, as in `{"peewee@4.0.1": "MIT"}`. The record is checked against the same list, an update asks for a new look, and an entry that is not needed fails.
- Their settings live in `ruff.toml`, `mypy.ini`, `pytest.toml` and `.coveragerc`, which the template owns.

## Types

- Every function is fully annotated, tests included. mypy runs in strict mode with unreachable code and redundant expressions as errors.
- A `type: ignore` is allowed only with an error code and a reason on the same line. The checks reject a bare one.
- No `Any` in public interfaces.
- Data that crosses a boundary (files, network, user input) is parsed into typed objects at the boundary: dataclasses for internal data, a validating model for untrusted data.

## Layout

| Size | Layout |
|---|---|
| Tool | `src/<package>/` with `cli.py` for the entry point and the logic in its own modules, `tests/` beside `src/` |
| Application | Sub packages by feature, `tests/` mirrors the package |

The package ships `py.typed`. Entry points are declared in `[project.scripts]`, and at least one test runs the installed script.

## Idioms

- `pathlib` for paths, `subprocess.run` with a list and never `shell=True`, `datetime` always with a timezone.
- Context managers for everything that must be closed.
- Exceptions: raise specific types, catch specific types. Never a bare `except`, never `except Exception: pass`.
- No mutable default arguments, no module level state, no work at import time.
- `argparse` parsers set `allow_abbrev=False`.
- A command line program treats a closed pipe as the end of output and exits quietly. Windows reports it as `EINVAL` and not as `BrokenPipeError`: `cli.py` in the template handles both.
- Standard library first. A dependency has to earn its place.

Three lint rules are off on purpose: the two that reject every `subprocess.run` with a list, which is the form required here, and the one that rejects a message built inside `raise`.

## Preferred packages

`argparse` or `typer` (arguments), `httpx` (HTTP), `pydantic` (validation of untrusted data), `structlog` or `logging` (logging), `hypothesis` (property tests), `atheris` (fuzzing, once it supports the pinned Python; until then `hypothesis`).

## Performance

Python is chosen where speed is not the point. If a profile shows a hot spot, fix the algorithm first. If that is not enough, that part belongs in Rust.

## Release

A wheel and a source distribution on the GitHub release. With `PUBLISH` set to `true`, they go to PyPI. See [releases.md](releases.md#publishing-to-a-registry).

A prerelease tag uses the spelling of the Python version: `v1.0.0rc1`, not `v1.0.0-rc.1`.
