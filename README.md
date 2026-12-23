<img src=".github/logo.svg" width="72" height="72" alt="">

# handbook

How umpty software is built. Every repository follows it. Where a project has to deviate, it says so in its own `CONTRIBUTING.md` and gives the reason.

## Read in this order

| Document | Answers |
|---|---|
| [start.md](start.md) | How does a project begin? |
| [process.md](process.md) | How is a project picked up, how does a change get made, and when is it done? |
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
| [releases.md](releases.md) | How does a version ship, and how does a project go public? |

Per language: [rust.md](rust.md), [python.md](python.md), [typescript.md](typescript.md), [go.md](go.md), [cpp.md](cpp.md), [swift.md](swift.md), [kotlin.md](kotlin.md), [csharp.md](csharp.md), [php.md](php.md).

For maintainers of the standard itself: [templates.md](templates.md).

## Principles

1. **Finished beats broad.** A small thing that fully works is worth more than a large thing that mostly works. Scope is cut before quality is.
2. **The checks are the standard.** `make check` is the same on every machine and in CI. A rule that is not checked is advice. A check is never weakened to get a change through.
3. **Correct, then clear, then fast.** Speed is claimed only with a measurement next to it.
4. **Safe by default.** The default configuration is the secure one. Unsafe behaviour is opt in and named as such.
5. **Boring where it does not matter.** Standard tools, standard layouts, few dependencies. Invention goes into the product, not the plumbing.
6. **No residue.** No dead code, no commented out code, no unfinished stubs, no notes to self. What is in the repository is meant to be there.
7. **Own work.** Every line, name and asset is ours to publish under the project license.

## Scripts

| Script | Does |
|---|---|
| `scripts/new-project <name> <stack> <tool\|application\|product> "<description>"` | Creates a private repository from `template-<stack>`, renames it, adds the documents the size requires, applies the settings, verifies `make check` and pushes |
| `scripts/sync-project <directory>` | Brings the files a template owns in a project up to date with the current template, as uncommitted changes to review |
| `scripts/publish <name>` | Makes a repository public and turns on the protections that only exist for public repositories |
| `scripts/org-policy` | Applies the organization wide Actions policy. Needs a token with `admin:org` |

## License

[MIT](LICENSE)
