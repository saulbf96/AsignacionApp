# Instala Asignación Inbursa para el usuario actual (no requiere administrador).
# Copia la app a %LOCALAPPDATA%\Programs\AsignacionApp, crea accesos directos y la registra en "Aplicaciones instaladas".
$ErrorActionPreference = 'Stop'

$MiApp     = 'Asignación Inbursa'
$MiVersion = '1.0.0'
$Origen    = Join-Path $PSScriptRoot 'app'
$Destino   = Join-Path $env:LOCALAPPDATA 'Programs\AsignacionApp'
$Exe       = Join-Path $Destino 'AsignacionApp.exe'
$ClaveReg  = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\AsignacionApp'

function Fallo($Mensaje) {
    Write-Host ''
    Write-Host "  ERROR: $Mensaje" -ForegroundColor Red
    exit 1
}

function Crear-Acceso($Ruta) {
    try {
        $Shell  = New-Object -ComObject WScript.Shell
        $Acceso = $Shell.CreateShortcut($Ruta)
        $Acceso.TargetPath       = $Exe
        $Acceso.WorkingDirectory = $Destino
        $Acceso.IconLocation     = "$Exe,0"
        $Acceso.Save()
    }
    catch {
        Write-Host "  No se pudo crear el acceso directo $Ruta" -ForegroundColor Yellow
    }
}

Write-Host ''
Write-Host "  Instalando $MiApp $MiVersion..." -ForegroundColor Cyan
Write-Host ''

# Si se abrió Instalar.cmd sin extraer el ZIP, Windows no copia la carpeta "archivos"
if (-not (Test-Path (Join-Path $Origen 'AsignacionApp.dll'))) {
    Fallo 'No se encontraron los archivos de la aplicación. Extraiga primero todo el ZIP (clic derecho > Extraer todo...) y ejecute Instalar.cmd desde la carpeta extraída.'
}

# .NET Desktop Runtime 9 o superior (la app usa .NET 10 si no hay 9)
$Runtimes = Join-Path $env:ProgramFiles 'dotnet\shared\Microsoft.WindowsDesktop.App'
$TieneNet = (Test-Path $Runtimes) -and
            [bool](Get-ChildItem $Runtimes -Directory | Where-Object { $_.Name -match '^(\d+)\.' -and [int]$Matches[1] -ge 9 })
if (-not $TieneNet) {
    Write-Host '  El equipo necesita ".NET Desktop Runtime 9" (x64) y no está instalado.' -ForegroundColor Yellow
    Write-Host '  Instálelo desde la página que se abrirá y después vuelva a ejecutar Instalar.cmd.' -ForegroundColor Yellow
    Start-Process 'https://dotnet.microsoft.com/download/dotnet/9.0'
    exit 1
}

# Si la app está abierta, no se pueden reemplazar sus archivos
if (Get-Process -Name 'AsignacionApp' -ErrorAction SilentlyContinue) {
    Fallo "$MiApp está abierta. Ciérrela y vuelva a ejecutar Instalar.cmd."
}

try {
    # Al actualizar se borra la versión anterior para no dejar archivos viejos
    if (Test-Path $Destino) { Remove-Item $Destino -Recurse -Force }
    New-Item -ItemType Directory -Path $Destino -Force | Out-Null
    Copy-Item (Join-Path $Origen '*') $Destino -Recurse -Force
    Copy-Item (Join-Path $PSScriptRoot 'Desinstalar.cmd') $Destino -Force
    # Quita la marca "descargado de Internet" de los archivos copiados
    Get-ChildItem $Destino -Recurse -File | Unblock-File
}
catch {
    Fallo "No se pudieron copiar los archivos: $($_.Exception.Message)"
}

$Escritorio = [Environment]::GetFolderPath('Desktop')
$Programas  = [Environment]::GetFolderPath('Programs')
Crear-Acceso (Join-Path $Escritorio "$MiApp.lnk")
Crear-Acceso (Join-Path $Programas  "$MiApp.lnk")

# Registro en "Aplicaciones instaladas" de Windows para poder desinstalarla desde ahí
try {
    New-Item -Path $ClaveReg -Force | Out-Null
    $Valores = @{
        DisplayName     = $MiApp
        DisplayVersion  = $MiVersion
        Publisher       = $MiApp
        DisplayIcon     = $Exe
        InstallLocation = $Destino
        UninstallString = "`"$Destino\Desinstalar.cmd`""
    }
    foreach ($Valor in $Valores.GetEnumerator()) {
        New-ItemProperty -Path $ClaveReg -Name $Valor.Key -Value $Valor.Value -PropertyType String -Force | Out-Null
    }
    New-ItemProperty -Path $ClaveReg -Name NoModify -Value 1 -PropertyType DWord -Force | Out-Null
    New-ItemProperty -Path $ClaveReg -Name NoRepair -Value 1 -PropertyType DWord -Force | Out-Null
}
catch {
    Write-Host '  No se pudo registrar en "Aplicaciones instaladas" (la app sí quedó instalada).' -ForegroundColor Yellow
}

Write-Host "  $MiApp se instaló correctamente." -ForegroundColor Green
Write-Host "  Ubicación: $Destino"
Write-Host '  Se creó el acceso directo en el Escritorio y en el menú Inicio.'
Start-Process $Exe -WorkingDirectory $Destino
