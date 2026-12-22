# Genera el instalador LIGERO en ZIP (sin .NET incluido): Salida\Instalar_AsignacionApp_<versión>_SinNet.zip
# Ejecutar desde PowerShell:  powershell -ExecutionPolicy Bypass -File Generar_ZIP.ps1
# Para una versión nueva, cambiar $MiVersion aquí y en Instalar.ps1.
$ErrorActionPreference = 'Stop'

$MiVersion = '1.0.0'
$Proyecto  = Join-Path $PSScriptRoot '..\..\AsignacionApp' | Resolve-Path
$Publicado = Join-Path $Proyecto 'bin\PublicadoSinNet'
$Salida    = Join-Path $PSScriptRoot '..\Salida' | Resolve-Path
$Armado    = Join-Path $env:TEMP 'AsignacionApp_ZIP'
$Carpeta   = Join-Path $Armado 'Instalar_AsignacionApp'
$Zip       = Join-Path $Salida "Instalar_AsignacionApp_${MiVersion}_SinNet.zip"

if (Test-Path $Publicado) { Remove-Item $Publicado -Recurse -Force }
dotnet publish $Proyecto -c Release -r win-x64 --self-contained false -o $Publicado
if ($LASTEXITCODE -ne 0) { throw 'Falló dotnet publish' }

if (Test-Path $Armado) { Remove-Item $Armado -Recurse -Force }
New-Item -ItemType Directory -Path (Join-Path $Carpeta 'archivos\app') -Force | Out-Null
Copy-Item (Join-Path $Publicado '*') (Join-Path $Carpeta 'archivos\app') -Recurse -Exclude '*.pdb'
Copy-Item (Join-Path $PSScriptRoot 'Instalar.cmd') $Carpeta
Copy-Item (Join-Path $PSScriptRoot 'Instalar.ps1'), (Join-Path $PSScriptRoot 'Desinstalar.cmd') (Join-Path $Carpeta 'archivos')

if (Test-Path $Zip) { Remove-Item $Zip -Force }
Compress-Archive -Path $Carpeta -DestinationPath $Zip -CompressionLevel Optimal
Remove-Item $Armado -Recurse -Force

Write-Host "Listo: $Zip ($([math]::Round((Get-Item $Zip).Length / 1MB, 2)) MB)" -ForegroundColor Green
