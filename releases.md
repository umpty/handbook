# Releases

## Versions

Semantic versioning. The public interface is what a user can depend on: the exported items of a library; the options, exit codes, `--json` output and configuration keys of a command line tool; the file formats and configuration of an application. Text meant for people is not part of it.

- Before 1.0 a minor version may break things. 1.0 is released when the interface is one we are willing to keep.
- Every breaking change is written into the release notes by hand, with the migration.
- After 1.0 nothing is removed before one minor release in which it still works and warns, naming the replacement.
- Only the latest release gets fixes, unless the README names older lines.
- A prerelease is tagged with a hyphen, in the spelling the language requires, and is marked as such on GitHub.

## Shipping a version

1. The bar in [quality.md](quality.md) is met, its review passes are done, and `main` is green. The repository is public if users are meant to install this release.
2. The first release is `0.1.0`, the version the template starts with. For every later release set the version in the manifest, run `make lock` and merge that as a pull request titled `Release vX.Y.Z`.
3. Tag the commit on `main`, never a commit on a branch:
   ```sh
   git switch main && git pull --ff-only && git tag vX.Y.Z && git push origin vX.Y.Z
   ```
4. Watch the release workflow to the end. Install with the command in the README on a machine that never built the project, and run it.

The workflow is described in [templates.md](templates.md#releaseyml). The page of each language says which artifacts it ships.

If the workflow fails before the GitHub release exists, delete the tag, fix the cause and tag again. Once a GitHub release or a registry upload exists the version is spent: fix forward.

## Publishing to a registry

Publishing uses trusted publishing. No registry token is stored anywhere. The publish job runs in the `release` environment.

- PyPI: add the repository, `release.yml` and the environment `release` as a pending publisher. The first release creates the project.
- crates.io, npm and NuGet: the package has to exist before a trusted publisher can be added. Publish `0.1.0` once by hand from a clean checkout of the tag, with a token scoped to that publish and revoked right after. Then register the repository, `release.yml` and the environment `release` as trusted publisher on the package.
- Languages without a registry step (Go, Swift, C++) or with a registry that reads tags by itself (PHP) have no publish job.

Then set the repository variable `PUBLISH` to `true`. A project that is not a package leaves it unset.

## Verifying a release

Every release has a bill of materials, `<name>.cdx.json`, listing the exact dependencies it was built from. Artifacts of a public repository also carry a build attestation. The README of a project that ships binaries states how to check one:

```sh
gh attestation verify <file> --repo umpty/<name>
```

## A bad release

A published version is never replaced. Fix forward with a new version. Yank the bad one on the registry and mark the GitHub release as withdrawn in its notes.

## Going public

A project goes public when it does what its README says and is ready for its first public release. Before that:

- `umpty/.github` and `umpty/handbook` are public. A public repository cannot call a workflow in a private one.
- Everything in [security.md](security.md#before-going-public) holds.
- README, license and logo are final. Nothing in the repository refers to private systems, people or data.
- Every branch, tag, commit and pull request ever pushed is fit to be read by anyone. All of it becomes public, including what was force pushed away. A repository whose history had to be cleaned is published as a new repository.
- CI on the latest commit of `main` is green.

Then:

```sh
scripts/publish <name>
```

It refuses unless the conditions it can check hold, scans the complete history for secrets, deletes the existing workflow runs because their logs would become public, makes the repository public, and turns on what only exists for public repositories:

- Branch rules on `main`: no deletion, no force push, linear history, signed commits, changes only through a pull request with the `gate` check green and squash merged.
- Tag rules on `v*`: no deletion and no moving.
- Secret scanning with push protection, code scanning, Dependabot alerts and security updates, private vulnerability reporting.

From that moment every change, a release commit included, goes through a pull request.

## End of life

A project nobody will continue is archived: the README opens with a line that says so and names a replacement, then the repository is archived. Published versions stay.
