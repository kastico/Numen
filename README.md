# Omancer

A small, distro-agnostic desktop shell for Hyprland: a top bar, a launcher, and
a themeable window look. Clean-room, inspired by Omarchy's shell.

- **Not Omarchy**: no Omarchy code, paths, or upgrade machinery.
- **Not Arch-only**: distro-specific work lives behind scripts in `platform/`.
- **Customizable at three levels**: tokens → per-file config → raw QML.

## Requirements

- Hyprland
- Quickshell (`quickshell` package, 0.3+)

## Layout

```
shell/     QML shell: shell.qml, Bar.qml, Launcher.qml, widgets/, tokens.json
hypr/      Hyprland fragments: looknfeel, bindings, autostart
platform/  Adapter scripts: detect, update-check, update-apply
docs/adr/  Why things are the way they are
```

## Try it (no install)

```sh
qs -p ./shell
```

The bar maps on every monitor. `Ctrl+C` stops it. Changes to QML are hot-reloaded.

## Install

```sh
./install.sh          # ~/.local/bin/omancer wrapper
./install.sh --hypr   # also link hypr/ into ~/.config/omancer/hypr
```

Then:

```sh
omancer                                  # start the shell
omancer ipc call launcher toggle         # toggle the launcher
```

Add to your `~/.config/hypr/hyprland.conf`:

```
source = ~/.config/omancer/hypr/looknfeel.conf   # optional look
source = ~/.config/omancer/hypr/bindings.conf    # SUPER+Space etc.
exec-once = omancer
```

`install.sh` never overwrites an existing config file: it backs it up with a
timestamp first, and only links what you ask for.

## Customize

1. **Tokens** - edit `shell/tokens.json`, or put any subset of it in
   `~/.config/omancer/tokens.json`. Keys are merged over the defaults.
2. **Layout** - the bar reads `bar.left`, `bar.center`, `bar.right` as lists of
   widget names. Reorder, remove, or point at a path: `"widgets/MyWidget.qml"`.
3. **QML** - drop a new component in `shell/widgets/` and name it in the tokens.
   For anything the tokens don't cover, edit the QML directly; Quickshell
   reloads on save.

## Platform adapters

Anything distro-specific is an executable in `platform/`:

- `detect` prints the distro id (`cachyos`, `debian`, ...).
- `update-check` prints `{"count": N, "manager": "pacman"}`.
- `update-apply` runs the distro's updater in the current terminal.

The bar's Updates widget calls these and never talks to pacman itself.
