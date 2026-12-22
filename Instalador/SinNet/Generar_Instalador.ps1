# Genera el instalador LIGERO en un solo .exe (sin .NET incluido): Salida\Instalar_AsignacionApp_<versión>_SinNet.exe
# El equipo donde se instale necesita ".NET Desktop Runtime 9" (x64); si no lo tiene, Windows avisa y da el enlace de descarga.
# Ejecutar desde PowerShell:  powershell -ExecutionPolicy Bypass -File Generar_Instalador.ps1
# Para una versión nueva, cambiar <Version> en ..\InstaladorApp\InstaladorApp.csproj.
$ErrorActionPreference = 'Stop'

$Proyecto   = Join-Path $PSScriptRoot '..\..\AsignacionApp' | Resolve-Path
$Instalador = Join-Path $PSScriptRoot '..\InstaladorApp' | Resolve-Path
$Publicado  = Join-Path $Proyecto 'bin\PublicadoSinNet'
$Paquete    = Join-Path $Instalador 'paquete'
$Temporal   = Join-Path $env:TEMP 'AsignacionApp_Instalador'
$Salida     = Join-Path $PSScriptRoot '..\Salida' | Resolve-Path

# 1. Publicar la app sin .NET
if (Test-Path $Publicado) { Remove-Item $Publicado -Recurse -Force }
dotnet publish $Proyecto -c Release -r win-x64 --self-contained false -o $Publicado
if ($LASTEXITCODE -ne 0) { throw 'Falló dotnet publish de la app' }

# 2. Comprimir la app + Desinstalar.cmd en paquete\app.zip (va incrustado en el instalador)
New-Item -ItemType Directory -Path $Paquete -Force | Out-Null
if (Test-Path $Temporal) { Remove-Item $Temporal -Recurse -Force }
New-Item -ItemType Directory -Path $Temporal | Out-Null
Copy-Item (Join-Path $Publicado '*') $Temporal -Recurse -Exclude '*.pdb'
Copy-Item (Join-Path $PSScriptRoot 'Desinstalar.cmd') $Temporal
Add-Type -AssemblyName System.IO.Compression.FileSystem
$Zip = Join-Path $Paquete 'app.zip'
if (Test-Path $Zip) { Remove-Item $Zip -Force }
[IO.Compression.ZipFile]::CreateFromDirectory($Temporal, $Zip, [IO.Compression.CompressionLevel]::Optimal, $false)
Remove-Item $Temporal -Recurse -Force

# 3. Publicar el instalador como un solo .exe (sin comprimir: Smart App Control bloquea los .exe que se autodescomprimen)
$SalidaInstalador = Join-Path $Instalador 'bin\Publicado'
if (Test-Path $SalidaInstalador) { Remove-Item $SalidaInstalador -Recurse -Force }
dotnet publish $Instalador -c Release -r win-x64 --self-contained false -p:PublishSingleFile=true -p:DebugType=none -o $SalidaInstalador
if ($LASTEXITCODE -ne 0) { throw 'Falló dotnet publish del instalador' }

[xml]$Csproj = Get-Content (Join-Path $Instalador 'InstaladorApp.csproj')
$MiVersion = $Csproj.Project.PropertyGroup.Version | Where-Object { $_ } | Select-Object -First 1
$Exe = Join-Path $Salida "Instalar_AsignacionApp_${MiVersion}_SinNet.exe"
Copy-Item (Join-Path $SalidaInstalador 'Instalar_AsignacionApp.exe') $Exe -Force

Write-Host "Listo: $Exe ($([math]::Round((Get-Item $Exe).Length / 1MB, 2)) MB)" -ForegroundColor Green
