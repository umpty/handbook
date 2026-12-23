# Website

## Stack

Static files. HTML and CSS written by hand or generated at build time, a small amount of TypeScript where behaviour is needed. No client side framework and no server unless a feature requires one.

## Shape

- Content in plain files, one template layer, one stylesheet built from design tokens. See [design.md](../design.md).
- Every page is real HTML that reads correctly without scripts and without styles.
- Assets are fingerprinted and cached forever. Pages are small enough not to need a loading state.

## First slice

The home page with its real content and final typography, deployed on the real domain over HTTPS.

## Hard parts

- **Content first.** Write the real words before designing. Design around placeholder text does not survive real text.
- **Typography.** Type size, line length and spacing carry most of the quality. Decide them once.
- **Images.** Correct dimensions in the markup, modern formats, responsive sizes, lazy loading below the fold.
- **Fonts.** Self hosted, subset, preloaded, with a matched fallback so the page does not jump.
- **Every width.** From 320 pixels to very wide, without a horizontal scroll bar.
- **Metadata.** Title, description, social preview, favicon, canonical address, sitemap.

## Tests

HTML validation, a link check, an accessibility check and a performance audit run in CI. Screenshots at phone, tablet and desktop widths are looked at before a release, in Safari and in Chromium.

## Finished when

- Largest paint under one second on a phone connection, no layout shift.
- A performance and accessibility audit scores in the top band.
- Looks deliberate at every width, in light and dark.
- No third party requests unless the page needs one.
