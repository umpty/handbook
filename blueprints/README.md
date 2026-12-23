# Blueprints

A blueprint is the known good shape for one kind of software: the stack, the components, the first slice, the parts that usually go wrong and what a finished one looks like. Start from the blueprint that fits, and record every deviation in `docs/architecture.md` with the reason.

| Blueprint | For |
|---|---|
| [cli.md](cli.md) | A command line tool |
| [library.md](library.md) | A package other programs depend on |
| [service.md](service.md) | A network service or API |
| [web-app.md](web-app.md) | An application in the browser with a back end |
| [site.md](site.md) | A website that is mostly content |
| [desktop-app.md](desktop-app.md) | A native application with windows |
| [audio-app.md](audio-app.md) | Audio software: editors, synthesizers, a DAW |
| [game.md](game.md) | A game |
| [mobile-app.md](mobile-app.md) | An application for phones and tablets |
| [security-tool.md](security-tool.md) | A scanner, analyzer or other tool pointed at systems |

A project that spans two kinds follows both. A DAW follows `desktop-app.md` and `audio-app.md`.
