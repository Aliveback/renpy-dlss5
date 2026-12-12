$ErrorActionPreference = "Stop"
$DataDir = "$env:LOCALAPPDATA\renpy-dlss5-pack"
$BinDir = "$env:LOCALAPPDATA\renpy-dlss5-bin"
$ReleaseUrl = "https://github.com/Aliveback/renpy-dlss5/releases/latest/download/payload.tar.gz"
$TempTar = "$env:TEMP\renpy-dlss5-payload.tar.gz"

$Esc = [char]27

function Get-GpuStatus {
    $gpuName = "Unknown GPU"
    if (Get-Command nvidia-smi.exe -ErrorAction SilentlyContinue) {
        $raw = (& nvidia-smi.exe --query-gpu=name --format=csv,noheader 2>$null | Select-Object -First 1)
        if ($raw) { $gpuName = $raw.Trim() }
    } else {
        $wmi = Get-CimInstance Win32_VideoController -ErrorAction SilentlyContinue | Where-Object { $_.Name -match "NVIDIA" } | Select-Object -First 1
        if ($wmi) { $gpuName = $wmi.Name.Trim() }
    }
    if ($gpuName -match "RTX\s*(40|50)\d{2}") {
        $badge = "$Esc[1;38;2;46;230;133m[Supported: RTX 40XX/50XX]$Esc[0m"
    } elseif ($gpuName -match "RTX|GTX") {
        $badge = "$Esc[1;38;2;255;200;80m[Legacy / Non-RTX 40/50]$Esc[0m"
    } else {
        $badge = "$Esc[38;2;255;100;100m[Unsupported / Check Driver]$Esc[0m"
    }
    return @{ Name = $gpuName; Badge = $badge }
}

New-Item -ItemType Directory -Force -Path $DataDir, $BinDir | Out-Null
$gpu = Get-GpuStatus
Clear-Host
Write-Host "$Esc[48;2;108;76;230m$Esc[1;38;2;255;255;255m DLSS 5 Neural Rendering for RenPy $Esc[0m"
Write-Host ""
Write-Host "Detected GPU: $Esc[1;37m$($gpu.Name)$Esc[0m $($gpu.Badge)"
Write-Host ""
Write-Host "$Esc[38;2;214;112;214m:::$Esc[0m Downloading payload bundle from GitHub Release..."
curl.exe -fL --progress-bar $ReleaseUrl -o $TempTar
tar.exe -xzf $TempTar -C $DataDir
Remove-Item -Force $TempTar -ErrorAction SilentlyContinue

$IniPath = "$DataDir\ReShade.ini"
if (Test-Path $IniPath) {
    (Get-Content $IniPath) -replace "^NRStyle=.*", "NRStyle=0" | Set-Content $IniPath
}

$InjectorScript = @"
param([string]$GameDir, [switch]$Gui, [switch]$Remove)
$ErrorActionPreference = "Stop"
$DataDir = "$env:LOCALAPPDATA\renpy-dlss5-pack"
$Esc = [char]27

function Get-GpuStatus {
    $gpuName = "Unknown GPU"
    if (Get-Command nvidia-smi.exe -ErrorAction SilentlyContinue) {
        $raw = (& nvidia-smi.exe --query-gpu=name --format=csv,noheader 2>$null | Select-Object -First 1)
        if ($raw) { $gpuName = $raw.Trim() }
    } else {
        $wmi = Get-CimInstance Win32_VideoController -ErrorAction SilentlyContinue | Where-Object { $_.Name -match "NVIDIA" } | Select-Object -First 1
        if ($wmi) { $gpuName = $wmi.Name.Trim() }
    }
    if ($gpuName -match "RTX\s*(40|50)\d{2}") {
        $badge = "$Esc[1;38;2;46;230;133m[Supported: RTX 40XX/50XX]$Esc[0m"
    } elseif ($gpuName -match "RTX|GTX") {
        $badge = "$Esc[1;38;2;255;200;80m[Legacy / Non-RTX 40/50]$Esc[0m"
    } else {
        $badge = "$Esc[38;2;255;100;100m[Unsupported / Check Driver]$Esc[0m"
    }
    return @{ Name = $gpuName; Badge = $badge }
}

function Format-Bytes([long]$bytes) {
    if ($bytes -ge 1MB) { return "{0:N1} MB" -f ($bytes / 1MB) }
    if ($bytes -ge 1KB) { return "{0:N1} KB" -f ($bytes / 1KB) }
    return "$bytes B"
}

