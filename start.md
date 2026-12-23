# Starting a project

## 1. Define it

Write these down before creating anything. They become the top of the README.

- **Name.** Lowercase, kebab case, short, pronounceable. Not taken on crates.io, PyPI or npm, and not the name of an existing product.
- **Purpose.** One sentence: what it does and for whom.
- **Non goals.** What it will not do. This list is what keeps the project finishable.
- **Size.** Pick one. It decides how much structure is required.

| Size | Means | Required before the first feature |
|---|---|---|
| Tool | One purpose. A command, a library, a small service | README |
| Application | Several features, persistent state or a user interface | README, `docs/architecture.md` |
| Product | Many components, months of work. An editor, a DAW, a platform | README, `docs/architecture.md`, `docs/roadmap.md`, `docs/decisions/` |

When in doubt pick the smaller size. A project moves up when it outgrows it, and adds the documents at that point.

## 2. Pick the stack

| Use | When |
|---|---|
| Rust | Anything shipped as a binary, native applications, audio, graphics, parsers, system tools, anything where latency or memory matters |
| Python | Automation, data work, security tooling, glue between systems |
| TypeScript | Web interfaces, browser code, Node services |

One language per project unless there is a hard reason. A native application with a web interface is the usual exception: Rust core, TypeScript front end, in one repository.

## 3. Create it

```sh
scripts/new-project <name> <stack> <tool|application|product> "<description>"
```

The result is a private repository with the checks, the release workflow and the settings in place, and a green first run.

## 4. Before the first feature

- Replace `.github/logo.svg`. See [writing.md](writing.md#logo).
- Rewrite the README for the project: purpose, install, usage. Remove everything that describes the template.
- Write the documents the size requires. See [architecture.md](architecture.md).
- Delete the sample code once the first real module exists.

## 5. Build it in slices

The first slice is the thinnest path that runs end to end: real input, real output, one test that proves it, CI green. For an editor that is a window that opens a file and shows it. For a DAW it is one sound through the audio device.

Every slice after that adds one capability, complete with tests, and leaves `make check` green. A project is never more than one slice away from a working state. See [process.md](process.md).

## 6. Release and go public

A project goes public when it does what its README says. See [releases.md](releases.md).
