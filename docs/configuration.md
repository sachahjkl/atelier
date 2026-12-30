# Configuration

Every setting of Atelier is a preference: a name, a type, a default value and limits. On Linux and Windows, read their values:

```sh
atelier prefs
```

Change one. Atelier saves it in `$XDG_CONFIG_HOME/FromentSoftware/Atelier/prefs`
(`%APPDATA%\FromentSoftware\Atelier\prefs` on Windows), and reads it at its next start:

```sh
atelier set appearance.mode light
atelier set programs.ticked false
```

Set one for a single run: `atelier --pref appearance.font_size=16`. `--look=dark` and `--look=light` are
`--pref appearance.mode=dark` and `--pref appearance.mode=light`.

The settings page (Ctrl+, or the gear of the title bar) shows them all and applies each change at once. It exports them
to JSON, TOML or INI, or to Atelier's own format, which it imports back. The command palette (Ctrl+K) finds them too,
after a `:`.

## The common settings

The look (`appearance.*`: the theme, light or dark, the finish, the glow, the text size, the zoom, the density...), the
text and fonts (`appearance.text.*`), the window (`window.system_title`, `window.placement`, `window.toast_position`),
the scrolling (`scrolling.*`), the input (`input.*`), the delays and menus (`timing.*`), the rendering (`rendering.*`),
the updates (`update.auto`, `update.base_url`), the messages (`general.messages`, `general.language`) and the keys and
aliases you set from the command palette (`keys.custom`, `keys.aliases`: Ctrl+Enter on a command records a key, Alt+Enter
makes the letters typed its alias) are the settings
that every program of trame has. Its
[docs/settings.md](https://github.com/sachahjkl/trame/blob/main/docs/settings.md) lists each with its default.
Atelier's defaults: the theme `atelier`, the text size 14 px, its own title bar (`window.system_title` off).

`appearance.theme` is `atelier`, a theme of trame by its name (Midnight, Graphite, Nord, Dracula, Gruvbox, Tokyo
Night, Catppuccin, Rosé Pine, Kanagawa, One Dark, Solarized…), or one of your own: Settings > Appearance links to
`$XDG_CONFIG_HOME/FromentSoftware/Atelier/themes.txt`, made with a commented guide at the first click and read again each time it is
saved.

`update.auto` applies to the installed Atelier only: it downloads the new release, with the new versions of the programs
it carries. `general.menu` and `general.autostart` are the install's (its dialog, the Installation page,
`atelier --install`).

On macOS, use the Settings window or the command palette. The Installation page explains how to install Atelier
from its signed disk image. **View releases** opens the release notes. The executable installer and automatic updater
settings apply to Linux and Windows.

A macOS development catalogue lets you browse programs and read their licences. Program installation is unavailable.
When installation is available, approved programs go in `~/Applications/Froment Software`.
On macOS, changes in a window opened with `--bundle` do not overwrite your saved preferences.

## Atelier's own

| Name | Setting | Type | Default | What it does |
|---|---|---|---|---|
| `programs.ticked` | Programs → Preselect programs | boolean | true | Selects missing or outdated programs, and programs that need repair. If off, all boxes start unchecked. |
