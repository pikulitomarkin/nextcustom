# Script de Configuracao Qt Nativo
# Force o uso das dependencias Qt ao inves do vcpkg
# Este script configura o CMake para usar as bibliotecas do Qt 6.10.1

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "Configuracao Qt Nativo - Sem vcpkg" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

$ErrorActionPreference = "Stop"

# Caminhos
$qtPath = "C:\Qt\6.10.1\msvc2022_64"
$qtBinPath = "$qtPath\bin"
$qtPluginsPath = "$qtPath\plugins"
$qtkeychainPath = "C:\qtkeychain-install"
$karchivePath = "C:\karchive-install"
$nextcloudPath = "C:\nextcloud-desktop"
$buildPath = "$nextcloudPath\build"

# Verificacoes
Write-Host "[1/5] Verificando instalacoes..." -ForegroundColor Yellow

if (-not (Test-Path $qtPath)) {
    Write-Host "ERRO: Qt 6.10.1 nao encontrado em $qtPath" -ForegroundColor Red
    Write-Host "   Instale o Qt 6.10.1 primeiro!" -ForegroundColor Yellow
    exit 1
}
Write-Host "OK: Qt 6.10.1 encontrado" -ForegroundColor Green

if (-not (Test-Path $qtkeychainPath)) {
    Write-Host "AVISO: QtKeychain nao encontrado em $qtkeychainPath" -ForegroundColor Yellow
}

if (-not (Test-Path $karchivePath)) {
    Write-Host "AVISO: KF6Archive nao encontrado em $karchivePath" -ForegroundColor Yellow
}

# Bibliotecas do Qt que substituem vcpkg
Write-Host "`n[2/5] Mapeando dependencias Qt nativas..." -ForegroundColor Yellow

$qtNativeDeps = @{
    "Qt6Core" = "$qtBinPath\Qt6Core.dll"
    "Qt6Gui" = "$qtBinPath\Qt6Gui.dll"
    "Qt6Widgets" = "$qtBinPath\Qt6Widgets.dll"
    "Qt6Network" = "$qtBinPath\Qt6Network.dll"
    "Qt6Sql" = "$qtBinPath\Qt6Sql.dll"
    "Qt6Svg" = "$qtBinPath\Qt6Svg.dll"
    "Qt6Xml" = "$qtBinPath\Qt6Xml.dll"
    "Qt6OpenGL" = "$qtBinPath\Qt6OpenGL.dll"
    "Qt6Core5Compat" = "$qtBinPath\Qt6Core5Compat.dll"
    "Qt6Qml" = "$qtBinPath\Qt6Qml.dll"
    "Qt6QmlMeta" = "$qtBinPath\Qt6QmlMeta.dll"
    "Qt6QmlModels" = "$qtBinPath\Qt6QmlModels.dll"
    "Qt6QmlWorkerScript" = "$qtBinPath\Qt6QmlWorkerScript.dll"
    "Qt6Quick" = "$qtBinPath\Qt6Quick.dll"
    "Qt6QuickControls2" = "$qtBinPath\Qt6QuickControls2.dll"
    "Qt6QuickTemplates2" = "$qtBinPath\Qt6QuickTemplates2.dll"
    "Qt6WebSockets" = "$qtBinPath\Qt6WebSockets.dll"
}

Write-Host "OK: Encontradas $($qtNativeDeps.Count) dependencias Qt nativas" -ForegroundColor Green

# Verificar quais existem
$missing = @()
foreach ($dep in $qtNativeDeps.GetEnumerator()) {
    if (-not (Test-Path $dep.Value)) {
        $missing += $dep.Key
    }
}

if ($missing.Count -gt 0) {
    Write-Host "ERRO: DLLs Qt faltando:" -ForegroundColor Red
    $missing | ForEach-Object { Write-Host "   - $_" -ForegroundColor Yellow }
    exit 1
}

Write-Host "OK: Todas as DLLs Qt necessarias estao presentes" -ForegroundColor Green

# Dependencias vcpkg minimas
Write-Host "`n[3/5] Verificando dependencias minimas do vcpkg..." -ForegroundColor Yellow

$vcpkgRequired = @{
    "OpenSSL" = "C:\vcpkg\installed\x64-windows\bin\libcrypto-3-x64.dll"
    "SQLite3" = "C:\vcpkg\installed\x64-windows\bin\sqlite3.dll"
    "LZMA" = "C:\vcpkg\installed\x64-windows\bin\liblzma.dll"
    "BZ2" = "C:\vcpkg\installed\x64-windows\bin\bz2.dll"
    "ZSTD" = "C:\vcpkg\installed\x64-windows\bin\zstd.dll"
}

Write-Host "Dependencias vcpkg necessarias (nao incluidas no Qt):" -ForegroundColor White
$vcpkgMissing = @()
foreach ($dep in $vcpkgRequired.GetEnumerator()) {
    if (Test-Path $dep.Value) {
        Write-Host "  OK: $($dep.Key)" -ForegroundColor Green
    } else {
        Write-Host "  FALTA: $($dep.Key)" -ForegroundColor Red
        $vcpkgMissing += $dep.Key
    }
}