function Draw-GradientBar([int]$Current, [int]$Total, [string]$HeaderAction, [string]$GameExe, [string]$Label, [string]$BytesInfo) {
    $width = 36
    $pct = [int](($Current * 100) / $Total)
    $filled = [int](($Current * $width) / $Total)
    $empty = $width - $filled

    [Console]::Write("$Esc[4;0H$Esc[2K$HeaderAction $Esc[1;37m$GameExe$Esc[0m...")
    [Console]::Write("$Esc[6;0H$Esc[2K$Esc[38;2;214;112;214m:::$Esc[0m $Label")
    [Console]::Write("$Esc[7;0H$Esc[2K$Esc[38;2;160;160;175mStep $Current/$Total$Esc[0m")

    $bar = "$Esc[8;0H$Esc[2K"
    for ($i = 0; $i -lt $filled; $i++) {
        $r = [int](110 + (125 * $i / $width))
        $g = [int](85 + (45 * $i / $width))
        $b = [int](245 - (25 * $i / $width))
        $bar += "$Esc[48;2;$r;$g;${b}m "
    }
    $bar += "$Esc[0m"
    for ($i = 0; $i -lt $empty; $i++) {
        $bar += "$Esc[38;2;65;65;80m$([char]0x2591)"
    }
    $bar += "$Esc[0m  $Esc[1;37m$("{0,3}" -f $pct)%$Esc[0m"
    [Console]::Write($bar)
    [Console]::Write("$Esc[9;0H$Esc[2K$Esc[38;2;120;135;255m$BytesInfo$Esc[0m")
}

