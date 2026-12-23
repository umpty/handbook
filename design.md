# Design

For anything with a screen. Behaviour is in [interface.md](interface.md). This is how it looks.

## A system, defined once

Every project with an interface defines these as named tokens in one file before the first screen, and nothing uses a value that is not a token.

| Token set | Rule |
|---|---|
| Spacing | One scale built on 4: 4, 8, 12, 16, 24, 32, 48, 64. All padding, gaps and sizes come from it |
| Type | One or two families. A scale of at most six sizes with set line heights. Body text at 16 pixels or larger |
| Colour | Roles, not hues: background, surface, text, muted text, border, accent, danger, success. Each role has a light and a dark value |
| Radius | Two or three values, used consistently per kind of element |
| Elevation | At most three levels. Depth has a meaning |
| Motion | Two or three durations between 100 and 300 ms, one easing. Motion explains a change and is never decoration |

## Layout

- Align everything to a grid. Things that belong together are close, things that do not are apart.
- One primary action per screen, and it is obvious which.
- Hierarchy through size, weight and space first, colour last.
- Text lines are 45 to 75 characters long.
- Density fits the task: tools used all day are compact, things used once are roomy.
- Design the smallest and the largest window first. The middle follows.

## Colour and type

- Mostly neutral. One accent colour, used for what can be acted on.
- Contrast of at least 4.5 to 1 for text and 3 to 1 for controls.
- Meaning is never carried by colour alone.
- Numbers that change or line up use tabular figures.
- No more than two weights of a family on one screen.

## Words

- Labels are nouns or verbs, short and specific. A button says what it does.
- No explanatory paragraphs in the interface. If a screen needs explaining, change the screen.
- States are terse: what is happening, or what went wrong and what to do.
- One term for one thing, everywhere.

## Components

- A small set, each built once: button, field, select, checkbox, list, table, dialog, menu, tooltip, notification.
- Every component has all its states: default, hover, focus, active, disabled, loading, error.
- Focus is always visible.
- Targets are at least 44 pixels on touch screens and 24 with a pointer.

## Icons and images

- One icon set, one stroke weight, one size grid. Our own or permissively licensed.
- An icon alone only for the universally known. Otherwise it has a label.
- Imagery has a reason to be there.

## Before it ships

Look at every screen in light and dark, at the smallest and largest size, with the longest realistic content and with none, in every browser or platform it supports. Fix what looks accidental.
