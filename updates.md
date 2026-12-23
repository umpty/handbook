# Updates

How a user gets from one version to the next. The promise is the same for every project: one command, no manual steps, nothing lost, and it works from any earlier version straight to the latest.

## How it arrives

| Kind | Install | Update |
|---|---|---|
| Runs in the browser | Open the address | Nothing. A reload is the new version |
| Command line tool or service, one binary | The [install](https://github.com/umpty/install) script, or `brew install umpty/tap/<name>` | The same command again, or `brew upgrade` |
| Library | The registry of the language | The package manager of the user |
| Application that runs from its source on a server | `git clone --branch release` | `git pull` |
| Container | `docker compose up --detach` with the `compose.yaml` of the README | `docker compose pull && docker compose up --detach` |
| Desktop application | The installer on the release | The application itself, after the user agreed once. See [blueprints/desktop-app.md](blueprints/desktop-app.md#distribution) |
| Mobile application | The store | The store |

The README names the install and the update command next to each other. The update command is always shown, also when it is the same.

Behind this, without work per project: every release has archives named the same way and a `checksums.txt`, the `release` branch always points at the latest stable release, and the formula follows a release within a day. A project ships the names in [templates.md](templates.md#releaseyml) and gets the rest.

A program does not update itself in the background and does not check for updates unless asked. `--version` prints the version, so a user can compare.

## What makes an update safe

- **No manual steps.** If a release note would have to say "after updating, do this", the program does it instead.
- **Any version to the latest.** Migrations run in order from whatever version is found. Skipping ten releases is the normal case.
- **Configuration keeps working.** A new setting has a default. A renamed setting is renamed in the file by the program itself, or its old name is read until the next major version, with one line about it on stderr. An unknown setting is a warning, not a failure.
- **Data migrates by itself.** On start the program compares the version of its data with its own, makes a copy of the data, migrates, and records the new version. A migration that fails leaves the copy in place, says where it is, and stops.
- **Migrating twice is harmless.** An interrupted migration continues or starts over on the next start.
- **Going back is honest.** A program that finds data from a newer version refuses to touch it and says which version is needed.
- **Nothing of the user lives in the installation.** Configuration, data, uploads, logs and secrets live outside it, so replacing the installation can never remove them.
- **Interfaces hold.** What scripts and other programs depend on changes only as [releases.md](releases.md#versions) allows.

## Applications that run from a clone

For software that people host themselves, updating is `git pull` and nothing else.

- Users clone the `release` branch, never `main`. It only moves forward, so a pull never conflicts.
- No tracked file is ever meant to be edited. Configuration is a file that git ignores, created from defaults on the first start. A user who never touches a tracked file never gets a merge conflict.
- Everything the application writes is ignored by git: configuration, data, uploads, caches, logs.
- Dependencies come along without a second command. An application with a start command of its own notices that the lockfile changed and installs them. A PHP application on ordinary hosting has no such command, so it has no runtime dependencies outside the repository, or it is installed and updated from the release archive, which holds `vendor/`: unpack it over the installation, which touches nothing of the user.
- The first start after a pull migrates the data, under a lock, so two processes never do it at once.
- While it migrates, the application answers with a short maintenance page, not with errors.
- A file that a release drops is not needed by anything that stays behind.

## Proof

A project that stores anything has an upgrade test in `make test`:

- Real data and configuration of every released format version are kept as fixtures.
- Each is opened by the current version, checked, and opened again.
- Data marked as newer than the current version is refused and left unchanged.

Before a release the update itself is done once by hand: install the previous release with the command in the README, use it, update with the command in the README, and go on with the same data.
