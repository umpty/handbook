# Quality

The checks keep bad work out. They do not make good work. This is the bar a release is held to on top of `make check`.

## The bar

1. **It solves the whole problem.** Someone with the problem in the brief, or in the current milestone of the roadmap, can finish their task with this and nothing else. A feature that is half there is left out.
2. **The first five minutes work.** Install with one command, first useful result without reading more than the top of the README, no configuration required.
3. **It is better at something.** The brief names what this does better than existing tools. That claim is true in the release, and shown in the README with a real example.
4. **It is fast.** Start time and the main operation meet the budget of the blueprint, measured.
5. **It fails well.** Wrong input, missing files, no network, no permission: each gives a clear message and leaves nothing broken.
6. **It looks deliberate.** Output, screens, documentation and the repository page are consistent and finished. Nothing is default, placeholder or left over.
7. **It is safe to run.** [security.md](security.md) holds, and the defaults are the safe ones.
8. **It updates without trouble.** One command brings any earlier version to this one with everything intact. See [updates.md](updates.md).
9. **It can be continued by someone else.** The repository alone is enough to understand it and carry on.

A release that misses one of these is not released. Cut scope until it meets all nine.

## Review passes

Before every release, and at the end of every milestone of a product, go through the project once per lens. Each pass is done on its own, reading the code and using the program, and ends in fixes or issues.

The outcome is an issue titled `Release vX.Y.Z` with one line per pass: what was done and what it found. A patch release that only fixes bugs needs the Correctness pass on the diff. Every other release needs all seven.

| Pass | Question | How |
|---|---|---|
| Correctness | Does it do what the brief and README say, in every case? | Walk each documented feature by hand, including the error paths. Read the diff since the last release |
| Security | Can input, a dependency or a network peer make it misbehave? | Walk the threats table, or the entry points in the brief, entry by entry. Try malformed, oversized and hostile input at every entry point |
| Performance | Does it meet its budgets with realistic data? | Run the benchmarks. Profile the main flow with large input. Look at memory, not only time |
| Interface | Is every screen, message and option clear and consistent? | Use it start to finish as a new user. Read every string. Check every state: empty, loading, error |
| Code | Would a new contributor understand this? | Read the largest and the most changed files. Remove what is unused. Simplify what needs explaining |
| Documentation | Is every statement in the README and docs true today? | Follow the README on a clean machine, exactly as written |
| Dependencies | Is each one still needed, maintained and safe? | Read the dependency list. Remove, replace or update |

`scripts/check-repo --release` has to pass before the pull request of a release is opened.

## Signs it is not ready

- The README describes things that are planned.
- A feature works only in the demonstrated case.
- There is a known bug without an issue.
- An error is caught and ignored somewhere.
- A test was skipped to get a release out.
- The author would not use it themselves.
