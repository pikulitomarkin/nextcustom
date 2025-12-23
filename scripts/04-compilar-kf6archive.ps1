# Script de Compilacao do KF6Archive - Fase 3
# Nextcloud Desktop Customizado - Solustec

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "COMPILACAO DO KF6ARCHIVE" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Configuracoes
$qtPath = "C:\Qt\6.10.1\msvc2022_64"
$vcpkgToolchain = "C:\vcpkg\scripts\buildsystems\vcpkg.cmake"
$installPath = "C:\karchive-install"
$sourcePath = "C:\karchive"
$buildPath = "$sourcePath\build"

# Verificar pre-requisitos
Write-Host "Verificando pre-requisitos..." -ForegroundColor Cyan
Write-Host ""

# Verificar Git
try {
    $gitVersion = git --version 2>&1
    Write-Host "[OK] Git encontrado: $gitVersion" -ForegroundColor Green
} catch {
    Write-Host "[X] Git nao encontrado" -ForegroundColor Red
    Write-Host "Instale o Git: https://git-scm.com/download/win" -ForegroundColor Yellow
    exit 1
}

# Verificar CMake
try {
    $cmakeVersion = cmake --version 2>&1 | Select-Object -First 1
    Write-Host "[OK] CMake encontrado: $cmakeVersion" -ForegroundColor Green
} catch {
    Write-Host "[X] CMake nao encontrado" -ForegroundColor Red
    Write-Host "Instale o CMake ou Visual Studio Build Tools" -ForegroundColor Yellow
    exit 1
}

# Verificar Visual Studio
$vsPath = "C:\Program Files\Microsoft Visual Studio\2022\Community\Common7\IDE\devenv.exe"
if (Test-Path $vsPath) {
    Write-Host "[OK] Visual Studio 2022 encontrado" -ForegroundColor Green
} else {
    Write-Host "[!] Visual Studio 2022 nao encontrado no caminho padrao" -ForegroundColor Yellow
    Write-Host "    O script tentara usar o gerador disponivel" -ForegroundColor Gray
}

# Verificar Qt
if (Test-Path $qtPath) {
    Write-Host "[OK] Qt 6.10.1 encontrado em $qtPath" -ForegroundColor Green
} else {
    Write-Host "[X] Qt 6.10.1 nao encontrado em $qtPath" -ForegroundColor Red
    Write-Host "Instale o Qt 6.10.1 primeiro ou ajuste o caminho no script" -ForegroundColor Yellow
    exit 1
}

# Verificar vcpkg toolchain
if (Test-Path $vcpkgToolchain) {
    Write-Host "[OK] vcpkg toolchain encontrado" -ForegroundColor Green
} else {
    Write-Host "[X] vcpkg toolchain nao encontrado em $vcpkgToolchain" -ForegroundColor Red
    Write-Host "Verifique a instalacao do vcpkg" -ForegroundColor Yellow
    exit 1
}

Write-Host ""

# Verificar se ja existe instalacao
if (Test-Path "$installPath\bin\KF6Archive.dll") {
    Write-Host "[!] KF6Archive ja esta instalado em $installPath" -ForegroundColor Yellow
    $resposta = Read-Host "Deseja recompilar? (S/N)"
    if ($resposta -ne "S" -and $resposta -ne "s") {
        Write-Host "Compilacao cancelada." -ForegroundColor Yellow
        exit 0
    }
    Write-Host "Removendo instalacao anterior..." -ForegroundColor Yellow
    Remove-Item -Path $installPath -Recurse -Force -ErrorAction SilentlyContinue
}

# Verificar se o codigo fonte ja existe
if (Test-Path $sourcePath) {
    Write-Host "[!] Codigo fonte do KF6Archive ja existe em $sourcePath" -ForegroundColor Yellow
    $resposta = Read-Host "Deseja baixar novamente? (S/N)"
    if ($resposta -eq "S" -or $resposta -eq "s") {
        Write-Host "Removendo codigo fonte anterior..." -ForegroundColor Yellow
        Remove-Item -Path $sourcePath -Recurse -Force -ErrorAction SilentlyContinue
    }
}

# Clonar repositorio se necessario
if (-not (Test-Path $sourcePath)) {
    Write-Host ""
    Write-Host "Clonando repositorio do KF6Archive..." -ForegroundColor Cyan
    Write-Host "[!] Este processo pode levar alguns minutos..." -ForegroundColor Yellow
    try {
        cd C:\
        git clone https://invent.kde.org/frameworks/karchive.git
        if ($LASTEXITCODE -ne 0) {
            throw "Erro ao clonar repositorio"
        }
        Write-Host "[OK] Repositorio clonado com sucesso" -ForegroundColor Green
    } catch {
        Write-Host "[X] Erro ao clonar repositorio" -ForegroundColor Red
        Write-Host "Erro: $_" -ForegroundColor Red
        exit 1
    }
} else {
    Write-Host "[OK] Usando codigo fonte existente" -ForegroundColor Green
}

