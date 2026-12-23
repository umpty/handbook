# Templates

A template is a repository named `template-<stack>` that a new project is created from. Every template meets this contract, so every project behaves the same whatever it is written in.

## Files

| File | Purpose |
|---|---|
| `README.md` | Opens with the logo, then `# template-<stack>`, then `Starting point for umpty <Language> projects.` The shape from [writing.md](writing.md#readme) |
| `LICENSE` | MIT |
| `CONTRIBUTING.md` | Points to this handbook, names `make check`, lists what must be installed |
| `Makefile` | The targets below |
| `.editorconfig`, `.gitignore` | |
| `.github/logo.svg` | The umpty mark, replaced per project |
| `.github/dependabot.yml` | Weekly grouped updates with a seven day cooldown for the package ecosystem and for `github-actions`, ignoring `umpty/*` |
| `.github/workflows/ci.yml` | Calls `repo.yml` and the language workflow from `umpty/.github` on push to `main`, on pull requests and weekly |
| `.github/workflows/release.yml` | Runs on a `v*` tag. See below |
| `.github/managed` | The paths the template owns, one per line. `scripts/sync-project` overwrites exactly these in a project |
| The manifest and lockfile of the language | Lockfile committed |
| Sample code | A `greet` function, a thin entry point, a unit test and a test through the real entry point. Small enough to delete, complete enough to show the layout |

Configuration files carry no comments.

## Make targets

| Target | Does |
|---|---|
| `make setup` | Installs everything `make check` needs beyond the toolchain. Safe to run twice |
| `make fmt` | Formats in place |
| `make lint` | Format check, linter with warnings as errors, type check or compile, unused dependency check where a tool exists |
| `make test` | Tests with a line coverage floor of 90 percent |
| `make audit` | Fails on a known vulnerability in a dependency |
| `make lock` | Regenerates the lockfile |
| `make check` | `lint`, `test`, `audit` |

The strictest settings a language offers are on by default. A project relaxes one only with a reason in `CONTRIBUTING.md`.

## Names

The template name appears in these forms only, so a rename is mechanical. For `template-go`:

| Form | Example |
|---|---|
| kebab | `template-go` |
| snake | `template_go` |
| Pascal | `TemplateGo` |
| camel | `templateGo` |
| flat | `templatego` |

The description appears only as `Starting point for umpty <Language> projects`.

## Language workflow

`umpty/.github/.github/workflows/<stack>.yml` is a reusable workflow with the inputs `os`, `directory` and `packages`. It checks out the code, sets up the toolchain, then runs `make setup`, `make lint`, `make test` and `make audit`. All logic lives in the Makefile, so the same commands run on a laptop.

Third party actions are pinned to a commit with the version as a trailing comment.

## Release workflow

On a `v*` tag `release.yml`:

1. Runs the language workflow.
2. Fails if the tag does not match the version in the manifest.
3. Builds the artifacts users install.
4. Attaches a build attestation when the repository is public.
5. Creates the GitHub release with generated notes and the artifacts.
6. Publishes to the registry of the language through trusted publishing when the repository variable `PUBLISH` is `true`.

## Adding a template

1. Build it to this contract with `template-rust` as the reference.
2. Add the language workflow to `umpty/.github`.
3. Add `<stack>.md` to this handbook.
4. Prove it: CI green, a trial release that produces the artifacts, and `scripts/rename-project` on a copy followed by a passing `make check`.
