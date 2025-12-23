# Script para copiar todas as DLLs necessárias para o Nextcloud Desktop
# Solustec - Customização Nextcloud
# Data: 21/12/2025

Write-Host "=====================================" -ForegroundColor Cyan
Write-Host "  Copiar DLLs - Nextcloud Solustec  " -ForegroundColor Cyan
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host ""

# Definir caminhos
$qtPath = "C:\Qt\6.10.1\msvc2022_64\bin"
$vcpkgPath = "C:\vcpkg\installed\x64-windows\bin"
$qtkeychainPath = "C:\qtkeychain-install\bin"
$karchivePath = "C:\karchive-install\bin"
$releasePath = "C:\nextcloud-desktop\build\bin\Release"

# Verificar se os diretórios existem
if (-not (Test-Path $releasePath)) {
    Write-Host "ERRO: Pasta Release não encontrada em $releasePath" -ForegroundColor Red
    Write-Host "Execute a compilação antes de copiar as DLLs." -ForegroundColor Yellow
    exit 1
}

Write-Host "Copiando DLLs do Qt..." -ForegroundColor Green

# DLLs do Qt
$qtDlls = @(
    "Qt6Core.dll",
    "Qt6Gui.dll",
    "Qt6Widgets.dll",
    "Qt6Network.dll",
    "Qt6Sql.dll",
    "Qt6Svg.dll",
    "Qt6Qml.dll",
    "Qt6QmlMeta.dll",
    "Qt6QmlModels.dll",
    "Qt6QmlWorkerScript.dll",
    "Qt6Quick.dll",
    "Qt6QuickControls2.dll",
    "Qt6QuickTemplates2.dll",
    "Qt6WebSockets.dll",
    "Qt6Xml.dll",
    "Qt6OpenGL.dll",
    "Qt6Core5Compat.dll"
)

foreach ($dll in $qtDlls) {
    $source = Join-Path $qtPath $dll
    if (Test-Path $source) {
        Copy-Item $source -Destination $releasePath -Force
        Write-Host "  ✓ $dll" -ForegroundColor Gray
    } else {
        Write-Host "  ✗ $dll não encontrada em $qtPath" -ForegroundColor Yellow
    }
}

Write-Host ""
Write-Host "Copiando DLLs do vcpkg..." -ForegroundColor Green

# DLLs do vcpkg
$vcpkgDlls = @(
    "bz2.dll",
    "liblzma.dll",
    "zstd.dll",
    "sqlite3.dll",
    "zlib1.dll",
    "libcrypto-3-x64.dll"
)

foreach ($dll in $vcpkgDlls) {
    $source = Join-Path $vcpkgPath $dll
    if (Test-Path $source) {
        Copy-Item $source -Destination $releasePath -Force
        Write-Host "  ✓ $dll" -ForegroundColor Gray
    } else {
        Write-Host "  ✗ $dll não encontrada em $vcpkgPath" -ForegroundColor Yellow
    }
}

Write-Host ""
Write-Host "Copiando DLLs das dependências manuais..." -ForegroundColor Green

# QtKeychain
$qtkeychainDll = Join-Path $qtkeychainPath "qt6keychain.dll"
if (Test-Path $qtkeychainDll) {
    Copy-Item $qtkeychainDll -Destination $releasePath -Force
    Write-Host "  ✓ qt6keychain.dll" -ForegroundColor Gray
} else {
    Write-Host "  ✗ qt6keychain.dll não encontrada em $qtkeychainPath" -ForegroundColor Yellow
}

# KF6Archive
$karchiveDll = Join-Path $karchivePath "KF6Archive.dll"
if (Test-Path $karchiveDll) {
    Copy-Item $karchiveDll -Destination $releasePath -Force
    Write-Host "  ✓ KF6Archive.dll" -ForegroundColor Gray
} else {
    Write-Host "  ✗ KF6Archive.dll não encontrada em $karchivePath" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "Copiando plugins do Qt..." -ForegroundColor Green

# Criar pastas de plugins se não existirem
$platformsPath = Join-Path $releasePath "platforms"
$stylesPath = Join-Path $releasePath "styles"
$imageFormatsPath = Join-Path $releasePath "imageformats"

if (-not (Test-Path $platformsPath)) { New-Item -ItemType Directory -Path $platformsPath -Force | Out-Null }
if (-not (Test-Path $stylesPath)) { New-Item -ItemType Directory -Path $stylesPath -Force | Out-Null }
if (-not (Test-Path $imageFormatsPath)) { New-Item -ItemType Directory -Path $imageFormatsPath -Force | Out-Null }

# Plugin platforms
$platformPlugin = Join-Path "$qtPath\..\plugins\platforms" "qwindows.dll"
if (Test-Path $platformPlugin) {
    Copy-Item $platformPlugin -Destination $platformsPath -Force
    Write-Host "  ✓ platforms/qwindows.dll" -ForegroundColor Gray
} else {
    Write-Host "  ✗ qwindows.dll não encontrada" -ForegroundColor Yellow
}

# Plugin styles
$stylePlugin = Join-Path "$qtPath\..\plugins\styles" "qmodernwindowsstyle.dll"
if (Test-Path $stylePlugin) {
    Copy-Item $stylePlugin -Destination $stylesPath -Force
    Write-Host "  ✓ styles/qmodernwindowsstyle.dll" -ForegroundColor Gray
} else {
    Write-Host "  ✗ qmodernwindowsstyle.dll não encontrada" -ForegroundColor Yellow
}

# Plugins de imagem
$imagePlugins = @("qsvg.dll", "qico.dll", "qjpeg.dll", "qgif.dll")
foreach ($plugin in $imagePlugins) {
    $pluginPath = Join-Path "$qtPath\..\plugins\imageformats" $plugin
    if (Test-Path $pluginPath) {
        Copy-Item $pluginPath -Destination $imageFormatsPath -Force
        Write-Host "  ✓ imageformats/$plugin" -ForegroundColor Gray
    } else {
        Write-Host "  ✗ $plugin não encontrada" -ForegroundColor Yellow
    }
}

Write-Host ""
Write-Host "=====================================" -ForegroundColor Green
Write-Host "  DLLs copiadas com sucesso!       " -ForegroundColor Green
Write-Host "=====================================" -ForegroundColor Green
Write-Host ""
Write-Host "Você pode executar o Nextcloud Desktop em:" -ForegroundColor Cyan
Write-Host "  $releasePath\nextcloud.exe" -ForegroundColor White
Write-Host ""
