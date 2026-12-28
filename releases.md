# Releases

## Versions

Semantic versioning. The public interface is what a user can depend on: the exported items of a library; the options, exit codes, `--json` output and configuration keys of a command line tool; the file formats and configuration of an application. Text meant for people is not part of it.

- Before 1.0 a minor version may break things. 1.0 is released when the interface is one we are willing to keep.
- Every breaking change is written into the release notes by hand, with the migration.
- After 1.0 something is removed only in a major version, after at least one minor release in which it still worked and warned, naming the replacement.
- Only the latest release gets fixes. A release is always made from `main`, and the workflow refuses a tag that is not on it.
- A prerelease is tagged in the spelling of the language, `v1.0.0-rc.1` or in Python `v1.0.0rc1`, and is marked as such on GitHub.

## Shipping a version

1. The bar in [quality.md](quality.md) is met and its review passes are done.
2. Open a pull request titled `Release vX.Y.Z`, from a branch named after the version, such as `release-v0.1.0`. Never call it `release`: that branch points at the latest release, and once a pull request has made it, the release workflow cannot move it. The first release is `0.1.0`, the version `new-project` sets. For every later one the pull request sets the version in the manifest and runs `make lock`. A Swift program sets it in its `Command.swift`. A `php-app` project sets it in `src/Version.php`. Where the tag alone is the version (Go, `php`, a Swift library) nothing needs to change: the pull request updates what the README says about the version, or is an empty commit. The first one also removes `Not released yet.` from the README, and the release check refuses to go on while it is there.
3. Merge it. The rest happens by itself: the merge is tagged, checked again (macOS was checked in this pull request, because its title starts with `Release v`; other pull requests leave macOS out, so run `make check` on a Mac before you merge them), built, released and, where that applies, published.
4. Install with the command in the README on a machine that never built the project, and run it. Update an older installation the same way. See [updates.md](updates.md#proof).

The workflows are described in [templates.md](templates.md#releaseyml). The page of each language says which artifacts it ships.

If the workflow fails for a reason outside the project, such as a registry that is down, run its failed jobs again: `gh run rerun <id> --failed` goes on where it stopped. If the project has to change and no GitHub release exists yet, delete the tag, fix the cause and merge a release pull request again. Once a GitHub release or a registry upload exists the version is spent: fix forward.

## Publishing to a registry

Publishing uses trusted publishing. No registry token is stored anywhere. The publish job runs in the `release` environment.

- PyPI: add the repository, `release.yml` and the environment `release` as a pending publisher. The first release creates the project.
- NuGet: add a policy for the owner with the repository, `release.yml` and the environment `release`, and allow new packages. It is active for seven days until the first upload. The variable `NUGET_USER` holds the name of the person who made the policy, also when the policy is owned by an organization.
- crates.io and npm: the package has to exist before a trusted publisher can be added. Publish `0.1.0` once by hand: for crates.io from a clean checkout of the tag, for npm the archive of the GitHub release, `npm publish ./<name>-0.1.0.tgz --access public`, because a checkout has no `dist/`. Do it with a token scoped to that publish and revoked right after. Then register the repository, `release.yml` and the environment `release` as trusted publisher on the package. On npm also allow `npm publish` under the allowed actions, which starts with staged publishing only, and do it on the day of the next release: a new trusted publisher expires when nothing is published with it within two days.
- Languages without a registry step (Go, Swift, C++, Kotlin) or with a registry that reads tags by itself (PHP) have no publish job.

The README of a Python project installs from the `release` branch, that of a TypeScript project from the GitHub release. When the package is in the registry it names the package instead: check first that the name there is yours.

Then set the repository variable `PUBLISH` to `true`. A registry that does not know the publisher yet refuses only the last job: the release itself stands, and after the fix `gh run rerun <id> --failed` publishes it. PyPI then says `invalid-publisher`, npm `ENEEDAUTH`, NuGet `No matching trust policy` and crates.io `No Trusted Publishing config found`. A project that is not a package leaves it unset.

## Verifying a release

Every release has a bill of materials, `<name>.cdx.json`, listing the exact dependencies that are in what it ships. What only runs during the build, such as a build script, a code generator or a test tool, is in the lockfile at the tag. Artifacts of a public repository also carry a build attestation. Anybody can check one:

```sh
gh attestation verify <file> --repo umpty/<name>
```

## A bad release

A published version is never replaced. First stop it from spreading: `gh release edit <previous> --latest`. The installer then serves the previous version again, and the formula follows within a day, or a night later when its check on macOS got no free runner. A container image has tags of its own: log in to `ghcr.io` with a token that may write packages, then `docker buildx imagetools create --tag ghcr.io/umpty/<name>:latest ghcr.io/umpty/<name>:<previous without the v>`, and the same for the minor version when both share it. Installations from the `release` branch wait for the fix. Fix forward with a new version. Yank the bad one on the registry and mark the GitHub release as withdrawn in its notes.

## In public from the start

A project is public from its first commit. That makes every worker, on every system, free of charge, and turns on the protections that only exist for public repositories. `scripts/protect` applies them, and `scripts/new-project` calls it:

- `main`: no deletion, no force push, linear history, changes only through a pull request with the `gate` check green, squash merged.
- `release` and the `v*` tags: they never move back. A released version cannot be changed, and its name cannot be used again.
- Secret scanning that blocks a push with a secret in it, code scanning for the languages it can read, alerts and fixes for vulnerable dependencies, private vulnerability reporting. Code scanning does not read PHP, which it does not know, and for now not Kotlin or Swift, because its build fails on a newer Kotlin and a newer Swift than it supports. `scripts/protect` says so when the language of a project is not read.
- The `release` environment, which only a `v*` tag can use.

Working in public asks two things. Nothing private is ever committed, not even for a moment: assume everything pushed is copied within seconds. And until the first release the README says under its first sentence: `Not released yet.`

## Starting private

`scripts/new-project --private` is for a project that has a reason to wait: it depends on something that is not public, or its subject has to stay quiet for now. Such a project goes public with `scripts/publish <name>`. Before that:

- `umpty/.github`, `umpty/handbook` and `umpty/install` are public. A public repository cannot call a workflow in a private one.
- Everything in [security.md](security.md#before-going-public) holds. Nothing in the repository refers to private systems, people or data.
- Every branch, tag, commit and pull request ever pushed is fit to be read by anyone, including what was force pushed away. A repository whose history had to be cleaned is published as a new repository.
- CI on the latest commit of `main` is green.

The script refuses unless the conditions it can check hold, scans the complete history for secrets, deletes the existing workflow runs because their logs would become public, makes the repository public and applies the protections.

## End of life

A project nobody will continue is archived: the README opens with a line that says so and names a replacement, then the repository is archived. Published versions stay.
