Remove-Item -Recurse -Force "$env:LOCALAPPDATA\renpy-dlss5-pack" -ErrorAction SilentlyContinue
Remove-Item -Recurse -Force "$env:LOCALAPPDATA\renpy-dlss5-bin" -ErrorAction SilentlyContinue
Remove-Item -Force "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Install DLSS 5 (Ren'Py).lnk" -ErrorAction SilentlyContinue
Write-Host "Ren'Py DLSS 5 removed from Windows." -ForegroundColor Green
