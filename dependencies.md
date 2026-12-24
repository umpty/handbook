# Dependencies

## Adding one

A dependency is code that ships under our name without our review. Add one only when all of these hold:

- The standard library and the existing dependencies cannot do it in a reasonable amount of code.
- It is maintained: recent releases, issues answered, more than one person able to publish.
- Its license is on the allow list.
- Its own dependency tree is small enough to look through.
- It has no history of unfixed security problems.

Small helpers are written, not imported. Large, hard problems (cryptography, compression, parsing of complex formats, rendering, audio I/O) are imported, not written.

## Licenses

| Allowed | Not allowed in an MIT project |
|---|---|
| MIT, MIT-0, Apache-2.0 (also with the LLVM or the Swift exception), BSD-2-Clause, BSD-3-Clause, ISC, Zlib, 0BSD, BSL-1.0, BlueOak-1.0.0, blessing, CC0-1.0, Unicode-3.0, PSF-2.0 (in Python also CNRI-Python and MIT-CMU), MPL-2.0, and CDLA-Permissive-2.0 and CC-BY-4.0 for data | GPL, AGPL, LGPL, SSPL, any source available or non commercial license, anything without a license |

- `make audit` enforces the list for what ships to users, in every language. Where the package manager does not know the license, a person reads it once and records it, and the audit guards the record. See the page of the language.
- A dependency offered under a choice of licenses is fine when one of them is on the list.
- A system library under LGPL may be linked dynamically. It is never linked statically and never bundled.
- A tool used only to build or test, and not shipped to users, is judged on whether its license allows that use.
- Fonts and other bundled assets count: check their license too. OFL-1.1 is meant for fonts. The audit lets it pass and cannot see whether a package is one, so a person looks. Its text ships with the font.
- A project that needs a copyleft dependency is licensed to match from the start.

## Versions

- Lockfiles are committed and CI installs from them.
- A release of a dependency is not used until it is seven days old. Dependabot waits that long, and so does the package manager where it has the setting.
- Dependabot opens updates weekly: minor and patch updates together, each major update on its own. They are handled in the week they open. See [process.md](process.md#maintenance).
- A failing `make audit` is fixed before other work continues: update, replace or remove.
- A security fix does not wait seven days. Dependabot opens it at once. By hand the wait is lifted for that one update, and the pull request names the advisory:

  | Stack | Command |
  |---|---|
  | Rust | `CARGO_REGISTRY_GLOBAL_MIN_PUBLISH_AGE=0 cargo update <name>` |
  | TypeScript, web | `npm update --package-lock-only --min-release-age=0 <name>`. For a direct dependency whose range is too old: `npm install --package-lock-only --min-release-age=0 <name>@<version>` |
  | Python | `exclude-newer-package = { <name> = "<today>" }` under `[tool.uv]` in `pyproject.toml`, then `uv lock --upgrade-package <name>`. When the release is seven days old remove the line and run `make lock` |
  | Go | `go get <module>@<version>`, then `make lock COOLDOWN=0` |
  | PHP | `COMPOSER_POLICY_COOLDOWN_PERIOD=0 composer update <name>`. Until the release is seven days old it is `make lock COMPOSER_POLICY_COOLDOWN_PERIOD=0`, in that order |
  | C# | The exact version in `Directory.Packages.props`, then `make lock` |
  | Kotlin | The exact version in `gradle/libs.versions.toml`, then `make lock` |
  | Swift | `swift package update <name>` |
  | C++ | The commit of the fixed release as `GIT_TAG` |
- Dependencies come from the public registry only. No git dependencies, except in Swift and C++, which have no registry: see their pages. No vendored copies without a recorded source and license.

## Provenance

Everything in a repository must be ours to publish.

- No code copied from proprietary, leaked or decompiled sources. No code copied from projects with an incompatible license.
- Copied permissively licensed code keeps its notice, and the source is recorded.
- A project that covers the same ground as an existing product is built from its public behaviour and documentation. It has its own name, its own interface design, its own assets and its own file formats, and does not use the other product's trademarks.
- Fonts, icons, samples, images and sounds have a license that allows redistribution, and the license is recorded next to them.
