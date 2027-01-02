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

READMEs, help output and web pages never say what was or was not tested or tried, never explain tests or proofs, and never call a program unproven, a trial or untried on real hardware. They read as the texts of a finished product: what it does, how to install and use it, what it needs, and its real limits as plain facts.

## Logo

Every project has its own mark in `.github/logo.svg`. It is a member of one family: the face of umpty, with one detail that tells what the program does. A tool that finds lost variables misses an eye, one that restores backups has an arrow back as its mouth.

- SVG, `viewBox="0 0 512 512"`, a rounded square with radius 96 in one flat color, and plain shapes in `#111`. No text, no gradient, no third color.
- Start from the mark of umpty: eyes with radius 44 at 176, 196 and 336, 196, and a mouth of 248 by 88 at 132, 304. Change one thing and leave the rest alone. That one thing may be bold, such as a band over the full width. Nothing sticks out of the rounded square: a band follows the corners. The mark stays calm and keeps its empty space.
- One idea. The detail comes from what the program does, not from its name or its language. When it needs an explanation it is the wrong detail.
- The color comes from the list of `scripts/mark parts`, and is not that of a project of the same kind. Yellow belongs to umpty.
- Recognisable at 16 pixels, on a white and on a dark page. Look at it there before it is committed.
- Our own design. Not derived from the logo of another product.
- Made before the first feature. The repository is public from the start, and a release with the mark of the organization is refused.

`scripts/mark` helps with both halves of the work:

```sh
scripts/mark parts
scripts/mark draw '#ff9e2c' dot check bar > ../<name>/.github/logo.svg
scripts/mark check ../<name>
```

`draw` puts a mark together from known parts. A shape that is not among them is drawn by hand, and is welcome when it says more. `check` holds the mark against these rules and against the marks of all other public projects. It refuses one that is nearly the same as another in the same color, and names the projects that have nearly the same face in another color. Choose another detail then, unless nothing else says it as well.

## Topics

GitHub finds a repository by its topics and its description, so every project has 5 to 10 topics. They are the words somebody types who has the problem and does not know the name:

- What it is for, in more than one wording: `duplicate-files`, `deduplication`, `disk-space`.
- What it is: `cli`, `library`, `desktop-app`, `self-hosted`, `web-app`.
- The language, which `scripts/new-project` sets, and the platforms where they matter.

Look at the topics of the tools in the prior art and take the ones people use: a page such as `github.com/topics/<topic>` shows how many repositories have it. Only what is true: no name of another product, and nothing the project does not do.

```sh
gh repo edit umpty/<name> --add-topic duplicate-files,deduplication,disk-space,cli
```

A release with fewer than 5 is refused. A project with a site also has its address on the repository page: `gh repo edit --homepage <address>`.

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
