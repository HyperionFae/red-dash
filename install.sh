#!/usr/bin/env bash
# Install (or update) Red Dash from an AppImage as a plain unpacked folder,
# and add it to the app launcher.
#
# USAGE: ./install.sh [path/to/red-dash-x.y.z-x86_64.AppImage]
#        (no argument = the newest AppImage in ./dist)
#
# Why unpack instead of running the AppImage: an AppImage runs from a FUSE
# mount that vanishes the moment the main process exits. Electron's helper
# (zygote) process can still be shutting down then, touches its now-missing
# binary and dies with SIGBUS. Overwriting the .AppImage while it runs does
# the same. Unpacked, each version lives in its own folder and `current` is
# switched atomically, so a running copy is never pulled out from under it.
set -e

# ---- SETTINGS ----
INSTALL_DIR="$HOME/.local/share/red-dash"
APPS_DIR="$HOME/.local/share/applications"
KEEP=2          # how many installed versions to keep (current one always kept)

# ---- pick the AppImage ----
SRC_DIR="$(cd "$(dirname "$0")" && pwd)"
APPIMAGE="${1:-$(ls -t "$SRC_DIR"/dist/red-dash-*.AppImage 2>/dev/null | head -n1)}"
if [ -z "$APPIMAGE" ] || [ ! -f "$APPIMAGE" ]; then
  echo "USAGE: $0 [path/to/red-dash-x.y.z-x86_64.AppImage]" >&2
  echo "No AppImage given and none found in $SRC_DIR/dist (run: npm run dist)" >&2
  exit 1
fi
APPIMAGE="$(cd "$(dirname "$APPIMAGE")" && pwd)/$(basename "$APPIMAGE")"

# version from the file name (red-dash-0.5.0-x86_64.AppImage -> 0.5.0),
# plus a timestamp so reinstalling the same version never touches a running copy
VERSION="$(basename "$APPIMAGE" | sed -nE 's/^red-dash-([0-9][^-]*)-.*\.AppImage$/\1/p')"
NAME="${VERSION:-unknown}-$(date +%Y%m%d-%H%M%S)"
VERSIONS="$INSTALL_DIR/versions"
mkdir -p "$VERSIONS" "$APPS_DIR"

# ---- unpack (on the same filesystem, so the final move is a rename) ----
TMP="$(mktemp -d "$INSTALL_DIR/.unpack-XXXXXX")"
trap 'rm -rf "$TMP"' EXIT
echo "Unpacking $(basename "$APPIMAGE")..."
chmod +x "$APPIMAGE"
(cd "$TMP" && "$APPIMAGE" --appimage-extract >/dev/null)
if [ ! -x "$TMP/squashfs-root/red-dash" ]; then
  echo "Unpacked AppImage has no red-dash binary — is this a Red Dash AppImage?" >&2
  exit 1
fi
mv "$TMP/squashfs-root" "$VERSIONS/$NAME"

# ---- switch `current` atomically ----
ln -sfn "versions/$NAME" "$INSTALL_DIR/.current-new"
mv -Tf "$INSTALL_DIR/.current-new" "$INSTALL_DIR/current"

# ---- launcher entry ----
ICON="$INSTALL_DIR/current/red-dash.png"
[ -f "$ICON" ] || ICON="utilities-terminal"
cat > "$APPS_DIR/red-dash.desktop" << EOF
[Desktop Entry]
Name=Red Dash
Comment=Visual red team cockpit
Exec=$INSTALL_DIR/current/red-dash %U
Icon=$ICON
Type=Application
Terminal=false
Categories=Security;
StartupWMClass=red-dash
EOF

# ---- prune old versions (never the current one, never one still running) ----
ls -1t "$VERSIONS" | tail -n +$((KEEP + 1)) | while read -r old; do
  [ "$old" = "$NAME" ] && continue
  if pgrep -f "$VERSIONS/$old/" >/dev/null; then
    echo "Keeping $old (still running)"
    continue
  fi
  rm -rf "${VERSIONS:?}/$old"
  echo "Removed old version $old"
done

echo "Installed Red Dash ${VERSION:-?} -> $VERSIONS/$NAME"
echo "Open it from the app launcher. Your data stays in ~/.config/red-dash."
