# On the web

Software that can run entirely in the browser is published there. Nobody has to install it, nobody has to update it, it works on every system, and hosting costs nothing. Prefer it whenever these hold:

- It needs no secret and no server of its own. All work happens on the machine of the user.
- What the browser offers is enough: files the user picks, storage in the browser, canvas, audio, workers, WebAssembly.
- A page is a sensible place for it. A tool that belongs in scripts and pipes is a command line tool.

Speed is rarely a reason against it: heavy work goes into a Rust module compiled to WebAssembly, in a worker.

What needs a server follows [blueprints/service.md](blueprints/service.md) and [blueprints/web-app.md](blueprints/web-app.md). A project that is not a web project can still have a page: documentation, or a demonstration that runs in the browser.

## GitHub Pages

The stack is `web`. Its template publishes to `https://umpty.github.io/<name>/`:

- Every merge to `main` with a green `gate` is live a minute later. There is no other way to deploy, and no branch with built files.
- A bad deploy is undone by reverting the pull request.
- The address contains the name of the project, so every link in the page is relative to the base path. The build sets it.
- Reloading any address works. An application with routes ships a `404.html` that loads the application, or uses the part after `#`.
- Published sites stay under 1 GB and about 100 GB of traffic a month. Large downloads belong on the release.

## What Pages cannot do

- **No response headers.** The Content Security Policy goes into a `meta` element as the first thing in `head`. It cannot stop other sites from framing the page, so a page where a click has consequences checks that it is the top window. Features that need isolation headers, such as threads in WebAssembly, are not available.
- **One origin for all projects.** Every project under `umpty.github.io` shares storage, cookies and permissions with every other one. So: names in storage start with `<name>:`, a service worker is registered with the path of the project as its scope, and nothing secret is ever stored. A project that must hold something sensitive gets its own domain first.
- **Nothing private.** Everything published is readable by anyone, source maps included.

## Data of the user

- It stays on the machine of the user. The page says so where data goes in.
- Stored data carries a version and migrates as in [updates.md](updates.md#what-makes-an-update-safe). A user can export and import everything as a file, because a browser may clear storage at any time.
- It works offline after the first visit where that makes sense, and then a new version takes over at the next start, never in the middle of work.
- No requests to third parties. Fonts, scripts and icons are part of the site.
