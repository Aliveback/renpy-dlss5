<p align="right"><strong>Português (Brasil)</strong> | <a href="README.md">English</a></p>

# Instalador de DLSS 5 Neural Rendering para Ren'Py no Linux (Steam / Proton)

Instalador automatizado (CLI + GUI para KDE/GNOME) para configurar **ReShade 6.8+**, **DLSS 5 Feed** e **RenoDX DLSS 5 Neural Rendering** em jogos baseados na engine **Ren'Py** rodando no Linux via **Steam (Proton)** com GPUs NVIDIA RTX.

## Instalação em uma linha

Execute o comando abaixo no terminal (não precisa de `git clone`):

```bash
curl -fsSL [https://raw.githubusercontent.com/Aliveback/renpy-dlss5-linux/main/install.sh](https://raw.githubusercontent.com/Aliveback/renpy-dlss5-linux/main/install.sh) | bash
```

## Recursos e o que este projeto resolve
- **Pipeline RTX Nativo:** Evita o fallback para WineD3D / emulação de GPU antiga forçando os overrides nativos **DXVK + NVAPI + NGX** via Opções de Inicialização da Steam.
- **Correção Automática do Present Path:** Configura `NRStyle=0` no `ReShade.ini` automaticamente para evitar falhas de leitura no swapchain/present path.
- **Pacote Pronto na Instalação:** Baixa e extrai automaticamente o pacote de binários pré-configurado da Release oficial no GitHub durante a instalação.
- **Integração com Menu e Terminal:** Instala o comando `renpy-dlss5` e cria um atalho gráfico (**Menu de Aplicativos > Jogos > Instalar DLSS 5 (Ren'Py)**) usando `kdialog` (KDE) ou `zenity` (GNOME) que copia as Opções de Inicialização da Steam direto para a área de transferência (`Ctrl+V`).

## Requisitos
- Distribuição Linux com **Steam** e **Proton Experimental** (ou uma versão recente do GE-Proton)
- GPU NVIDIA RTX com drivers proprietários instalados (`nvidia-utils`)
- Opcional (para seletor gráfico de pastas e cópia automática para o `Ctrl+V`): `kdialog` ou `zenity`, `wl-clipboard` (Wayland) ou `xclip` (X11)

## Como aplicar em um jogo Ren'Py

1. Abra **Menu de Aplicativos > Jogos > Instalar DLSS 5 (Ren'Py)** e selecione a pasta raiz do jogo (ou execute `renpy-dlss5 "/caminho/do/jogo"` no terminal).
2. Abra a **Steam** e adicione o `.exe` do jogo como **Jogo Não-Steam**.
3. Vá em **Propriedades > Compatibilidade**, marque **Forçar o uso de uma ferramenta de compatibilidade específica do Steam Play** e selecione **Proton Experimental**.
4. Vá em **Propriedades > Geral > Opções de Inicialização** e cole (`Ctrl+V`):
   ```text
   PROTON_ENABLE_NVAPI=1 PROTON_ENABLE_NGX_UPDATER=1 DXVK_ENABLE_NVAPI=1 WINEDLLOVERRIDES="d3d11=n,b;dxgi=n,b;nvapi64=n,b;nvngx_dlss=n,b;nvngx_dlssnr=n,b;_nvngx=n,b" %command%
   ```
5. Inicie o jogo, aperte **Insert** para abrir o menu do ReShade e ative **`DLSS5_Feed.fx`** na aba **Home**.

## Desinstalação

Para remover o pacote local, o comando de terminal e o atalho do menu do seu usuário:

```bash
curl -fsSL [https://raw.githubusercontent.com/Aliveback/renpy-dlss5-linux/main/uninstall.sh](https://raw.githubusercontent.com/Aliveback/renpy-dlss5-linux/main/uninstall.sh) | bash
```
