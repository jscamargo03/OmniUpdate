@echo off
setlocal EnableExtensions

set "INSTALL=%LOCALAPPDATA%\OmniUpdate"
set "OMNIUPDATE_INSTALL=%INSTALL%"
where pwsh.exe >nul 2>&1
if %ERRORLEVEL%==0 (set "PSHOST=pwsh.exe") else (set "PSHOST=powershell.exe")

%PSHOST% -NoProfile -ExecutionPolicy Bypass -Command "$install=$env:OMNIUPDATE_INSTALL; $path=[Environment]::GetEnvironmentVariable('Path','User'); $parts=@($path -split ';' | Where-Object { $_ -and $_.TrimEnd('\') -ne $install.TrimEnd('\') }); [Environment]::SetEnvironmentVariable('Path', ($parts -join ';'),'User')"
if exist "%INSTALL%" rmdir /S /Q "%INSTALL%"

echo OmniUpdate se desinstalo para el usuario actual.
echo Cierra y vuelve a abrir PowerShell para actualizar el PATH.
pause
endlocal
