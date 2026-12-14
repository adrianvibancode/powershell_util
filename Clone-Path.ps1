# ==============================================
# PROGRAMA: COPIAR ESTRUCTURA DE CARPETAS VACIAS
# ==============================================

Clear-Host

Write-Host "========================================"
Write-Host "   COPIADOR DE CARPETAS VACIAS"
Write-Host "========================================" -ForegroundColor Cyan

# Solicitar ruta de origen
$origen = Read-Host "Introduce la ruta de ORIGEN"

# Verificar origen
if (-not (Test-Path -LiteralPath $origen -PathType Container)) {
    Write-Host "ERROR: La ruta de origen no existe." -ForegroundColor Red
    exit
}

# Solicitar ruta de destino
$destino = Read-Host "Introduce la ruta de DESTINO"

# Verificar destino
if (-not (Test-Path -LiteralPath $destino -PathType Container)) {

    $respuesta = Read-Host "El destino no existe. Deseas crearlo? (S/N)"

    if ($respuesta -match '^[Ss]$') {
        New-Item -ItemType Directory -Path $destino -Force | Out-Null
    }
    else {
        Write-Host "Operacion cancelada." -ForegroundColor Yellow
        exit
    }
}

# Obtener rutas completas
$origen = (Resolve-Path -LiteralPath $origen).ProviderPath
$destino = (Resolve-Path -LiteralPath $destino).ProviderPath

# Evitar copiar dentro del propio origen
$origenNormalizado = $origen.TrimEnd('\')
$destinoNormalizado = $destino.TrimEnd('\')

if (
    $destinoNormalizado -eq $origenNormalizado -or
    $destinoNormalizado.StartsWith(
        $origenNormalizado + '\',
        [System.StringComparison]::OrdinalIgnoreCase
    )
) {
    Write-Host "ERROR: El destino no puede estar dentro del origen." -ForegroundColor Red
    exit
}

# Obtener todas las carpetas y subcarpetas
$carpetas = @(Get-ChildItem -LiteralPath $origen `
    -Directory -Recurse -Force -ErrorAction Stop)

$total = $carpetas.Count
$creadas = 0
$existentes = 0
$errores = 0

Write-Host ""
Write-Host "Carpetas encontradas: $total" -ForegroundColor Cyan
Write-Host "Iniciando creacion..." -ForegroundColor Yellow
Write-Host ""

foreach ($carpeta in $carpetas) {

    # Obtener ruta relativa
    $rutaRelativa = $carpeta.FullName.Substring($origen.Length).TrimStart('\')

    # Construir ruta de destino
    $nuevaRuta = Join-Path $destino $rutaRelativa

    if (Test-Path -LiteralPath $nuevaRuta) {

        Write-Host "[EXISTE] $rutaRelativa" -ForegroundColor Yellow
        $existentes++

    }
    else {

        try {

            New-Item -ItemType Directory `
                -Path $nuevaRuta `
                -Force `
                -ErrorAction Stop | Out-Null

            Write-Host "[CREADA] $rutaRelativa" -ForegroundColor Green
            $creadas++

        }
        catch {

            Write-Host "[ERROR] $rutaRelativa" -ForegroundColor Red
            $errores++

        }
    }
}

# Resumen
Write-Host ""
Write-Host "========================================"
Write-Host "              RESUMEN"
Write-Host "========================================" -ForegroundColor Cyan

Write-Host "Carpetas encontradas: $total"
Write-Host "Carpetas creadas: $creadas" -ForegroundColor Green
Write-Host "Carpetas existentes: $existentes" -ForegroundColor Yellow
Write-Host "Errores: $errores" -ForegroundColor Red

Write-Host ""
Write-Host "Origen: $origen"
Write-Host "Destino: $destino"

Write-Host ""
Write-Host "Proceso finalizado." -ForegroundColor Cyan