# Numen

A desktop shell for Hyprland, built with Quickshell.

Numen takes its name from the Latin *numen*, the power that dwells in an object. It is a medium: a tool that helps you cast your spells and shape what you want to create.

![Numen](docs/screenshot.png)

## Status

Numen is in early development. Features, structure and configuration may change between releases.

## Customization

Numen is designed to be easy to edit and easy to make your own.

- `shell/tokens.json`: default colors, sizes, fonts and bar layout
- `~/.config/numen/tokens.json`: user overrides, merged over the defaults
- `shell/widgets/`: custom QML widgets, referenced by name in the bar layout

## Extensions

Bar entries in `tokens.json` can be a built-in widget name, a QML file path, or
an extension id.

- `~/.config/numen/widgets/Name.qml`: a single Quickshell widget, referenced as `"Name"`
- `~/.config/numen/extensions/<id>/manifest.json`: an extension whose
  `entryPoints.barWidget` (default `BarWidget.qml`) is loaded as `"<id>"` or
  `"ext:<id>"`

Widgets are ordinary QML components. If they declare `property var ui` or
`property var notifier`, the bar injects shared shell state (popup state/island
pin and the notification list). Extensions that need Omarchy's `qs.*` host API
are not loadable unchanged; standalone Quickshell widgets work.

## Island

The center of the bar is the Island: a compact strip with the clock and agent
marks that expands downward on hover into a panel of live agent sessions.
Clicking pins it, `Esc` or moving away closes it, and the shell IPC still works:

```
numen ipc call island toggle
numen ipc call island open
numen ipc call island close
```

`platform/agents` lists running agents and, when available, reads their local
session files (pi JSONL, OpenCode SQLite, both read-only) to show the project,
current action, model and status. Clicking a session focuses its terminal
window through Hyprland. Size, card height, polling delays and colors live in
the `island` and `colors` sections of `tokens.json`.

## AI usage

The `AiUsage` widget and popup read `platform/ai-usage`, which reads
`~/.local/state/numen/ai-usage.json`:

```json
{"providers":[{"name":"Claude","percent":42,"detail":"5h window"}]}
```

`percent` is optional; without a snapshot the widget stays idle in the bar
instead of showing made-up numbers.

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
