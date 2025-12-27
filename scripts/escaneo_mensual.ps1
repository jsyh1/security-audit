# ============================
# Escaneo básico de integridad
# ============================

$ErrorActionPreference = "SilentlyContinue"

$rutas = Get-Content "..\config\rutas.txt"

$fecha = Get-Date -Format "yyyy-MM-dd_HH-mm"
$salida = "$env:USERPROFILE\Documents\security-audit\reports\reporte_$fecha.txt"

"REPORTE DE ESCANEO - $fecha" | Out-File $salida
"---------------------------------" | Out-File $salida -Append

foreach ($ruta in $rutas) {

    Write-Host "Escaneando: $ruta"

    if (-Not (Test-Path $ruta)) {
        "Ruta no encontrada: $ruta" | Out-File $salida -Append
        continue
    }

    Get-ChildItem -Path $ruta -Recurse -File |
    Where-Object { $_.Extension -match '\.(exe|dll|ps1|bat|cmd)$' } |
    ForEach-Object {

        $hash = Get-FileHash $_.FullName -Algorithm SHA256

        "$($hash.Hash)  $($_.FullName)" | Out-File $salida -Append
    }
}

Write-Host "Escaneo terminado"
Write-Host "Reporte creado en:"
Write-Host $salida
