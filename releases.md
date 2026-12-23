# Releases

## Versions

Semantic versioning. Before 1.0 a minor version may break things and says so in the notes. 1.0 is released when the interface is one we are willing to keep.

## Shipping a version

1. `main` is green and the program has been run by hand through its main flows.
2. Set the version in `Cargo.toml`, `pyproject.toml` or `package.json`, refresh the lockfile, commit as `Release vX.Y.Z`.
3. Tag that commit `vX.Y.Z` and push the tag.

The release workflow then:

- Runs every check again.
- Fails if the tag does not match the version in the manifest.
- Builds the artifacts: binaries for Linux, macOS and Windows for Rust, a wheel and source distribution for Python, a package tarball for TypeScript.
- Creates the GitHub release with generated notes and the artifacts attached.
- Attaches a build attestation when the repository is public.
- Publishes to crates.io, PyPI or npm when the repository variable `PUBLISH` is `true`.

## Publishing to a registry

Publishing uses trusted publishing. No registry token is stored anywhere.

1. Register the repository and its `release.yml` as a trusted publisher on the registry.
2. Set the repository variable `PUBLISH` to `true`.

A project that is not a package leaves `PUBLISH` unset.

## A bad release

A published version is never replaced. Fix forward with a new version. Yank the bad one on the registry and mark the GitHub release as withdrawn in its notes.

## Going public

A project goes public when it does what its README says. Before that:

- Everything in [security.md](security.md#before-going-public) holds.
- README, license and logo are final. Nothing in the repository refers to private systems, people or data.
- The full history is fit to be read by anyone. It becomes public with the code.
- CI on `main` is green.

Then:

```sh
scripts/publish <name>
```

This makes the repository public and turns on what only exists for public repositories: branch rules on `main`, secret scanning with push protection, code scanning and private vulnerability reporting.
