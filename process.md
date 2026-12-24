# Process

## Picking up a project

The repository is the only memory a project has. Whoever continues it, on any day, starts here:

1. Read `README.md`, `CONTRIBUTING.md` and `docs/brief.md`.
2. Read `docs/architecture.md`, `docs/roadmap.md` and the latest files in `docs/decisions/` where they exist.
3. Read the open issues, the open pull requests, the last twenty commits and the state of CI on `main`.
4. Run `make setup` and `make check`. If it fails on a clean clone, fixing that is the first task.
5. Run `scripts/sync-project` from the handbook. Commit what it changes as its own change before other work.
6. Run the program and use it.

Only then change something.

## Putting it down

Work stops at a point where someone else can continue without asking anything:

- `main` is green and everything finished is pushed.
- The roadmap, or the issues where there is no roadmap, say what is done and what is next.
- Unfinished work is on a pushed branch with a draft pull request that says what is left, or it is discarded.
- Every known bug and every gap has an issue.
- Decisions made along the way are in `docs/decisions/` or in the pull request that made them.
- Nothing needed to continue exists only in someone's head, a chat or a local file.

## A change

1. **Understand.** Read the code around the change and the documents it touches. Existing conventions in the project win over personal habit.
2. **Decide the smallest design** that solves the problem. If it changes a public interface, a file format or the architecture, write that down first: in `docs/decisions/` where the project has it, otherwise in the issue.
3. **Write the test, then the code.** A bug fix starts with a test that fails for the reason the bug exists.
4. **Run `make check`.** Fix what it reports. Do not silence it.
5. **Run the real thing.** Start the program and exercise the change the way a user would. Passing tests are not proof that it works.
6. **Read your own diff** from top to bottom before committing. Remove everything that is not part of the change.
7. **Commit, run `scripts/check-repo`** from the handbook for what CI checks around the code, **and push.** It looks for secrets in commits, so it comes after the commit and before anybody else can see it. A finding is amended away.
8. **Watch CI.** Red is fixed before anything else.

## Done

A change is done when all of these hold:

- It does what was asked, including the error paths and the edge cases.
- New behaviour has tests. Changed behaviour has changed tests.
- `make check` passes locally and CI is green.
- It was run for real, not only under test.
- Documentation that describes the changed behaviour is updated in the same change.
- Nothing is left behind: no debug output, no commented out code, no unused code, no unfinished stubs.
- Anything knowingly left out is stated in the pull request, not hidden.

A release has a higher bar than a change. See [quality.md](quality.md).

## Never

- Never weaken a check to make a change pass. No lowered thresholds, no skipped or deleted tests, no blanket ignores. The exceptions are the coverage floor in [testing.md](testing.md#coverage) and those the page of the language names, such as `SCAN` in [go.md](go.md) and `BUDGET` in [web.md](web.md). The reason goes into `CONTRIBUTING.md`.
- A single suppression is allowed when the tool is wrong. It goes on the exact line and carries the reason.
- Never commit a secret, a credential, a private key or personal data. Not in code, not in tests, not in history.
- Never commit code that does not run. No placeholders that pretend to work.
- Never copy code, text or assets from a source whose license does not allow it. See [dependencies.md](dependencies.md#provenance).
- Never rewrite published history on `main`. The one exception is removing a secret or private data before a repository goes public.

## When stuck

If the same fix has failed twice, stop changing code. Reproduce the problem in the smallest possible case, find the cause, then fix the cause. Do not stack workarounds.

If a requirement is unclear and the choice is expensive to reverse, ask the owner named in `docs/brief.md`. Without an answer, open an issue with the question, take the option that is cheapest to reverse and say so there. If the choice is cheap to reverse, choose the simplest option and state the choice.

## Commits and branches

- `main` always passes `make check`.
- Every change goes through a pull request and is squash merged once `gate` is green. A public repository enforces this and merges by itself: `gh pr create`, fill in the template, read the whole diff on the pull request page, then `gh pr merge --auto --squash`. In a private repository without a release, small changes may go straight to `main`.
- A pull request is read by someone who did not write it whenever a second contributor is active. Where there is none, the author reads it against the Done list before switching on the merge, and says so in the pull request.
- One change per commit. A commit message is one short imperative line: `Fix retry on timeout`. The reason goes into the pull request: only the title of it reaches `main`.
- Branch names are short and describe the change: `retry-timeout`.

## Issues

An issue states the observed behaviour, the expected behaviour and how to reproduce it. A feature request states the need before the solution. Work that is planned but not started lives in issues or in `docs/roadmap.md`, never in code comments.

## Maintenance

- A new issue gets a label and an answer within a week. Data loss and security reports come before all other work.
- Workers do the routine, every night, from `maintain.yml` in `umpty/.github`: they open a pull request in every project that is behind its template, merge those and the minor dependency updates that are green, and bring the Homebrew formulas up to date. A pull request of their own whose check got no free runner gets its checks run again, once a night.
- What they cannot decide ends up in one issue in `umpty/.github`, titled `Needs a person`: a major update, a security update, a change whose checks are red, or a release that stopped, a check of the worker that had no runner twice, or the number of projects the worker did not reach within its hour. It is handled the same week. Read the release notes of a major update before merging it. In a Kotlin project an update or a sync that moves a version needs `make lock` on its branch first.
- `scripts/maintain` does the same by hand.
- Before somebody joins the organization, run `scripts/org-policy`. From the second member on it also checks the base permission and who may invite outside collaborators: with one member those keep nobody out.
