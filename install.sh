#!/usr/bin/env bash
# Install the Numen shell for the current user. Re-runnable.
#   ./install.sh          ~/.local/bin/numen wrapper
#   ./install.sh --hypr   also link hypr/ into ~/.config/numen/hypr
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
exec qs -p "$repo/shell" "\$@"
EOF
chmod +x "$HOME/.local/bin/numen"
echo "wrote $HOME/.local/bin/numen"

echo "distro: $(sh "$repo/platform/detect")"

if [ "${1:-}" = "--hypr" ]; then
  link "$repo/hypr/hyprland.lua" "$config/hypr/hyprland.lua"
  cat <<EOF

Hyprland (Lua config provider, 0.57+) now loads $config/hypr/hyprland.lua.
The legacy .conf fragments stay in hypr/ for older Hyprland builds.
EOF
fi

cat <<EOF

Run now:  numen
Launcher: numen ipc call launcher toggle
Override: $numen/tokens.json (any subset of shell/tokens.json)
EOF
