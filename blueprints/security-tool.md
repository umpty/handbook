# Security tool

A scanner, analyzer, fuzzer or other tool that is pointed at systems. It follows [cli.md](cli.md), and usually [service.md](service.md) when it runs as a worker.

## Stack

Python for breadth and speed of writing checks. Rust or Go when throughput matters or when it ships as a single binary.

## Shape

```
targets -> scheduler -> checks -> findings -> report
```

- **Targets and scope.** An explicit, validated list of what may be touched. Everything outside is refused in one place, before any request is made.
- **Scheduler.** Owns concurrency, rate limits, timeouts and retries for the whole run.
- **Checks.** Small, independent units with one job, a stable identifier and their own tests. A check takes a target and returns findings or nothing.
- **Findings.** A typed record: what, where, evidence, severity, confidence, how to verify, how to fix. The same record feeds every output format.
- **Report.** Text for people, JSON and SARIF for programs.

## First slice

One check against one target, with the scope guard and rate limit in place, producing one finding with evidence in JSON, tested against a local vulnerable fixture and a local clean one.

## Hard parts

- **Authorization.** The tool only acts on targets the operator has stated they may test. Scope is enforced by the tool, not left to the operator's care. Redirects, DNS and discovered hosts do not widen it.
- **Do no harm.** Safe by default: no destructive requests, no state changes, bounded load. Intrusive checks are opt in, named as such and off unless asked for.
- **False positives.** A finding without evidence is noise. Every check proves its claim, states its confidence, and is tested against a target that looks vulnerable but is not.
- **False negatives.** A benchmark of known vulnerable targets runs in CI and recall does not go down.
- **Hostile targets.** The tool parses untrusted responses. Limits on size, time and depth everywhere, and no evaluation of anything a target returns.
- **Reproducibility.** The same scan of the same target gives the same findings. Every finding carries the exact request that proves it.
- **Secrets in output.** Evidence can contain credentials and personal data. Redact by default.
- **Its own surface.** A tool that holds credentials and reaches into networks is a target. Apply [security.md](../security.md) to the tool with extra care.

## Tests

Each check has a vulnerable fixture, a clean fixture and a near miss. Fixtures run locally in containers, never against systems on the internet. A benchmark tracks recall and false positives per release. Fuzzing covers every parser of target responses.

## Finished when

- Zero findings on the clean fixtures and full recall on the vulnerable ones it claims to cover.
- Every finding can be verified by hand from its evidence in under a minute.
- A scan can be stopped and resumed, and never exceeds its stated load.
- It cannot be made to touch a target outside its scope.
- Output plugs into other tooling without a parser written for it.
