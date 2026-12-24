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
| Fuzz | Anything that parses untrusted bytes | cargo-fuzz, `go test -fuzz`, libFuzzer, and what the page of the language names |
| End to end | A web interface in real browser engines | Playwright |
| Accessibility | Every screen | axe-core, and a person with a screen reader |
| Snapshot | Large structured output such as rendered text or generated files | insta |
| Benchmark | Any claim about speed, and every budget in the brief or in `docs/architecture.md`. Worst case budgets (callback, frame, start time) record the maximum and high percentiles over a long run, not an average | criterion for throughput, a harness in the repository for worst case |

Most tests are unit tests. Every feature has at least one integration test that runs it the way a user does.

## Rules

- Tests are deterministic. No dependence on the clock, test order, the network or the machine. Randomness is seeded, and a failing property test prints the seed that reproduces it.
- Unit tests touch no network and no shared files. Integration tests use temporary directories and local servers.
- Prefer the real thing over a mock when it is cheap: a real file, a real in memory database. Mock only what is slow, external or nondeterministic.
- A test has one reason to fail and a name that states the behaviour: `rejects_path_outside_root`.
- No sleeping to wait for something. Wait on the condition.
- A flaky test is fixed or removed the day it is noticed. It is never retried into passing.
- Test code is held to the same standard as the rest: linted, typed, readable.

## Coverage

`make test` fails below 90 percent line coverage, counted over every source file, also the ones no test loads. Some stacks hold branches and functions to the same floor. Coverage is a floor that catches untested code. It is not a goal, and a covered line is not a tested behaviour.

The floor applies to the core of a project. A project where a large part cannot run headless, such as a graphical shell, sets `COVERAGE` in `project.mk`, states the reason in `CONTRIBUTING.md` and never goes below 80. In Rust it leaves the floor alone and names the files in `UNCOVERED`, each with its reason in `CONTRIBUTING.md`. Such a file is a thin shell: what can be decided without the hardware lives in the core and is tested there.

The total hides the file that matters. The files where a fault costs the most (writing and deleting, parsing input, permissions, money, concurrency) are read in the report one by one, and what no test covers there is covered or explained in the pull request.

## Benchmarks

A performance budget is a number in the brief or in `docs/architecture.md` with a benchmark that measures it. A change that claims to be faster shows the numbers before and after. Benchmarks live in the repository and run on demand, not on every push. A comparison, with an earlier version or with another tool, runs both in turn in one session on a quiet machine, at least five times each, and states the median and the spread. An optimization is run many times before it is believed: a crash in one run out of three is a crash.

## Beyond tests

Before a release, run the program by hand through its main flows on every supported platform. Automated tests show that what was thought of works. Using it shows what was not thought of.
