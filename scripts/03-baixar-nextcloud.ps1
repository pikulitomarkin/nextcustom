# Script para Baixar Código-Fonte do Nextcloud - Fase 2
# Nextcloud Desktop Customizado - Solustec

param(
    [string]$Versao = "3.14.3",
    [string]$DiretorioDestino = "C:\nextcloud-desktop"
)

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "DOWNLOAD NEXTCLOUD DESKTOP v$Versao" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Verificar se Git está instalado
try {
    $gitCheck = git --version 2>$null
    if (-not $gitCheck) {
        throw "Git não encontrado"
    }
} catch {
    Write-Host "✗ Git não está instalado" -ForegroundColor Red
    Write-Host "  Instale em: https://git-scm.com/download/win" -ForegroundColor Yellow
    exit 1
}

Write-Host "✓ Git encontrado" -ForegroundColor Green
Write-Host ""

# Verificar se o diretório já existe
if (Test-Path $DiretorioDestino) {
    Write-Host "⚠ O diretório $DiretorioDestino já existe" -ForegroundColor Yellow
    $resposta = Read-Host "Deseja removê-lo e baixar novamente? (S/N)"
    if ($resposta -eq "S" -or $resposta -eq "s") {
        Write-Host "Removendo diretório existente..." -ForegroundColor Yellow
        Remove-Item -Path $DiretorioDestino -Recurse -Force
    } else {
        Write-Host "Operação cancelada." -ForegroundColor Yellow
        exit 0
    }
}

Write-Host "Criando diretório: $DiretorioDestino" -ForegroundColor Cyan
New-Item -ItemType Directory -Path $DiretorioDestino -Force | Out-Null

Write-Host "Clonando repositório do Nextcloud Desktop..." -ForegroundColor Cyan
Write-Host "⚠ Este processo pode levar alguns minutos" -ForegroundColor Yellow
Write-Host ""

try {
    # Clonar repositório
    git clone https://github.com/nextcloud/desktop.git $DiretorioDestino
    
    if ($LASTEXITCODE -ne 0) {
        throw "Erro ao clonar repositório"
    }
    
    Write-Host "✓ Repositório clonado com sucesso" -ForegroundColor Green
    Write-Host ""
    
    # Mudar para o diretório
    Set-Location $DiretorioDestino
    
    # Checkout da versão específica
    Write-Host "Fazendo checkout da versão v$Versao..." -ForegroundColor Cyan
    git checkout "v$Versao"
    
    if ($LASTEXITCODE -ne 0) {
        throw "Erro ao fazer checkout da versão v$Versao"
    }
    
    Write-Host "✓ Versão v$Versao configurada" -ForegroundColor Green
    Write-Host ""
    
    # Inicializar e atualizar submódulos
    Write-Host "Inicializando submódulos..." -ForegroundColor Cyan
    git submodule update --init --recursive
    
    if ($LASTEXITCODE -ne 0) {
        throw "Erro ao inicializar submódulos"
    }
    
    Write-Host "✓ Submódulos inicializados" -ForegroundColor Green
    
} catch {
    Write-Host "✗ Erro durante o download" -ForegroundColor Red
    Write-Host "  Erro: $_" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "DOWNLOAD CONCLUÍDO" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Código-fonte baixado em: $DiretorioDestino" -ForegroundColor Green
Write-Host "Versão: v$Versao" -ForegroundColor Green
Write-Host ""
Write-Host "Próximo passo: Execute o script 04-compilar-nextcloud.ps1" -ForegroundColor Green

