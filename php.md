# PHP

## Toolchain

- PHP 8.5, pinned in `.php-version` and required in `composer.json`. PHP-CS-Fixer refuses to run on a release it does not know, and is the last tool that does not support 8.6. The pin moves in the template when it does.
- CI installs PHP with `shivammathur/setup-php`: the runner images carry an older patch release or no PHP at all.
- Composer 2.11 or newer with a committed `composer.lock`, for libraries too. `make setup` and `make lock` refuse an older one, because it ignores the cooldown.
- PHP-CS-Fixer formats to PER Coding Style, PHPStan checks types, PHPUnit runs tests in random order, composer-dependency-analyser finds unused and undeclared dependencies.
- `make check` needs `jq`, and the PCOV or Xdebug extension for coverage. `tests/coverage.php` enforces the floor, because PHPUnit has none. Every file under `src/` counts, also one that no test loads.
- Configuration files carry the `.dist` name. A local override without it is ignored by git and never used in CI.

## Two templates

| Stack | For |
|---|---|
| `php` | A library, a command line tool, or code inside an existing PHP system |
| `php-app` | An application that people host themselves on ordinary PHP hosting |

`template-php-app` runs from a clone and updates with `git pull`:

- No runtime dependencies, because a clone has no `vendor/`. `make lint` refuses one. It has its own autoloader and an HTML builder that escapes everything.
- The release pull request sets the version in `src/Version.php`, and `make build` refuses any other. A release also ships `<name>.tar.gz`, so the latest archive has a fixed address.
- Everything of the user is in `var/`. The application refuses to start when the web server would serve it. On Apache it needs `mod_rewrite` and `AllowOverride All`, and the README says so.
- Changes to the database are listed in `src/Schema.php` and are never edited after a release. A renamed setting goes into `Config::RENAMED`. After a release with a new format, `make fixture` keeps its data for the upgrade test. The upgrade test fails when the fixture of an earlier format is missing.
- The extensions that `composer.json` requires are also in `Web::EXTENSIONS` and in the README, and a test compares the three. The program names a missing one, on the web and on the command line.
- The web server sends the files of `public/` itself. `public/.htaccess` adds `X-Content-Type-Options: nosniff` where Apache has `mod_headers`, and the nginx rules of the README add it too; the README names the servers where a file goes out without it. A file is kept by browsers for a year only under an address with `?v=`, on Apache with `mod_headers` and with the nginx rules alike; a page links every file of `public/` with the version, and the tests refuse a link without it.
- A new setting is added to an existing `config.ini` with its remark; nothing else in the file changes.
- `src/Platform/` and the entry points are managed files, so a fix to the way updates work reaches every project.
- The sample page has no accounts. Sign in comes before anything private.
- Browser tests live in `tests/browser/`, a Node project of its own with a `package-lock.json`, a `.node-version` and the `.npmrc` of `template-ts`. CI then runs `make browser`, which the project defines in `project.mk`. It ignores `node_modules/`, and it takes over `.github/dependabot.yml` to add an `npm` entry for that directory.

## Types

- Every file starts with `declare(strict_types=1)`.
- Every parameter, return value and property has a native type. PHPDoc adds only what the language cannot say: `list<string>`, `array<string, int>`, `non-empty-string`, generics.
- PHPStan runs at level `max` with bleeding edge, strict rules and deprecation rules on every PHP file in the repository, tests and entry points included. No baseline.
- A `@phpstan-ignore` is allowed only with an error identifier and a reason: `// @phpstan-ignore argument.type (the reason)`. The checks reject any other form.
- No `mixed` in public interfaces. Data that crosses a boundary (request, file, database row, environment) is parsed into typed objects at the boundary: readonly classes and enums, never loose arrays.

## Layout

| Size | Layout |
|---|---|
| Library or tool | `src/` under one PSR-4 namespace, `bin/<name>` only loads the autoloader and calls into `src/`, `tests/` mirrors `src/` |
| Web application | `public/index.php` is the front controller and the only PHP file in the web root. `src/` by feature, `var/` for what the application writes, and `templates/` and `config/` where the project has them |

