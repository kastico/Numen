#!/usr/bin/env bash
# Install the Omancer shell for the current user. Re-runnable.
#   ./install.sh          ~/.local/bin/omancer wrapper
#   ./install.sh --hypr   also link hypr/ into ~/.config/omancer/hypr
set -euo pipefail

repo=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
config=${XDG_CONFIG_HOME:-$HOME/.config}
omancer=$config/omancer

link() { # link <target> <linkname>
  mkdir -p "$(dirname "$2")"
  if [ -e "$2" ] && [ ! -L "$2" ]; then
    mv "$2" "$2.bak.$(date +%s)"
    echo "backed up $2"
  fi
  ln -sfn "$1" "$2"
  echo "linked $2 -> $1"
}

mkdir -p "$omancer" "$HOME/.local/bin"

cat >"$HOME/.local/bin/omancer" <<EOF
#!/bin/sh
exec qs -p "$repo/shell" "\$@"
EOF
chmod +x "$HOME/.local/bin/omancer"
echo "wrote $HOME/.local/bin/omancer"

echo "distro: $(sh "$repo/platform/detect")"

if [ "${1:-}" = "--hypr" ]; then
  link "$repo/hypr" "$omancer/hypr"
  cat <<EOF

Add to ~/.config/hypr/hyprland.conf:
  source = $omancer/hypr/looknfeel.conf
  source = $omancer/hypr/bindings.conf
  source = $omancer/hypr/autostart.conf
EOF
fi

cat <<EOF

Run now:  omancer
Launcher: omancer ipc call launcher toggle
Override: $omancer/tokens.json (any subset of shell/tokens.json)
EOF
