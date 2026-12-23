# Network service

## Stack

Rust or Go for services that must be fast, small or long running. TypeScript when it shares types with a browser front end. Python for internal automation.

## Shape

```
transport -> handlers -> core -> storage
```

- **Transport.** HTTP or another protocol. Parses and validates every request into typed values, applies limits, authenticates. Knows nothing about the rules of the domain.
- **Handlers.** Thin. Call the core, map results and errors to responses.
- **Core.** The rules. No knowledge of HTTP or SQL.
- **Storage.** One module owns every query. The core talks to it through a narrow interface.

Configuration comes from the environment, is validated at startup, and the service refuses to start when it is wrong.

## First slice

One endpoint that reads and writes real storage, a health endpoint, structured logs, a container image, and an integration test that starts the service and calls it over the network.

## Hard parts

- **Every request is hostile.** Limits on body size, field length, time and rate. See [security.md](../security.md#input).
- **Authentication and authorization.** Checked in one place, on every route, denied by default. Authorization is tested per route for the wrong user, not only for the right one.
- **Timeouts everywhere.** On incoming requests, on every outgoing call, on every query. No call waits forever.
- **Failure of dependencies.** Decide per dependency what happens when it is slow or down. Retries have a limit, a backoff and are only for idempotent calls.
- **Migrations.** Schema changes are versioned files, applied automatically, and each release works with the schema of the previous one so a deploy can be rolled back.
- **Idempotency.** Any request a client may retry can be safely applied twice.
- **Shutdown.** On a stop signal the service stops accepting, finishes what is in flight and exits within a bound.
- **Observability.** Structured logs with a request identifier, metrics for rate, errors and duration, and a health check that tests the real dependencies.

## Tests

Unit tests on the core. Integration tests against the real storage engine in a container or in memory. Contract tests for the documented interface. A load test that holds the stated budget.

## Distribution

A minimal container image that runs as a non root user with a read only file system, and a single binary where the language allows it. Secrets come from the environment at runtime.

## Finished when

- The interface is documented and the documentation is generated from or tested against the code.
- It starts with one command and safe defaults.
- p99 latency and memory have stated budgets and a test that holds them.
- A restart or a crash loses no acknowledged data.
- Every route has a test for an unauthenticated and an unauthorized caller.
