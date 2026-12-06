<p align="right"><strong>English</strong> | <a href="README.pt-BR.md">Português (Brasil)</a></p>

# Ren'Py DLSS 5 Neural Rendering Installer for Linux (Steam / Proton)

Automated installer (CLI + GUI for KDE/GNOME) to set up **ReShade 6.8+**, **DLSS 5 Feed**, and **RenoDX DLSS 5 Neural Rendering** in **Ren'Py** engine games running on Linux via **Steam (Proton)** with NVIDIA RTX GPUs.

## One-Line Installation

Run the following command in your terminal (no `git clone` required):

```bash
curl -fsSL [https://raw.githubusercontent.com/Aliveback/renpy-dlss5-linux/main/install.sh](https://raw.githubusercontent.com/Aliveback/renpy-dlss5-linux/main/install.sh) | bash
```

## Features & What It Solves
- **Native RTX Pipeline:** Prevents WineD3D / legacy GPU fallback by forcing native **DXVK + NVAPI + NGX** DLL overrides via Steam Launch Options.
- **Automatic Present Path Fix:** Sets `NRStyle=0` in `ReShade.ini` automatically to prevent swapchain/present path read failures.
- **Zero-Setup Payload:** Automatically fetches and extracts the pre-configured binary bundle from the official GitHub Release during installation.
- **Desktop & CLI Integration:** Installs the `renpy-dlss5` command and adds a desktop launcher (**Application Menu > Games > Instalar DLSS 5 (Ren'Py)**) powered by `kdialog` (KDE) or `zenity` (GNOME) that automatically copies the required Steam Launch Options to your clipboard.

## Requirements
- Linux distribution with **Steam** and **Proton Experimental** (or a recent GE-Proton build)
- NVIDIA RTX GPU with proprietary NVIDIA drivers installed (`nvidia-utils`)
- Optional (for GUI file picker and clipboard copy): `kdialog` or `zenity`, `wl-clipboard` (Wayland) or `xclip` (X11)

## How to Apply to a Ren'Py Game

1. Open **Application Menu > Games > Instalar DLSS 5 (Ren'Py)** and select the game's root directory (or run `renpy-dlss5 "/path/to/game"` in the terminal).
2. Open **Steam** and add the game's `.exe` as a **Non-Steam Game**.
3. Go to **Properties > Compatibility**, check **Force the use of a specific Steam Play compatibility tool**, and select **Proton Experimental**.
4. Go to **Properties > General > Launch Options** and paste (`Ctrl+V`):
   ```text
   PROTON_ENABLE_NVAPI=1 PROTON_ENABLE_NGX_UPDATER=1 DXVK_ENABLE_NVAPI=1 WINEDLLOVERRIDES="d3d11=n,b;dxgi=n,b;nvapi64=n,b;nvngx_dlss=n,b;nvngx_dlssnr=n,b;_nvngx=n,b" %command%
   ```
5. Launch the game, press **Insert** to open the ReShade overlay, and enable **`DLSS5_Feed.fx`** under the **Home** tab.

## Uninstalling

To remove the local payload, CLI command, and desktop entry from your user profile:

```bash
curl -fsSL [https://raw.githubusercontent.com/Aliveback/renpy-dlss5-linux/main/uninstall.sh](https://raw.githubusercontent.com/Aliveback/renpy-dlss5-linux/main/uninstall.sh) | bash
```
