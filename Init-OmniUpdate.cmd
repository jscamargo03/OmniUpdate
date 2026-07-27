@echo off
setlocal EnableExtensions

set "SOURCE=%~dp0"
set "INSTALL=%LOCALAPPDATA%\OmniUpdate"

if not exist "%SOURCE%OmniUpdate.ps1" (
    echo No se encontro OmniUpdate.ps1 junto al inicializador.
    exit /b 1
)

echo Instalando OmniUpdate en:
echo   %INSTALL%
if not exist "%INSTALL%" mkdir "%INSTALL%"
copy /Y "%SOURCE%OmniUpdate.ps1" "%INSTALL%\OmniUpdate.ps1" >nul
copy /Y "%SOURCE%OmniUpdate.cmd" "%INSTALL%\OmniUpdate.cmd" >nul
if errorlevel 1 (
    echo No se pudieron copiar los archivos de OmniUpdate.
    exit /b 1
)

set "OMNIUPDATE_INSTALL=%INSTALL%"
where pwsh.exe >nul 2>&1
if %ERRORLEVEL%==0 (set "PSHOST=pwsh.exe") else (set "PSHOST=powershell.exe")

%PSHOST% -NoProfile -ExecutionPolicy Bypass -Command "$install=$env:OMNIUPDATE_INSTALL; $path=[Environment]::GetEnvironmentVariable('Path','User'); $parts=@($path -split ';' | Where-Object { $_ -and $_.TrimEnd('\') -ne $install.TrimEnd('\') }); [Environment]::SetEnvironmentVariable('Path', (($parts + $install) -join ';'),'User')"
if errorlevel 1 (
    echo No se pudo registrar OmniUpdate en el PATH del usuario.
    exit /b 1
)

echo.
echo OmniUpdate se instalo correctamente.
echo Cierra y vuelve a abrir PowerShell para actualizar el PATH.
echo Despues podras ejecutar: OmniUpdate
echo.
pause
endlocal
