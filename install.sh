#!/usr/bin/env bash
set -e

DATA_DIR="$HOME/.local/share/renpy-dlss5-pack"
BIN_DIR="$HOME/.local/bin"
APP_DIR="$HOME/.local/share/applications"
RELEASE_URL="https://github.com/Aliveback/renpy-dlss5-linux/releases/latest/download/payload.tar.gz"

mkdir -p "$DATA_DIR" "$BIN_DIR" "$APP_DIR"

echo "==> Downloading binary bundle from GitHub Release..."
curl -fL "$RELEASE_URL" -o /tmp/renpy-dlss5-payload.tar.gz
tar -xzf /tmp/renpy-dlss5-payload.tar.gz -C "$DATA_DIR"
rm -f /tmp/renpy-dlss5-payload.tar.gz "$DATA_DIR/.gitkeep"

if [[ -f "$DATA_DIR/ReShade.ini" ]]; then
    sed -i 's/^NRStyle=.*/NRStyle=0/' "$DATA_DIR/ReShade.ini"
fi

printf "%s\n" "#!/usr/bin/env bash" "set -e" "DATA_DIR=\"\$HOME/.local/share/renpy-dlss5-pack\"" "STEAM_OPTS='PROTON_ENABLE_NVAPI=1 PROTON_ENABLE_NGX_UPDATER=1 DXVK_ENABLE_NVAPI=1 WINEDLLOVERRIDES=\"d3d11=n,b;dxgi=n,b;nvapi64=n,b;nvngx_dlss=n,b;nvngx_dlssnr=n,b;_nvngx=n,b\" %command%'" "copy_clipboard() { command -v wl-copy >/dev/null 2>&1 && printf \"%s\" \"\$STEAM_OPTS\" | wl-copy && return 0; command -v xclip >/dev/null 2>&1 && printf \"%s\" \"\$STEAM_OPTS\" | xclip -selection clipboard && return 0; return 1; }" "install_to_game() { local target=\"\$1\"; [[ ! -d \"\$target\" ]] && echo \"Error: Invalid directory -> \$target\" && exit 1; cp -rf \"\$DATA_DIR/\"* \"\$target/\"; [[ -f \"\$DATA_DIR/dlss5_settings.rpy\" && -d \"\$target/game\" ]] && cp -f \"\$DATA_DIR/dlss5_settings.rpy\" \"\$target/game/\"; }" "if [[ \"\$1\" == \"--gui\" ]]; then" "    TARGET=\"\"" "    if command -v kdialog >/dev/null 2>&1; then TARGET=\$(kdialog --getexistingdirectory \"\$HOME\" --title \"Select the Ren'Py game root directory\") || exit 0; elif command -v zenity >/dev/null 2>&1; then TARGET=\$(zenity --file-selection --directory --title=\"Select the Ren'Py game root directory\") || exit 0; else echo \"Error: Install kdialog or zenity to use GUI mode.\"; exit 1; fi" "    [[ -z \"\$TARGET\" ]] && exit 0" "    install_to_game \"\$TARGET\"" "    CLIP_MSG=\"Copy the Steam Launch Options manually from the terminal.\"" "    copy_clipboard && CLIP_MSG=\"Steam Launch Options have been copied to your clipboard (Ctrl+V)!\"" "    if command -v kdialog >/dev/null 2>&1; then kdialog --msgbox \"DLSS 5 + ReShade installed in:\n\$TARGET\n\n\$CLIP_MSG\" --title \"Ren'Py DLSS 5\"; else zenity --info --text=\"DLSS 5 + ReShade installed in:\n\$TARGET\n\n\$CLIP_MSG\" --title=\"Ren'Py DLSS 5\"; fi" "    exit 0" "fi" "[[ -z \"\$1\" ]] && echo \"Usage: renpy-dlss5 \\"/path/to/game\\" (or renpy-dlss5 --gui)\" && exit 1" "TARGET=\"\$(realpath \"\$1\")\"" "install_to_game \"\$TARGET\"" "echo \"==> Successfully installed in: \$TARGET\"" "copy_clipboard && echo \"==> Steam Launch Options copied to clipboard (Ctrl+V)!\"" "echo \"\"" "echo \"Paste into Steam Launch Options:\"" "echo \"\$STEAM_OPTS\"" > "$BIN_DIR/renpy-dlss5"

chmod +x "$BIN_DIR/renpy-dlss5"

printf "%s\n" "[Desktop Entry]" "Name=Install DLSS 5 (Ren'Py)" "Comment=Inject ReShade + RenoDX DLSS 5 Neural Rendering into Ren'Py games for Steam" "Exec=$BIN_DIR/renpy-dlss5 --gui" "Icon=applications-games" "Terminal=false" "Type=Application" "Categories=Game;" > "$APP_DIR/renpy-dlss5.desktop"

update-desktop-database "$APP_DIR" 2>/dev/null || true
echo "=================================================================="
echo " Installation complete!"
echo " - Application Menu > Games > Install DLSS 5 (Ren'Py)"
echo " - Terminal: renpy-dlss5 \"/path/to/game\""
echo "=================================================================="