# Criar diretorio de build
Write-Host ""
Write-Host "Preparando diretorio de build..." -ForegroundColor Cyan
if (Test-Path $buildPath) {
    Remove-Item -Path $buildPath -Recurse -Force
}
New-Item -Path $buildPath -ItemType Directory -Force | Out-Null
Write-Host "[OK] Diretorio de build criado" -ForegroundColor Green

# Configurar com CMake
Write-Host ""
Write-Host "Configurando projeto com CMake..." -ForegroundColor Cyan
Write-Host "Qt Path: $qtPath" -ForegroundColor Gray
Write-Host "Install Path: $installPath" -ForegroundColor Gray
Write-Host "vcpkg Toolchain: $vcpkgToolchain" -ForegroundColor Gray
Write-Host ""

cd $buildPath

try {
    $cmakeArgs = @(
        "-G", "Visual Studio 17 2022",
        "-A", "x64",
        "-DCMAKE_PREFIX_PATH=$qtPath",
        "-DCMAKE_INSTALL_PREFIX=$installPath",
        "-DCMAKE_TOOLCHAIN_FILE=$vcpkgToolchain",
        "-DBUILD_SHARED_LIBS=ON",
        ".."
    )
    
    Write-Host "Executando: cmake $($cmakeArgs -join ' ')" -ForegroundColor Gray
    Write-Host ""
    
    & cmake @cmakeArgs
    
    if ($LASTEXITCODE -ne 0) {
        throw "CMake configuracao falhou"
    }
    
    Write-Host ""
    Write-Host "[OK] Configuracao concluida" -ForegroundColor Green
} catch {
    Write-Host "[X] Erro na configuracao do CMake" -ForegroundColor Red
    Write-Host "Erro: $_" -ForegroundColor Red
    exit 1
}

# Compilar
Write-Host ""
Write-Host "Compilando KF6Archive (Release)..." -ForegroundColor Cyan
Write-Host "[!] Este processo pode levar varios minutos..." -ForegroundColor Yellow
Write-Host ""

try {
    $startTime = Get-Date
    cmake --build . --config Release
    $endTime = Get-Date
    $duration = [math]::Round(($endTime - $startTime).TotalSeconds, 1)
    
    if ($LASTEXITCODE -ne 0) {
        throw "Compilacao falhou"
    }
    
    Write-Host ""
    Write-Host "[OK] Compilacao concluida (${duration}s)" -ForegroundColor Green
} catch {
    Write-Host "[X] Erro na compilacao" -ForegroundColor Red
    Write-Host "Erro: $_" -ForegroundColor Red
    exit 1
}

# Instalar
Write-Host ""
Write-Host "Instalando KF6Archive..." -ForegroundColor Cyan

try {
    cmake --install . --config Release
    
    if ($LASTEXITCODE -ne 0) {
        throw "Instalacao falhou"
    }
    
    Write-Host "[OK] Instalacao concluida" -ForegroundColor Green
} catch {
    Write-Host "[X] Erro na instalacao" -ForegroundColor Red
    Write-Host "Erro: $_" -ForegroundColor Red
    exit 1
}

# Verificar instalacao
Write-Host ""
Write-Host "Verificando instalacao..." -ForegroundColor Cyan

$dllPath = "$installPath\bin\KF6Archive.dll"
if (Test-Path $dllPath) {
    $dllInfo = Get-Item $dllPath
    Write-Host "[OK] KF6Archive.dll encontrado" -ForegroundColor Green
    Write-Host "    Local: $dllPath" -ForegroundColor Gray
    Write-Host "    Tamanho: $([math]::Round($dllInfo.Length / 1KB, 2)) KB" -ForegroundColor Gray
    Write-Host "    Data: $($dllInfo.LastWriteTime)" -ForegroundColor Gray
} else {
    Write-Host "[X] KF6Archive.dll NAO encontrado em $dllPath" -ForegroundColor Red
    Write-Host "A compilacao pode ter falhado" -ForegroundColor Yellow
    exit 1
}

# Verificar outros arquivos importantes
$libPath = "$installPath\lib\KF6Archive.lib"
if (Test-Path $libPath) {
    Write-Host "[OK] KF6Archive.lib encontrado" -ForegroundColor Green
} else {
    Write-Host "[!] KF6Archive.lib NAO encontrado" -ForegroundColor Yellow
}

$cmakePath = "$installPath\lib\cmake\KF6Archive\KF6ArchiveConfig.cmake"
if (Test-Path $cmakePath) {
    Write-Host "[OK] Arquivos CMake encontrados" -ForegroundColor Green
} else {
    Write-Host "[!] Arquivos CMake NAO encontrados" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "COMPILACAO CONCLUIDA COM SUCESSO" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Resumo da Instalacao:" -ForegroundColor Cyan
Write-Host "  Codigo fonte: $sourcePath" -ForegroundColor White
Write-Host "  Build: $buildPath" -ForegroundColor White
Write-Host "  Instalacao: $installPath" -ForegroundColor White
Write-Host ""
Write-Host "Proximo passo: Execute o script 05-baixar-nextcloud.ps1" -ForegroundColor Green
