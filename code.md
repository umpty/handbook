# Code

Formatting and most style questions are settled by the formatter and the linter. This document covers what they cannot check.

## Clarity

- Names say what a thing is or does, in full words. No abbreviations beyond the common ones.
- A function does one thing. If its description needs "and", split it.
- Prefer plain code over clever code. The next reader has less context than the writer.
- Keep the happy path at the left margin. Return early for the exceptions.
- Make invalid states impossible to represent: use types, enums and constructors that validate, instead of checks scattered through the code.
- Avoid boolean parameters. Use two functions or an enum.
- No numbers or strings with hidden meaning inline. Name them.

## Size

- A function longer than a screen, or a file longer than about 500 lines, is a signal to look for a missing boundary. It is not a hard limit.
- Abstractions are extracted on the third use, not the first. Duplication is cheaper than the wrong abstraction.
- Do not build for a requirement that does not exist yet.

## Comments

- Code says what. Comments say why, and only when the why is not obvious.
- Public items get a short doc comment: what it does, what it returns, when it fails.
- No commented out code, no change history in comments, no decorative banners.
- `TODO` is not allowed without an issue reference, and unfinished work does not ship.

## Errors

- Fail early and loudly. An error message states what went wrong, with which input, and what the user can do about it.
- Never swallow an error. Handle it, or pass it up with context.
- Panics, uncaught exceptions and aborts are for bugs, never for bad input.
- Clean up on every path: files closed, locks released, temporary files removed.

## Output and logging

- Libraries do not print. They return values and errors.
- Programs log through one logging facility with levels. Debug output is off by default.
- Logs never contain secrets, tokens or personal data.

## Text in the repository

- English everywhere: code, comments, documentation, commits.
- Plain ASCII punctuation. No emoji, in code, documentation or output.
- UTF-8, LF line endings, final newline. `.editorconfig` holds the rest.
