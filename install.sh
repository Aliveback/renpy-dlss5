#!/usr/bin/env bash
set -e

DATA_DIR="$HOME/.local/share/renpy-dlss5-pack"
BIN_DIR="$HOME/.local/bin"
APP_DIR="$HOME/.local/share/applications"
RELEASE_URL="https://github.com/Aliveback/renpy-dlss5/releases/latest/download/payload.tar.gz"

mkdir -p "$DATA_DIR" "$BIN_DIR" "$APP_DIR"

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
echo -e "\033[48;2;108;76;230m\033[1;38;2;255;255;255m DLSS 5 Neural Rendering for Ren'Py \033[0m"
echo ""
echo -e "Detected GPU: \033[1;37m${GPU_NAME}\033[0m${GPU_BADGE}"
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
BASE_STEAM_OPTS=\x27PROTON_ENABLE_NVAPI=1 PROTON_ENABLE_NGX_UPDATER=1 DXVK_ENABLE_NVAPI=1 WINEDLLOVERRIDES="d3d11=n,b;dxgi=n,b;nvapi64=n,b;nvngx_dlss=n,b;nvngx_dlssnr=n,b;_nvngx=n,b" %command%'

detect_renpy_renderer() {
    if find "$1/lib" -maxdepth 2 -type d -name "py3-*" 2>/dev/null | grep -q .; then
        echo "angle2"
    else
        echo "angle"
    fi
}

get_steam_opts() {
    echo "RENPY_RENDERER=$(detect_renpy_renderer "$1") ${BASE_STEAM_OPTS}"
}

generate_linux_launcher() {
    local target_dir="$1"
    local exe_file="$2"
    local launcher_path="$target_dir/launch-dlss5.sh"
    local renderer
    renderer="$(detect_renpy_renderer "$target_dir")"
    local fs_type
    fs_type=$(stat -f -c %T "$target_dir" 2>/dev/null || df -T "$target_dir" | awk \x27NR==2 {print $2}\x27)
    local mount_line=""
    if [[ "$fs_type" =~ ^(exfat|msdos|vfat|ntfs|ntfs3|fuseblk)$ ]]; then
        mount_line="export STEAM_COMPAT_MOUNTS=\"$target_dir\""
    fi
    cat <<LAUNCHER_EOF > "$launcher_path"
#!/usr/bin/env bash
cd "$target_dir" || exit 1
$mount_line
export RENPY_RENDERER="$renderer"
export PROTON_ENABLE_NVAPI=1
export PROTON_ENABLE_NGX_UPDATER=1
export DXVK_ENABLE_NVAPI=1
export WINEDLLOVERRIDES="d3d11=n,b;dxgi=n,b;nvapi64=n,b;nvngx_dlss=n,b;nvngx_dlssnr=n,b;_nvngx=n,b"
exec umu-run "./$exe_file" "\$@"
LAUNCHER_EOF
    chmod +x "$launcher_path" 2>/dev/null || true
    echo -e "\033[1;38;2;46;230;133m✔ Launcher created:\033[0m ${launcher_path} (Renderer: ${renderer}, FS: ${fs_type})"
}