The namespace is `Umpty\<Name>`. The checks find entry points in `bin/`, `public/` and `config/` by themselves.

## Idioms

- Classes are `final` and properties `readonly` unless there is a reason. Extend through interfaces and composition.
- Enums instead of class constants or strings with meaning. `match` instead of `switch`.
- Strict comparison only: `===`, `in_array` with `true` as third argument.
- Exceptions: throw specific types, catch specific types. Never an empty `catch`.
- `DateTimeImmutable` with an explicit time zone. `random_int` and `random_bytes` for randomness.
- Processes start through `proc_open` with an argument list or `symfony/process`. Never a shell string.
- No code at file level outside entry points, no global state, no static mutable state. Dependencies arrive through the constructor.

`make lint` rejects `empty()`, `@`, `eval()`, `extract()`, `global`, variable variables, shell functions and backticks, `unserialize()`, `md5()`, `sha1()`, `rand()`, `mt_rand()`, `uniqid()`, `DateTime` and debug output.

## Command line programs

- Write with `fwrite` or `SplFileObject`, not `echo`. When `echo` cannot write, PHP ends the process with code 255 and no message.
- A failed write is a warning, not an exception. Turn warnings into exceptions at the entry point, treat a closed pipe as the end of output, and report anything else on stderr with exit code 1. `Cli` in the template does this.
- An uncaught exception ends in code 255 with a stack trace. Errors a user can cause are caught in `Cli`.

## Dependencies

