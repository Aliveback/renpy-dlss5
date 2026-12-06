# Ren'Py DLSS 5 Neural Rendering Installer for Linux (Steam / Proton)

Instalador automatizado (CLI + GUI para KDE/GNOME) para configurar **ReShade 6.8+**, **DLSS 5 Feed** e **RenoDX DLSS 5 Neural Rendering** em jogos baseados na engine **Ren'Py** rodando no Linux via **Steam (Proton)** com GPUs NVIDIA RTX.

## O que este projeto resolve
- Evita o fallback para WineD3D / emulacao de GPU antiga forcando o pipeline nativo **DXVK + NVAPI + NGX** via Steam Launch Options.
- Configura automaticamente `NRStyle=0` no `ReShade.ini` para evitar falhas de leitura no `present path`.
- Cria um atalho grafico (**Menu de Aplicativos > Jogos > Instalar DLSS 5 (Ren'Py)**) usando `kdialog` (KDE) ou `zenity` (GNOME) que copia as opcoes de inicializacao da Steam direto para o `Ctrl+V`.

## Como preparar e instalar

1. Clone este repositorio:
   ```bash
   git clone [https://github.com/Aliveback/renpy-dlss5-linux.git](https://github.com/Aliveback/renpy-dlss5-linux.git)
   cd renpy-dlss5-linux
   ```

2. Copie os arquivos do pacote ReShade + RenoDX DLSS 5 (`dxgi.dll`, `dlss5-feed.addon64`, `renodx-dlss5.addon64`, `nvngx_dlssnr.dll`, `ReShade.ini`, `dlss5_settings.rpy` e a pasta `reshade-shaders/Shaders/DLSS5_Feed.fx`) para dentro de `payload/`.

3. Execute o instalador:
   ```bash
   ./install.sh
   ```

## Como aplicar em um jogo Ren'Py

1. Abra **Menu de Aplicativos > Jogos > Instalar DLSS 5 (Ren'Py)** e selecione a pasta raiz do jogo (ou rode `renpy-dlss5 "/caminho/do/jogo"`).
2. Na **Steam**, adicione o `.exe` do jogo como **Jogo Nao-Steam**.
3. Em **Propriedades > Compatibilidade**, selecione **Proton Experimental**.
4. Em **Propriedades > Geral > Opcoes de Inicializacao**, cole (`Ctrl+V`):
   ```text
   PROTON_ENABLE_NVAPI=1 PROTON_ENABLE_NGX_UPDATER=1 DXVK_ENABLE_NVAPI=1 WINEDLLOVERRIDES="d3d11=n,b;dxgi=n,b;nvapi64=n,b;nvngx_dlss=n,b;nvngx_dlssnr=n,b;_nvngx=n,b" %command%
   ```
5. Inicie o jogo, aperte **Insert** no ReShade e ative **`DLSS5_Feed.fx`** na aba **Home**.
