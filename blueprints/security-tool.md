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
- **Findings.** A typed record: what, where, evidence, severity, confidence, how to verify, how to fix, the check identifier, a CWE identifier, a CVSS 4.0 vector where one applies, and a fingerprint that is the same on every run. The same record feeds every output format.
- **Report.** Text for people. JSON with a documented, versioned schema, one finding per line, for programs. SARIF 2.1.0 when findings point at files.

## First slice

One check against one target, with the scope guard and rate limit in place, producing one finding with evidence in JSON, tested against a local vulnerable fixture, a local clean one, and a target outside the scope that is refused.

## Hard parts

- **Authorization.** The tool only acts on targets the operator has stated they may test. Scope is enforced by the tool, not left to the operator's care. Exclusions win over inclusions. Scope is checked against the address connected to, on every connection: resolve once, check, connect to that address. Redirects, DNS answers, links and discovered hosts do not widen it. Hosts run by a third party, such as a CDN or a cloud provider, are out of scope unless named.
- **Do no harm.** Safe by default: no destructive requests, no state changes, bounded load. Intrusive checks are opt in, named as such and off unless asked for.
- **Identify itself.** Every request carries the tool name, version and a contact or opt out address set by the operator. Nothing is disguised unless a check needs it and the operator asks.
- **Back off.** Rate limits hold per host as well as per run. A 429, a `Retry-After`, timeouts or a rising error rate slow the scan. A stop takes effect at once.
- **False positives.** A finding without evidence is noise. Every check proves its claim, states its confidence, and is tested against a target that looks vulnerable but is not.
- **False negatives.** A suite of known vulnerable fixtures runs in CI and recall does not go down.
- **Accepted findings.** A finding can be accepted in a file with a reason and an end date. It is reported as accepted, not hidden.
- **Hostile targets.** The tool parses untrusted responses. Limits on size, time and depth everywhere, and no evaluation of anything a target returns.
- **Reproducibility.** The same responses give the same findings in the same order. A run records tool version, check versions, configuration and time. Every finding carries the exact request that proves it, with credentials redacted.
- **Audit trail.** Every request is logged with time, target, check and result, so the operator can show exactly what was done.
- **Secrets in output.** Evidence can contain credentials and personal data. Redact by default. Reports and logs are readable by the owner only and hold the least that proves the finding.
- **Its own surface.** A tool that holds credentials and reaches into networks is a target. Apply [security.md](../security.md) to the tool with extra care.

## Tests

Each check has a vulnerable fixture, a clean fixture and a near miss. Fixtures run locally in containers, never against systems on the internet. Recall and false positives are tracked per release. Fuzzing covers every parser of target responses.

## Finished when

- Zero findings on the clean fixtures and full recall on the vulnerable ones it claims to cover.
- Every finding can be verified by hand from its evidence in under a minute.
- A scan can be stopped and resumed, and never exceeds its stated load.
- It cannot be made to touch a target outside its scope.
- Output plugs into other tooling without a parser written for it.
