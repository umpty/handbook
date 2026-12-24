# Design

For anything with a screen. Behaviour is in [interface.md](interface.md). This is how it looks.

## A system, defined once

Every project with an interface defines these as named tokens in one file before the first screen (on the web the breakpoints have a file of their own, because a media query cannot read a property), and nothing uses a value that is not a token.

| Token set | Rule |
|---|---|
| Spacing | One scale built on 4: 4, 8, 12, 16, 24, 32, 48, 64. All padding and gaps come from it |
| Size | Control heights and icon sizes from one scale: 16, 20, 24, 32, 40, 48 |
| Type | One or two families. A scale of at most six sizes in relative units, body at the default size of the platform or larger, with set line heights: 1.5 for body, 1.1 to 1.3 for headings |
| Colour | Roles, not hues: background, surface, text, muted text, border, accent, text on accent, focus, danger, warning, success, info, selected, disabled, overlay. Each role has a light and a dark value. Each text and background pair is checked for contrast in both |
| Border | One or two widths |
| Radius | Two or three values, used consistently per kind of element |
| Elevation | At most three levels. Depth has a meaning |
| Focus | One ring: 2 pixels, offset from the element, 3 to 1 against what it sits on |
| Layer | A named order: content, sticky, menu, dialog, notification, tooltip. No raw numbers |
| Breakpoint | One to four named widths, set where the content breaks |
| Motion | Two or three durations between 100 and 300 ms. One easing for entering, one for leaving, and leaving is faster. Motion explains a change and is never decoration. With reduced motion, movement becomes a fade or nothing |

## Layout

- Align everything to a grid. Things that belong together are close, things that do not are apart.
- Align by eye where geometry lies: icons next to text, shapes in circles, labels in buttons.
- One primary action per screen, and it is obvious which.
- Hierarchy through size, weight and space first, colour last.
- Text lines are 45 to 75 characters long.
- Density fits the task: tools used all day are compact, things used once are roomy.
- Design the smallest and the largest window first. The middle follows.

## Colour and type

- Mostly neutral. One accent colour, used for what can be acted on.
- Contrast of at least 4.5 to 1 for text, muted text and placeholders included, and 3 to 1 for large text, control boundaries, icons, focus indicators and states. Disabled controls are exempt.
- Meaning is never carried by colour alone.
- Numbers that change or line up use tabular figures.
- No more than two weights of a family on one screen.

## Light and dark

- Dark is designed, not inverted. Surfaces get lighter as they rise. Shadows carry little.
- No pure black background and no pure white text over large areas. Check the accent again for contrast.
- Native controls and scroll bars follow the scheme.
- Works in forced colours: borders and focus do not rely on background colour or shadow.

## Words

- Labels are nouns or verbs, short and specific. A button says what it does.
- No explanatory paragraphs in the interface. If a screen needs explaining, change the screen.
- States are terse: what is happening, or what went wrong and what to do.
- One term for one thing, everywhere.

## Components

- A small set, each built once: button, field, select, checkbox, list, table, dialog, menu, tooltip, notification.
- Every component has all its states: default, hover, focus, active, selected, disabled, read only, loading, error.
- Use the native element when one exists. A custom widget follows the keyboard pattern of the ARIA Authoring Practices Guide.
- Focus is always visible.
- Targets are at least 48 pixels on touch screens and 24 with a pointer. A smaller visible control gets its target from padding. Targets do not overlap. Objects on a canvas may be smaller when zooming in makes them large enough and the keyboard reaches them.
- A dialog takes focus, keeps it, closes on Escape and returns focus to what opened it.
- A notification that reports an error stays until dismissed and is announced to assistive technology.

## Touch and pointer

- Nothing depends on hover. What hover shows is also reachable by focus and by touch.
- Content that appears on hover or focus can be dismissed, can itself be hovered, and stays until dismissed.
- Everything that can be dragged can also be done without dragging.
- A tooltip names a control. It never holds what the task needs.

## Responsive

- Reflows at 320 pixels wide and at 400 percent zoom without horizontal scrolling. A canvas that needs two dimensions, such as a timeline, a map or a drawing, scrolls inside its own area. A desktop editor states its smallest window instead.
- A component responds to the space it has, not only to the window.
- Long words, names and translations wrap or truncate by rule, with the full text reachable.

## States

- Empty: what belongs here and the one action that fills it. First use, no results and no permission are different states.
- Loading: the layout of the loaded screen, so nothing jumps. Old content stays visible while it refreshes.
- Error: what failed, what was kept, and the action that retries.

## Forms

- Every field has a visible label. A placeholder is not a label.
- An error is text next to its field, tied to it for assistive technology, and says how to fix it. Validate when the field is left or the form is sent, not on each key.
- Fields for personal data declare what they hold so the platform can fill them. Paste works everywhere, password fields included.

## Icons and images

- One icon set, one stroke weight, one size grid. Our own or permissively licensed.
- An icon alone only for the universally known. Otherwise it has a label.
- Imagery has a reason to be there.

## Before it ships

Look at every screen in light and dark, at the smallest and largest size, with the longest realistic content and with none, in every browser or platform it supports. Also at 200 percent text size, with the keyboard alone, with a screen reader, with reduced motion and in forced colours. Fix what looks accidental.
