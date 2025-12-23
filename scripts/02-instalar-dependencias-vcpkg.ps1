# Script de Instalacao de Dependencias via vcpkg - Fase 1
# Nextcloud Desktop Customizado - Solustec

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "INSTALACAO DE DEPENDENCIAS - vcpkg" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Verificar se vcpkg esta disponivel
try {
    $vcpkgPath = Get-Command vcpkg -ErrorAction Stop
    $vcpkgVersion = vcpkg --version 2>&1 | Out-String
    Write-Host "[OK] vcpkg encontrado: $($vcpkgPath.Source)" -ForegroundColor Green
    Write-Host "Versao: $($vcpkgVersion.Trim())" -ForegroundColor Gray
} catch {
    Write-Host "[X] vcpkg nao esta instalado ou nao esta no PATH" -ForegroundColor Red
    Write-Host ""
    Write-Host "Instalacao do vcpkg:" -ForegroundColor Yellow
    Write-Host "1. git clone https://github.com/Microsoft/vcpkg.git C:\vcpkg" -ForegroundColor White
    Write-Host "2. cd C:\vcpkg" -ForegroundColor White
    Write-Host "3. .\bootstrap-vcpkg.bat" -ForegroundColor White
    Write-Host "4. .\vcpkg integrate install" -ForegroundColor White
    Write-Host "5. Adicionar C:\vcpkg ao PATH" -ForegroundColor White
    exit 1
}

Write-Host ""

# Verificar espaco em disco disponivel
$drive = (Get-Location).Drive
$freeSpace = [math]::Round((Get-PSDrive $drive.Name).Free / 1GB, 2)
Write-Host "Espaco disponivel em ${drive}: ${freeSpace} GB" -ForegroundColor Cyan
if ($freeSpace -lt 20) {
    Write-Host "[!] AVISO: Espaco em disco baixo. Recomendado: 20+ GB" -ForegroundColor Yellow
}
Write-Host ""

# Lista de dependencias basicas a instalar via vcpkg
# As dependencias do Qt6 serao utilizadas da instalacao do Qt 6.10
$dependencias = @(
    "openssl:x64-windows",
    "sqlite3:x64-windows",
    "zlib:x64-windows"
)

# Verificar quais pacotes ja estao instalados
Write-Host "Verificando pacotes ja instalados..." -ForegroundColor Cyan
$instalados = vcpkg list 2>&1 | Out-String
$dependenciasRestantes = @()
$dependenciasJaInstaladas = @()

foreach ($dep in $dependencias) {
    $packageName = $dep -replace ":x64-windows", ""
    if ($instalados -match $packageName) {
        $dependenciasJaInstaladas += $dep
    } else {
        $dependenciasRestantes += $dep
    }
}

Write-Host ""
if ($dependenciasJaInstaladas.Count -gt 0) {
    Write-Host "Pacotes ja instalados ($($dependenciasJaInstaladas.Count)):" -ForegroundColor Green
    foreach ($dep in $dependenciasJaInstaladas) {
        Write-Host "  [OK] $dep" -ForegroundColor Green
    }
    Write-Host ""
}

if ($dependenciasRestantes.Count -eq 0) {
    Write-Host "[OK] Todas as dependencias ja estao instaladas!" -ForegroundColor Green
    Write-Host ""
    Write-Host "Proximo passo: Execute o script 03-baixar-nextcloud.ps1" -ForegroundColor Green
    exit 0
}

Write-Host "Dependencias a serem instaladas ($($dependenciasRestantes.Count)):" -ForegroundColor Cyan
foreach ($dep in $dependenciasRestantes) {
    Write-Host "  - $dep" -ForegroundColor White
}
Write-Host ""

$resposta = Read-Host "Deseja continuar com a instalacao? (S/N)"
if ($resposta -ne "S" -and $resposta -ne "s") {
    Write-Host "Instalacao cancelada." -ForegroundColor Yellow
    exit 0
}

Write-Host ""
Write-Host "Iniciando instalacao..." -ForegroundColor Yellow
Write-Host "[!] Este processo pode levar de 30 minutos a 2 horas dependendo da sua maquina" -ForegroundColor Yellow
Write-Host ""

$contador = 1
$total = $dependenciasRestantes.Count
$erros = @()
$sucessos = @()

foreach ($dep in $dependenciasRestantes) {
    Write-Host "[$contador/$total] Instalando $dep..." -ForegroundColor Cyan
    
    try {
        # Executar instalacao e capturar saida
        $startTime = Get-Date
        $process = Start-Process -FilePath "vcpkg" -ArgumentList "install", $dep -NoNewWindow -Wait -PassThru
        $endTime = Get-Date
        $duration = [math]::Round(($endTime - $startTime).TotalSeconds, 1)
        
        if ($process.ExitCode -eq 0) {
            Write-Host "  [OK] $dep instalado com sucesso (${duration}s)" -ForegroundColor Green
            $sucessos += $dep
        } else {
            Write-Host "  [X] Erro ao instalar $dep (codigo: $($process.ExitCode))" -ForegroundColor Red
            $erros += @{Pacote=$dep; Codigo=$process.ExitCode}
        }
    } catch {
        Write-Host "  [X] Excecao ao instalar $dep" -ForegroundColor Red
        Write-Host "  Erro: $_" -ForegroundColor Red
        $erros += @{Pacote=$dep; Erro=$_.Exception.Message}
    }
    
    Write-Host ""
    $contador++
}

# Integracao com Visual Studio
Write-Host "Integrando vcpkg com Visual Studio..." -ForegroundColor Cyan
try {
    vcpkg integrate install
    Write-Host "[OK] Integracao concluida" -ForegroundColor Green
} catch {
    Write-Host "[X] Erro na integracao" -ForegroundColor Red
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "INSTALACAO CONCLUIDA" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Resumo:" -ForegroundColor Cyan
Write-Host "  Ja instalados: $($dependenciasJaInstaladas.Count)" -ForegroundColor Green
Write-Host "  Sucessos: $($sucessos.Count)" -ForegroundColor Green
Write-Host "  Erros: $($erros.Count)" -ForegroundColor Red
Write-Host ""

if ($erros.Count -gt 0) {
    Write-Host "Pacotes com erro:" -ForegroundColor Red
    foreach ($erro in $erros) {
        Write-Host "  - $($erro.Pacote)" -ForegroundColor Yellow
        if ($erro.Erro) {
            Write-Host "    Erro: $($erro.Erro)" -ForegroundColor Gray
        }
    }
    Write-Host ""
    Write-Host "[!] Execute novamente este script ou instale manualmente os pacotes com erro" -ForegroundColor Yellow
    Write-Host "[!] Comando: vcpkg install <nome-do-pacote>" -ForegroundColor Yellow
    exit 1
}

Write-Host "[OK] Todas as dependencias foram instaladas com sucesso!" -ForegroundColor Green
Write-Host ""
Write-Host "Proximo passo: Execute o script 03-baixar-nextcloud.ps1" -ForegroundColor Green
