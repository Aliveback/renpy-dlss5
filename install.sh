#!/usr/bin/env bash
set -e

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PAYLOAD_DIR="$REPO_DIR/payload"
DATA_DIR="$HOME/.local/share/renpy-dlss5-pack"
BIN_DIR="$HOME/.local/bin"
APP_DIR="$HOME/.local/share/applications"

REQUIRED_FILES=("dxgi.dll" "dlss5-feed.addon64" "renodx-dlss5.addon64" "nvngx_dlssnr.dll")

echo "==> Verificando arquivos em: $PAYLOAD_DIR"
MISSING=0
for f in "${REQUIRED_FILES[@]}"; do
    if [[ ! -f "$PAYLOAD_DIR/$f" ]]; then
        echo "  [FALTANDO] $f"
        MISSING=1
    fi
done

if [[ ! -f "$PAYLOAD_DIR/reshade-shaders/Shaders/DLSS5_Feed.fx" ]]; then
    echo "  [FALTANDO] reshade-shaders/Shaders/DLSS5_Feed.fx"
    MISSING=1
fi

if [[ $MISSING -eq 1 ]]; then
    echo ""
    echo "Erro: Coloque os binarios do ReShade + RenoDX DLSS 5 dentro de '$PAYLOAD_DIR' antes de instalar."
    echo "Consulte o README.md para a lista completa de arquivos."
    exit 1
fi

mkdir -p "$DATA_DIR" "$BIN_DIR" "$APP_DIR"
cp -rf "$PAYLOAD_DIR/"* "$DATA_DIR/"
rm -f "$DATA_DIR/.gitkeep"

if [[ -f "$DATA_DIR/ReShade.ini" ]]; then
    sed -i 's/^NRStyle=.*/NRStyle=0/' "$DATA_DIR/ReShade.ini"
fi

printf "%s\n" "#!/usr/bin/env bash" "set -e" "DATA_DIR=\"\$HOME/.local/share/renpy-dlss5-pack\"" "STEAM_OPTS='PROTON_ENABLE_NVAPI=1 PROTON_ENABLE_NGX_UPDATER=1 DXVK_ENABLE_NVAPI=1 WINEDLLOVERRIDES=\"d3d11=n,b;dxgi=n,b;nvapi64=n,b;nvngx_dlss=n,b;nvngx_dlssnr=n,b;_nvngx=n,b\" %command%'" "copy_clipboard() { command -v wl-copy >/dev/null 2>&1 && printf \"%s\" \"\$STEAM_OPTS\" | wl-copy && return 0; command -v xclip >/dev/null 2>&1 && printf \"%s\" \"\$STEAM_OPTS\" | xclip -selection clipboard && return 0; return 1; }" "install_to_game() { local target=\"\$1\"; [[ ! -d \"\$target\" ]] && echo \"Erro: Diretorio invalido -> \$target\" && exit 1; cp -rf \"\$DATA_DIR/\"* \"\$target/\"; [[ -f \"\$DATA_DIR/dlss5_settings.rpy\" && -d \"\$target/game\" ]] && cp -f \"\$DATA_DIR/dlss5_settings.rpy\" \"\$target/game/\"; }" "if [[ \"\$1\" == \"--gui\" ]]; then" "    TARGET=\"\"" "    if command -v kdialog >/dev/null 2>&1; then TARGET=\$(kdialog --getexistingdirectory \"\$HOME\" --title \"Selecione a pasta raiz do jogo Ren'Py\") || exit 0; elif command -v zenity >/dev/null 2>&1; then TARGET=\$(zenity --file-selection --directory --title=\"Selecione a pasta raiz do jogo Ren'Py\") || exit 0; else echo \"Erro: Instale kdialog ou zenity.\"; exit 1; fi" "    [[ -z \"\$TARGET\" ]] && exit 0" "    install_to_game \"\$TARGET\"" "    CLIP_MSG=\"Copie manualmente do terminal.\"" "    copy_clipboard && CLIP_MSG=\"As Opcoes de Inicializacao da Steam ja foram copiadas para o seu Ctrl+V!\"" "    if command -v kdialog >/dev/null 2>&1; then kdialog --msgbox \"DLSS 5 + ReShade instalado em:\n\$TARGET\n\n\$CLIP_MSG\" --title \"Ren'Py DLSS 5\"; else zenity --info --text=\"DLSS 5 + ReShade instalado em:\n\$TARGET\n\n\$CLIP_MSG\" --title=\"Ren'Py DLSS 5\"; fi" "    exit 0" "fi" "[[ -z \"\$1\" ]] && echo \"Uso: renpy-dlss5 \\"/caminho/da/pasta/do/jogo\\" (ou renpy-dlss5 --gui)\" && exit 1" "TARGET=\"\$(realpath \"\$1\")\"" "install_to_game \"\$TARGET\"" "echo \"==> Instalado com sucesso em: \$TARGET\"" "copy_clipboard && echo \"==> Opcoes de Inicializacao da Steam copiadas para o Ctrl+V!\"" "echo \"\"" "echo \"Cole nas Opcoes de Inicializacao da Steam:\"" "echo \"\$STEAM_OPTS\"" > "$BIN_DIR/renpy-dlss5"

chmod +x "$BIN_DIR/renpy-dlss5"

printf "%s\n" "[Desktop Entry]" "Name=Instalar DLSS 5 (Ren'Py)" "Comment=Injeta ReShade + RenoDX DLSS 5 Neural Rendering em jogos Ren'Py para Steam" "Exec=$BIN_DIR/renpy-dlss5 --gui" "Icon=applications-games" "Terminal=false" "Type=Application" "Categories=Game;" > "$APP_DIR/renpy-dlss5.desktop"

update-desktop-database "$APP_DIR" 2>/dev/null || true
echo "=================================================================="
echo " Instalacao concluida!"
echo " - Menu de Aplicativos > Jogos > Instalar DLSS 5 (Ren'Py)"
echo " - Terminal: renpy-dlss5 \"/caminho/do/jogo\""
echo "=================================================================="
