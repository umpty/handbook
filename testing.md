# Testing

## What to test

- **Behaviour, not implementation.** A test calls the public surface and checks the result. It survives a refactor.
- **Every error path** that a user or caller can reach.
- **Every bug, once.** A fix comes with the test that would have caught it.
- **Boundaries.** Empty, one, many, maximum, malformed, duplicated, out of order.

## Kinds

| Kind | For | Tools |
|---|---|---|
| Unit | Core logic, in memory, fast | built in test runners |
| Integration | The program through its real entry points: the binary, the HTTP interface, real files in a temporary directory | built in test runners |
| Property | Parsers, encoders, data structures, anything with an invariant or a round trip | proptest, hypothesis, fast-check |
| Fuzz | Anything that parses untrusted bytes | cargo-fuzz |
| Snapshot | Large structured output such as rendered text or generated files | insta |
| Benchmark | Any claim about speed, and every budget in `docs/architecture.md` | criterion |

Most tests are unit tests. Every feature has at least one integration test that runs it the way a user does.

## Rules

- Tests are deterministic. No dependence on the clock, random seeds, test order, the network or the machine.
- Unit tests touch no network and no shared files. Integration tests use temporary directories and local servers.
- Prefer the real thing over a mock when it is cheap: a real file, a real in memory database. Mock only what is slow, external or nondeterministic.
- A test has one reason to fail and a name that states the behaviour: `rejects_path_outside_root`.
- No sleeping to wait for something. Wait on the condition.
- A flaky test is fixed or removed the day it is noticed. It is never retried into passing.
- Test code is held to the same standard as the rest: linted, typed, readable.

## Coverage

`make test` fails below 90 percent line coverage. Coverage is a floor that catches untested code. It is not a goal, and a covered line is not a tested behaviour.

A project may set a different floor in its own configuration when a large part of it cannot run headless, such as a graphical shell. It states the reason in `CONTRIBUTING.md` and never goes below 80.

## Benchmarks

A performance budget is a number in `docs/architecture.md` with a benchmark that measures it. A change that claims to be faster shows the numbers before and after. Benchmarks live in the repository and run on demand, not on every push.

## Beyond tests

Before a release, run the program by hand through its main flows on every supported platform. Automated tests show that what was thought of works. Using it shows what was not thought of.
