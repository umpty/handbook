# Website

## Stack

Static files. HTML and CSS written by hand or generated at build time, a small amount of TypeScript where behaviour is needed. No client side framework and no server unless a feature requires one.

On GitHub Pages, where the stack `web` publishes, the limits in [web.md](../web.md#what-pages-cannot-do) apply: no response headers, no caching rules, no server side redirects. A site that needs those is hosted elsewhere.

## Shape

- Content in plain files, one template layer, one stylesheet built from design tokens. See [design.md](../design.md).
- Every page is real HTML that reads correctly without scripts and without styles.
- Assets are fingerprinted and cached forever. Pages are small enough not to need a loading state.

## First slice

The home page with its real content and final typography, built from its content file through the template, deployed by the pipeline on the real domain over HTTPS.

## Hard parts

- **Content first.** Write the real words before designing. Design around placeholder text does not survive real text.
- **Typography.** Type size, line length and spacing carry most of the quality. Decide them once.
- **Images.** Correct dimensions in the markup, modern formats, responsive sizes, lazy loading below the fold. The largest image above the fold is not lazy and is fetched with high priority. Every image has `alt`, empty when decorative.
- **Fonts.** System fonts unless the design needs its own. Then self hosted WOFF2, subset, swapped in without blocking text, with a fallback matched in size so the page does not jump, and at most two files preloaded.
- **Every width.** From 320 pixels to very wide, without a horizontal scroll bar.
- **Metadata.** Title, description, social preview, favicon, canonical address, sitemap, `robots.txt`, the language on the root element. Structured data where a search result can use it. A feed for anything published by date.
- **Hosting.** HTTPS only, one canonical host with the other redirecting, compression, a real 404 page with status 404, and the headers from [security.md](../security.md#web).
- **Addresses.** URLs do not change. A moved page redirects permanently.
- **Measurement.** None by default. If needed: self hosted, no cookies, no personal data, no third party.

## Tests

HTML validation, a link check, an accessibility check and a performance audit run in CI. Screenshots at phone, tablet and desktop widths are looked at before a release, in Safari, Firefox and Chromium.

## Finished when

- Largest Contentful Paint under 1.5 s and Cumulative Layout Shift under 0.01 in a Lighthouse mobile run with default throttling.
- Lighthouse scores 100 for accessibility and 90 or more for performance, best practices and SEO.
- Looks deliberate at every width, in light and dark.
- No third party requests unless the page needs one.
