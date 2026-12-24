# Command line tool

## Stack

Rust when it ships as a binary to people who do not have a toolchain, when it must start instantly, or when it processes a lot of data. Go for network heavy tools. Python when the users are developers and the work is glue.

## Shape

```
arguments -> config -> core -> output
```

- **Entry point.** Parses arguments into one typed configuration value and maps the result to an exit code. Nothing else.
- **Core.** Takes the configuration and inputs, returns a result value or an error. No printing, no `exit`, no reading of the environment.
- **Output.** Turns the result into text for people or JSON for programs. One place decides the format.

Behaviour follows [interface.md](../interface.md#command-line).

## First slice

One command, one real input, one line of real output, one wrong input with its message and exit code, an integration test that runs the binary, and a build from `make build` installed locally.

## Hard parts

- **Streaming.** Process input as a stream. Do not load a file into memory unless the format requires it.
- **Pipes.** Handle a closed stdout without a crash or a stack trace: stop quietly. In Rust write through a locked handle and treat a broken pipe as the end of output, because `println!` panics on it. In Python do what `cli.py` of the template does: it also knows the error of Windows, and points stdout at the null device before exit. Do not emit partial lines. Flush before exit.
- **Signals.** Ctrl-C and a termination signal stop quickly, leave no half written files and exit with 128 plus the signal number. Write to a temporary file in the same directory, sync, rename.
- **Windows.** Paths, line endings, terminals and file locking differ. Test there if it is supported.
- **Large input.** Decide the complexity up front and test with input a hundred times larger than expected.
- **Error messages.** They are the interface in the failing case. State the file, the line and the fix.

## When it changes files

A tool that writes, replaces, links or deletes files of the user is held to more. Decide each of these before writing the code, write the answer in the brief, and test it:

- **The file changes under it.** Between finding, reading and replacing, at every step. Compare identity, size and time again right before the change. Clocks of file systems are coarse: two writes can carry the same time.
- **It is killed.** Not only Ctrl-C, also `kill -9` and a power cut, between any two steps. At no moment is a name missing or content reachable by no name. Leftovers have a recognizable name and the next run cleans them up.
- **It runs twice at once**, on the same files.
- **Limits.** Open files with many threads, links per file, length of paths and names, free space.
- **Other file systems.** Links and renames across them fail. Network and case insensitive ones behave differently.
- **What a replacement loses.** Owner, permissions, times, extended attributes, access lists, links that already exist.
- **What is not a file.** Symbolic links, devices, pipes, sockets, directories without permission.
- **`--dry-run` shows exactly what would happen**, and is the first thing the README shows.

## Tests

Unit tests on the core. Integration tests that run the real binary and check stdout, stderr and the exit code, for the success paths and for every documented error. Snapshot tests for help text and formatted output.

## Distribution

Prebuilt binaries for Linux, macOS and Windows, x86-64 and ARM64, statically linked on Linux where the language can, on the release, plus the registry of the language. The install command in the README is run on a clean machine after every release.

## Finished when

- The first useful result takes one command and no configuration.
- `--help` is enough to use every feature.
- Starts in under 50 ms for a compiled tool and under 200 ms for an interpreted one, measured.
- Works in a pipe, in a script and in a terminal, and behaves sensibly in each.
- Never prints a stack trace for a user error.
- Every option, exit code and JSON field is documented and has a test.
- Interrupted at any point, it leaves no partial file.
