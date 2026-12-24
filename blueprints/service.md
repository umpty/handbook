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

## Interface

- The interface is an OpenAPI document in the repository. Contract tests check the running service against it.
- Errors have one shape everywhere: problem details (RFC 9457) with a stable `type` a client can branch on. No stack traces, no internals.
- A breaking change gets a new version in the path. Within a version, changes only add. A route that will go says so with `Deprecation` and `Sunset` headers first.
- Every list is paginated with a cursor and a maximum page size.
- A request refused for load gets 429 or 503 with `Retry-After`.
- A request that creates something accepts an idempotency key chosen by the client and replays the stored response on a repeat.
- Unknown fields in a request are rejected. A response names its fields and never returns a stored record whole.
- Times are UTC in RFC 3339. Identifiers are opaque strings.

## First slice

One endpoint that reads and writes real storage created by the first migration, with authentication if the service will have any, the error format decided, a liveness and a readiness endpoint, structured logs, a container image, deployed where it will run, and an integration test that starts the service and calls it over the network.

## Hard parts

- **Every request is hostile.** Limits on body size, field length, time and rate. See [security.md](../security.md#input).
- **Authentication and authorization.** Authentication happens once, in the transport, on every route, denied by default. The core receives the caller and decides per object, not per route. Tests cover no caller, the wrong role and the wrong owner. Tokens use a standard protocol and a maintained library. Never design one.
- **Timeouts everywhere.** On incoming requests, on every outgoing call, on every query. No call waits forever.
- **Failure of dependencies.** Decide per dependency what happens when it is slow or down. Retries have a limit, a backoff and are only for idempotent calls.
- **Overload.** Queues and concurrency are bounded. Past the limit the service refuses quickly instead of slowing down for everyone.
- **Storage.** Constraints live in the schema, not only in code. A change that spans statements is one transaction. The connection pool is bounded and every query has a timeout. Backups run on a schedule and a restore has been done.
- **Migrations.** Schema changes are versioned files, applied on start or by one step of the deploy, under a lock, before new code takes traffic. Every migration keeps the previous release working, so old and new code run side by side and a rollback needs no schema change. A breaking change is split over releases: add, backfill, switch, remove.
- **Background work.** Jobs live in a durable queue, run at least once and are therefore idempotent. Failures retry with backoff and end in a dead letter list that someone reads. A write and the message about it commit together.
- **Shutdown.** On a stop signal the service fails readiness, stops accepting, finishes what is in flight and exits within a bound shorter than the kill timeout of the platform.
- **Health.** Two endpoints. Liveness says this process can make progress and checks nothing outside it. Readiness says it can take traffic and checks the dependencies it cannot serve without, with a short timeout. A failing dependency takes an instance out of rotation. It never restarts it.
- **Observability.** Structured logs on stdout, one JSON object per line, with a request identifier. Metrics for rate, errors, duration and saturation. An incoming trace context is accepted and passed on with every outgoing call.
- **Deploy and rollback.** New instances take traffic only when ready. Old ones drain. A rollback is one command and has been done once on purpose.

## Tests

Unit tests on the core. Integration tests against the same storage engine as production, in a container. Contract tests for the documented interface. A load test that holds the stated budget.

## Distribution

A single binary where the language allows it, and a container image. A `Dockerfile` in the root is enough: the release builds and publishes the image. For a language that ships a binary it copies the one that was released and runs nothing:

```dockerfile
FROM gcr.io/distroless/static-debian13:nonroot@sha256:<digest>
ARG TARGETPLATFORM
COPY image/$TARGETPLATFORM/<name> /usr/local/bin/
COPY image/$TARGETPLATFORM/LICENSE image/$TARGETPLATFORM/NOTICES /licenses/
USER nonroot
ENTRYPOINT ["/usr/local/bin/<name>"]
```

- Every image is pinned to a digest, also in `COPY --from`, in a mount and in a `# syntax=` line, and the last stage names a user that is not root, written out and not in a variable. The checks refuse anything else. The project adds the `docker` ecosystem to its `.github/dependabot.yml`, and lists that file in `.github/unmanaged`, so the digest moves. Dependabot reads only `FROM` lines: an image that is copied or mounted from gets its own line, `FROM <image>:<tag>@sha256:<digest> AS <name>`, and is used as `--from=<name>`. Leave out `# syntax=`, because nothing moves its digest.
- The archives only exist in the release. To build the image before it, put the program, `LICENSE` and `NOTICES` into `image/linux/amd64/` or `image/linux/arm64/`, and list `/image/` in `.gitignore`.
- A program linked against the C library needs `base-debian13` or `cc-debian13` instead of `static-debian13`. A C# program needs `cc-debian13`: it loads `libgcc`, which `base-debian13` does not have.
- A C# program with a native library unpacks it under the home directory of its user on the first start, see [csharp.md](../csharp.md#release). In the image above that is `/home/nonroot`, so it starts only with the volume mounted there. A service without that volume sets `ENV DOTNET_BUNDLE_EXTRACT_BASE_DIR=/tmp/.net` in the `Dockerfile` and has `tmpfs: ["/tmp:exec"]` in its `compose.yaml`. Without `exec` the library cannot be loaded.
- The image runs with a read only file system and without capabilities. Everything it writes goes to one volume, mounted on a directory that the image has and that belongs to its user: `/home/nonroot` in the image above. Docker creates any other path as root, and the service cannot write there.
- Secrets come from mounted files or the environment at runtime, never from the image.
- The README has a `compose.yaml` that works as it is: the image with the tag `latest`, the volume, `read_only: true`, `cap_drop: [ALL]`, `no-new-privileges` and a health check. Updating is `docker compose pull && docker compose up --detach`.
- After the first release the owner sets the package to public once, in its settings on GitHub. There is no other way to do that.

## Finished when

- The interface is documented and the documentation is tested against the code.
- It starts with one command and safe defaults.
- p99 latency and memory have stated budgets and a test that holds them.
- Killing the process during writes loses no acknowledged data, shown by a test.
- A deploy and a rollback under load drop no requests.
- A restore from backup has been done and timed.
- Every route has a test for an unauthenticated caller, an unauthorized caller and a caller who owns a different object.
