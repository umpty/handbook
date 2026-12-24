# TypeScript

## Toolchain

- The latest Node LTS line, pinned in `.node-version`. npm with a committed `package-lock.json`.
- `.npmrc` turns off install scripts, refuses git and remote tarball dependencies, and does not install a release that is less than seven days old.
- Install scripts being off also covers the project's own `pre`, `post` and `prepare` scripts. Every step is called explicitly from the `Makefile`, and `package.json` has no `scripts`.
- biome formats and lints with warnings as errors, `tsc` checks types, knip finds unused dependencies and exports, the Node test runner runs tests with coverage.
- `make audit` checks for vulnerabilities, registry signatures and the licenses of everything that ships. It needs `jq`. A package without a license in the lockfile, or with one that is only free text, fails. Read it at the source, then record it in `.github/licenses.json` under the exact version, as in `{"busboy@1.6.0": "MIT"}`. The record is checked against the same list, an update asks for a new look, and an entry that is not needed fails.
- Lines, branches and functions each have the coverage floor, counted over every file in `src/`.
- Source runs directly under Node. `make build` emits `dist/` for publishing.

## Types

- The strict settings in the template `tsconfig.json` stay on.
- No `any`. Use `unknown` and narrow it.
- No non null assertions and no type assertions to silence the compiler. Narrow with code.
- Data from outside (network, storage, user input, environment) is validated at the boundary into typed values before the rest of the code sees it.
- `outside.d.ts` makes `JSON.parse` and the `json()` of a request or a response return `unknown`, so the compiler refuses data that was not checked.
- Only erasable syntax: no enums, no namespaces, no parameter properties. Use unions of string literals.

The linter enforces the rules on this page that a tool can check: `any`, non null assertions, type assertions that narrow, default exports, floating promises, thrown values that are not errors, undeclared dependencies and imports without an extension.

## Layout

| Size | Layout |
|---|---|
| Tool or library | `src/` with `index.ts` as the public surface and `cli.ts` as the entry point named in `bin`, `test/` beside it |
| Application | `src/` by feature. Front end and back end in separate directories with a shared types module |

ES modules only. Imports carry the `.ts` extension.

## Idioms

- `const` by default. No `var`.
- `async` and `await`, never a floating promise. Every promise is awaited or explicitly handled.
- Errors are `Error` subclasses with a `cause`. Never throw a string.
- No default exports.
- Node built ins first: `node:test`, `node:assert`, `node:util` `parseArgs`, `fetch`, `node:fs/promises`.

## In the browser

- No framework for a page that does not need one.
- Browser code lives in its own directory with its own `tsconfig.json` that has the DOM library and no Node types.
- It is bundled, minified and fingerprinted by one build tool, named in the README, and tested in Chromium, Firefox and WebKit.
- Never build HTML from strings with untrusted data. Use text nodes or a templating layer that escapes.
- No inline scripts. The Content Security Policy follows [security.md](security.md#web).
- See [interface.md](interface.md#graphical-interfaces) and [design.md](design.md).

## Preferred packages

`zod` (validation), `fast-check` (property tests), `vite` (browser builds), `@playwright/test` (browser tests). Everything else: look in Node first.

## Release

The package tarball on the GitHub release. With `PUBLISH` set to `true`, it goes to npm.

- `repository.url` in `package.json` must match the repository exactly, or npm refuses the upload.
- The first version is published by hand. See [releases.md](releases.md#publishing-to-a-registry).
