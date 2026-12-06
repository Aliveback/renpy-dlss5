#!/usr/bin/env bash
set -e

DATA_DIR="$HOME/.local/share/renpy-dlss5-pack"
BIN_DIR="$HOME/.local/bin"
APP_DIR="$HOME/.local/share/applications"
RELEASE_URL="https://github.com/Aliveback/renpy-dlss5/releases/latest/download/payload.tar.gz"

mkdir -p "$DATA_DIR" "$BIN_DIR" "$APP_DIR"

# Detect NVIDIA GPU
GPU_NAME="Unknown GPU"
GPU_BADGE="\033[38;2;255;100;100m[Unsupported / Check Driver]\033[0m"
if command -v nvidia-smi >/dev/null 2>&1; then
    RAW_GPU=$(nvidia-smi --query-gpu=name --format=csv,noheader | head -n1)
    [[ -n "$RAW_GPU" ]] && GPU_NAME="$RAW_GPU"
    if [[ "$GPU_NAME" =~ RTX\ (40|50)[0-9]{2} ]]; then
        GPU_BADGE="\033[1;38;2;46;230;133m[Supported: RTX 40XX/50XX]\033[0m"
    else
        GPU_BADGE="\033[1;38;2;255;200;80m[Legacy / Non-RTX 40/50]\033[0m"
    fi
fi

clear
echo -e "\033[48;2;108;76;230m\033[1;38;2;255;255;255m DLSS 5 Neural Rendering for Ren'Py Manager \033[0m"
echo ""
echo -e "Detected GPU: \033[1;37m${GPU_NAME}\033[0m ${GPU_BADGE}"
echo ""
echo -e "\033[38;2;214;112;214m⋮⋮\033[0m Downloading payload bundle from GitHub Release..."
curl -fL --progress-bar "$RELEASE_URL" -o /tmp/renpy-dlss5-payload.tar.gz
tar -xzf /tmp/renpy-dlss5-payload.tar.gz -C "$DATA_DIR"
rm -f /tmp/renpy-dlss5-payload.tar.gz "$DATA_DIR/.gitkeep"

if [[ -f "$DATA_DIR/ReShade.ini" ]]; then
    sed -i 's/^NRStyle=.*/NRStyle=0/' "$DATA_DIR/ReShade.ini"
fi

cat << 'EOF' > "$BIN_DIR/renpy-dlss5"
#!/usr/bin/env bash
set -e

DATA_DIR="$HOME/.local/share/renpy-dlss5-pack"
STEAM_OPTS='PROTON_ENABLE_NVAPI=1 PROTON_ENABLE_NGX_UPDATER=1 DXVK_ENABLE_NVAPI=1 WINEDLLOVERRIDES="d3d11=n,b;dxgi=n,b;nvapi64=n,b;nvngx_dlss=n,b;nvngx_dlssnr=n,b;_nvngx=n,b" %command%'

copy_clipboard() {
    command -v wl-copy >/dev/null 2>&1 && printf "%s" "$STEAM_OPTS" | wl-copy && return 0
    command -v xclip >/dev/null 2>&1 && printf "%s" "$STEAM_OPTS" | xclip -selection clipboard && return 0
    return 1
}

detect_gpu() {
    GPU_NAME="Unknown GPU"
    GPU_BADGE="\033[38;2;255;100;100m[Unsupported / Check Driver]\033[0m"
    if command -v nvidia-smi >/dev/null 2>&1; then
        RAW_GPU=$(nvidia-smi --query-gpu=name --format=csv,noheader | head -n1)
        [[ -n "$RAW_GPU" ]] && GPU_NAME="$RAW_GPU"
        if [[ "$GPU_NAME" =~ RTX\ (40|50)[0-9]{2} ]]; then
            GPU_BADGE="\033[1;38;2;46;230;133m[Supported: RTX 40XX/50XX]\033[0m"
        else
            GPU_BADGE="\033[1;38;2;255;200;80m[Legacy / Non-RTX 40/50]\033[0m"
        fi
    fi
}

draw_gradient_bar() {
    local current=$1
    local total=$2
    local label="$3"
    local bytes_info="$4"
    local width=36
    local pct=$(( current * 100 / total ))
    local filled=$(( current * width / total ))
    local empty=$(( width - filled ))

    printf "\033[4;0H\033[2K"
    echo -e "Installing components for \033[1;37m${GAME_EXE}\033[0m..."
    printf "\033[6;0H\033[2K"
    echo -e "\033[38;2;214;112;214m⋮⋮\033[0m ${label}"
    printf "\033[7;0H\033[2K"
    echo -e "\033[38;2;160;160;175mStep ${current}/${total}\033[0m"

    printf "\033[8;0H\033[2K"
    for ((i=0; i<filled; i++)); do
        r=$(( 110 + (125 * i / width) ))
        g=$(( 85 + (45 * i / width) ))
        b=$(( 245 - (25 * i / width) ))
        printf "\033[48;2;%d;%d;%dm " "$r" "$g" "$b"
    done
    printf "\033[0m"
    for ((i=0; i<empty; i++)); do
        printf "\033[38;2;65;65;80m░"
    done
    printf "\033[0m  \033[1;37m%3d%%\033[0m\n" "$pct"

    printf "\033[9;0H\033[2K"
    echo -e "\033[38;2;120;135;255m${bytes_info}\033[0m"
}

