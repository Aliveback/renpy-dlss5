#!/usr/bin/env bash
rm -rf "$HOME/.local/share/renpy-dlss5-pack"
rm -f "$HOME/.local/bin/renpy-dlss5"
rm -f "$HOME/.local/share/applications/renpy-dlss5.desktop" "$HOME/.local/share/applications/renpy-dlss5-remove.desktop"
update-desktop-database "$HOME/.local/share/applications" 2>/dev/null || true
echo "Ren'Py DLSS 5 removed from your system."
