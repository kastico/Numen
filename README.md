# Numen

<img src="logo.svg" width="72" align="right" alt="Numen sigil">

A desktop shell for Hyprland, built with Quickshell.

Numen takes its name from the Latin *numen*, the power that dwells in an object. It is a medium: a tool that helps you cast your spells and shape what you want to create.

Its sigil is the **quintessence** from the alchemical table: an outer ring, an upward fire triangle and a point at the center (`shell/NumenMark.qml`, `logo.svg`).

![Numen](docs/screenshot.png)

## Status

Numen is in early development. Features, structure and configuration may change between releases.

## Identity

Numen is an instrument for craft, not a Windows-style toolbar. Its default
palette is ink and red: obsidian `#0e1114`, parchment `#e6dfd1`, red accent
`#f04a32`, with brass `#d6a84b` and verdigris `#56b7a5` available as secondary
customization choices. Cards and menus are chamfered surfaces, the center is
the Island (Presence), and the menu is the **Workbench** — a centered,
keyboard-first command surface organized by intent:

- **Cast** — launch and open (Applications, Browser, Terminal, Files, Editor)
- **Shape** — defaults and keybindings
- **Scry** — live lenses (Display, Sound, Network, Bluetooth, Notifications,
  System monitor)
- **AI** — AI usage meters, plus coding agents and local AI installs
- **Forge** — dev tools by category: C/C++, Python, Qt, languages, shells and
  terminal, all in one searchable page
- **Settings** — Bar, Extensions, Menus, Numen (colors, typography, surfaces,
  motion), Workspaces and Config Files
- **Tend** — session actions (Lock, Log Out, Reboot, Shut Down)

Type to filter, Up/Down to move, Enter to act, Tab/Shift+Tab to move groups,
Ctrl+1–9 jump straight to a group, Esc goes back or closes. Settings sections
are keyboard-adjustable too: Tab moves between rows, Left/Right changes values,
Enter/Space activates, Esc returns.

`SUPER + SHIFT + S` opens Settings directly; `SUPER + SHIFT + M/P/D/K` open the
Workbench, Power, Defaults and Keybindings views.

## Customization

Numen is designed to be easy to edit and easy to make your own.

- `shell/tokens.json`: default colors, sizes, fonts and bar layout
- `~/.config/numen/tokens.json`: user overrides, merged over the defaults
- `shell/widgets/`: custom QML widgets (instruments), referenced by name in the bar layout
- `shell/actions.json`: Workbench actions, grouped by intent; user overrides in
  `~/.config/numen/actions.json` replace a group or append a new one
- `~/.config/numen/apps.json`: default applications chosen in Shape → Defaults
- `platform/dev-tools.json`: development tools offered in Settings → Dev Tools
  (distro packages, npm packages or uv tools)

Themes are token-driven: colors, `font.display`, `window.chamfer`, `motion`,
`workbench`, `island`, and the ink/brass palette all live in `shell/tokens.json`
and deep-merge with `~/.config/numen/tokens.json`.

## Settings

The Workbench **Settings** group is divided into clear scopes:

- **Bar** — height, padding, spacing, workspace spacing, chip radius; links to the layout zones
- **Extensions** — toggle built-in widgets, user widgets and extensions on the bar
- **Menus** — Workbench and Launcher widths, row heights, fonts and limits
- **Numen** — accent and background presets, all color tokens, display typeface,
  sizes, card/row padding, icon size, row height, chamfer and motion timings
- **Workspaces** — live list of open apps in each Hyprland workspace; Enter focuses it
- **Config Files** — opens user overrides, shell defaults, apps, action overrides,
  Hyprland config and config folders in your default editor/file manager

All edits are written as minimal overrides in `~/.config/numen/tokens.json` and
live-reload.

## Actions

Every Workbench row and Hyprland shortcut runs through one registry
(`platform/action`):

```sh
numen run ui.workbench        # open/toggle Workbench
numen run ui.defaults         # Shape → Defaults
numen run ui.keybindings      # Shape → Keybindings
numen run app.browser         # default browser
numen run lens.display        # Display lens
numen run session.lock        # lock session
```

Actions can be `qs` (shell IPC), `open` (a default app slot), `exec` (a command
array), or `view` (a Workbench page).

## Lock and login

Numen owns both ends of the session:

