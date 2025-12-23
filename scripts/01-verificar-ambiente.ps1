# Script de Verificacao do Ambiente - Fase 1
# Nextcloud Desktop Customizado - Solustec

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "VERIFICACAO DO AMBIENTE - FASE 1" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$requisitos = @()

# 1. Visual Studio 2019/2022
Write-Host "[1/7] Verificando Visual Studio..." -ForegroundColor Yellow
$vsPath2022 = "C:\Program Files\Microsoft Visual Studio\2022"
$vsPath2019 = "C:\Program Files (x86)\Microsoft Visual Studio\2019"

if (Test-Path $vsPath2022) {
    Write-Host "  [OK] Visual Studio 2022 encontrado" -ForegroundColor Green
    $requisitos += @{Nome="Visual Studio 2022"; Status="OK"}
} elseif (Test-Path $vsPath2019) {
    Write-Host "  [OK] Visual Studio 2019 encontrado" -ForegroundColor Green
    $requisitos += @{Nome="Visual Studio 2019"; Status="OK"}
} else {
    Write-Host "  [X] Visual Studio nao encontrado" -ForegroundColor Red
    Write-Host "    Instale: https://visualstudio.microsoft.com/downloads/" -ForegroundColor Yellow
    $requisitos += @{Nome="Visual Studio"; Status="FALTANDO"}
}

# 2. CMake
Write-Host "[2/7] Verificando CMake..." -ForegroundColor Yellow
try {
    $cmakeVersion = cmake --version 2>$null | Select-Object -First 1
    if ($cmakeVersion) {
        Write-Host "  [OK] $cmakeVersion" -ForegroundColor Green
        $requisitos += @{Nome="CMake"; Status="OK"}
    } else {
        throw
    }
} catch {
    Write-Host "  [X] CMake nao encontrado" -ForegroundColor Red
    Write-Host "    Instale: https://cmake.org/download/" -ForegroundColor Yellow
    $requisitos += @{Nome="CMake"; Status="FALTANDO"}
}

# 3. Git
Write-Host "[3/7] Verificando Git..." -ForegroundColor Yellow
try {
    $gitVersion = git --version 2>$null
    if ($gitVersion) {
        Write-Host "  [OK] $gitVersion" -ForegroundColor Green
        $requisitos += @{Nome="Git"; Status="OK"}
    } else {
        throw
    }
} catch {
    Write-Host "  [X] Git nao encontrado" -ForegroundColor Red
    Write-Host "    Instale: https://git-scm.com/download/win" -ForegroundColor Yellow
    $requisitos += @{Nome="Git"; Status="FALTANDO"}
}

# 4. Qt Framework
Write-Host "[4/7] Verificando Qt..." -ForegroundColor Yellow
$qtPaths = @(
    "C:\Qt",
    "C:\Qt6",
    "C:\Program Files\Qt"
)

$qtFound = $false
foreach ($path in $qtPaths) {
    if (Test-Path $path) {
        Write-Host "  [OK] Qt encontrado em: $path" -ForegroundColor Green
        $qtFound = $true
        $requisitos += @{Nome="Qt Framework"; Status="OK"}
        break
    }
}

if (-not $qtFound) {
    Write-Host "  [X] Qt nao encontrado" -ForegroundColor Red
    Write-Host "    Instale: https://www.qt.io/download-qt-installer" -ForegroundColor Yellow
    $requisitos += @{Nome="Qt Framework"; Status="FALTANDO"}
}

# 5. vcpkg
Write-Host "[5/7] Verificando vcpkg..." -ForegroundColor Yellow
try {
    $vcpkgVersion = vcpkg version 2>$null
    if ($vcpkgVersion) {
        Write-Host "  [OK] vcpkg encontrado" -ForegroundColor Green
        $requisitos += @{Nome="vcpkg"; Status="OK"}
    } else {
        throw
    }
} catch {
    Write-Host "  [X] vcpkg nao encontrado" -ForegroundColor Red
    Write-Host "    Clone: git clone https://github.com/Microsoft/vcpkg.git" -ForegroundColor Yellow
    Write-Host "    Execute: .\vcpkg\bootstrap-vcpkg.bat" -ForegroundColor Yellow
    $requisitos += @{Nome="vcpkg"; Status="FALTANDO"}
}

# 6. OpenSSL
Write-Host "[6/7] Verificando OpenSSL..." -ForegroundColor Yellow
try {
    $opensslVersion = openssl version 2>$null
    if ($opensslVersion) {
        Write-Host "  [OK] $opensslVersion" -ForegroundColor Green
        $requisitos += @{Nome="OpenSSL"; Status="OK"}
    } else {
        throw
    }
} catch {
    Write-Host "  [!] OpenSSL nao encontrado no PATH" -ForegroundColor Yellow
    Write-Host "    Pode ser instalado via vcpkg: vcpkg install openssl:x64-windows" -ForegroundColor Yellow
    $requisitos += @{Nome="OpenSSL"; Status="AVISO"}
}

# 7. Python (opcional mas util)
Write-Host "[7/7] Verificando Python..." -ForegroundColor Yellow
try {
    $pythonVersion = python --version 2>$null
    if ($pythonVersion) {
        Write-Host "  [OK] $pythonVersion" -ForegroundColor Green
        $requisitos += @{Nome="Python"; Status="OK"}
    } else {
        throw
    }
} catch {
    Write-Host "  [!] Python nao encontrado (opcional)" -ForegroundColor Yellow
    $requisitos += @{Nome="Python"; Status="OPCIONAL"}
}

# Resumo
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "RESUMO" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

$ok = ($requisitos | Where-Object { $_.Status -eq "OK" }).Count
$faltando = ($requisitos | Where-Object { $_.Status -eq "FALTANDO" }).Count
$aviso = ($requisitos | Where-Object { $_.Status -eq "AVISO" }).Count

Write-Host "[OK] Instalados: $ok" -ForegroundColor Green
Write-Host "[X] Faltando: $faltando" -ForegroundColor Red
Write-Host "[!] Avisos: $aviso" -ForegroundColor Yellow

Write-Host ""
if ($faltando -eq 0) {
    Write-Host "Ambiente pronto para compilar! Proximo passo: Fase 2" -ForegroundColor Green
} else {
    Write-Host "Instale os componentes faltando antes de prosseguir" -ForegroundColor Yellow
}
