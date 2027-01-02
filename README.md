<img src=".github/logo.svg" width="72" height="72" alt="">

# handbook

How umpty software is built. Every repository follows it. Where a project has to deviate, it says so in its own `CONTRIBUTING.md` and gives the reason.

## Read in this order

| Document | Answers |
|---|---|
| [start.md](start.md) | How does a project begin? |
| [process.md](process.md) | How is a project picked up, how does a change get made, and when is it done? |
| [stack.md](stack.md) | Which language fits this project? |
| [blueprints](blueprints/README.md) | What is the known good shape for this kind of software? |
| [architecture.md](architecture.md) | How is a codebase structured, from a small tool to a large product? |
| [code.md](code.md) | What does good code look like here? |
| [testing.md](testing.md) | What gets tested, and how? |
| [security.md](security.md) | What makes it safe to run? |
| [dependencies.md](dependencies.md) | When may something be added, and under which license? |
| [interface.md](interface.md) | How do command lines and screens behave? |
| [design.md](design.md) | How do screens look? |
| [writing.md](writing.md) | How are READMEs, docs and commits written? |
| [quality.md](quality.md) | What is the bar for a release? |
| [web.md](web.md) | When does it run in the browser, and how is it published? |
| [updates.md](updates.md) | How does a user get the next version without trouble? |
| [releases.md](releases.md) | How does a version ship, and what does working in public ask? |

Per language: [rust.md](rust.md), [python.md](python.md), [typescript.md](typescript.md), [go.md](go.md), [cpp.md](cpp.md), [swift.md](swift.md), [kotlin.md](kotlin.md), [csharp.md](csharp.md), [php.md](php.md), [web.md](web.md).

For maintainers of the standard itself: [templates.md](templates.md).

## Principles

1. **Finished beats broad.** A small thing that fully works is worth more than a large thing that mostly works. Scope is cut before quality is.
2. **The checks are the standard.** `make check` runs the same lint, tests and audit on every machine and in CI. CI adds the repository checks: secret scan, workflow audit, spelling, text rules and layout. A rule that is not checked is advice. A check is never weakened to get a change through.
3. **Correct, then clear, then fast.** Speed is claimed only after it was measured.
4. **Safe by default.** The default configuration is the secure one. Unsafe behaviour is opt in and named as such.
5. **Boring where it does not matter.** Standard tools, standard layouts, few dependencies. Invention goes into the product, not the plumbing.
6. **No residue.** No dead code, no commented out code, no unfinished stubs, no notes to self. What is in the repository is meant to be there.
7. **Own work.** Every line, name and asset is ours to publish under the project license.

## Scripts

| Script | Does |
|---|---|
| `scripts/new-project [--private] <name> <stack> <tool\|application\|product> "<description>"` | Copies `template-<stack>`, renames it, adds the documents the size requires and verifies `make check`. Only then creates the public repository, pushes and protects it |
| `scripts/rename-project <directory> <name> "<description>"` | The rename step on its own. Used by the other scripts |
| `scripts/check-repo [--release] <directory>` | The repository checks of CI on your own machine: workflows, spelling, text, paths, messages, logo, layout, secrets, and with `--release` whether the documents are filled in and the branch is not called `release` |
| `scripts/sync-project <directory>` | Overwrites the managed files of a project with the current template, as uncommitted changes to review |
| `scripts/sync-all` | Does the same for every project in the organization and opens a pull request where something changed |
| `scripts/merge-updates` | Merges the green sync and minor update pull requests in every repository, except dependency updates in the four shared ones, and lists the ones that need a person. A pull request of the worker whose checks only lacked a free runner gets them run again, once a night |
| `scripts/protect <name>` | Applies the settings and protections of a repository, and says so when code scanning does not read the language of the stack. Safe to run again |
| `scripts/maintain` | What the nightly worker runs: `merge-updates`, `sync-all`, `update-tap`, `resume-releases` and `outdated`, and one issue with what is left. After fifty minutes it starts no further project, so that the issue is still written, and the issue says how many were not reached |
| `scripts/split-rust` | Turns a fresh Rust project into a workspace. `new-project` calls it for a `product` |
| `scripts/resume-releases` | Lists the releases that stopped, and the projects whose releases the login may not read. A release that only lacked a free runner is run again when the login may do that, otherwise the command is in the list |
| `scripts/outdated` | Lists the hand maintained versions in the templates and the shared workflows that are behind, except the language versions and GoogleTest, see [templates.md](templates.md#changing-the-standard) |
| `scripts/update-tap <directory>` | Writes the Homebrew formulas from the latest releases. For each macOS program it also makes a bottle and publishes it in a release of the tap |
| `scripts/program-needs <program>` | Prints what a released program asks of a machine: the libraries it loads on Linux, the oldest macOS it starts on |
| `scripts/each-project <script> <function>` | Runs a function of a script for every project on standard input, four at a time, and prints the results in the order of the list. Used by `merge-updates`, `sync-all`, `update-tap` and `resume-releases` |
| `scripts/lacked-runner <repository> <run>` | Tells whether a run stopped only because no runner was free. Used by `merge-updates` and `resume-releases` |
| `scripts/worker-branch <directory> <repository> <branch>` | Looks up a branch of the worker and tells whether a person has commits on it. Used by `sync-all` and `maintain`, which then leave it alone |
| `scripts/mark parts\|draw\|check` | Puts the mark of a project together from known parts, and checks a mark against the rules and against the marks of all other public projects. Needs `uv`. See [writing.md](writing.md#logo) |
| `scripts/publish <name>` | Checks that a repository is fit to be public, makes it public and turns on the protections that only exist for public repositories |
| `scripts/org-policy [--check]` | Applies the organization wide settings and prints the ones that have to be set by hand. Needs a token with `admin:org`. With `--check` it changes nothing: it prints each setting that differs from the organization and each one the token cannot read, and exits 1 on a difference. The base permission and the invitation of outside collaborators are compared once the organization has a second member |

## License

[MIT](LICENSE)