- **Lock**: `numen lock` holds an ext-session-lock surface on every monitor
  and authenticates through PAM (the `login` stack by default;
  `NUMEN_LOCK_PAM` picks another service). It replaces hyprlock: point
  hypridle's `lock_cmd` at `numen lock` or use **Tend → Lock Screen**.
  `numen lock --preview` shows the same screen in a window, so you can style
  it without locking yourself out.
- **Login**: `./install.sh --greeter` points greetd at
  `platform/greeter-session`, a minimal Hyprland running `shell/greeter.qml`:
  user, password and a session picker from the installed `.desktop` sessions
  (`platform/sessions`). It replaces the distro greeter on the next reboot and
  keeps a backup of the previous greetd config. Run `qs -p shell/greeter.qml`
  to preview it: outside greetd it stays in test mode and logs nothing in.

## Extensions

Bar entries in `tokens.json` can be a built-in widget name, a QML file path, or
an extension id.

- `~/.config/numen/widgets/Name.qml`: a single Quickshell widget, referenced as `"Name"`
- `~/.config/numen/extensions/<id>/manifest.json`: an extension whose
  `entryPoints.barWidget` (default `BarWidget.qml`) is loaded as `"<id>"` or
  `"ext:<id>"`

Widgets are ordinary QML components. If they declare `property var ui` or
`property var notifier`, the bar injects shared shell state (popup state/island
pin and the notification list). Extensions that declare `property QtObject bar`
receive a lightweight host with Numen's palette and bar geometry.

### Create an extension

Scaffold a native extension from the bundled template:

```sh
numen ext new my.widget "My Widget"          # creates and enables it on the right
numen ext new my.widget "My Widget" --no-enable --section center
numen ext list                                # installed extensions
numen ext template                            # path to templates/extension
```

The scaffold writes `~/.config/numen/extensions/<id>/manifest.json`,
`BarWidget.qml` and `README.md`. `BarWidget.qml` is plain Qt Quick — the bar
injects `bar`, `ui` and `notifier` when declared. Edit the QML, then toggle it
live in **Settings → Extensions**.

### Omarchy plugin compatibility

Numen ships its own clean-room middleman in `shell/Commons` and `shell/Ui`
(QML module names `qs.Commons` and `qs.Ui`) so Omarchy Quattro bar-widget
plugins can run without Omarchy's source. No environment setup is needed: the
shell directory is already on Quickshell's import path.

It implements the subset plugins commonly use: design tokens (`Style`, `Color`,
`Util`, `I18n`, `Border`, `Translations`) and UI primitives (`BarWidget`,
`Panel`, `KeyboardPanel`, `Button`, `PanelActionButton`, `Toggle`, `Dropdown`,
`TextField`, `PanelSlider`, `ConfirmDialog`, etc.). `KeyboardPanel` reparents
plugin panel content into Numen's ink card, anchors it under the bar widget and
forwards keyboard close/tab/move/activate events.

Install third-party plugin repos under `~/.config/numen/extensions/<id>/` and
add `<id>` to `bar.left`/`right` in `tokens.json`, or enable it from Settings.
Plugins run unsandboxed as ordinary QML. Coverage is intentionally partial:
plugins that depend on Omarchy shell services, IPC namespaces, or external CLIs
may render with limited actions, and a missing component is skipped with a
warning rather than breaking the bar.

## Island

