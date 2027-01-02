# Updates

How a user gets from one version to the next. The promise is the same for every project: one command, no manual steps, nothing lost, and it works from any earlier version straight to the latest.

## How it arrives

| Kind | Install | Update |
|---|---|---|
| Runs in the browser | Open the address | Nothing. A reload is the new version |
| Command line tool or service, one binary | The [install](https://github.com/umpty/install) script, or `brew install umpty/tap/<name>` | The same command again, or `brew upgrade` |
| Command line tool that needs a runtime on the machine | The install command in its README | The update command in its README |
| Library | The registry of the language, or what its page names | The package manager of the user |
| Application that runs from its source on a server | `git clone --branch release` | `git pull` |
| Container | `docker compose up --detach` with the `compose.yaml` of the README | `docker compose pull && docker compose up --detach` |
| Desktop application | The installer on the release | The application itself, after the user agreed once. See [blueprints/desktop-app.md](blueprints/desktop-app.md#distribution) |
| Mobile application | The store | The store |

The README names the install and the update command next to each other. The update command is always shown, also when it is the same.

Behind this, without work per project: every release has a `checksums.txt`, every program that is one binary has archives named the same way, the `release` branch always points at the latest stable release, and the formula follows a release within a day, or a night later when its check on macOS got no free runner. A project ships the names in [templates.md](templates.md#releaseyml) and gets the rest.

A formula installs the released program as it is and builds nothing, so it needs no compiler and no Command Line Tools on a Mac: Homebrew pours a bottle that holds the program of the release. The formula names the oldest macOS the program starts on. It offers Linux only when the program needs no library beyond the C library of the system; a program with a window is installed on Linux from the packages of its release.

A program does not update itself in the background and does not check for updates unless asked. `--version` prints the version, so a user can compare.

## What makes an update safe

- **No manual steps.** If a release note would have to say "after updating, do this", the program does it instead.
- **Any version to the latest.** Migrations run in order from whatever version is found. Skipping ten releases is the normal case.
- **Configuration keeps working.** A new setting has a default. A renamed setting is renamed in the file by the program itself, or its old name is read until the next major version, with one line about it on stderr. An unknown setting is a warning, not a failure.
- **Data migrates by itself.** On start the program compares the version of its data with its own, makes a copy of the data, migrates, and records the new version. A migration that fails leaves the copy in place, says where it is, and stops.
- **Migrating twice is harmless.** An interrupted migration continues or starts over on the next start.
- **Going back is honest.** The data records the oldest version that can still read it. An older program refuses to touch it and says which version is needed. For most programs that is the version that wrote it. A service keeps the previous release working, as [blueprints/service.md](blueprints/service.md#hard-parts) asks.
- **Nothing of the user is mixed with the program.** Configuration, data, uploads, logs and secrets live outside the installation, so replacing it can never remove them. An application that runs from a clone keeps all of it in one directory that git ignores, `var/`, and nothing else in the clone is ever written, except dependencies that it installs, which git ignores too.
- **A higher requirement is announced, not discovered.** The minimum version of a runtime or a system goes up only in a major version, before 1.0 in a minor one. In Python, TypeScript, PHP and Kotlin the pin comes from the template, so the first release after a sync that raises it is such a version. The user is told which version is needed: by the package manager in Python and TypeScript, by Composer in `php`, by the start script in Kotlin on Linux and macOS (on Windows Java refuses with an error of its own), and by the entry point in `php-app`, before it loads any other code.
- **Interfaces hold.** What scripts and other programs depend on changes only as [releases.md](releases.md#versions) allows.

## Applications that run from a clone

For software that people host themselves, updating is `git pull` and nothing else.

- Users clone the `release` branch, never `main`. It only moves forward, so a pull never conflicts.
- No tracked file is ever meant to be edited. Configuration is a file that git ignores, created from defaults on the first start. A user who never touches a tracked file never gets a merge conflict.
- Everything the application writes is in `var/`: configuration, data, uploads, caches, logs. The web server must not serve it. The application checks that on install and refuses to go on when it is exposed.
- Dependencies come along without a second command. An application with a start command of its own notices that the lockfile changed and installs them. A PHP application on ordinary hosting has no such command, so it has no runtime dependencies outside the repository. See [php.md](php.md#two-templates).
- The first start after a pull migrates the data, under a lock, so two processes never do it at once.
- While it migrates, the application answers with a short maintenance page, not with errors.
- The README gives the way out of an interrupted update: delete the lock files Git left behind, then `git reset --hard origin/release`. Nothing in `var/` is touched.
- A file that a release drops stays behind when an archive is unpacked over the installation. It must do no harm: migrations, routes and plugins are named in a list in the code, and never found by reading a directory.

## Proof

A project that stores anything has an upgrade test in `make test`:

- Real data and configuration of every released format version are kept as fixtures.
- Each is opened by the current version, checked, and opened again.
- Data that needs a newer version is refused and left unchanged.
- An application on a server is also updated while it is warm and under load, with the old code still in every cache. Tests that start a fresh process cannot see that fault.

A fixture is made by a script that is in the repository, from invented data. Random values in it look like secrets and misspelled words to the repository checks, which read the whole history, so a merged fixture that fails stays red:

- Commit it, run `scripts/check-repo` of the handbook, and amend before the first push.
- Give identifiers a readable fixed value, and do not name a field `key`, `token` or `secret` when it holds none.
- What still has to look random is excluded from the spelling check by path in `_typos.toml`, and from the secret scan by its fingerprint in `.gitleaksignore`.

Right after a release the update itself is done once by hand: install the previous release with the command in the README, use it, update with the command in the README, and go on with the same data.
