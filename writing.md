# Writing

## README

Every README of a project has this shape, in this order. The handbook, `.github`, `install` and `homebrew-tap` are no projects and only share the logo and the name:

1. The logo, 72 pixels: `<img src=".github/logo.svg" width="72" height="72" alt="">`
2. The name as the only top level heading.
3. One sentence: what it does and for whom.
4. **Install and update.** One command each, or one block that is copied whole. See [updates.md](updates.md). Before the first release they are the commands the release will make true: try them with the output of `make build`, and keep `Not released yet.` above them.
5. **Usage.** The shortest real example, then the common ones.
6. **Configuration**, when there is any.
7. **Development.** `make check` and a link to `CONTRIBUTING.md`.
8. **License.**

A README describes what exists today. Planned features belong in the roadmap or in issues.

## Logo

Every project has its own mark in `.github/logo.svg`:

- A simple shape, recognisable at 32 pixels.
- SVG, `viewBox="0 0 512 512"`, a rounded square background with radius 96, two or three flat colours, no text, no gradients.
- Our own design. Not derived from the logo of another product.

## Tone

- Plain and factual. State what it does. No superlatives, no slogans, no exclamation marks.
- Short sentences, active voice, present tense.
- Plain ASCII punctuation, no emoji. CI rejects em dashes, emoji, check marks and other picture symbols in Markdown. The symbols of keyboard keys, such as the command and return key, pass.
- Examples are real and run as written.
- At most two badges: CI status and current version.

## Documentation

- `docs/` holds what does not fit the README. One topic per file, lowercase file names.
- Documentation changes in the same commit as the behaviour it describes.
- Explain why a thing is the way it is. The code already shows how.
- No screenshots of text. Images only where a picture is the content.

## Commits and pull requests

- A commit message is one short imperative line.
- A pull request states what changed and why, and what was not tested.
- Release notes are generated from merged pull request titles, so a title reads well on its own.

## Attribution

The repository records the work, not how it was produced. Commits carry the name of the person responsible for them and nothing else: no tool names, no generated-by lines, no co-author trailers for tools. The same holds for documentation, comments and release notes.
