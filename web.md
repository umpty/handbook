# On the web

Software that can run entirely in the browser is published there. Nobody has to install it, nobody has to update it, it works on every system, and hosting costs nothing. Prefer it whenever these hold:

- It needs no secret and no server of its own. All work happens on the machine of the user.
- What the browser offers is enough: files the user picks, storage in the browser, canvas, audio, workers, WebAssembly.
- A page is a sensible place for it. A tool that belongs in scripts and pipes is a command line tool.
- It is not a shop and not a paid online service. The terms of GitHub do not allow those on Pages.

Speed is rarely a reason against it: heavy work goes into a Rust module compiled to WebAssembly, in a worker.

What needs a server follows [blueprints/service.md](blueprints/service.md) and [blueprints/web-app.md](blueprints/web-app.md). A project that is not a web project can still have a page: documentation, or a demonstration that runs in the browser.

## Toolchain

The stack is `web`. Node, npm, types and idioms are those of [typescript.md](typescript.md). What differs:

- Vite builds the site, and its only output is static files. No framework. A warning of the build is an error.
- biome also formats and lints CSS and HTML. It rejects a hex colour outside `src/tokens.css`, a class or a custom property that does not exist, a class nothing uses, and CSS that is not [Baseline widely available](https://web.dev/baseline).
- In `src/` biome also rejects what the policy of the page or the shared origin forbids: HTML from a string (`innerHTML`, `outerHTML`, `insertAdjacentHTML`, `document.write`), an event handler set as an attribute, a timer with a string, `localStorage.clear()` and `sessionStorage.clear()`, and a name for storage, a database or a cache that is written out and does not start with `<name>:`. A name that is held in a constant is not seen. `.github/browser.ts` proves each rule.
- knip follows `@import` in the stylesheets of `src/`, so a package that only a stylesheet uses counts as used, and a stylesheet that nothing links is reported.
- html-validate checks the built pages: valid HTML, every internal link and `#` target exists and stays under the base path, the policy comes first and is strict (scripts only from the site itself or by hash, trusted types required), nothing is inline.
- What is in `dependencies` ships. The build fails when anything in the site, from a script, a stylesheet, a page or a worker, comes from a package outside `dependencies`, and names it. A module in `src/` cannot import from `devDependencies`, so the bill of materials, the license check and `licenses.md` in the site are complete. The build fails when a package that ships has no license text: read it at the source and put it in `.github/notices/<name>.txt`, named as in [templates.md](templates.md#releaseyml).
- `make dev` serves the site while working on it.
- `make setup` downloads the three browsers. `BROWSERS=chromium` limits it on a slow connection, but `make test` needs all three.
- `BUDGET` in `project.mk` is the size of the whole site in kilobytes, compressed and without source maps and `licenses.md`, 100 by default. `make lint` fails above it. A project with large assets raises it and gives the number in its brief and the reason in `CONTRIBUTING.md`.

## Layout

| Path | Holds |
|---|---|
| `index.html`, `404.html`, `<page>/index.html` | One file per page. The build finds them by itself. Each links the stylesheets and one script. `404.html` has no script |
| `src/tokens.css` | Every value of [design.md](design.md) |
| `src/breakpoints.css` | The named widths, as `@custom-media`. A stylesheet that uses one imports this file |
| `src/base.css`, `src/page.css` | Elements and components, then the page |
| `src/main.ts` | Connects the page to the modules. Everything else is a module without a page |
| `src/settings.ts` | Stored preferences, with the name of the project as prefix and a version |
| `public/` | Files that keep their name, such as `robots.txt` for a site with its own domain. Only when needed |
| `test/unit/` | Vitest in Chromium: real storage, canvas and styles instead of an imitation |
| `test/e2e/` | Playwright in Chromium, Firefox and WebKit against the built site, served under its base path the way Pages serves it |

A file copied into `public/` from a package is a vendored copy: no build can see where it came from, so its source and license are recorded, and its notice is kept, as [dependencies.md](dependencies.md) asks. A link from `public/` into a package is judged like any other file of the site.

- `test/e2e/site.spec.ts` runs for every page without being touched: no violation in axe in light and dark, visible focus, no horizontal scrolling at 320 pixels.
- Import `test` from `test/e2e/site.ts`, never from Playwright. It fails a test when the page logs an error or a warning, or asks another origin for anything. `expectAccessible` and `expectFits` check a state that a test has reached.
- The coverage floor is over unit tests and counts lines, branches and functions of every file in `src/`.
- `test/unit/tokens.test.ts` checks the contrast of each text and background pair in both schemes. A new pair is added there.

## GitHub Pages

The template publishes to `https://umpty.github.io/<name>/`:

- Every merge to `main` with a green `gate` is deployed, and `gh workflow run ci` deploys `main` again. There is no other way to deploy, and no branch with built files. A bad deploy is undone by reverting the pull request.
- `check` keeps the site it tested as an artifact. `deploy` in `ci.yml` publishes exactly those files and runs nothing else. It is a job of the project and not a shared workflow, because it needs `pages: write` and `id-token: write`.
- Pages tells browsers to keep every file for ten minutes. Whoever opens the address again within that time can get the previous version. A reload asks again.
- A deploy removes the files of the previous one. A page that is still open fails when it loads a module later, so a site loads its modules at the start, or handles `vite:preloadError` by offering a reload.
- The address contains the name of the project, so every link is relative and starts with `./` or `../`. The built site works at any address.
- `404.html` is the exception. It is served at every address that does not exist, so its `base` element holds the path. A project with its own domain, or somebody who hosts it elsewhere, changes that line. The domain also goes into the canonical address and into `vite.config.ts`, `html-validate.config.ts` and `test/e2e/site.ts`, which the project then takes over.
- An application with routes keeps them after the `#`, which works for every address. Routes in the path need a `404.html` that loads the application, and are then answered with status 404, which search engines and link previews do not accept.
- A published site stays under 1 GB, about 100 GB of traffic a month, and ten minutes per deploy. Large downloads belong on the release.

Pages is off in a private repository, and `deploy` is skipped there. `scripts/protect` switches it on in a public one, with GitHub Actions as the source and `main` as the only branch that may deploy. `scripts/publish` starts the first deployment.

## What Pages cannot do

- **No response headers.** The Content Security Policy goes into a `meta` element, before everything else in `head` except the character set. `frame-ancestors` does not work there, so other sites can frame the page. One where a click has consequences checks that it is the top window. Threads in WebAssembly need isolation headers. Only a service worker can add those, so plan without threads.
- **One origin for all projects.** Every project under `umpty.github.io` shares storage, cookies and permissions with every other one. So: names in storage, databases and caches start with `<name>:`, a service worker is registered with the path of the project as its scope, and nothing secret is ever stored. `localStorage.clear()` empties every project. A project that must hold something sensitive gets its own domain first.
- **Nothing private.** Everything published is readable by anyone, source maps included. GitHub logs the address of each visitor.

## Content Security Policy

The template starts from `default-src 'none'` and allows its own scripts, styles, images and requests. Add what a feature needs, by name, on that page only.

- No inline script, style or event handler, and no `'unsafe-inline'` or `'unsafe-eval'`. WebAssembly needs `'wasm-unsafe-eval'` in `script-src`. A file the user picks, shown as an image, needs `blob:` in `img-src`.
- Trusted Types are on and no policy may be created, so `innerHTML` and everything like it fails. Build the page from elements and text.
- zod tries `new Function` when the first object schema is made. The policy refuses that and reports it, which fails every end to end test. Call `z.config({ jitless: true })` in one module of the project, and import `z` from that module everywhere, so that it runs before any schema exists. The build fails when zod is in the site and no module does this.
- The address of a worker counts as script, so it needs one policy. Name it after the project in `trusted-types`, and give it only addresses that the build made. `src/trusted.ts` takes the factory as a parameter, because Chromium always has one and a test must also run without:

```ts
type Rules = { readonly createScriptURL: (url: string) => string };
type Factory = { readonly createPolicy: (name: string, rules: Rules) => Rules };

declare global {
  interface Window {
    readonly trustedTypes?: Factory;
  }
}

const rules: Rules = { createScriptURL: (url) => url };

/** A browser without trusted types takes the address as it is. */
export function policy(factory: Factory | undefined): Rules {
  return factory?.createPolicy('<name>', rules) ?? rules;
}

export const trusted: Rules = policy(window.trustedTypes);
```

`test/unit/trusted.test.ts`:

```ts
import { expect, test } from 'vitest';
import { policy, trusted } from '../../src/trusted.ts';

test('the policy of the browser keeps the address', () => {
  expect(String(trusted.createScriptURL('./work.js'))).toBe('./work.js');
});

test('a browser without trusted types gets the address as it is', () => {
  expect(policy(undefined).createScriptURL('./work.js')).toBe('./work.js');
});
```

```ts
import address from './work.ts?worker&url';

const worker = new Worker(trusted.createScriptURL(address), { type: 'module' });
```

## Data of the user

- It stays on the machine of the user. The page says so where data goes in.
- Stored data carries a version and migrates as in [updates.md](updates.md#what-makes-an-update-safe). A user can export and import everything as a file, because a browser may clear storage at any time. Safari does so after seven days of use without a visit to the site.
- Storage can be full, blocked or damaged. The page works without it and says that nothing was saved.
- No requests to third parties. Fonts, scripts and icons are part of the site.

## Offline

Not in the template, because a service worker outlives the deploy that installed it. An application that is useful without a network adds one, and a site that is only read does not. Then:

- The build writes `offline.js` next to `index.html`, with the list of all built files except source maps and `404.html`, and a hash over their content as the version. A small plugin in `vite.config.ts` does this, so the project takes that file over. Everything of one version is in one cache, so versions never mix.
- A new version is installed in the background and waits. At the next start the page finds it waiting, asks it to take over and reloads, before the user has done anything. With another tab open it keeps waiting.
- Caches of older versions are deleted when the new one takes over, and only those of this project.

```js
const cache = '<name>:<hash>';
const files = ['./', './assets/...'];

addEventListener('install', (event) => {
  const requests = files.map((file) => new Request(file, { cache: 'reload' }));
  event.waitUntil(caches.open(cache).then((store) => store.addAll(requests)));
});
addEventListener('activate', (event) => {
  const old = (key) => key.startsWith('<name>:') && key !== cache;
  event.waitUntil(caches.keys().then((keys) => Promise.all(keys.filter(old).map((key) => caches.delete(key)))));
});
addEventListener('message', (event) => {
  const all = clients.matchAll({ type: 'window', includeUncontrolled: true });
  const own = (page) => page.url.startsWith(registration.scope);
  event.waitUntil(all.then((pages) => pages.filter(own).length === 1 && skipWaiting()));
});
addEventListener('fetch', (event) => {
  if (event.request.method === 'GET') {
    const found = caches.open(cache).then((store) => store.match(event.request));
    event.respondWith(found.then((response) => response ?? fetch(event.request)));
  }
});
```

`index.html` registers it before it shows anything the user can change:

```ts
const address = trusted.createScriptURL('./offline.js');
const registration = await navigator.serviceWorker.register(address, { scope: './', updateViaCache: 'none' });
if (registration.waiting) {
  navigator.serviceWorker.addEventListener('controllerchange', () => location.reload());
  registration.waiting.postMessage('start');
}
```

- The end to end tests cover it: the first visit, a visit without the server, a new version with one tab and with two.
- To remove it again, publish an `offline.js` that deletes the caches of the project and unregisters itself, and keep it for good.
- A web manifest makes the page installable. It belongs with this and not before, and needs `manifest-src 'self'`.

## Release

A release is for people who host the site themselves, and it is a copy of what is published. The release has `<name>-<tag>.tar.gz` with one directory: the site, `README.md` and `LICENSE`. There is no package and no container image: any web server serves the directory.
