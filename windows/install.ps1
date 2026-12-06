$ErrorActionPreference = "Stop"
$DataDir = "$env:LOCALAPPDATA\renpy-dlss5-pack"
$BinDir = "$env:LOCALAPPDATA\renpy-dlss5-bin"
$ReleaseUrl = "https://github.com/Aliveback/renpy-dlss5-linux/releases/latest/download/payload.tar.gz"
$TempTar = "$env:TEMP\renpy-dlss5-payload.tar.gz"

New-Item -ItemType Directory -Force -Path $DataDir, $BinDir | Out-Null
Write-Host "==> Baixando pacote de binarios da Release do GitHub..." -ForegroundColor Cyan
curl.exe -fL $ReleaseUrl -o $TempTar
tar.exe -xzf $TempTar -C $DataDir
Remove-Item -Force $TempTar -ErrorAction SilentlyContinue

$IniPath = "$DataDir\ReShade.ini"
if (Test-Path $IniPath) {
    (Get-Content $IniPath) -replace "^NRStyle=.*", "NRStyle=0" | Set-Content $IniPath
}

$InjectorScript = @"
param([string]$GameDir, [switch]$Gui)
$ErrorActionPreference = "Stop"
$DataDir = "$env:LOCALAPPDATA\renpy-dlss5-pack"

if ($Gui -or -not $GameDir) {
    Add-Type -AssemblyName System.Windows.Forms
    $Dialog = New-Object System.Windows.Forms.FolderBrowserDialog
    $Dialog.Description = "Selecione a pasta raiz do jogo RenPy"
    if ($Dialog.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { exit 0 }
    $GameDir = $Dialog.SelectedPath
}

if (-not (Test-Path $GameDir)) { Write-Error "Diretorio invalido: $GameDir"; exit 1 }
Copy-Item -Path "$DataDir\*" -Destination $GameDir -Recurse -Force
if ((Test-Path "$DataDir\dlss5_settings.rpy") -and (Test-Path "$GameDir\game")) {
    Copy-Item -Path "$DataDir\dlss5_settings.rpy" -Destination "$GameDir\game\" -Force
}

$LauncherBat = "$GameDir\Jogar_com_DLSS5.bat"
"@echo off`r`nset RENPY_RENDERER=angle_d3d11`r`nfor %%f in (*.exe) do (`r`n  echo %%f | findstr /I \"dxwebsetup vcredist unins\" >nul || (start \"\" \"%%f\" & exit /b)`r`n)" | Set-Content -Encoding ASCII $LauncherBat

if ($Gui) {
    Add-Type -AssemblyName System.Windows.Forms
    [System.Windows.Forms.MessageBox]::Show("DLSS 5 + ReShade instalado em:`n$GameDir`n`nUse o arquivo Jogar_com_DLSS5.bat criado na pasta do jogo para iniciar com DirectX 11 ativo!", "RenPy DLSS 5") | Out-Null
} else {
    Write-Host "==> Instalado com sucesso em: $GameDir" -ForegroundColor Green
    Write-Host "==> Inicie o jogo pelo arquivo: $LauncherBat" -ForegroundColor Yellow
}
"@

$InjectorScript | Set-Content -Encoding UTF8 "$BinDir\renpy-dlss5.ps1"
"@echo off`r`npowershell -NoProfile -ExecutionPolicy Bypass -File `"%~dp0renpy-dlss5.ps1`" %*" | Set-Content -Encoding ASCII "$BinDir\renpy-dlss5.cmd"

$UserPath = [Environment]::GetEnvironmentVariable("Path", "User")
if ($UserPath -notlike "*$BinDir*") {
    [Environment]::SetEnvironmentVariable("Path", "$UserPath;$BinDir", "User")
}

$WshShell = New-Object -ComObject WScript.Shell
$StartMenu = "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Instalar DLSS 5 (RenPy).lnk"
$Shortcut = $WshShell.CreateShortcut($StartMenu)
$Shortcut.TargetPath = "powershell.exe"
$Shortcut.Arguments = "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$BinDir\renpy-dlss5.ps1`" -Gui"
$Shortcut.IconLocation = "shell32.dll,14"
$Shortcut.Save()

Write-Host "==================================================================" -ForegroundColor Green
Write-Host " Instalacao concluida no Windows!" -ForegroundColor Green
Write-Host " - Menu Iniciar: Instalar DLSS 5 (RenPy)"
Write-Host " - Terminal (PowerShell/CMD): renpy-dlss5 `"C:\Caminho\Do\Jogo`""
Write-Host "==================================================================" -ForegroundColor Green
