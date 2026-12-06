Remove-Item -Recurse -Force "$env:LOCALAPPDATA\renpy-dlss5-pack" -ErrorAction SilentlyContinue
Remove-Item -Recurse -Force "$env:LOCALAPPDATA\renpy-dlss5-bin" -ErrorAction SilentlyContinue
Remove-Item -Force "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Instalar DLSS 5 (RenPy).lnk" -ErrorAction SilentlyContinue
Write-Host "RenPy DLSS 5 removido do Windows." -ForegroundColor Green
