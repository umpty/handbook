# Web application

## Stack

TypeScript in the browser. The back end follows [service.md](service.md), in TypeScript when sharing types is worth more than raw speed, otherwise Rust or Go. An application that people host themselves on ordinary PHP hosting is `php-app`, and then the server sends all the HTML and there is no second stack: see [php.md](../php.md#two-templates). One repository: the server in the root, the front end in `web/`, as in [templates.md](../templates.md#two-stacks-in-one-repository), with the request and response types defined once.

Use the platform first: HTML, CSS, `fetch`. Add a framework when the application has enough client side state to need one, and then pick one and use it everywhere.

## Shape

- **Rendering is decided first.** The server sends HTML for every route and scripts enhance it. Render in the browser only for a tool behind a sign in, and write the reason down.
- **Server owns the truth.** The browser is a view. Every rule that matters is enforced on the server, even when the browser also checks it.
- **Three kinds of state, each with one home.** What the address says lives in the URL. What the server knows is a cache with a rule for when it is stale. Only the rest is client state.
- **Routes are addresses.** Every screen has a URL that can be reloaded, bookmarked and shared. Back and forward work.

Behaviour and visual rules follow [interface.md](../interface.md#graphical-interfaces) and [design.md](../design.md).

## First slice

One screen that loads real data from the real back end, one action that changes it, behind the real sign in if there will be one, served with the final Content Security Policy, deployed somewhere reachable, with an end to end test that drives a real browser.

## Hard parts

- **Security.** Sessions, cross site requests, Content Security Policy and response headers follow [security.md](../security.md#web). Authorization on every request.
- **Sessions.** An expired session does not lose what the user typed.
- **Loading, empty and error states.** Each screen has all three designed. Most of the perceived quality lives here.
- **Forms.** Validation on both sides, errors next to the field, input never lost on failure, submit disabled only while in flight.
- **Slow and offline.** Requests fail and arrive out of order. Show what is pending, cancel what is stale.
- **Performance budget.** Script size, Largest Contentful Paint, Interaction to Next Paint and Cumulative Layout Shift have numbers, no worse than 2.5 s, 200 ms and 0.1 at the 75th percentile. In the lab, Total Blocking Time stands in for Interaction to Next Paint. Measure on a mid range phone profile with a throttled connection, not a development machine.
- **Accessibility.** Semantic HTML first. Keyboard, focus order, labels and contrast are checked on every screen.
- **Deploys.** Old pages talk to a new server and ask for assets that are gone. Keep the previous assets and reload the client on a version mismatch.
- **Languages and regions.** Strings live outside the code from the first screen. Dates, numbers and plurals go through the internationalization interface of the platform. Layout uses logical properties and survives longer text and right to left.
- **Browsers.** State the support policy. Default: features that are Baseline Widely available, anything newer with a fallback. Automated runs in Chromium, Firefox and WebKit at phone, tablet and desktop widths. Before a release, by hand in real Safari on macOS and iOS.

## Tests

Unit tests for logic. Component tests where state is complex. End to end tests in real browser engines for the main flows. An automated accessibility check on every screen.

## Distribution

One build produces fingerprinted assets served as immutable with a cache lifetime of a year. HTML is served with `no-cache`. A deploy is atomic and a rollback is one command.

## Finished when

- The main flow meets its budget in a Lighthouse mobile run with default throttling: Largest Contentful Paint under 2.5 s, Cumulative Layout Shift under 0.1, Total Blocking Time within the stated number.
- Every screen works with the keyboard alone, passes the automated accessibility check with zero violations, and has been used start to finish with a screen reader.
- Reloading any URL shows the same screen.
- No request the user makes fails silently.
