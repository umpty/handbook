# PHP

## Toolchain

- PHP 8.5, pinned in `.php-version` and required in `composer.json`. CI installs it with `shivammathur/setup-php`.
- Composer 2.11 or newer with a committed `composer.lock`, for libraries too. `allow-plugins` is `false`, so no dependency runs code during an install. The cooldown policy in `composer.json` withholds versions younger than seven days.
- PHP-CS-Fixer formats to PER Coding Style, PHPStan checks types, PHPUnit runs tests in random order, composer-dependency-analyser finds unused and undeclared dependencies, `composer audit` checks advisories.
- `make check` needs the PCOV or Xdebug extension for coverage. `tests/coverage.php` enforces the floor, because PHPUnit has none.
- PHP-CS-Fixer refuses to run on a PHP release it does not know. The pin moves to a new release when the formatter supports it.
- Configuration files carry the `.dist` name. A local override without it is ignored by git and never used in CI.

## Types

- Every file starts with `declare(strict_types=1)`.
- Every parameter, return value and property has a native type. PHPDoc adds only what the language cannot say: `list<string>`, `array<string, int>`, `non-empty-string`, generics.
- PHPStan runs at level `max` with bleeding edge, strict rules and deprecation rules, tests included. No baseline.
- A `@phpstan-ignore` is allowed only with an error identifier and a reason on the same line.
- No `mixed` in public interfaces. Data that crosses a boundary (request, file, database row, environment) is parsed into typed objects at the boundary: readonly classes and enums, never loose arrays.

## Layout

| Size | Layout |
|---|---|
| Library or tool | `src/` under one PSR-4 namespace, `bin/<name>` only loads the autoloader and calls into `src/`, `tests/` mirrors `src/` |
| Web application | `public/index.php` is the front controller and the only PHP file in the web root. `src/` by feature, `templates/`, `config/`, `var/` for what the application writes |

The namespace is `Umpty\<Name>`. An entry point in `bin/` is listed in `phpstan.dist.neon` and `composer-dependency-analyser.php`, because it has no `.php` extension.

## Idioms

- Classes are `final` and properties `readonly` unless there is a reason. Extend through interfaces and composition.
- Enums instead of class constants or strings with meaning. `match` instead of `switch`.
- Strict comparison only: `===`, `in_array` with `true` as third argument. No `empty()`, no `@`, no `extract()`, no `eval()`, no variable variables.
- Exceptions: throw specific types, catch specific types. Never an empty `catch`.
- `DateTimeImmutable` with an explicit time zone. `random_int` and `random_bytes` for randomness.
- Processes start through `proc_open` with an argument list or `symfony/process`. Never a shell string.
- No code at file level outside entry points, no global state, no static mutable state. Dependencies arrive through the constructor.

## On the web

- Output is escaped for its context, by a template engine with automatic escaping. Never echo request data, never build HTML, SQL or shell commands by concatenation.
- Queries go through PDO prepared statements with `PDO::ATTR_EMULATE_PREPARES` off and `PDO::ERRMODE_EXCEPTION`. Identifiers that cannot be bound come from an allow list.
- Sessions: `session.use_strict_mode=1`, cookies `Secure`, `HttpOnly` and `SameSite=Lax` or stricter. The session id is regenerated on login and on every change of privilege.
- Every request that changes state carries a CSRF token, compared with `hash_equals`. `GET` never changes state.
- Uploads: a size limit, the type detected from the content with `finfo`, a generated file name, storage outside the web root. Moved with `move_uploaded_file`, never executed, never included.
- `include` and `require` take constant paths. A path, class name or callable never comes from input.
- No `unserialize` on data from outside. Use JSON with `JSON_THROW_ON_ERROR`.
- Passwords: `password_hash` with `PASSWORD_ARGON2ID`, `password_verify`, `password_needs_rehash`.
- Production sets `display_errors=0` and `expose_php=0`, logs errors, and sends a Content Security Policy.

## Releases

The version lives in `composer.json`, and `make lock` refreshes the lockfile hash after a change. `make build` writes `dist/<name>-<version>.tar.gz` from the last commit: the source without tests and tooling, with production dependencies and an optimized autoloader in `vendor/`. It runs after unpacking. The release workflow attaches that archive.

Packagist picks up a tag by itself through its GitHub hook and skips a tag that disagrees with the version in `composer.json`. There is no token and no `PUBLISH` step. A library is submitted to Packagist once, by hand.

## Preferred packages

Use these before looking further: `symfony/console` (arguments), `symfony/process` (processes), `psr/log` with `monolog/monolog` (logging), `guzzlehttp/guzzle` (HTTP), PDO (databases), `twig/twig` (templates), `cuyz/valinor` (mapping untrusted data to typed objects), `infection/infection` (mutation tests), `phpbench/phpbench` (benchmarks).

## Performance

- Production runs with OPcache on, `opcache.validate_timestamps=0` and the autoloader from `composer install --no-dev --classmap-authoritative`.
- Measure with `phpbench` before and after. Keep the benchmark in the repository.
- Fix the query count and the algorithm first. Stream large data with generators instead of loading it into arrays.
