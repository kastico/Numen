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
