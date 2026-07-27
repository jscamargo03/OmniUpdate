# OmniUpdate

Herramienta interactiva para actualizar aplicaciones con `winget` y Windows Update mediante `PSWindowsUpdate`.

## Instalacion recomendada

Ejecuta una sola vez `Init-OmniUpdate.cmd`. No es necesario cambiar la politica de ejecucion ni escribir comandos de PowerShell.

El inicializador instala los archivos en `%LOCALAPPDATA%\OmniUpdate`, registra esa carpeta en el `PATH` del usuario y usa PowerShell 7 si esta disponible.

Cierra y vuelve a abrir PowerShell. Desde entonces podras ejecutar OmniUpdate desde cualquier carpeta:

```powershell
OmniUpdate
```

## Ejecucion directa desde el proyecto

```powershell
.\Ejecutar-OmniUpdate.cmd
```

El script solicita elevacion de administrador automaticamente y conserva PowerShell 7 al elevarse. Navega con `Up` y `Down`, confirma con `Enter` y vuelve con `Esc`.

## Ejecutar desde un acceso directo

Crea un acceso directo a `Ejecutar-OmniUpdate.cmd`. El lanzador usa `pwsh.exe` si está instalado y usa `powershell.exe` únicamente como fallback. El script solicitara permisos de administrador al iniciar. Para que el acceso directo los solicite antes, abre sus propiedades, selecciona **Avanzado** y activa **Ejecutar como administrador**.

Para eliminar la instalacion global, ejecuta `Uninstall-OmniUpdate.cmd` desde esta carpeta.

La opcion de confirmacion se puede cambiar en **Configuracion** y queda guardada en `OmniUpdate.settings.json`.

## Mejoras futuras

- TODO: evaluar una migracion opcional a `Terminal.Gui`.
- TODO: mantener la ejecucion exclusivamente dentro de PowerShell y la terminal.
- TODO: añadir un panel de logs desplazable y progreso detallado sin depender de una GUI externa.