The center of the bar is the Island: a compact pill around the clock. While
music plays its left wing shows album artwork (gently pulsing with a live
equalizer on the right) like a notch; otherwise it stays just the clock. When
an agent finishes or needs input, a solid provider-colored circular **badge**
(one color per agent, no glyph) briefly appears on the right side instead of a
large notification. The pill has the
accent red border while active and morphs downward on hover into a panel that
grows out of the bar (same bar color, square top join, red outline, rendered on
the bar's layer instead of floating above everything). The transition runs on
one animated progress value inside a fixed surface, so it never resizes the
Wayland window. Clicking pins it, `Esc` or moving away closes it, and the shell
IPC still works:

```
numen ipc call island toggle
numen ipc call island open
numen ipc call island close
```

The panel has four tabs:

- **Agents**: live sessions from `platform/agents`, which reads local pi
  session files and the OpenCode database (both read-only) for project, current
  action, model, status and elapsed time. Clicking a session focuses its
  terminal window through Hyprland.
- **Music**: now-playing page driven by MPRIS with large artwork, title/artist,
  a seekable timeline and transport controls.
- **Tools**: live tiles for the widgets/extensions enabled in `island.widgets`
  (one independent list from `bar.right`). Each tile renders the real widget;
  clicking it opens that widget's content **inside the Island as a page**
  instead of a popup, with a back button. Widgets that live on the right side of
  the bar keep opening their normal popups/menus from the bar.
- **Settings**: compact badges mode (`finish` = event badges only, `running` =
  one colored badge per live agent, `off`), music artwork + bars toggle, music
  wing style (`art cover`, or `song name`: a centered media pill with the
  ellipsized song title, clock, badges and equalizer, plus a left-to-right
  accent shine sweeping the title while playing), alert toggles for
  finish/input, and the **island widgets**
  grid. Every available
  widget/extension (built-ins, `~/.config/numen/widgets/*.qml`,
  `~/.config/numen/extensions/<id>/`) appears there; clicking a tile toggles
  whether it is shown in the Island (`island.widgets`), with a filled green dot
  when enabled and a ring when off. `platform/island-widgets` and
  `platform/island-config` write overrides to `~/.config/numen/tokens.json`
  (preserving other keys) and reload live.

`bar.right` stays the list for the bar itself and remains editable in tokens, so
a newly installed widget can be placed only in the Island without touching the
bar.

Size, corner timing, card height, polling delays, badge duration, initial page
and colors live in the `island` and `colors` sections of `tokens.json`.

## AI usage

The `AiUsage` widget and popup read `platform/ai-usage`, which reads
`~/.local/state/numen/ai-usage.json`:

```json
{"providers":[{"name":"Claude","percent":42,"detail":"5h window"}]}
```

`percent` is optional; without a snapshot the widget stays idle in the bar
instead of showing made-up numbers.

## AI sandboxes

`numen sandbox` runs agents inside a bubblewrap sandbox: the host home, `/run`,
the display and SSH sockets are hidden, the system is read-only, and only the
sandbox home and work directories are writable. The network stays on so agents can reach
their APIs; `--offline` cuts it.

```sh
numen sandbox open                       # sandboxed terminal in "scratch"
numen sandbox open myproj                # create it on first use
numen sandbox shell myproj -- pi         # run one agent inside
numen sandbox shell myproj --work ~/Projects/x -- pi
numen sandbox shell myproj --ro ~/.pi/agent/auth.json:$HOME/.pi/agent/auth.json -- pi
numen sandbox list
numen sandbox show myproj
numen sandbox share myproj ~/datasets --rw     # add a mount (remembered)
numen sandbox unshare myproj ~/datasets        # drop it
numen sandbox network myproj off               # cut the network
numen sandbox gui myproj on                    # let apps open on the host display
numen sandbox start myproj                    # headless session (no terminal)
numen sandbox attach myproj                   # join it from this terminal
numen sandbox stop myproj
numen sandbox rm myproj
```

A sandbox is `~/.local/share/numen/sandboxes/<name>/`: `home/` is mounted as
`$HOME` and `work/` as the working directory, both persistent between runs.
`--work DIR` uses an existing project as `/work`; `--ro SRC[:DEST]` and
`--rw SRC[:DEST]` mount extra host paths. Options given to `shell`/`open` are
saved in the sandbox's `meta.json`, so the next run keeps them. Environment
variables (API keys included) are inherited.

The **Sandboxes** bar widget (enable it in Settings → Extensions) opens a lens
with every sandbox, its state and what it shares; click one to enter it. The
Workbench **Sandboxes** row lists the same and opens a detail page with what it
can write and read, what is hidden, the display and network toggles, every share
and any live agent inside. Typing a name creates one. Sandboxed agent sessions
also get a sandbox chip in the Island's Agents page.

`start` keeps a detached sandbox alive (a session) so `attach` can join the same
namespaces from your terminal; `open` attaches automatically while a session is
live. With `gui on`, Wayland/X11, the session bus and audio are shared so apps
built or installed inside can open windows on the host - useful for testing,
but it weakens the isolation, so it is off by default.

The **AI Sandbox** row in the Workbench AI group opens a sandboxed terminal, and
Bubblewrap can be installed from **Settings → Dev Tools**.

## Hyprland setup

`./install.sh --hypr` links `hypr/hyprland.lua` into
`~/.config/hypr/hyprland.lua` (Hyprland 0.57+ Lua config provider). It starts
Numen on login and defines the Numen launcher / island / workspace keys.
Legacy `hypr/*.conf` fragments remain for older Hyprland builds.

## Requirements

- Hyprland
- Quickshell

## Contributing

Issues and pull requests are welcome.

## License

Released under the [MIT License](LICENSE).
