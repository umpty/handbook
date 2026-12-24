# Choosing the stack

The stack is chosen once, before the repository exists, and written into `docs/brief.md` with the reason. Answer these in order and stop at the first that decides it.

## 1. Where does it have to run?

First ask whether it can run entirely in the browser. If it can, it does: nobody has to install or update it. See [web.md](web.md). Answer for everything the project is meant to become, not for its first version. It cannot when it needs an audio device at low latency, plugins from others, or free access to files and devices.

| It runs | Stack |
|---|---|
| Entirely in the browser: a tool, a game, a site | `web` |
| In a browser, with a server of its own | `web` for the front, the server by step 3 |
| As an application on Apple platforms only | `swift` |
| As an Android application | `kotlin` |
| On the PHP hosting of the people who use it | `php-app` |
| Inside an existing PHP system | `php` |
| Inside an existing .NET system, or as a Windows only desktop application | `csharp` |
| Inside an existing JVM system | `kotlin` |

## 2. What does it have to build on?

If the hardest part of the project is already solved by a mature library or kit in one ecosystem, and nowhere else, use that ecosystem. Examples: a vendor kit that only ships for C++, a plugin format that requires C++, a scientific library that only exists for Python.

Check the license of that library against [dependencies.md](dependencies.md#licenses) before deciding.

## 3. What does it demand?

| It needs | Stack |
|---|---|
| Hard timing: audio, real time graphics, a render loop | `rust`, or `cpp` when step 2 forces it |
| To ship as one binary to people without a toolchain | `rust`, or `go` for network tools |
| To parse untrusted bytes at speed, or to use little memory | `rust` |
| To be a long running network service | `go` or `rust`: `go` for plain request and response services, `rust` when latency, memory or correctness under concurrency is the point |
| To share types with a browser front end and little else | `ts` |
| To automate, glue systems together, process data or run many small checks | `python` |

## 4. Still open?

- A command line tool for developers: `python` if it is glue, `rust` if it will be installed by people who are not developers of it.
- A library: the language of the programs that will use it.
- Anything else: `rust`.

## Rules

- One language per project. A second one needs a reason from step 1 or 2. The main one is in the root, the other in a directory of its own. See [templates.md](templates.md#two-stacks-in-one-repository).
- The usual pair is a native core with a web interface: `rust` and `ts`.
- Familiarity is not a reason. Neither is what the last project used.
- Performance is a reason only with a number: the budget in the brief that the slower choice cannot meet.
- A blueprint may narrow the choice further. Where it disagrees with this page, the blueprint wins, because it knows the kind of software.
- The stack does not change after the first release. A rewrite is a new project.

## What each one costs

| Stack | Strong at | Costs |
|---|---|---|
| `rust` | Speed, memory safety, one static binary, correctness under concurrency | Slower to write, long compile times, young interface toolkits |
| `go` | Network services, simple concurrency, fast builds, static binaries | Garbage collector pauses, a thin type system, weak for interfaces |
| `python` | Breadth of libraries, speed of writing, data and security tooling | Slow at runtime, needs an interpreter on the machine, packaging |
| `web` | Runs everywhere, nothing to install or update, free hosting | No server, no secrets, only what the browser allows |
| `ts` | Node tools and services, shared types across front and back end, a huge ecosystem | A deep dependency tree, a runtime to ship, no hard timing |
| `cpp` | Existing native ecosystems, plugin formats, vendor kits | No memory safety, slow builds, dependency management |
| `swift` | Native Apple applications | Apple platforms only in practice |
| `kotlin` | Android, the JVM ecosystem | A virtual machine to ship, start time |
| `csharp` | Windows desktop, .NET systems, engine scripting | A runtime inside every binary, about 20 MB, and Alpine Linux only on request |
| `php`, `php-app` | Deployment on plain hosting, existing PHP systems | Request scoped execution, weak for long running work |
