[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$script:ConfigPath = Join-Path $PSScriptRoot 'OmniUpdate.settings.json'
$script:Config = [ordered]@{ ConfirmBeforeInstall = $true }
$script:LastResults = @()

function Test-IsAdministrator {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Start-Elevated {
    if (Test-IsAdministrator) { return }
    $arguments = '-NoProfile -ExecutionPolicy Bypass -File "{0}"' -f $PSCommandPath
    $shell = if (Get-Command pwsh.exe -ErrorAction SilentlyContinue) { 'pwsh.exe' } else { 'powershell.exe' }
    try {
        Start-Process $shell -Verb RunAs -ArgumentList $arguments | Out-Null
    } catch {
        Write-Host 'No se pudo obtener privilegios de administrador.' -ForegroundColor Red
        Read-Host 'Presiona Enter para salir' | Out-Null
    }
    exit
}

function Import-Settings {
    if (-not (Test-Path -LiteralPath $script:ConfigPath)) { return }
    try {
        $saved = Get-Content -LiteralPath $script:ConfigPath -Raw | ConvertFrom-Json
        if ($null -ne $saved.ConfirmBeforeInstall) {
            $script:Config.ConfirmBeforeInstall = [bool]$saved.ConfirmBeforeInstall
        }
    } catch { }
}

function Save-Settings {
    $script:Config | ConvertTo-Json | Set-Content -LiteralPath $script:ConfigPath -Encoding UTF8
}

function Write-Header {
    Clear-Host
    $width = [Math]::Max(64, [Console]::WindowWidth)
    $line = '=' * ([Math]::Min($width - 1, 78))
    $mode = if ($script:Config.ConfirmBeforeInstall) { 'CONFIRMACIONES ACTIVADAS' } else { 'MODO DIRECTO' }
    Write-Host $line -ForegroundColor DarkCyan
    Write-Host '  OMNIUPDATE  |  CENTRO DE ACTUALIZACIONES' -ForegroundColor Cyan
    Write-Host $line -ForegroundColor DarkCyan
    Write-Host ("  {0}    {1}    {2}" -f $mode, $script:PowerShellLabel, (Get-Date -Format 'yyyy-MM-dd HH:mm')) -ForegroundColor DarkGray
    Write-Host ''
}

function Write-StatusPanel {
    $winget = if (Get-Command winget -ErrorAction SilentlyContinue) { 'LISTO' } else { 'NO DISPONIBLE' }
    $module = if (Get-Module -ListAvailable -Name PSWindowsUpdate) { 'INSTALADO' } else { 'SE INSTALARA' }
    $admin = if (Test-IsAdministrator) { 'SI' } else { 'NO' }
    Write-Host '  ESTADO DEL SISTEMA' -ForegroundColor Yellow
    Write-Host '  ----------------------------------------------------------' -ForegroundColor DarkGray
    Write-Host ("  Winget              [{0}]" -f $winget) -ForegroundColor $(if ($winget -eq 'LISTO') { 'Green' } else { 'Yellow' })
    Write-Host ("  PSWindowsUpdate     [{0}]" -f $module) -ForegroundColor $(if ($module -eq 'INSTALADO') { 'Green' } else { 'Yellow' })
    Write-Host ("  Administrador       [{0}]" -f $admin) -ForegroundColor $(if ($admin -eq 'SI') { 'Green' } else { 'Red' })
    Write-Host ''
}

function Read-MenuChoice {
    param([array]$Items, [array]$Descriptions, [int]$Selected = 0)
    while ($true) {
        Write-Header
        Write-StatusPanel
        Write-Host '  ACCIONES' -ForegroundColor Yellow
        Write-Host '  ----------------------------------------------------------' -ForegroundColor DarkGray
        for ($i = 0; $i -lt $Items.Count; $i++) {
            if ($i -eq $Selected) {
                Write-Host ("  >  {0}" -f $Items[$i]) -ForegroundColor Black -BackgroundColor Cyan
            } else {
                Write-Host ("     {0}" -f $Items[$i]) -ForegroundColor Gray
            }
        }
        Write-Host '' -ForegroundColor Gray
        if ($Descriptions -and $Selected -lt $Descriptions.Count) {
            Write-Host '  DESCRIPCION' -ForegroundColor Yellow
            Write-Host ("  {0}" -f $Descriptions[$Selected]) -ForegroundColor White
            Write-Host ''
        }
        Write-Host '  Flechas: navegar   Enter: seleccionar   Esc: volver   Q: salir' -ForegroundColor DarkGray
        $key = [Console]::ReadKey($true).Key
        switch ($key) {
            'UpArrow' { $Selected = ($Selected - 1 + $Items.Count) % $Items.Count }
            'DownArrow' { $Selected = ($Selected + 1) % $Items.Count }
            'Enter' { return $Selected }
            'Escape' { return -1 }
            'Q' { return -1 }
        }
    }
}

function Confirm-Operation {
    if (-not $script:Config.ConfirmBeforeInstall) { return $true }
    Write-Host ''
    Write-Host 'Esta operacion instalara actualizaciones y puede tardar.' -ForegroundColor Yellow
    $answer = Read-Host 'Continuar? [S/N]'
    return $answer -match '^(s|si|y|yes)$'
}

function Add-Result {
    param([string]$Name, [bool]$Success, [string]$Message)
    $script:LastResults += [pscustomobject]@{ Name = $Name; Success = $Success; Message = $Message }
}

function Invoke-WingetUpdate {
    if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
        Add-Result 'Winget' $false 'winget no esta disponible en PATH.'
        return
    }
    Write-Host 'Actualizando aplicaciones con Winget...' -ForegroundColor DarkCyan
    & winget upgrade --all --include-unknown --accept-package-agreements --accept-source-agreements
    $success = ($LASTEXITCODE -eq 0)
    Add-Result 'Winget' $success $(if ($success) { 'Proceso finalizado correctamente.' } else { "Codigo de salida: $LASTEXITCODE" })
}

function Ensure-PSWindowsUpdate {
    if (-not (Get-Module -ListAvailable -Name PSWindowsUpdate)) {
        Write-Host 'Instalando PSWindowsUpdate...' -ForegroundColor Yellow
        if (-not (Get-PackageProvider -ListAvailable -Name NuGet -ErrorAction SilentlyContinue)) {
            Install-PackageProvider -Name NuGet -MinimumVersion 2.8.5.201 -Force | Out-Null
        }
        Install-Module -Name PSWindowsUpdate -Scope AllUsers -Force -AllowClobber
    }
    Import-Module PSWindowsUpdate -Force
}

function Invoke-WindowsUpdate {
    Write-Host 'Verificando actualizaciones de Windows...' -ForegroundColor DarkCyan
    try {
        Ensure-PSWindowsUpdate
        Get-WindowsUpdate -AcceptAll -Install -IgnoreReboot
        Add-Result 'Windows Update' $true 'Proceso finalizado. Puede ser necesario reiniciar.'
    } catch {
        Add-Result 'Windows Update' $false $_.Exception.Message
    }
}

function Show-Results {
    Clear-Host
    Write-Header
    Write-Host '  RESULTADO DE LA OPERACION' -ForegroundColor Yellow
    Write-Host '  ----------------------------------------------------------' -ForegroundColor DarkGray
    Write-Host ''
    foreach ($result in $script:LastResults) {
        $symbol = if ($result.Success) { '[ OK ]' } else { '[ERR ]' }
        $color = if ($result.Success) { 'Green' } else { 'Red' }
        Write-Host ("  {0}  {1}" -f $symbol, $result.Name) -ForegroundColor $color
        Write-Host ("         {0}" -f $result.Message) -ForegroundColor Gray
    }
    Write-Host ''
    Write-Host '  Si Windows Update instalo componentes, puede ser necesario reiniciar.' -ForegroundColor DarkYellow
    Write-Host ''
    Read-Host 'Presiona Enter para continuar' | Out-Null
}

function Invoke-UpdateSelection {
    param([int]$Selection)
    if (-not (Confirm-Operation)) { return }
    $script:LastResults = @()
    switch ($Selection) {
        0 { Invoke-WingetUpdate }
        1 { Invoke-WindowsUpdate }
        2 { Invoke-WingetUpdate; Write-Host ''; Invoke-WindowsUpdate }
    }
    Show-Results
}

function Show-Settings {
    while ($true) {
        $options = @(
            ('Confirmar antes de instalar: ' + $(if ($script:Config.ConfirmBeforeInstall) { 'SI' } else { 'NO' })),
            'Volver'
        )
        $descriptions = @(
            'Solicita confirmacion antes de iniciar una actualizacion.',
            'Regresa al menu principal.'
        )
        $choice = Read-MenuChoice $options $descriptions
        if ($choice -eq -1 -or $choice -eq 1) { return }
        $script:Config.ConfirmBeforeInstall = -not $script:Config.ConfirmBeforeInstall
        Save-Settings
    }
}

Start-Elevated
Import-Settings
$Host.UI.RawUI.WindowTitle = 'OmniUpdate TUI'

if ($PSVersionTable.PSEdition -eq 'Core') {
    $script:PowerShellLabel = "PowerShell $($PSVersionTable.PSVersion)"
} else {
    $script:PowerShellLabel = "Windows PowerShell $($PSVersionTable.PSVersion)"
}

while ($true) {
    $choice = Read-MenuChoice @(
        'Actualizar aplicaciones (Winget)',
        'Actualizar Windows (PSWindowsUpdate)',
        'Actualizacion completa (apps + Windows)',
        'Configuracion',
        'Salir'
    ) @(
        'Actualiza las aplicaciones instaladas mediante Windows Package Manager.',
        'Busca e instala actualizaciones de Windows usando PSWindowsUpdate.',
        'Ejecuta primero Winget y despues Windows Update.',
        'Cambia el modo de confirmacion antes de instalar actualizaciones.',
        'Cierra OmniUpdate.'
    )
    if ($choice -eq -1 -or $choice -eq 4) { break }
    if ($choice -eq 3) { Show-Settings } else { Write-Header; Invoke-UpdateSelection $choice }
}

Clear-Host
Write-Host 'OmniUpdate finalizado.' -ForegroundColor Cyan