- Add one by writing it into `composer.json` and running `make lock`, which keeps every locked version and withholds releases younger than seven days. The waiting time is set in the `Makefile`, so a bare `composer require` or `composer update` does not wait.
- Keep `config.policy` out of `composer.json`. Dependabot runs an older Composer that leaves it out of the lockfile hash, and every one of its pull requests then fails `make lint`.
- `allow-plugins` is `false`, and Composer runs only the scripts of the project itself, so no dependency runs code during an install. The bill of materials needs a plugin: it has its own Composer project in `tools/sbom`, away from the dependencies of the project.
- `make audit` fails on a known vulnerability and on an abandoned package, development packages included, and on a runtime dependency whose license is not on the list in [dependencies.md](dependencies.md#licenses). A package offered under a choice of licenses passes when one of them is on the list. One that states no license, or only free text, is recorded after reading it at the source, in `.github/licenses.json` under the exact version, as in `{"vendor/name@1.2.3": "MIT"}`. The record is checked against the same list, an update asks for a new look, and an entry that is not needed fails. A finding that is accepted goes under `config.audit` in `composer.json` with its reason.

## On the web

[security.md](security.md#web) holds the rules. In PHP they mean:

- **Output.** A template engine with automatic escaping, or the HTML builder of `template-php-app`, writes all HTML. Its default covers HTML text and quoted attributes: a value in a script, a style or a URL is escaped for that place. No `raw` on data from outside. Never build HTML, SQL or shell commands by concatenation.
- **Queries.** PDO prepared statements, with `PDO::ATTR_EMULATE_PREPARES` off and `PDO::ERRMODE_EXCEPTION`. Identifiers that cannot be bound come from an allow list. In `template-php-app` the methods of `Database` take a `literal-string`, so `make lint` refuses a query that is built from a value.
- **Session settings.** `session.name=__Host-session`, `session.cookie_secure=1`, `session.cookie_httponly=1`, `session.cookie_samesite=Lax`, `session.use_strict_mode=1`. All are off or different by default in 8.5. Path, domain and identifier length are right by default and stay untouched.
- **Hosting we do not control.** An application that others host sets every session setting in code with `session_start([...])`, not in `php.ini`, and stores its sessions in its own database. The scheme and the address of the client come from `HTTPS` and `REMOTE_ADDR`. Forwarded headers count only from a proxy named in the configuration. In `template-php-app` that is the setting `proxy`: `X-Forwarded-Proto` is believed only from the addresses in it, and nothing else that is forwarded.
- **Session life.** `session_regenerate_id(true)` after sign in and every change of privilege. The idle and the absolute timeout are timestamps in the session, checked on every request: `session.gc_maxlifetime` only cleans up. Sign out calls `session_destroy()` and expires the cookie. Sessions are stored so that a password change can end all sessions of that user.
- **Cross site requests.** `GET` never changes state. Every other request is refused when `Sec-Fetch-Site`, or `Origin` where that is missing, says it comes from another site, or it carries the token of the framework. A token of our own is compared with `hash_equals`.
- **Uploads.** `upload_max_filesize`, `post_max_size` and `max_file_uploads` are set, `UPLOAD_ERR_OK` is checked, the type is detected from the content with `finfo`, the name is generated. The file goes through `move_uploaded_file` to a directory outside the web root and is sent back by a script, as an attachment unless its type is on an allow list. Never executed, never included.
- **Includes.** `include` and `require` take constant paths. A path, class name or callable never comes from input.
- **Requests to other servers.** Through an HTTP client, with the address checks from [security.md](security.md#input). `allow_url_fopen=0`, so that no file function fetches a URL.
- **Data.** No `unserialize`. JSON with `JSON_THROW_ON_ERROR`. XML without `LIBXML_NOENT` and `LIBXML_DTDLOAD`.
- **Passwords.** `password_hash` with `PASSWORD_ARGON2ID`, whose defaults exceed the required cost, then `password_verify` and `password_needs_rehash`. Parameters that carry a secret are marked `#[\SensitiveParameter]`.
- **Production.** Start from `php.ini-production`, which hides errors, logs them and keeps arguments out of stack traces. Add `expose_php=0`. The process can write to `var/` and nowhere else, and the web server runs no PHP file but `public/index.php`.

## Tests

Every test class names what it covers, and a deprecation, warning, notice, skipped or risky test fails the run.

- `assertSame` for scalars and arrays. `assertEquals` is for value objects and lists of them, and `make lint` refuses it for anything else.
- PHPStan does not know that warnings become exceptions, and calls `catch (ErrorException)` dead. The function that can cause one says `@throws ErrorException`.
- The dependency check sees an extension only through its classes and functions. SQLite is `new Pdo\Sqlite(...)`, not `new PDO('sqlite:...')`.

## Preferred packages

Use these before looking further: `symfony/console` (arguments), `symfony/process` (processes), `psr/log` with `monolog/monolog` (logging), `guzzlehttp/guzzle` (HTTP), PDO (databases), `twig/twig` (templates), `cuyz/valinor` (mapping untrusted data to typed objects), `infection/infection` (mutation tests), `phpbench/phpbench` (benchmarks).

## Performance

- Production runs with OPcache on and the autoloader from `composer install --no-dev --classmap-authoritative`.
- OPcache mixes two versions after an update of an application that people pull or unpack themselves. It looks at each file again at its own moment, or never, so a cached class of the old version asks for one that is gone, and the site is down until the cache expires. No setting prevents that. `src/Platform/Release.php` of `template-php-app` does: a request shortly after an update runs without the cache.
- `opcache.validate_timestamps=0` belongs to a deploy that restarts PHP itself.
- Measure with `phpbench` before and after. Keep the benchmark in the repository.
- Fix the query count and the algorithm first. Stream large data with generators instead of loading it into arrays.

## Release

`<name>-<version>.tar.gz` on the GitHub release: the source without tests and tooling, with production dependencies and an optimized autoloader in `vendor/`. It runs after unpacking.

The version is the tag. `composer.json` has no `version` field, as Composer and Packagist advise, and `make lint` rejects one. A release of a library or tool therefore changes no file: the pull request titled `Release vX.Y.Z` in [releases.md](releases.md#shipping-a-version) is an empty commit. The build writes the version into the archive, readable with `Composer\InstalledVersions`. A prerelease is tagged `v1.0.0-RC1`, with `alpha`, `beta` or `RC`.

Packagist picks up a tag by itself through its GitHub hook. There is no token and no `PUBLISH` step. A library is submitted to Packagist once, by hand.
