# Interfaces

## Command line

- `--help`, `-h` and `--version` work in every valid call and exit 0. Help shows a usage line, the options and one example. A wrong invocation prints the usage line and what was wrong to stderr, with the closest valid spelling where the parser knows it.
- Exit code 0 on success, 1 on failure, 2 on wrong usage. A command that exists to fail a script when something is wrong (a check, a scan, a diff) exits 0 for clean, 1 for findings and 3 when it could not finish. A command that lists things exits 0, also when the list is long or empty. Killed by a signal: 128 plus the signal number, 130 for Ctrl-C. Every code is listed in the help.
- Results go to stdout. Diagnostics, progress and errors go to stderr. Output on stdout stays parseable.
- Offer `--json` wherever another program might read the output. `--json` is a contract: documented, one document or one object per line, fields added but never renamed or removed within a major version. Text for people is not a contract.
- No prompts when stdin is not a terminal. Everything a prompt asks can be given as an option.
- Colour only when the stream is a terminal, and never when `NO_COLOR` is set to a non empty value or `TERM` is `dumb`. `--color=always|never|auto` overrides both.
- Long options are full words in kebab case. Short options only for the common ones. Long options and subcommands are never matched by prefix.
- A file argument of `-` means stdin or stdout. `--` ends the options.
- `--quiet` leaves only errors. `--verbose` adds detail on stderr. Anything that changes state offers `--dry-run`.
- Progress appears within a second, on stderr, and only when stderr is a terminal. No pager and no animation outside a terminal.
- Destructive actions name what they will destroy and need confirmation or `--yes`.
- Secrets are never passed as options.
- Configuration precedence: option, then environment variable, then configuration file, then default.
- Configuration, data, state and cache live in the standard directories of the platform, not in the home directory root. Unix: `$XDG_CONFIG_HOME`, `$XDG_DATA_HOME`, `$XDG_STATE_HOME`, `$XDG_CACHE_HOME` with their defaults. Windows: `%APPDATA%` and `%LOCALAPPDATA%`. macOS: the XDG variables when set, otherwise `~/Library/Application Support` and `~/Library/Caches`.
- Shell completions and a man page are generated from the same definition as the help.
- Options, environment variables, exit codes and JSON fields are public interface under [releases.md](releases.md).

## Graphical interfaces

- **Responsive.** Input gets a visible reaction within 100 ms. Work that may take longer runs off the interface thread. Past one second show that it is working. Past ten seconds show how far it is and offer cancel. The interface never freezes.
- **Keyboard.** Everything can be done from the keyboard. Focus is visible. Shortcuts follow the platform.
- **Accessible.** Meets WCAG 2.2 level AA. Controls have names, roles and states for assistive technology. Text contrast is at least 4.5 to 1, or 3 to 1 for text from 24 pixels, or from 19 pixels in bold. Control boundaries, icons, focus indicators and states have at least 3 to 1. Nothing is communicated by colour alone. Status changes are announced without moving focus. Reduced motion is respected.
- **Native behaviour.** Menus, dialogs, shortcuts, file locations and window behaviour follow the conventions of each platform.
- **Scales.** Works at high pixel density, at 200 percent text size, at 400 percent zoom, and at the smallest supported window.
- **Forgiving.** Every change can be undone. Nothing is lost on a crash or on closing by accident.
- **States.** Every screen has a designed empty state, loading state and error state.
- **Words.** Labels are short and concrete. Error messages say what happened and what to do next.
- **Light and dark.** Both, following the system. Forced colours are respected.

The design is a system: one spacing scale, one type scale, one palette, one set of components, defined once and reused. A screen never invents its own. See [design.md](design.md).

## Programming interfaces

- Small, consistent, hard to misuse. The easy way to call it is the correct way.
- Stable once released. Breaking changes follow [releases.md](releases.md).
- Every public item is documented with an example that runs.