if ($Gui -or -not $GameDir) {
    Add-Type -AssemblyName System.Windows.Forms
    $Dialog = New-Object System.Windows.Forms.FolderBrowserDialog
    $Dialog.Description = if ($Remove) { "Select the RenPy game folder to REMOVE DLSS 5" } else { "Select the RenPy game root folder" }
    if ($Dialog.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { exit 0 }
    $GameDir = $Dialog.SelectedPath
}

if (-not (Test-Path $GameDir)) { Write-Error "Invalid directory: $GameDir"; exit 1 }

$ExeObj = Get-ChildItem -Path $GameDir -Filter "*.exe" -File | Where-Object { $_.Name -notmatch "unins|dxweb|vcredist" } | Select-Object -First 1
$GameExe = if ($ExeObj) { $ExeObj.Name } else { Split-Path $GameDir -Leaf }

$gpu = Get-GpuStatus
Clear-Host
Write-Host "$Esc[48;2;108;76;230m$Esc[1;38;2;255;255;255m DLSS 5 Neural Rendering for RenPy $Esc[0m"
Write-Host ""
Write-Host "Detected GPU: $Esc[1;37m$($gpu.Name)$Esc[0m $($gpu.Badge)"

$Items = Get-ChildItem -Path $DataDir | Sort-Object Name
$Total = $Items.Count
$Step = 0
$History = New-Object System.Collections.Generic.List[string]

foreach ($Item in $Items) {
    $Step++
    if ($Remove) {
        $Label = "Removing $($Item.Name)..."
        Draw-GradientBar -Current $Step -Total $Total -HeaderAction "Removing components from" -GameExe $GameExe -Label $Label -BytesInfo "Cleanup ($Step/$Total)"
        Remove-Item -Path (Join-Path $GameDir $Item.Name) -Recurse -Force -ErrorAction SilentlyContinue
        if (($Item.Name -eq "dlss5_settings.rpy") -and (Test-Path "$GameDir\game")) {
            Remove-Item -Path "$GameDir\game\dlss5_settings.rpy", "$GameDir\game\dlss5_settings.rpyc" -Force -ErrorAction SilentlyContinue
        }
        $History.Add("Removed $($Item.Name)")
    } else {
        $SizeBytes = if ($Item.PSIsContainer) {
            (Get-ChildItem $Item.FullName -Recurse -File | Measure-Object -Property Length -Sum).Sum
        } else {
            $Item.Length
        }
        $SizeStr = Format-Bytes ([long]$SizeBytes)
        $Label = "Deploying $($Item.Name) ($SizeStr)..."
        Draw-GradientBar -Current $Step -Total $Total -HeaderAction "Installing components for" -GameExe $GameExe -Label $Label -BytesInfo "$SizeStr / $SizeStr (100%)"
        Copy-Item -Path $Item.FullName -Destination $GameDir -Recurse -Force
        if (($Item.Name -eq "dlss5_settings.rpy") -and (Test-Path "$GameDir\game")) {
            Copy-Item -Path $Item.FullName -Destination "$GameDir\game\" -Force
        }
        $History.Add($Label)
    }

    [Console]::Write("$Esc[10;0H$Esc[J")
    $StartIdx = [Math]::Max(0, $History.Count - 5)
    for ($h = $StartIdx; $h -lt $History.Count; $h++) {
        Write-Host " $Esc[38;2;140;140;160m$([char]0x2022) $($History[$h])$Esc[0m"
    }
    Start-Sleep -Milliseconds 60
}

$LauncherBat = "$GameDir\Play_with_DLSS5.bat"
if ($Remove) {
    Remove-Item -Path $LauncherBat, "$GameDir\ReShade.log", "$GameDir\ReShadePreset.ini" -Force -ErrorAction SilentlyContinue
    Write-Host ""
    Write-Host "$Esc[1;38;2;46;230;133mDLSS 5 + ReShade removed from $GameExe!$Esc[0m"
    if ($Gui) {
        Add-Type -AssemblyName System.Windows.Forms
        [System.Windows.Forms.MessageBox]::Show("DLSS 5 + ReShade files removed from:`n$GameDir", "RenPy DLSS 5") | Out-Null
    }
} else {
    $Renderer = if (Test-Path "$GameDir\lib\py3-*") { "angle2" } else { "angle" }
    "@echo off`r`nset RENPY_RENDERER=$Renderer`r`nfor %%f in (*.exe) do (`r`n  echo %%f | findstr /I \"dxwebsetup vcredist unins\" >nul || (start \"\" \"%%f\" & exit /b)`r`n)" | Set-Content -Encoding ASCII $LauncherBat
    Write-Host ""
    Write-Host "$Esc[1;38;2;46;230;133mInstallation complete for $GameExe!$Esc[0m"
    if ($Gui) {
        Add-Type -AssemblyName System.Windows.Forms
        [System.Windows.Forms.MessageBox]::Show("DLSS 5 + ReShade installed in:`n$GameDir`n`nLaunch the game using Play_with_DLSS5.bat inside the game folder to force DirectX 11!", "RenPy DLSS 5") | Out-Null
    } else {
        Write-Host "$Esc[38;2;255;200;80m==> Launch the game using: $LauncherBat$Esc[0m"
    }
}
"@

$InjectorScript | Set-Content -Encoding UTF8 "$BinDir\renpy-dlss5.ps1"
"@echo off`r`npowershell -NoProfile -ExecutionPolicy Bypass -File `"%~dp0renpy-dlss5.ps1`" %*" | Set-Content -Encoding ASCII "$BinDir\renpy-dlss5.cmd"

$UserPath = [Environment]::GetEnvironmentVariable("Path", "User")
if ($UserPath -notlike "*$BinDir*") {
    [Environment]::SetEnvironmentVariable("Path", "$UserPath;$BinDir", "User")
}

$WshShell = New-Object -ComObject WScript.Shell
$StartMenuInstall = "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Install DLSS 5 (RenPy).lnk"
$Shortcut1 = $WshShell.CreateShortcut($StartMenuInstall)
$Shortcut1.TargetPath = "powershell.exe"
$Shortcut1.Arguments = "-NoProfile -ExecutionPolicy Bypass -File `"$BinDir\renpy-dlss5.ps1`" -Gui"
$Shortcut1.IconLocation = "shell32.dll,14"
$Shortcut1.Save()

$StartMenuRemove = "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Remove DLSS 5 from Game (RenPy).lnk"
$Shortcut2 = $WshShell.CreateShortcut($StartMenuRemove)
$Shortcut2.TargetPath = "powershell.exe"
$Shortcut2.Arguments = "-NoProfile -ExecutionPolicy Bypass -File `"$BinDir\renpy-dlss5.ps1`" -Remove -Gui"
$Shortcut2.IconLocation = "shell32.dll,131"
$Shortcut2.Save()

Write-Host ""
Write-Host "$Esc[1;38;2;46;230;133mSetup complete!$Esc[0m Run: $Esc[1;37mrenpy-dlss5 `"C:\Path\To\Game`"$Esc[0m or $Esc[1;37mrenpy-dlss5 -Remove `"C:\Path\To\Game`"$Esc[0m"
