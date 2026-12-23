# TypeScript

## Toolchain

- Node 24, pinned in `.node-version`. npm with a committed `package-lock.json`.
- `.npmrc` sets `ignore-scripts=true`. Install scripts of dependencies do not run.
- biome formats and lints, `tsc` checks types, the Node test runner runs tests with coverage thresholds.
- Source runs directly under Node. `npm run build` emits `dist/` for publishing.

## Types

- The strict settings in the template `tsconfig.json` stay on.
- No `any`. Use `unknown` and narrow it.
- No non null assertions and no type assertions to silence the compiler. Narrow with code.
- Data from outside (network, storage, user input, environment) is validated at the boundary into typed values before the rest of the code sees it.
- Only erasable syntax: no enums, no namespaces, no parameter properties. Use unions of string literals.

## Layout

| Size | Layout |
|---|---|
| Tool or library | `src/` with `index.ts` as the public surface, `test/` beside it |
| Application | `src/` by feature. Front end and back end in separate directories with a shared types module |

ES modules only. Imports carry the `.ts` extension.

## Idioms

- `const` by default. No `var`.
- `async` and `await`, never a floating promise. Every promise is awaited or explicitly handled.
- Errors are `Error` subclasses with a `cause`. Never throw a string.
- No default exports.
- Node built ins first: `node:test`, `node:assert`, `fetch`, `node:fs/promises`.

## In the browser

- No framework for a page that does not need one.
- Never build HTML from strings with untrusted data. Use text nodes or a templating layer that escapes.
- No inline scripts. Ship a Content Security Policy.
- See [interface.md](interface.md#graphical-interfaces) for accessibility and responsiveness.

## Preferred packages

`zod` (validation), `fast-check` (property tests). Everything else: look in Node first.

## Release

The package tarball on the GitHub release. With `PUBLISH` set, it goes to npm.
