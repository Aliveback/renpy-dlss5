<p align="right"><strong>English</strong> | <a href="README.pt-BR.md">Português (Brasil)</a></p>

# Ren'Py DLSS 5 Neural Rendering Installer for Linux & Windows

Automated installer (CLI + GUI) to set up **ReShade 6.8+**, **DLSS 5 Feed**, and **RenoDX DLSS 5 Neural Rendering** in **Ren'Py** engine games on **Linux (Steam / Proton)** and **Windows** with NVIDIA RTX GPUs.

## One-Line Installation

### Linux (Bash / Fish / Zsh)
```bash
curl -fsSL [https://raw.githubusercontent.com/Aliveback/renpy-dlss5-linux/main/install.sh](https://raw.githubusercontent.com/Aliveback/renpy-dlss5-linux/main/install.sh) | bash
```

### Windows 10 / 11 (PowerShell)
```powershell
irm [https://raw.githubusercontent.com/Aliveback/renpy-dlss5-linux/main/windows/install.ps1](https://raw.githubusercontent.com/Aliveback/renpy-dlss5-linux/main/windows/install.ps1) | iex
```

## How to Apply to a Ren'Py Game

### On Linux (Steam / Proton)
1. Open **Application Menu > Games > Instalar DLSS 5 (Ren'Py)** and select the game's root directory (or run `renpy-dlss5 "/path/to/game"`).
2. Add the game's `.exe` to **Steam** as a **Non-Steam Game** and select **Proton Experimental** under **Properties > Compatibility**.
3. Paste (`Ctrl+V`) into **Properties > General > Launch Options**:
   ```text
   PROTON_ENABLE_NVAPI=1 PROTON_ENABLE_NGX_UPDATER=1 DXVK_ENABLE_NVAPI=1 WINEDLLOVERRIDES="d3d11=n,b;dxgi=n,b;nvapi64=n,b;nvngx_dlss=n,b;nvngx_dlssnr=n,b;_nvngx=n,b" %command%
   ```
4. Launch the game, press **Insert** to open ReShade, and enable **`DLSS5_Feed.fx`**.

### On Windows
1. Open **Start Menu > Instalar DLSS 5 (Ren'Py)** and select the game's root folder (or run `renpy-dlss5 "C:\Path\To\Game"`).
2. Launch the game using **`Jogar_com_DLSS5.bat`** created inside the game folder (forces `RENPY_RENDERER=angle_d3d11` so ReShade + DLSS 5 hook into DirectX 11).
3. Press **Insert** in-game and enable **`DLSS5_Feed.fx`**.

## Uninstalling

* **Linux:** `curl -fsSL https://raw.githubusercontent.com/Aliveback/renpy-dlss5-linux/main/uninstall.sh | bash`
* **Windows (PowerShell):** `irm https://raw.githubusercontent.com/Aliveback/renpy-dlss5-linux/main/windows/uninstall.ps1 | iex`
