# Security

## Threat model

Every application and product has a threats section in `docs/architecture.md`, written before the first feature and updated when the surface changes. A tool keeps the short form under Entry points in `docs/brief.md`.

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
- Outgoing requests to user supplied addresses are checked against internal ranges after resolution, connect to the address that was checked, and follow a redirect only after the same check.
- Archives are extracted with path, size and symlink checks.

## Secrets

- Never in the repository, in history, in test fixtures or in logs. CI scans every branch and tag on every run, and `scripts/publish` scans the complete history before a repository goes public.
- Read from a file readable by the owner only, the operating system keychain, a secret store, or the environment. Never from a command line option: it shows in the process list and the shell history. `.env` is ignored.
- Compared in constant time. Kept in memory no longer than needed.
- A leaked secret is revoked first and cleaned up second.
- Nothing of the machine that made a file is committed: a symbolic link that is absolute or leaves the repository, the home path of a real person, coverage data, `node_modules`. `scripts/check-repo` refuses these in what a change adds, never in what was already there. An example path uses a made up name such as `alice`. A line that has to keep one carries `pathguard:ignore`, and a file or folder is listed in `.pathguardignore`, one path per line.

## Cryptography

- Never invent it. Use the platform or a well known, maintained library.
- Randomness for anything security related comes from the operating system.
- Passwords are stored with argon2id, at least 19 MiB of memory, 2 iterations, 1 lane. Data at rest uses an authenticated cipher.
- TLS verification is never disabled, not in tests either.

## Web

- The session is a cookie named with the `__Host-` prefix, with `Secure`, `HttpOnly`, `SameSite=Lax` or `Strict`, and `Path=/`. Its value is at least 128 random bits. The session itself lives on the server.
- No session identifier or token in `localStorage` or `sessionStorage`.
- A new identifier after sign in and after any change of privilege. An idle and an absolute timeout, enforced on the server. Sign out and a password change end the session on the server.
- State never changes on GET. A state changing request from another site is refused: check `Sec-Fetch-Site`, fall back to `Origin`, or use the token of the framework. `SameSite` alone is not the defence.
- Content Security Policy: `script-src` by nonce or hash with `'strict-dynamic'`, or `'self'` where every script is a file of the site, `object-src 'none'`, `base-uri 'none'`, or `'self'` on a page with a `base` element, `frame-ancestors 'none'`. No `'unsafe-inline'`, no `'unsafe-eval'`. Add `require-trusted-types-for 'script'` where the code allows.
- Every page sends `Strict-Transport-Security: max-age=63072000; includeSubDomains`, `X-Content-Type-Options: nosniff`, `Referrer-Policy: strict-origin-when-cross-origin` or stricter, a `Permissions-Policy` that turns off what is unused, and `Cross-Origin-Opener-Policy: same-origin`. Software that people host themselves leaves out `includeSubDomains`: the other names under their domain are not ours to decide on. Every other file sends at least `X-Content-Type-Options: nosniff`. Where a web server that is not ours sends the file itself, as with software that people host themselves, the header depends on that server, and the README names the servers that leave it out. No `X-XSS-Protection`, no `X-Powered-By`, no server version.
- CORS allows named origins. Never `*` with credentials.
- Sign in: passkeys or an identity provider before passwords of our own. Where passwords exist: at least 15 characters as the only factor, 8 with a second factor, at least 64 accepted, no composition rules, no forced rotation, checked against breached passwords (software that people host themselves carries a list of the most common ones, and sends nothing out), paste and password managers allowed. Attempts are rate limited. Answers do not reveal whether an account exists.
- Authorization is checked on the server for every request and every object.

## Defaults

- Least privilege: the program asks for no more access than it needs.
- Deny by default: access is granted by an allow list.
- A listener binds to localhost unless configured otherwise. Anything exposed further requires authentication. A container image listens on all interfaces of its own network; that is the configured exception.
- Files holding user data or credentials are created readable by the owner only.
- No telemetry and no network calls the user did not ask for. Update checks are opt in.
- Debug features do not exist in release builds.

## Updates and plugins

- An updater installs only artifacts whose signature verifies against a key shipped in the program, over TLS, and refuses a downgrade.
- Plugins and scripts run behind a defined interface with explicitly granted capabilities. Where a plugin is native code it has the full rights of its process: say so in the threats section and isolate it in its own process.
- Desktop releases are signed and notarized on macOS and signed on Windows. See [blueprints/desktop-app.md](blueprints/desktop-app.md#distribution).

## Memory safety

- Rust projects deny `unsafe`. The exception and its rules are in [rust.md](rust.md#unsafe).
- C and C++ build with the compiler hardening flags of the platform, and their tests run under AddressSanitizer and UndefinedBehaviorSanitizer in CI.
- Native code called from another language follows the same rules as Rust `unsafe`: one module, a safe wrapper, tests against the real library.
- Parsers of untrusted input are fuzzed.

## Supply chain

- Dependencies follow [dependencies.md](dependencies.md). `make audit` fails on a known vulnerability.
- Lockfiles are committed. Builds use them. A new release of a dependency is not used until it is seven days old, unless it fixes a vulnerability. See [dependencies.md](dependencies.md#versions).
- npm install scripts do not run. Python installs wheels where they exist. Rust build scripts and proc macros run at build time and are reviewed when a dependency is added.
- Actions are pinned to a commit. Workflows get a read only token and request more per job.
- A release is built by a job with read access only. The jobs that can sign, release and publish run no project code. The `image` job builds the `Dockerfile`, whose `RUN` lines get no token.
- Packages are published through trusted publishing from a protected environment, never with a stored token. Every release carries a bill of materials of its dependencies. Release artifacts of public repositories carry a build attestation, and a released version cannot be changed afterwards.

## Code scanning

- The default setup of GitHub runs CodeQL on every project, for the languages that it reads. A result of "0 alerts" only counts for a language that appears in `gh api repos/umpty/<name>/code-scanning/default-setup` or in the categories of `code-scanning/analyses`.
- Swift is not read. CodeQL supports Swift up to 6.3 and needs macOS, and every Swift project pins 6.4. A Swift project is scanned by Semgrep (`p/swift` and `p/default`) once a week, on Linux.
- PHP is not read, CodeQL has no PHP support. A PHP project is scanned by Semgrep (`p/php`) once a week, on Linux. PHPStan with the disallowed calls of `make lint` stays the check of every change.
- Kotlin is read by CodeQL up to Kotlin 2.4.21, and the template pins a newer one. Its scan builds a copy with 2.4.21 and uploads the result, on every push to `main`, every pull request and once a week, on Linux. GitHub refuses results from the default setup and from a workflow together, so the default setup of a Kotlin project is off, and `scripts/protect` turns it off.
- All of this is the managed workflow `.github/workflows/scan.yml`, which calls `umpty/.github/.github/workflows/scan.yml`. The weekly run happens on one weekday per project, taken from the name, so the projects do not scan together. It is never part of `gate` and uses no macOS worker. Pull requests of Dependabot and of forks are not scanned by it, because their token cannot upload.
- An alert is repaired, or dismissed with a reason after a review. It is never dismissed to make a check green.

## Vulnerabilities

Reports come in through private vulnerability reporting on the repository. A report gets a reply within 7 days. A confirmed one is fixed and disclosed within 90 days, in a release with a published advisory that credits the reporter. The fix is not discussed in public before the release.

## Before going public

- The threats section, or the entry points in the brief, match the code.
- Every entry point has tests with malformed and oversized input.
- Every branch, tag and pull request is free of secrets and private data.
- The program has been run with the lowest privileges it claims to need.
