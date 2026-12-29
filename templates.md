# Templates

A template is a repository named `template-<stack>` that a new project is copied from. Every template meets this contract, so every project behaves the same whatever it is written in.

## Files

| File | Purpose |
|---|---|
| `README.md` | Opens with the logo, then `# template-<stack>`, then `Starting point for umpty <Language> projects.` The shape from [writing.md](writing.md#readme) |
| `LICENSE` | MIT |
| `CONTRIBUTING.md` | Points to this handbook, names `make check`, lists what must be installed. A project records its deviations here |
| `Makefile` | The targets below |
| `.editorconfig`, `.gitignore` | |
| `.github/logo.svg` | The umpty mark, replaced per project |
| `.github/dependabot.yml` | Weekly updates with a seven day cooldown for the package ecosystem, the toolchain where Dependabot knows it, and `github-actions`, ignoring `umpty/*`. Two groups: `minor` for minor and patch updates, `security` for security updates. A major update is a pull request of its own |
| `.github/workflows/ci.yml` | See below |
| `.github/workflows/release.yml` | See below |
| `.github/workflows/scan.yml` | Only in `swift`, `kotlin`, `php` and `php-app`. Code scanning where the default setup of GitHub does not read the language. See [security.md](security.md#code-scanning) |
| `.github/managed` | The paths the template owns, one per line |
| `.github/platforms` | The runners of the systems the project supports, one per line. Belongs to the project |
| `.github/packages` | Only when needed: the system packages a build on Linux takes, one per line. They are installed in the check and in the release. Belongs to the project. C++ uses `PACKAGES` in `project.mk` instead |
| The manifest and lockfile of the language | Lockfile committed |
| Sample code | A `greet` function, a thin entry point, a unit test and a test through the real entry point. Small enough to delete, complete enough to show the layout |

Configuration files carry no comments.

## Managed files

A project does not edit the paths in `.github/managed`. `scripts/sync-project` overwrites them with the current template, and removes a managed path that the template dropped.

- Settings that define the standard live in a managed file wherever the tool accepts one: lint, type check and test configuration, the toolchain pin, the workflows, the `Makefile`.
- The manifest, the lockfile (except those of `build-logic` in Kotlin), the sample code, `README.md` and `CONTRIBUTING.md` belong to the project and are never managed.
- A project that must change a managed path lists it in `.github/unmanaged`, one path per line, and gives the reason in `CONTRIBUTING.md`. The sync skips it.
- Project specific make targets and variables go in `project.mk`, which the `Makefile` includes last.
- `.github/template` in a project names the stack it came from. `scripts/new-project` writes it.
- `.gitignore` is not managed, but the sync adds the lines that the template has and the project lacks.
- A managed file never contains the description of the project.
- The pins of actions and of the toolchain move in the template and reach a project through the sync. In a project Dependabot opens pull requests for packages only: the rename sets `open-pull-requests-limit: 0` on the other ecosystems, which leaves security updates on. A project that takes over a workflow also takes over `.github/dependabot.yml` and removes that line for `github-actions`.

## Two stacks in one repository

The root holds the main stack and is the one that is synced. The second part lives in its own directory, copied from its template with its own `Makefile` and without `.github/`, except the files in there that it uses: those for licenses, and in `web` the logo and the browser rules (`browser.grit`, `browser.ts`). The project then takes over `ci.yml`, `release.yml` and `.github/dependabot.yml`:

- `ci.yml` calls the workflow of the second stack with `directory` set, as one more job that `gate` needs.
- `release.yml` calls it the same way before the build.
- `.github/dependabot.yml` gets an entry for the second package ecosystem in that directory.
- `make check` at the root runs the check of both, through `project.mk`.

## Make targets

| Target | Does |
|---|---|
| `make setup` | Installs everything `make check` needs beyond the toolchain. Safe to run twice, fast when nothing is missing |
| `make fmt` | Formats in place and applies safe fixes |
| `make lint` | Format check, linter with warnings as errors, type check or compile, unused dependency check where a tool exists |
| `make test` | Tests with a line coverage floor of `COVERAGE`, 90 by default |
| `make audit` | Fails on a known vulnerability in a dependency, and on a runtime dependency whose license is not on the list in [dependencies.md](dependencies.md#licenses). Where the bill of materials holds licenses, `.github/licenses.jq` of `template-ts` checks it |
| `make lock` | Brings the lockfile in line with the manifest. Never upgrades a dependency that is already locked |
| `make build` | Builds what a release ships, into the place the release workflow reads |
| `make sbom` | Writes a CycloneDX bill of materials of the locked runtime dependencies, as `<name>.cdx.json`, where the release reads it |
| `make notices` | Writes `NOTICES`: the name, version, license and full texts of everything of others inside the shipped program. Only in the stacks that ship a program: Rust, Go, C++, C#, Swift, Kotlin |
| `make check` | `lint`, `test`, `audit` |

The strictest settings a language offers are on by default. New releases of dependencies are not picked up until they are seven days old, through the setting of the package manager where it has one.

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

No formatting or lint result may depend on the length of the name.

## Language workflow

`umpty/.github/.github/workflows/<stack>.yml` is a reusable workflow with the inputs `os`, `directory` and `packages`. It checks out the code, sets up the toolchain, then runs `make setup`, `make lint`, `make test` and `make audit`. All logic lives in the Makefile, so the same commands run on a laptop.

Third party actions are pinned to a commit with the version as a trailing comment. A job that calls a shared workflow never gets more than `contents: read`, except the job of `scan.yml`, which also gets `security-events: write` to upload its results.

## ci.yml

Runs on pushes to `main`, on pull requests and weekly. Three jobs, and `deploy` as a fourth in `web`:

- `repo` calls `repo.yml`: secret scan, lint and audit of the workflows, spelling, text rules, layout.
- `check` calls the language workflow on every system in `.github/platforms`. macOS runners are few and shared by the whole organization, so they are left out on a push to `main`, in the sync and in the updates of Dependabot. Pull requests by people and the weekly run use them. The release of a public project does not check on `macos-latest` again, because its pull request just did, and uses a macOS runner only to build a program for it. A tag pushed by hand has no such pull request: release through a pull request titled `Release vX.Y.Z`. When GitHub has none free, the job is cancelled: `gh run rerun <id> --failed`. A private repository uses Linux only, because the others cost money there, and meets the rest at the release.
- `gate` needs both and fails unless both succeeded. It is the one status check a public repository requires, so its name never changes.

## tag.yml

Runs on every push to `main` and does nothing unless the title of the merged commit starts with `Release v` and a number. It refuses anything that is not exactly `Release vX.Y.Z`, with an optional prerelease, and a pull request that comes from a fork. Then it creates the tag and starts `release.yml` for it.

## release.yml

Runs for a `v*` tag, started by `tag.yml` or by a tag pushed by hand.

1. `repo` with `release: true` and `check` run again. The repository check then also fails on unfilled documents and on the organization logo.
2. `build` has read access only. It fails unless it runs for a tag, the tagged commit is on `main` and the tag matches the version in the manifest, runs `make build` (Rust: `cargo build` per target) and `make sbom` and uploads the result as an artifact. In Go and `php` the tag is the version and the build stamps it into the program. Swift and `php-app` keep the version in a source file, and the build refuses another one.
3. `release` runs no project code. It downloads the artifact, writes `checksums.txt`, attaches a build attestation when the repository is public, and creates the GitHub release with generated notes and all files in one step. A version with anything after the third number becomes a prerelease. For any other version it moves the `release` branch to the tag.
4. `publish` runs only when the repository variable `PUBLISH` is `true`, in the `release` environment, with an identity token and nothing else. It publishes the artifact that was released through trusted publishing. Python and TypeScript take uv and Node there in one exact version that `release.yml` names, uv with its checksum, and check out nothing, so no file of the project has a say. `scripts/outdated` reports when a release of at least seven days old is newer. crates.io takes no built artifact, so Rust checks out the tag there and packages it without running it.

5. `image` runs only when the root holds a `Dockerfile`. It builds the image for x86-64 and ARM64 from the released archives, pushes it to `ghcr.io/umpty/<name>` with the full version, the minor version and `latest`, and attests it. See [blueprints/service.md](blueprints/service.md#distribution).

An archive with programs is named `<name>-<tag>-<os>-<arch>.tar.gz`, or `.zip` for Windows. It builds for the systems in `.github/platforms`: a project that drops one removes that line and nothing else. The os is `linux`, `macos` or `windows`, the arch is `x86_64`, `aarch64` or `universal`. It holds one directory of the same name with the programs, `README.md` and `LICENSE`. Only the programs are installed, so each works as a single file: what it needs is inside it, or it is created on the first start. A program that needs a runtime of its language on the machine (Kotlin, PHP, Python, TypeScript) ships as the page of its language says, and its README has the commands. The installer and the Homebrew formulas rely on this. See [updates.md](updates.md).

Every such archive holds `NOTICES` next to `LICENSE`. `make notices` writes it in the root, where git ignores it: for every component inside the program its name, version, license and full license and notice texts, the runtime and the standard library included where they are embedded. A program without such components gets a file that says so. The target fails when a text cannot be found. Read it at the source and put it in `.github/notices/<name>.txt`, with every character other than letters, digits, `.`, `_` and `-` replaced by `-`. The texts of the runtimes are managed files. `make audit` checks the packages the same way, so a missing text shows before the release.

## Adding a template

1. Build it to this contract with `template-rust` as the reference.
2. Add the language workflow to `umpty/.github`.
3. Add `<stack>.md` to this handbook, the stack to [stack.md](stack.md), and the page to the index in `README.md`.
4. Mark the repository as a template and apply the repository settings that `scripts/new-project` applies.
5. Prove it: CI green, a trial release that produces the artifacts, and `scripts/rename-project` on two copies, one named `a` and one with a forty character name, each followed by `make fmt` that changes nothing and a passing `make check`.

## Changing the standard

1. Change the handbook, the shared workflow and every template together. A template and its language page never disagree.
2. A new requirement reaches existing projects through `scripts/sync-all`, which opens a pull request in every project that is behind. `repo.yml` starts enforcing it only after the projects are synced, because a change to a shared workflow reaches every repository at its next run.
3. The versions that no update service moves, such as tools with a checksum in a `Makefile`, are compared every night by `scripts/outdated`. What is behind a release of at least seven days old ends up in the issue `Needs a person`, and is moved by hand in the template. The version of the language itself (Python, Node, PHP, Java) and GoogleTest are not compared: somebody looks at them when a new line comes out, because the tools have to support it first.
4. `.github`, `handbook`, `install` and `homebrew-tap` reach every project or every user at once. Only the owner merges there, except the formulas that the nightly worker writes into `homebrew-tap`. The worker leaves dependency updates in them to a person, and a change to a shared workflow goes through a pull request and is run against one template before it is merged: a branch of the template points `uses:` at the branch of the change.
