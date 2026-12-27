# Starting a project

## 1. Study the problem

Before naming anything, find the best existing tools for the problem and use them. A paid one may be judged from its manual and its reviews, and the brief says which. For each, note what it gets right and what it gets wrong. A project starts only when there is something it will do clearly better: faster, simpler, safer, more complete, or free where the rest is not.

This goes into `docs/brief.md`, which `scripts/new-project` creates. The brief is short and is the reference for every later decision about scope.

## 2. Define it

- **Name.** Lowercase, kebab case, short, pronounceable. It is written that way everywhere, also as the name of an application, in its menus and at the start of a sentence. Not taken on the registry of the language, and not the name of an existing product.
- **Purpose.** One sentence: what it does and for whom.
- **Non goals.** What it will not do. This list is what keeps the project finishable.
- **Kind.** Pick the [blueprint](blueprints/README.md) that fits. It gives the stack, the shape and the first slice.
- **Size.** Pick one. It decides how much structure is required.

| Size | Means | Documents |
|---|---|---|
| `tool` | One purpose. A command, a library | `docs/brief.md` |
| `application` | Several features, persistent state or a user interface | plus `docs/architecture.md` |
| `product` | Many components, months of work. An editor, a DAW, a platform | plus `docs/roadmap.md` and `docs/decisions/` |

When in doubt pick the smaller size, except for anything that listens on a network: that is at least an application. A project moves up when it outgrows it, and adds the documents from `skeleton/` in this handbook at that point.

## 3. Pick the stack

Follow [stack.md](stack.md). It asks where the program has to run, what it has to build on and what it demands, in that order, and the first answer that decides it wins. The blueprint narrows it further.

Write the choice and the reason into the brief.

## 4. Create it

Needs `git`, `perl`, `make`, `uv` and `gitleaks` for `scripts/check-repo`, `gh` logged in with the right to create repositories in the organization, and the Requirements in `CONTRIBUTING.md` of the template.

Clone the handbook once. Then, from the directory that will contain the project, not from inside the handbook:

```sh
<path to handbook>/scripts/new-project <name> <stack> <tool|application|product> "<description>"
```

The description is the one sentence purpose, without a final period, quotes, backslashes, ampersands or angle brackets. It becomes the repository description, the manifest description and the first line of the README.

The script copies the template, renames it, adds the empty documents and runs `make check`. Nothing is created on GitHub until that passes. When the script stops before that, it names the cause and leaves the directory behind: delete it before the next run. The result is a public repository with the checks, the workers and the protections in place. See [releases.md](releases.md#in-public-from-the-start) for what that asks, and for the reasons to add `--private`.

## 5. Before the first feature

- Fill in `docs/brief.md`, and the other documents the size requires. See [architecture.md](architecture.md).
- Replace the README text that describes the template with the purpose of the project. Install and Usage are written in the first slice, from commands that were run.
- Replace `.github/logo.svg` by a mark of its own, and run `scripts/mark check` on it. See [writing.md](writing.md#logo).
- Set the topics of the repository, so that people find it. See [writing.md](writing.md#topics).
- For anything with a screen, define the design tokens. See [design.md](design.md).

## 6. Build it in slices

The first slice is the thinnest path that runs end to end: real input, real output, one test that proves it, CI green. Each blueprint names its first slice.

The first slice is not a release: its artifact is built with `make build` and installed locally. The first release pull request is opened when the bar in [quality.md](quality.md) is met. Where two blueprints apply, the first slice is that of the more specific one.

Every slice after that adds one capability, complete with tests, and leaves `make check` green. A project is never more than one slice away from a working state. The sample code from the template is deleted in the slice that makes it unused. See [process.md](process.md).

## 7. Release

A release meets the bar in [quality.md](quality.md). Merging a pull request titled `Release v0.1.0` does the rest. See [releases.md](releases.md) and, for how users get the next version, [updates.md](updates.md).