copy_clipboard() { local STEAM_OPTS; STEAM_OPTS="$(get_steam_opts "$1")";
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
    local header_action="$3"
    local label="$4"
    local bytes_info="$5"
    local width=36
    local pct=$(( current * 100 / total ))
    local filled=$(( current * width / total ))
    local empty=$(( width - filled ))

    printf "\033[4;0H\033[2K"
    echo -e "${header_action} \033[1;37m${GAME_EXE}\033[0m..."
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

process_game_tui() {
    local target="$1"
    local mode="$2"
    [[ ! -d "$target" ]] && echo "Error: Invalid directory -> $target" && exit 1

    GAME_EXE=$(find "$target" -maxdepth 1 -type f -name "*.exe" ! -iname "*unins*" ! -iname "*dxweb*" ! -iname "*vcredist*" -printf "%f\n" | head -n1)
    [[ -z "$GAME_EXE" ]] && GAME_EXE=$(basename "$target")

    detect_gpu
    clear
    echo -e "\033[48;2;108;76;230m\033[1;38;2;255;255;255m DLSS 5 Neural Rendering for Ren'Py \033[0m"
    echo ""
    echo -e "Detected GPU: \033[1;37m${GPU_NAME}\033[0m${GPU_BADGE}"

    mapfile -t FILES < <(find "$DATA_DIR" -maxdepth 1 -mindepth 1 | sort)
    local total=${#FILES[@]}
    local step=0
    local history=()

    for item in "${FILES[@]}"; do
        step=$((step + 1))
        fname=$(basename "$item")
        fsize=$(du -sh "$item" | cut -f1)
        if [[ "$mode" == "remove" ]]; then
            draw_gradient_bar "$step" "$total" "Removing components from" "Removing ${fname}..." "Cleanup (${step}/${total})"
            rm -rf "${target:?}/${fname}"
            if [[ "$fname" == "dlss5_settings.rpy" && -d "$target/game" ]]; then
                rm -f "$target/game/dlss5_settings.rpy" "$target/game/dlss5_settings.rpyc"
            fi
            history+=("Removed ${fname}")
        else
            draw_gradient_bar "$step" "$total" "Installing components for" "Deploying ${fname} (${fsize})..." "${fsize} /${fsize} (100%)"
            cp -rf "$item" "$target/"
            if [[ "$fname" == "dlss5_settings.rpy" && -d "$target/game" ]]; then
                cp -f "$item" "$target/game/"
            fi
            history+=("Deploying ${fname} (${fsize})...")
        fi

        printf "\033[10;0H\033[J"
        local start=$(( ${#history[@]} > 5 ? ${#history[@]} - 5 : 0 ))
        for ((h=start; h<${#history[@]}; h++)); do
            echo -e " \033[38;2;140;140;160m• ${history[$h]}\033[0m"
        done
        sleep 0.06
    done

    if [[ "$mode" == "remove" ]]; then
        rm -f "$target/ReShade.log" "$target/ReShadePreset.ini"
        echo ""
        echo -e "\033[1;38;2;46;230;133m✔ DLSS 5 + ReShade removed from ${GAME_EXE}!\033[0m"
    else
        echo ""
        echo -e "\033[1;38;2;46;230;133m✔ Installation complete for ${GAME_EXE}!\033[0m"
    fi
}

MODE="install"
USE_GUI=0
RAW_TARGET=""

for arg in "$@"; do
    case "$arg" in
        --remove|-r) MODE="remove" ;;
        --gui|-g) USE_GUI=1 ;;
        *) RAW_TARGET="$arg" ;;
    esac
done

if [[ "$USE_GUI" -eq 1 ]]; then
    DIALOG_TITLE="Select the Ren'Py game root directory"
    [[ "$MODE" == "remove" ]] && DIALOG_TITLE="Select the Ren'Py game folder to REMOVE DLSS 5"
    TARGET=""
    if command -v kdialog >/dev/null 2>&1; then
        TARGET=$(kdialog --getexistingdirectory "$HOME" --title "$DIALOG_TITLE") || exit 0
    elif command -v zenity >/dev/null 2>&1; then
        TARGET=$(zenity --file-selection --directory --title="$DIALOG_TITLE") || exit 0
    else
        echo "Error: Install kdialog or zenity to use GUI mode."; exit 1
    fi
    [[ -z "$TARGET" ]] && exit 0
    process_game_tui "$TARGET" "$MODE"
    if [[ "$MODE" == "remove" ]]; then
        MSG="DLSS 5 + ReShade files removed from:\n$TARGET\n\nRemember to clear Steam Launch Options if no longer needed."
    else
        CLIP_MSG="Copy the Steam Launch Options manually from the terminal."
        copy_clipboard "$TARGET" && CLIP_MSG="Steam Launch Options have been copied to your clipboard (Ctrl+V)!"
        MSG="DLSS 5 + ReShade installed in:\n$TARGET\n\n$CLIP_MSG"
    fi
    if command -v kdialog >/dev/null 2>&1; then
        kdialog --msgbox "$MSG" --title "Ren'Py DLSS 5"
    else
        zenity --info --text="$MSG" --title="Ren'Py DLSS 5"
    fi
    exit 0
fi

if [[ -z "$RAW_TARGET" ]]; then
    echo "Usage:"
    echo "  renpy-dlss5 \"/path/to/game\"           # Install DLSS 5 into a game"
    echo "  renpy-dlss5 --remove \"/path/to/game\"  # Remove DLSS 5 from a game"
    echo "  renpy-dlss5 --gui                     # Open folder picker (Install)"
    echo "  renpy-dlss5 --remove --gui            # Open folder picker (Remove)"
    exit 1
fi

TARGET="$(realpath "$RAW_TARGET")"
process_game_tui "$TARGET" "$MODE"
if [[ "$MODE" == "install" ]]; then
    copy_clipboard "$TARGET" && echo -e "\033[38;2;180;150;255m==> Steam Launch Options copied to clipboard (Ctrl+V)!\033[0m"
    echo ""
    echo "Paste into Steam Launch Options:"
    echo "$STEAM_OPTS"
fi
EOF

chmod +x "$BIN_DIR/renpy-dlss5"

printf "%s\n" "[Desktop Entry]" "Name=Install DLSS 5 (Ren'Py)" "Comment=Inject ReShade + RenoDX DLSS 5 Neural Rendering into Ren'Py games for Steam" "Exec=$BIN_DIR/renpy-dlss5 --gui" "Icon=applications-games" "Terminal=false" "Type=Application" "Categories=Game;" > "$APP_DIR/renpy-dlss5.desktop"
printf "%s\n" "[Desktop Entry]" "Name=Remove DLSS 5 from Game (Ren'Py)" "Comment=Remove ReShade + DLSS 5 files from a specific Ren'Py game folder" "Exec=$BIN_DIR/renpy-dlss5 --remove --gui" "Icon=edit-delete" "Terminal=false" "Type=Application" "Categories=Game;" > "$APP_DIR/renpy-dlss5-remove.desktop"

update-desktop-database "$APP_DIR" 2>/dev/null || true
echo ""
echo -e "\033[1;38;2;46;230;133m✔ Setup complete!\033[0m Run: \033[1;37mrenpy-dlss5 \"/path/to/game\"\033[0m or \033[1;37mrenpy-dlss5 --remove \"/path/to/game\"\033[0m"
