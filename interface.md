# Interfaces

## Command line

- `--help` and `--version` always work and exit 0. Help shows a usage line, the options and one example.
- Exit code 0 on success, 1 on failure, 2 on wrong usage.
- Results go to stdout. Diagnostics, progress and errors go to stderr. Output on stdout stays parseable.
- Offer `--json` wherever another program might read the output.
- No prompts when stdin is not a terminal. Everything a prompt asks can be given as an option.
- Colour only on a terminal, and never when `NO_COLOR` is set.
- Long options are full words in kebab case. Short options only for the common ones.
- Destructive actions name what they will destroy and need confirmation or `--yes`.
- Configuration precedence: option, then environment variable, then configuration file, then default.
- Configuration and data live in the standard directories of the platform, not in the home directory root.

## Graphical interfaces

- **Responsive.** Input gets a visible reaction within 100 ms. Work longer than that runs off the interface thread and shows progress. The interface never freezes.
- **Keyboard.** Everything can be done from the keyboard. Focus is visible. Shortcuts follow the platform.
- **Accessible.** Controls have names for assistive technology. Text contrast is at least 4.5 to 1. Nothing is communicated by colour alone. Reduced motion is respected.
- **Native behaviour.** Menus, dialogs, shortcuts, file locations and window behaviour follow the conventions of each platform.
- **Scales.** Works at high pixel density, at 200 percent text size, and at the smallest supported window.
- **Forgiving.** Every change can be undone. Nothing is lost on a crash or on closing by accident.
- **States.** Every screen has a designed empty state, loading state and error state.
- **Words.** Labels are short and concrete. Error messages say what happened and what to do next.
- **Light and dark.** Both, following the system.

The design is a system: one spacing scale, one type scale, one palette, one set of components, defined once and reused. A screen never invents its own.

## Programming interfaces

- Small, consistent, hard to misuse. The easy way to call it is the correct way.
- Stable once released. Breaking changes follow [releases.md](releases.md).
- Every public item is documented with an example that runs.
