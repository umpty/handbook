# Security

## Threat model

Every application and product has a threats section in `docs/architecture.md`, written before the first feature and updated when the surface changes:

- **Assets.** What is worth protecting: user data, credentials, the machine it runs on.
- **Entry points.** Everything that takes input: arguments, files, network, environment, plugins, clipboard.
- **Trust boundaries.** Where data moves from less trusted to more trusted.
- **Decisions.** What is defended against, how, and what is explicitly out of scope.

## Input

All input from outside is hostile until parsed.

- Parse into typed values at the boundary. The core never sees raw input.
- Put a limit on everything: size, length, depth, count, time.
- Paths: resolve, then verify the result is inside the allowed root. Never join user input into a path without that check.
- Commands: pass arguments as a list. Never build a shell string from input.
- Queries: always parameters. Never string concatenation.
- Output into HTML, terminals, logs or other formats is escaped for that format.
- Deserialization never executes code. No `pickle`, no `eval`, no dynamic imports from data.
- Outgoing requests to user supplied addresses are checked against internal ranges.
- Archives are extracted with path and size checks.

## Secrets

- Never in the repository, in history, in test fixtures or in logs. CI scans the full history on every run.
- Read from the environment or the operating system keychain. `.env` is ignored.
- Compared in constant time. Kept in memory no longer than needed.
- A leaked secret is revoked first and cleaned up second.

## Cryptography

- Never invent it. Use the platform or a well known, maintained library.
- Randomness for anything security related comes from the operating system.
- Passwords are stored with argon2id. Data at rest uses an authenticated cipher.
- TLS verification is never disabled, not in tests either.

## Defaults

- Least privilege: the program asks for no more access than it needs.
- Deny by default: access is granted by an allow list.
- A listener binds to localhost unless configured otherwise. Anything exposed further requires authentication.
- Files holding user data or credentials are created readable by the owner only.
- No telemetry and no network calls the user did not ask for. Update checks are opt in.
- Debug features do not exist in release builds.

## Memory safety

Rust projects forbid `unsafe`. The exception and its rules are in [rust.md](rust.md#unsafe). Parsers of untrusted input are fuzzed.

## Supply chain

- Dependencies follow [dependencies.md](dependencies.md). `make audit` fails on a known vulnerability.
- Lockfiles are committed. Builds use them.
- Actions are pinned to a commit. Workflows get a read only token and request more per job.
- Packages are published through trusted publishing, never with a stored token. Release artifacts of public repositories carry a build attestation.
- Dependency install scripts do not run.

## Vulnerabilities

Reports come in through private vulnerability reporting on the repository. A confirmed report gets a fix, a release and a published advisory that credits the reporter. The fix is not discussed in public before the release.

## Before going public

- The threats section matches the code.
- Every entry point has tests with malformed and oversized input.
- The full history is free of secrets and private data.
- The program has been run with the lowest privileges it claims to need.
