# Process

## Picking up a project

The repository is the only memory a project has. Whoever continues it, on any day, starts here:

1. Read `README.md`, `CONTRIBUTING.md` and `docs/brief.md`.
2. Read `docs/architecture.md`, `docs/roadmap.md` and the latest files in `docs/decisions/` where they exist.
3. Read the open issues and the last twenty commits.
4. Run `make setup` and `make check`. If it fails on a clean clone, fixing that is the first task.
5. Run the program and use it.

Only then change something.

## Putting it down

Work stops at a point where someone else can continue without asking anything:

- `main` is green and everything finished is pushed.
- The roadmap says what is done and what is next.
- Every known bug and every gap has an issue.
- Decisions made along the way are in `docs/decisions/` or in the commit that made them.
- Nothing needed to continue exists only in someone's head, a chat or a local file.

## A change

1. **Understand.** Read the code around the change and the documents it touches. Existing conventions in the project win over personal habit.
2. **Decide the smallest design** that solves the problem. If it changes a public interface, a file format or the architecture, write that down first: in the issue for a tool, in `docs/decisions/` for a product.
3. **Write the test, then the code.** A bug fix starts with a test that fails for the reason the bug exists.
4. **Run `make check`.** Fix what it reports. Do not silence it.
5. **Run the real thing.** Start the program and exercise the change the way a user would. Passing tests are not proof that it works.
6. **Read your own diff** from top to bottom before committing. Remove everything that is not part of the change.
7. **Commit and push.**

## Done

A change is done when all of these hold:

- It does what was asked, including the error paths and the edge cases.
- New behaviour has tests. Changed behaviour has changed tests.
- `make check` passes locally and CI is green.
- It was run for real, not only under test.
- Documentation that describes the changed behaviour is updated in the same change.
- Nothing is left behind: no debug output, no commented out code, no unused code, no unfinished stubs.
- Anything knowingly left out is stated in the commit or pull request, not hidden.

A release has a higher bar than a change. See [quality.md](quality.md).

## Never

- Never weaken a check to make a change pass. No lowered thresholds, no skipped or deleted tests, no blanket ignores.
- A single suppression is allowed when the tool is wrong. It goes on the exact line and carries the reason.
- Never commit a secret, a credential, a private key or personal data. Not in code, not in tests, not in history.
- Never commit code that does not run. No placeholders that pretend to work.
- Never copy code, text or assets from a source whose license does not allow it. See [dependencies.md](dependencies.md#provenance).
- Never rewrite published history on `main`.

## When stuck

If the same fix has failed twice, stop changing code. Reproduce the problem in the smallest possible case, find the cause, then fix the cause. Do not stack workarounds.

If a requirement is unclear and the choice is expensive to reverse, ask. If it is cheap to reverse, choose the simplest option and state the choice.

## Commits and branches

- `main` always passes `make check`.
- Before the first release, small changes may go straight to `main`. From the first release on, every change goes through a pull request with green CI and is squash merged.
- One change per commit. A commit message is one short imperative line: `Fix retry on timeout`. Add a body only when the reason is not obvious from the diff.
- Branch names are short and describe the change: `retry-timeout`.

## Issues

An issue states the observed behaviour, the expected behaviour and how to reproduce it. A feature request states the need before the solution. Work that is planned but not started lives in issues or in `docs/roadmap.md`, never in code comments.
