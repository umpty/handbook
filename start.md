# Starting a project

## 1. Study the problem

Before naming anything, find the best existing tools for the problem and use them. For each, note what it gets right and what it gets wrong. A project starts only when there is something it will do clearly better: faster, simpler, safer, more complete, or free where the rest is not.

This goes into `docs/brief.md`, which `scripts/new-project` creates. The brief is short and is the reference for every later decision about scope.

## 2. Define it

- **Name.** Lowercase, kebab case, short, pronounceable. Not taken on the registry of the language, and not the name of an existing product.
- **Purpose.** One sentence: what it does and for whom.
- **Non goals.** What it will not do. This list is what keeps the project finishable.
- **Kind.** Pick the [blueprint](blueprints/README.md) that fits. It gives the stack, the shape and the first slice.
- **Size.** Pick one. It decides how much structure is required.

| Size | Means | Documents |
|---|---|---|
| `tool` | One purpose. A command, a library, a small service | `docs/brief.md` |
| `application` | Several features, persistent state or a user interface | plus `docs/architecture.md` |
| `product` | Many components, months of work. An editor, a DAW, a platform | plus `docs/roadmap.md` and `docs/decisions/` |

When in doubt pick the smaller size. A project moves up when it outgrows it, and adds the documents at that point.

## 3. Pick the stack

The blueprint narrows it down. In general:

| Stack | When |
|---|---|
| `rust` | Anything shipped as a binary, native applications, audio, graphics, parsers, system tools, anything where latency or memory matters |
| `python` | Automation, data work, security tooling, glue between systems |
| `ts` | Web interfaces, browser code, Node services |
| `go` | Network services and tools, infrastructure |
| `cpp` | Work that must live in an existing C++ world: plugin formats, engines, vendor libraries |
| `swift` | Applications for Apple platforms |
| `kotlin` | Android applications and JVM services |
| `csharp` | .NET applications, Windows desktop, engine scripting |
| `php` | Web applications on PHP hosting |

One language per project unless there is a hard reason. The usual exception is a native core with a web interface: one repository, each part in its own directory with its own `Makefile`, and the language workflow called once per directory.

## 4. Create it

From a clone of this handbook, in the directory where the project should live:

```sh
scripts/new-project <name> <stack> <tool|application|product> "<description>"
```

The result is a private repository with the checks, the release workflow, the settings and the empty documents in place, and a green first run.

## 5. Before the first feature

- Fill in `docs/brief.md`, and the other documents the size requires. See [architecture.md](architecture.md).
- Rewrite the README for the project: purpose, install, usage. Remove everything that describes the template.
- Replace `.github/logo.svg`. See [writing.md](writing.md#logo).
- For anything with a screen, define the design tokens. See [design.md](design.md).

## 6. Build it in slices

The first slice is the thinnest path that runs end to end: real input, real output, one test that proves it, CI green. Each blueprint names its first slice.

Every slice after that adds one capability, complete with tests, and leaves `make check` green. A project is never more than one slice away from a working state. The sample code from the template is deleted in the slice that makes it unused. See [process.md](process.md).

## 7. Release and go public

A release meets the bar in [quality.md](quality.md). A project goes public when it does what its README says. See [releases.md](releases.md).
