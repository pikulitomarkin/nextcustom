# Script de Compilação do Nextcloud Desktop - Fase 2
# Nextcloud Desktop Customizado - Solustec

param(
    [string]$DiretorioFonte = "C:\nextcloud-desktop",
    [string]$DiretorioBuild = "C:\nextcloud-desktop\build",
    [string]$VcpkgRoot = "C:\vcpkg"
)

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "COMPILAÇÃO NEXTCLOUD DESKTOP (BUILD VANILLA)" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Verificações básicas
Write-Host "Verificando pré-requisitos..." -ForegroundColor Yellow

# 1. Verificar diretório fonte
if (-not (Test-Path $DiretorioFonte)) {
    Write-Host "✗ Diretório fonte não encontrado: $DiretorioFonte" -ForegroundColor Red
    Write-Host "  Execute primeiro: 03-baixar-nextcloud.ps1" -ForegroundColor Yellow
    exit 1
}
Write-Host "✓ Diretório fonte: $DiretorioFonte" -ForegroundColor Green

# 2. Verificar CMake
try {
    $cmakeVersion = cmake --version 2>$null
    if (-not $cmakeVersion) { throw }
    Write-Host "✓ CMake instalado" -ForegroundColor Green
} catch {
    Write-Host "✗ CMake não encontrado" -ForegroundColor Red
    exit 1
}

# 3. Verificar vcpkg
if (-not (Test-Path $VcpkgRoot)) {
    Write-Host "✗ vcpkg não encontrado em: $VcpkgRoot" -ForegroundColor Red
    Write-Host "  Ajuste o caminho com o parâmetro -VcpkgRoot" -ForegroundColor Yellow
    exit 1
}
Write-Host "✓ vcpkg: $VcpkgRoot" -ForegroundColor Green

# 4. Verificar Visual Studio
$vsPaths = @(
    "C:\Program Files\Microsoft Visual Studio\18\Community\Common7\Tools\VsDevCmd.bat",
    "C:\Program Files\Microsoft Visual Studio\2022\Community\Common7\Tools\VsDevCmd.bat",
    "C:\Program Files\Microsoft Visual Studio\2022\Professional\Common7\Tools\VsDevCmd.bat",
    "C:\Program Files\Microsoft Visual Studio\2022\Enterprise\Common7\Tools\VsDevCmd.bat",
    "C:\Program Files (x86)\Microsoft Visual Studio\2019\Community\Common7\Tools\VsDevCmd.bat",
    "C:\Program Files (x86)\Microsoft Visual Studio\2019\Professional\Common7\Tools\VsDevCmd.bat"
)

$vsDevCmd = $null
foreach ($path in $vsPaths) {
    if (Test-Path $path) {
        $vsDevCmd = $path
        break
    }
}

if (-not $vsDevCmd) {
    Write-Host "✗ Visual Studio não encontrado" -ForegroundColor Red
    exit 1
}
Write-Host "✓ Visual Studio encontrado" -ForegroundColor Green

Write-Host ""
Write-Host "Configuração:" -ForegroundColor Cyan
Write-Host "  Fonte: $DiretorioFonte" -ForegroundColor White
Write-Host "  Build: $DiretorioBuild" -ForegroundColor White
Write-Host "  vcpkg: $VcpkgRoot" -ForegroundColor White
Write-Host ""

$resposta = Read-Host "Iniciar compilação? (S/N)"
if ($resposta -ne "S" -and $resposta -ne "s") {
    Write-Host "Compilação cancelada." -ForegroundColor Yellow
    exit 0
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "INICIANDO COMPILAÇÃO" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "⚠ Este processo pode levar 1-3 horas" -ForegroundColor Yellow
Write-Host ""

# Criar diretório de build
if (Test-Path $DiretorioBuild) {
    Write-Host "Removendo build anterior..." -ForegroundColor Yellow
    Remove-Item -Path $DiretorioBuild -Recurse -Force
}

New-Item -ItemType Directory -Path $DiretorioBuild -Force | Out-Null
Set-Location $DiretorioBuild

# Configurar CMake
Write-Host "[1/3] Configurando projeto com CMake..." -ForegroundColor Cyan
Write-Host ""

$Qt6Path = "C:\Qt\6.10.1\msvc2022_64;C:\qtkeychain-install;C:\karchive-install"

$cmakeArgs = @(
    "-S", $DiretorioFonte,
    "-B", $DiretorioBuild,
    "-G", "Visual Studio 18 2026",
    "-A", "x64",
    "-DCMAKE_PREFIX_PATH=$Qt6Path",
    "-DCMAKE_TOOLCHAIN_FILE=$VcpkgRoot\scripts\buildsystems\vcpkg.cmake",
    "-DCMAKE_BUILD_TYPE=Release",
    "-DBUILD_TESTING=OFF",
    "-DTOKEN_AUTH_ONLY=OFF",
    "-DQt6_DIR=C:/Qt/6.10.1/msvc2022_64/lib/cmake/Qt6",
    "-DQt6GuiPrivate_DIR=C:/Qt/6.10.1/msvc2022_64/lib/cmake/Qt6GuiPrivate"
)

try {
    & cmake @cmakeArgs
    
    if ($LASTEXITCODE -ne 0) {
        throw "Erro na configuração CMake"
    }
    
    Write-Host ""
    Write-Host "✓ Configuração CMake concluída" -ForegroundColor Green
    Write-Host ""
    
} catch {
    Write-Host "✗ Erro na configuração CMake" -ForegroundColor Red
    Write-Host "  Erro: $_" -ForegroundColor Red
    Write-Host ""
    Write-Host "Verifique:" -ForegroundColor Yellow
    Write-Host "  1. Todas as dependências do vcpkg estão instaladas" -ForegroundColor White
    Write-Host "  2. Qt está configurado corretamente" -ForegroundColor White
    Write-Host "  3. Logs de erro acima para detalhes" -ForegroundColor White
    exit 1
}

# Compilar
Write-Host "[2/3] Compilando código-fonte..." -ForegroundColor Cyan
Write-Host ""

try {
    cmake --build $DiretorioBuild --config Release --parallel
    
    if ($LASTEXITCODE -ne 0) {
        throw "Erro na compilação"
    }
    
    Write-Host ""
    Write-Host "✓ Compilação concluída" -ForegroundColor Green
    Write-Host ""
    
} catch {
    Write-Host "✗ Erro na compilação" -ForegroundColor Red
    Write-Host "  Erro: $_" -ForegroundColor Red
    exit 1
}

# Verificar arquivos gerados
Write-Host "[3/3] Verificando arquivos gerados..." -ForegroundColor Cyan
Write-Host ""

$exePath = Join-Path $DiretorioBuild "bin\Release\nextcloud.exe"
if (Test-Path $exePath) {
    Write-Host "✓ Executável encontrado: $exePath" -ForegroundColor Green
} else {
    Write-Host "⚠ Executável não encontrado em: $exePath" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "COMPILAÇÃO CONCLUÍDA COM SUCESSO! 🎉" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Build disponível em: $DiretorioBuild" -ForegroundColor Green
Write-Host ""
Write-Host "Próxima fase: Customização (Fase 3)" -ForegroundColor Green
