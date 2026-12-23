# Library

## Stack

The language of the programs that will use it.

## Shape

- **A small public surface.** Every public item is a promise that costs a major version to break. Start with the least that makes the library useful.
- **No global state.** Everything hangs off values the caller creates.
- **No side effects the caller did not ask for.** No printing, no logging without a hook, no network, no files, no threads started behind the caller's back.
- **Errors as values of a documented type.** The caller can tell the failure cases apart without parsing strings.
- **Few dependencies.** Each one becomes a dependency of every user.

## First slice

The one function or type that is the reason the library exists, with its documentation example running as a test, published as `0.1.0`.

## Hard parts

- **The interface.** Write the usage example before the implementation. If the example is awkward, the design is wrong.
- **Compatibility.** Decide what is public on purpose. Seal what users should not implement. Leave room to add fields and cases without breaking callers.
- **Misuse.** Make the wrong call fail to compile, or fail immediately with a clear error. Never fail silently later.
- **Performance contracts.** State the complexity and the allocation behaviour of the main operations and keep benchmarks that hold them.
- **Platforms and versions.** State the minimum language version and test it in CI.

## Tests

Unit tests through the public interface only. Property tests for every invariant and round trip. Every documentation example is compiled and run. Fuzzing for anything that parses.

## Distribution

The registry of the language, through trusted publishing. Release notes list every breaking change with the migration.

## Finished when

- A new user gets a correct result from the README example in under five minutes.
- Every public item has documentation with an example.
- The surface could not be made smaller without losing a use case.
- Breaking changes are detected in CI, not by users.