install_to_game_tui() {
    local target="$1"
    [[ ! -d "$target" ]] && echo "Error: Invalid directory -> $target" && exit 1

    GAME_EXE=$(find "$target" -maxdepth 1 -type f -name "*.exe" ! -iname "*unins*" ! -iname "*dxweb*" ! -iname "*vcredist*" -printf "%f\n" | head -n1)
    [[ -z "$GAME_EXE" ]] && GAME_EXE=$(basename "$target")

    detect_gpu
    clear
    echo -e "\033[48;2;108;76;230m\033[1;38;2;255;255;255m DLSS 5 Neural Rendering for Ren'Py Manager \033[0m"
    echo ""
    echo -e "Detected GPU: \033[1;37m${GPU_NAME}\033[0m ${GPU_BADGE}"

    mapfile -t FILES < <(find "$DATA_DIR" -maxdepth 1 -mindepth 1 | sort)
    local total=${#FILES[@]}
    local step=0
    local history=()

    for item in "${FILES[@]}"; do
        step=$((step + 1))
        fname=$(basename "$item")
        fsize=$(du -sh "$item" | cut -f1)
        draw_gradient_bar "$step" "$total" "Deploying ${fname} (${fsize})..." "${fsize} / ${fsize} (100%)"
        cp -rf "$item" "$target/"
        if [[ "$fname" == "dlss5_settings.rpy" && -d "$target/game" ]]; then
            cp -f "$item" "$target/game/"
        fi
        history+=("Deploying ${fname} (${fsize})...")

        printf "\033[10;0H\033[J"
        local start=$(( ${#history[@]} > 5 ? ${#history[@]} - 5 : 0 ))
        for ((h=start; h<${#history[@]}; h++)); do
            echo -e " \033[38;2;140;140;160m• ${history[$h]}\033[0m"
        done
        sleep 0.08
    done

    echo ""
    echo -e "\033[1;38;2;46;230;133m✔ Installation complete for ${GAME_EXE}!\033[0m"
}

if [[ "$1" == "--gui" ]]; then
    TARGET=""
    if command -v kdialog >/dev/null 2>&1; then
        TARGET=$(kdialog --getexistingdirectory "$HOME" --title "Select the Ren'Py game root directory") || exit 0
    elif command -v zenity >/dev/null 2>&1; then
        TARGET=$(zenity --file-selection --directory --title="Select the Ren'Py game root directory") || exit 0
    else
        echo "Error: Install kdialog or zenity to use GUI mode."; exit 1
    fi
    [[ -z "$TARGET" ]] && exit 0
    install_to_game_tui "$TARGET"
    CLIP_MSG="Copy the Steam Launch Options manually from the terminal."
    copy_clipboard && CLIP_MSG="Steam Launch Options have been copied to your clipboard (Ctrl+V)!"
    if command -v kdialog >/dev/null 2>&1; then
        kdialog --msgbox "DLSS 5 + ReShade installed in:\n$TARGET\n\n$CLIP_MSG" --title "Ren'Py DLSS 5"
    else
        zenity --info --text="DLSS 5 + ReShade installed in:\n$TARGET\n\n$CLIP_MSG" --title="Ren'Py DLSS 5"
    fi
    exit 0
fi

[[ -z "$1" ]] && echo "Usage: renpy-dlss5 \"/path/to/game\" (or renpy-dlss5 --gui)" && exit 1
TARGET="$(realpath "$1")"
install_to_game_tui "$TARGET"
copy_clipboard && echo -e "\033[38;2;180;150;255m==> Steam Launch Options copied to clipboard (Ctrl+V)!\033[0m"
echo ""
echo "Paste into Steam Launch Options:"
echo "$STEAM_OPTS"
EOF

chmod +x "$BIN_DIR/renpy-dlss5"

printf "%s\n" "[Desktop Entry]" "Name=Install DLSS 5 (Ren'Py)" "Comment=Inject ReShade + RenoDX DLSS 5 Neural Rendering into Ren'Py games for Steam" "Exec=$BIN_DIR/renpy-dlss5 --gui" "Icon=applications-games" "Terminal=false" "Type=Application" "Categories=Game;" > "$APP_DIR/renpy-dlss5.desktop"

update-desktop-database "$APP_DIR" 2>/dev/null || true
echo ""
echo -e "\033[1;38;2;46;230;133m✔ Setup complete!\033[0m Run: \033[1;37mrenpy-dlss5 \"/path/to/game\"\033[0m"
