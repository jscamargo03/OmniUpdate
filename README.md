# OmniUpdate

**Actualiza todo tu sistema desde una sola interfaz interactiva.**

OmniUpdate es un menú interactivo en terminal (TUI) para Windows que unifica dos herramientas de actualización en un solo lugar:

- **Winget** — actualiza todas tus aplicaciones instaladas (Spotify, Discord, 7-Zip, etc.)
- **PSWindowsUpdate** — busca e instala actualizaciones de Windows

Olvídate de abrir Configuración, recordar comandos de winget o revisar Windows Update manualmente. Con OmniUpdate navegas con las flechas, presionas Enter y listo.

---

## ¿Qué hace exactamente?

| Opción | ¿Qué hace? |
|---|---|
| **Actualizar aplicaciones (Winget)** | Ejecuta `winget upgrade --all` para actualizar todas las apps instaladas vía Windows Package Manager |
| **Actualizar Windows** | Usa el módulo `PSWindowsUpdate` para buscar e instalar actualizaciones de Windows automáticamente |
| **Actualización completa** | Hace las dos cosas en orden: primero las apps y luego Windows Update |
| **Configuración** | Activa o desactiva la confirmación antes de instalar (útil si quieres que lo haga sin preguntar) |

---

## Instalación (recomendado)

Ejecuta **una sola vez** el archivo `Init-OmniUpdate.cmd`:

```
.\Init-OmniUpdate.cmd
```

Esto hace todo automáticamente:
1. Copia los archivos a `%LOCALAPPDATA%\OmniUpdate`
2. Agrega esa carpeta al `PATH` del usuario
3. Detecta si tienes PowerShell 7 (`pwsh.exe`) y lo usa; si no, usa Windows PowerShell

**Importante:** cierra y vuelve a abrir la terminal después de instalar para que el PATH se actualice.

Luego solo escribe `OmniUpdate` desde cualquier carpeta:

```powershell
OmniUpdate
```

---

## Uso directo (sin instalar)

Si prefieres no instalarlo, ejecuta desde la carpeta del proyecto:

```powershell
.\Ejecutar-OmniUpdate.cmd
```

El script **solicita permisos de administrador automáticamente** (necesario para actualizar el sistema).

---

## Cómo se usa el menú

Una vez abierto, verás una pantalla como esta:

```
  ================================================================
    OMNIUPDATE  |  CENTRO DE ACTUALIZACIONES
  ================================================================
    CONFIRMACIONES ACTIVADAS    PowerShell 7.4.6    2026-07-27 14:30

    ESTADO DEL SISTEMA
    ----------------------------------------------------------
    Winget              [LISTO]
    PSWindowsUpdate     [INSTALADO]
    Administrador       [SI]

    ACCIONES
    ----------------------------------------------------------
  >  Actualizar aplicaciones (Winget)
     Actualizar Windows (PSWindowsUpdate)
     Actualizacion completa (apps + Windows)
     Configuracion
     Salir
```

- **Flechas ↑/↓**: navegar entre opciones
- **Enter**: seleccionar la opción destacada
- **Esc**: volver al menú anterior / salir
- **Q**: salir directamente
- Al seleccionar una opción de actualización, pedirá confirmación (a menos que la desactives en Configuración)

---

## Atajo de escritorio

Puedes crear un acceso directo a `Ejecutar-OmniUpdate.cmd`. Para que pida permisos de administrador al abrirlo:

1. Abre las propiedades del acceso directo
2. Haz clic en **Opciones avanzadas**
3. Marca **Ejecutar como administrador**

---

## Configuración

OmniUpdate guarda un solo ajuste en `OmniUpdate.settings.json`:

| Ajuste | Valores | Qué hace |
|---|---|---|
| `ConfirmBeforeInstall` | `true` / `false` | Pide confirmación antes de instalar actualizaciones |

Lo puedes cambiar desde el menú de **Configuración** dentro de OmniUpdate o editando el archivo directamente.

---

## Desinstalación

Ejecuta `Uninstall-OmniUpdate.cmd` desde la carpeta del proyecto:

```
.\Uninstall-OmniUpdate.cmd
```

Esto elimina los archivos de `%LOCALAPPDATA%\OmniUpdate` y limpia el `PATH` del usuario.

---

## Requisitos

- **Windows 10/11** con Windows Package Manager (winget) instalado
- PowerShell 5.1+ (viene incluido en Windows). PowerShell 7 es opcional pero recomendado
- El módulo `PSWindowsUpdate` se instala automáticamente la primera vez que ejecutas una actualización de Windows

---

## Archivos del proyecto

| Archivo | Propósito |
|---|---|
| `OmniUpdate.ps1` | El script principal con la interfaz y toda la lógica |
| `OmniUpdate.cmd` | Lanzador que usa `pwsh.exe` o `powershell.exe` (para PATH) |
| `Ejecutar-OmniUpdate.cmd` | Lanzador para ejecución directa desde la carpeta |
| `Init-OmniUpdate.cmd` | Instalador: copia archivos y registra en PATH |
| `Uninstall-OmniUpdate.cmd` | Desinstalador: limpia archivos y PATH |
| `OmniUpdate.settings.json` | Archivo de configuración |
