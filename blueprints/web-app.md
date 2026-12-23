# Web application

## Stack

TypeScript in the browser. The back end follows [service.md](service.md), in TypeScript when sharing types is worth more than raw speed, otherwise Rust or Go. One repository, `web/` and `server/`, with the request and response types defined once.

Use the platform first: HTML, CSS, web components, `fetch`. Add a framework when the application has enough client side state to need one, and then pick one and use it everywhere.

## Shape

- **Server owns the truth.** The browser is a view. Every rule that matters is enforced on the server, even when the browser also checks it.
- **State in one place** on the client, with the interface derived from it.
- **Routes are addresses.** Every screen has a URL that can be reloaded, bookmarked and shared. Back and forward work.
- **Progressive.** The first render does not wait on scripts where it can be avoided. The core path works on a slow connection.

Behaviour and visual rules follow [interface.md](../interface.md#graphical-interfaces) and [design.md](../design.md).

## First slice

One screen that loads real data from the real back end, one action that changes it, deployed somewhere reachable, with an end to end test that drives a real browser.

## Hard parts

- **Security.** Output escaping, a strict Content Security Policy, same site cookies, CSRF protection, authorization on every request. See [security.md](../security.md).
- **Loading, empty and error states.** Each screen has all three designed. Most of the perceived quality lives here.
- **Forms.** Validation on both sides, errors next to the field, input never lost on failure, submit disabled only while in flight.
- **Slow and offline.** Requests fail and arrive out of order. Show what is pending, cancel what is stale.
- **Performance budget.** Script size, time to interactive and layout shift have numbers. Measure on a mid range phone, not a development machine.
- **Accessibility.** Semantic HTML first. Keyboard, focus order, labels and contrast are checked on every screen.
- **Browsers.** Test in Safari, Firefox and Chromium, at phone, tablet and desktop widths.

## Tests

Unit tests for logic. Component tests where state is complex. End to end tests in a real browser for the main flows. An automated accessibility check on every screen.

## Finished when

- The main flow is usable in under two seconds on a mid range phone.
- Every screen works with the keyboard alone and passes the accessibility check.
- Reloading any URL shows the same screen.
- No request the user makes fails silently.
