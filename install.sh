#!/usr/bin/env bash
# Install the Numen shell for the current user. Re-runnable.
#   ./install.sh          ~/.local/bin/numen wrapper
#   ./install.sh --hypr    also link hypr/ into ~/.config/numen/hypr
#   ./install.sh --greeter point greetd at the Numen greeter (needs sudo)
#   ./install.sh --udev    allow reading wireless headset/keyboard charge (needs sudo)
set -euo pipefail

repo=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
config=${XDG_CONFIG_HOME:-$HOME/.config}
numen=$config/numen

link() { # link <target> <linkname>
  mkdir -p "$(dirname "$2")"
  if [ -e "$2" ] && [ ! -L "$2" ]; then
    mv "$2" "$2.bak.$(date +%s)"
    echo "backed up $2"
  fi
  ln -sfn "$1" "$2"
  echo "linked $2 -> $1"
}

mkdir -p "$numen" "$HOME/.local/bin"

cat >"$HOME/.local/bin/numen" <<EOF
#!/bin/sh
if [ "\$1" = "run" ]; then
  shift
  exec "$repo/platform/action" run "\$@"
fi
if [ "\$1" = "open" ]; then
  shift
  exec "$repo/platform/defaults" open "\$@"
fi
if [ "\$1" = "ext" ] || [ "\$1" = "extension" ]; then
  shift
  exec "$repo/platform/extension" "\$@"
fi
if [ "\$1" = "sandbox" ]; then
  shift
  exec "$repo/platform/sandbox" "\$@"
fi
if [ "\$1" = "lock" ]; then
  shift
  if [ "\${1:-}" = "--preview" ]; then
    exec qs -p "$repo/shell/LockPreview.qml"
  fi
  exec qs -p "$repo/shell/lock.qml"
fi
exec qs -p "$repo/shell" "\$@"
EOF
chmod +x "$HOME/.local/bin/numen"
echo "wrote $HOME/.local/bin/numen"

echo "distro: $(sh "$repo/platform/detect")"

for arg in "$@"; do
  case "$arg" in
  --hypr)
    link "$repo/hypr/hyprland.lua" "$config/hypr/hyprland.lua"
    cat <<EOF

Hyprland (Lua config provider, 0.57+) now loads $config/hypr/hyprland.lua.
The legacy .conf fragments stay in hypr/ for older Hyprland builds.
EOF
    ;;
  --udev)
    rule=60-numen-hid.rules
    sudo install -m 0644 "$repo/udev/$rule" "/etc/udev/rules.d/$rule"
    sudo udevadm control --reload
    sudo udevadm trigger --subsystem-match=hidraw
    echo "installed /etc/udev/rules.d/$rule"
    ;;
  --greeter)
    chmod +x "$repo/platform/greeter-session"
    greetd=/etc/greetd/config.toml
    if [ -f "$greetd" ]; then
      sudo cp -a "$greetd" "$greetd.bak.$(date +%s)"
    fi
    sudo mkdir -p /etc/greetd
    sudo tee "$greetd" >/dev/null <<EOF
[terminal]
vt = 1

[default_session]
command = "$repo/platform/greeter-session"
user = "greeter"
EOF
    cat <<EOF

Wrote $greetd: greetd now runs the Numen greeter.
Takes effect on the next reboot - greetd is not restarted, so this session
stays alive. If the greeter fails, switch to a TTY (Ctrl+Alt+F3), log in and
restore the backup: sudo cp $greetd.bak.* $greetd
EOF
    ;;
  esac
done

cat <<EOF

Run now:  numen
Launcher: numen ipc call launcher toggle
Override: $numen/tokens.json (any subset of shell/tokens.json)
EOF
