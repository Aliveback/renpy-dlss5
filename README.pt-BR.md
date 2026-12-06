<p align="right"><strong>Português (Brasil)</strong> | <a href="README.md">English</a></p>

# Instalador de DLSS 5 Neural Rendering para Ren'Py (Linux & Windows)

Instalador automatizado (CLI + GUI) para configurar **ReShade 6.8+**, **DLSS 5 Feed** e **RenoDX DLSS 5 Neural Rendering** em jogos da engine **Ren'Py** no **Linux (Steam / Proton)** e **Windows** com GPUs NVIDIA RTX.

## Instalação em uma linha

### Linux (Bash / Fish / Zsh)
```bash
curl -fsSL [https://raw.githubusercontent.com/Aliveback/renpy-dlss5-linux/main/install.sh](https://raw.githubusercontent.com/Aliveback/renpy-dlss5-linux/main/install.sh) | bash
```

### Windows 10 / 11 (PowerShell)
```powershell
irm [https://raw.githubusercontent.com/Aliveback/renpy-dlss5-linux/main/windows/install.ps1](https://raw.githubusercontent.com/Aliveback/renpy-dlss5-linux/main/windows/install.ps1) | iex
```

## Como aplicar em um jogo Ren'Py

### No Linux (Steam / Proton)
1. Abra **Menu de Aplicativos > Jogos > Instalar DLSS 5 (Ren'Py)** e selecione a pasta raiz do jogo (ou rode `renpy-dlss5 "/caminho/do/jogo"`).
2. Adicione o `.exe` do jogo na **Steam** como **Jogo Não-Steam** e selecione **Proton Experimental** em **Propriedades > Compatibilidade**.
3. Cole (`Ctrl+V`) em **Propriedades > Geral > Opções de Inicialização**:
   ```text
   PROTON_ENABLE_NVAPI=1 PROTON_ENABLE_NGX_UPDATER=1 DXVK_ENABLE_NVAPI=1 WINEDLLOVERRIDES="d3d11=n,b;dxgi=n,b;nvapi64=n,b;nvngx_dlss=n,b;nvngx_dlssnr=n,b;_nvngx=n,b" %command%
   ```
4. Inicie o jogo, aperte **Insert** para abrir o ReShade e ative **`DLSS5_Feed.fx`**.

### No Windows
1. Abra **Menu Iniciar > Instalar DLSS 5 (Ren'Py)** e selecione a pasta raiz do jogo (ou rode `renpy-dlss5 "C:\Caminho\Do\Jogo"`).
2. Inicie o jogo pelo arquivo **`Jogar_com_DLSS5.bat`** criado dentro da pasta do jogo (força `RENPY_RENDERER=angle_d3d11` para ativar o DirectX 11).
3. Aperte **Insert** no jogo e ative **`DLSS5_Feed.fx`**.

## Desinstalação

* **Linux:** `curl -fsSL https://raw.githubusercontent.com/Aliveback/renpy-dlss5-linux/main/uninstall.sh | bash`
* **Windows (PowerShell):** `irm https://raw.githubusercontent.com/Aliveback/renpy-dlss5-linux/main/windows/uninstall.ps1 | iex`
