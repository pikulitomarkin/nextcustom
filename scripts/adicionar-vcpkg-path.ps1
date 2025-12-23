# Script para Adicionar vcpkg ao PATH Automaticamente
# Nextcloud Desktop Customizado - Solustec

param(
    [string]$VcpkgPath = "C:\vcpkg"
)

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "ADICIONAR VCPKG AO PATH" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Verificar se vcpkg existe
if (-not (Test-Path $VcpkgPath)) {
    Write-Host "[X] vcpkg nao encontrado em: $VcpkgPath" -ForegroundColor Red
    Write-Host "Execute primeiro o bootstrap do vcpkg" -ForegroundColor Yellow
    exit 1
}

Write-Host "[OK] vcpkg encontrado em: $VcpkgPath" -ForegroundColor Green
Write-Host ""

# Verificar se ja esta no PATH
$currentPath = [Environment]::GetEnvironmentVariable("Path", "Machine")

if ($currentPath -like "*$VcpkgPath*") {
    Write-Host "[!] vcpkg ja esta no PATH do sistema" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Caminho atual: $VcpkgPath" -ForegroundColor Green
    exit 0
}

Write-Host "Adicionando vcpkg ao PATH do sistema..." -ForegroundColor Cyan
Write-Host ""
Write-Host "[!] IMPORTANTE: Este script precisa de privilegios de Administrador" -ForegroundColor Yellow
Write-Host ""

try {
    # Adicionar ao PATH do sistema
    $newPath = $currentPath + ";" + $VcpkgPath
    [Environment]::SetEnvironmentVariable("Path", $newPath, "Machine")
    
    Write-Host "[OK] vcpkg adicionado ao PATH com sucesso!" -ForegroundColor Green
    Write-Host ""
    Write-Host "IMPORTANTE:" -ForegroundColor Yellow
    Write-Host "1. Feche e reabra o PowerShell para aplicar as mudancas" -ForegroundColor White
    Write-Host "2. Ou reinicie o computador" -ForegroundColor White
    Write-Host ""
    Write-Host "Para verificar, execute: vcpkg version" -ForegroundColor Cyan
    
} catch {
    Write-Host "[X] Erro ao adicionar ao PATH" -ForegroundColor Red
    Write-Host "Erro: $_" -ForegroundColor Red
    Write-Host ""
    Write-Host "Adicione manualmente:" -ForegroundColor Yellow
    Write-Host "1. Pressione Win + Pause/Break (ou Win + X > Sistema)" -ForegroundColor White
    Write-Host "2. Clique em 'Configuracoes avancadas do sistema'" -ForegroundColor White
    Write-Host "3. Clique em 'Variaveis de Ambiente'" -ForegroundColor White
    Write-Host "4. Em 'Variaveis do sistema', selecione 'Path' e clique em 'Editar'" -ForegroundColor White
    Write-Host "5. Clique em 'Novo' e adicione: $VcpkgPath" -ForegroundColor White
    Write-Host "6. Clique em 'OK' em todas as janelas" -ForegroundColor White
    exit 1
}
