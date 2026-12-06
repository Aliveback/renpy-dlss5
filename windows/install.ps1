$ErrorActionPreference = "Stop"
$DataDir = "$env:LOCALAPPDATA\renpy-dlss5-pack"
$BinDir = "$env:LOCALAPPDATA\renpy-dlss5-bin"
$ReleaseUrl = "https://github.com/Aliveback/renpy-dlss5-linux/releases/latest/download/payload.tar.gz"
$TempTar = "$env:TEMP\renpy-dlss5-payload.tar.gz"

New-Item -ItemType Directory -Force -Path $DataDir, $BinDir | Out-Null
Write-Host "==> Downloading binary bundle from GitHub Release..." -ForegroundColor Cyan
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
    $Dialog.Description = "Select the Ren'Py game root folder"
    if ($Dialog.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { exit 0 }
    $GameDir = $Dialog.SelectedPath
}

if (-not (Test-Path $GameDir)) { Write-Error "Invalid directory: $GameDir"; exit 1 }
Copy-Item -Path "$DataDir\*" -Destination $GameDir -Recurse -Force
if ((Test-Path "$DataDir\dlss5_settings.rpy") -and (Test-Path "$GameDir\game")) {
    Copy-Item -Path "$DataDir\dlss5_settings.rpy" -Destination "$GameDir\game\" -Force
}

$LauncherBat = "$GameDir\Play_with_DLSS5.bat"
"@echo off`r`nset RENPY_RENDERER=angle_d3d11`r`nfor %%f in (*.exe) do (`r`n  echo %%f | findstr /I \"dxwebsetup vcredist unins\" >nul || (start \"\" \"%%f\" & exit /b)`r`n)" | Set-Content -Encoding ASCII $LauncherBat

if ($Gui) {
    Add-Type -AssemblyName System.Windows.Forms
    [System.Windows.Forms.MessageBox]::Show("DLSS 5 + ReShade installed in:`n$GameDir`n`nLaunch the game using Play_with_DLSS5.bat inside the game folder to force DirectX 11!", "Ren'Py DLSS 5") | Out-Null
} else {
    Write-Host "==> Successfully installed in: $GameDir" -ForegroundColor Green
    Write-Host "==> Launch the game using: $LauncherBat" -ForegroundColor Yellow
}
"@

$InjectorScript | Set-Content -Encoding UTF8 "$BinDir\renpy-dlss5.ps1"
"@echo off`r`npowershell -NoProfile -ExecutionPolicy Bypass -File `"%~dp0renpy-dlss5.ps1`" %*" | Set-Content -Encoding ASCII "$BinDir\renpy-dlss5.cmd"

$UserPath = [Environment]::GetEnvironmentVariable("Path", "User")
if ($UserPath -notlike "*$BinDir*") {
    [Environment]::SetEnvironmentVariable("Path", "$UserPath;$BinDir", "User")
}

$WshShell = New-Object -ComObject WScript.Shell
$StartMenu = "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Install DLSS 5 (Ren'Py).lnk"
$Shortcut = $WshShell.CreateShortcut($StartMenu)
$Shortcut.TargetPath = "powershell.exe"
$Shortcut.Arguments = "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$BinDir\renpy-dlss5.ps1`" -Gui"
$Shortcut.IconLocation = "shell32.dll,14"
$Shortcut.Save()

Write-Host "==================================================================" -ForegroundColor Green
Write-Host " Windows installation complete!" -ForegroundColor Green
Write-Host " - Start Menu: Install DLSS 5 (Ren'Py)"
Write-Host " - Terminal (PowerShell/CMD): renpy-dlss5 `"C:\Path\To\Game`""
Write-Host "==================================================================" -ForegroundColor Green