if ($vcpkgMissing.Count -gt 0) {
    Write-Host "`nAVISO: Instale as dependencias vcpkg faltando:" -ForegroundColor Yellow
    Write-Host "  vcpkg install openssl:x64-windows sqlite3:x64-windows" -ForegroundColor White
    Write-Host "  vcpkg install liblzma:x64-windows bzip2:x64-windows zstd:x64-windows" -ForegroundColor White
}

# Criar arquivo de configuracao CMake
Write-Host "`n[4/5] Criando configuracao CMake otimizada..." -ForegroundColor Yellow

$cmakeConfig = @"
# Configuracao CMake para usar Qt Nativo
# Gerado automaticamente em $(Get-Date -Format "yyyy-MM-dd HH:mm:ss")

# Caminhos Qt
set(Qt6_DIR "$qtPath/lib/cmake/Qt6" CACHE PATH "Qt6 directory")
set(CMAKE_PREFIX_PATH "$qtPath;$qtkeychainPath;$karchivePath" CACHE STRING "CMake prefix path")

# Usar bibliotecas do Qt ao inves de vcpkg quando possivel
set(ZLIB_INCLUDE_DIR "$qtPath/include/QtZlib" CACHE PATH "zlib from Qt")
set(ZLIB_LIBRARY "$qtBinPath/Qt6Core.dll" CACHE FILEPATH "zlib from Qt6Core")

# Otimizacoes
set(BUILD_TESTING OFF CACHE BOOL "Disable tests")
set(BUILD_WITH_WEBENGINE OFF CACHE BOOL "Disable WebEngine")
set(TOKEN_AUTH_ONLY OFF CACHE BOOL "Enable all auth methods")
set(BUILD_UPDATER ON CACHE BOOL "Enable updater")

# Toolchain vcpkg (apenas para dependencias nao-Qt)
set(CMAKE_TOOLCHAIN_FILE "C:/vcpkg/scripts/buildsystems/vcpkg.cmake" CACHE FILEPATH "vcpkg toolchain")

# Build type
set(CMAKE_BUILD_TYPE Release CACHE STRING "Build type")
"@

$configFile = "$nextcloudPath\cmake-qt-native.txt"
Set-Content -Path $configFile -Value $cmakeConfig
Write-Host "OK: Configuracao salva em: $configFile" -ForegroundColor Green

# Resumo
Write-Host "`n[5/5] Resumo de Dependencias:" -ForegroundColor Yellow
Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "DEPENDENCIAS DO QT 6.10.1 (Nativo)" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

Write-Host "`nCore Qt: Qt6Core, Qt6Gui, Qt6Widgets, Qt6Network, Qt6Sql, Qt6Svg" -ForegroundColor Gray
Write-Host "QML/Quick: Qt6Qml, Qt6Quick, Qt6QuickControls2" -ForegroundColor Gray
Write-Host "Network: Qt6WebSockets" -ForegroundColor Gray
Write-Host "Compressao: zlib (incluido no Qt6Core)" -ForegroundColor Gray

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "DEPENDENCIAS VCPKG (Minimas)" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

Write-Host "`nOpenSSL, SQLite3, LZMA, BZ2, ZSTD" -ForegroundColor Gray

Write-Host "`n========================================" -ForegroundColor Green
Write-Host "CONFIGURACAO CONCLUIDA" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green

Write-Host "`nBeneficios:" -ForegroundColor Cyan
Write-Host "  - Usa bibliotecas Qt nativas" -ForegroundColor White
Write-Host "  - Reduz duplicacao de bibliotecas" -ForegroundColor White
Write-Host "  - Compilacao mais rapida" -ForegroundColor White

Write-Host "`nStatus:" -ForegroundColor Cyan
Write-Host "  Qt 6.10.1: $(if (Test-Path $qtPath) { 'OK' } else { 'FALTA' })" -ForegroundColor $(if (Test-Path $qtPath) { 'Green' } else { 'Red' })
Write-Host "  QtKeychain: $(if (Test-Path $qtkeychainPath) { 'OK' } else { 'FALTA' })" -ForegroundColor $(if (Test-Path $qtkeychainPath) { 'Green' } else { 'Red' })
Write-Host "  KF6Archive: $(if (Test-Path $karchivePath) { 'OK' } else { 'FALTA' })" -ForegroundColor $(if (Test-Path $karchivePath) { 'Green' } else { 'Red' })

Write-Host "`nProximo passo:" -ForegroundColor Cyan
Write-Host "  cd $buildPath" -ForegroundColor White
Write-Host "  cmake -G `"Visual Studio 17 2022`" -A x64 -C `"$configFile`" .." -ForegroundColor White
Write-Host "  cmake --build . --config Release" -ForegroundColor White

Write-Host ""
