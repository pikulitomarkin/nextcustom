# ========================================
# FASE 3: Customização Solustec
# ========================================
# Este script aplica o branding Solustec ao Nextcloud Desktop

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "FASE 3: Customização Solustec" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

$ErrorActionPreference = "Stop"
$nextcloudPath = "C:\nextcloud-desktop"

# ========================================
# 1. Backup dos arquivos originais
# ========================================
Write-Host "[1/4] Criando backup dos arquivos originais..." -ForegroundColor Yellow
$backupPath = "$nextcloudPath\backup_original"
if (-not (Test-Path $backupPath)) {
    New-Item -ItemType Directory -Path $backupPath -Force | Out-Null
    Copy-Item "$nextcloudPath\NEXTCLOUD.cmake" "$backupPath\NEXTCLOUD.cmake.bak" -Force
    Write-Host "✓ Backup criado em: $backupPath" -ForegroundColor Green
} else {
    Write-Host "✓ Backup já existe, pulando..." -ForegroundColor Green
}

# ========================================
# 2. Modificar NEXTCLOUD.cmake
# ========================================
Write-Host "`n[2/4] Aplicando configurações Solustec..." -ForegroundColor Yellow

$cmakeFile = "$nextcloudPath\NEXTCLOUD.cmake"
$content = Get-Content $cmakeFile -Raw

# Alterar nome da aplicação
$content = $content -replace 'set\(\s*APPLICATION_NAME\s+"Nextcloud"\s*\)', 'set( APPLICATION_NAME       "Nextcloud - Solustec" )'

# Alterar vendor
$content = $content -replace 'set\(\s*APPLICATION_VENDOR\s+"Nextcloud GmbH"\s*\)', 'set( APPLICATION_VENDOR     "Solustec" )'

# Alterar URL de update para Solustec
$content = $content -replace 'set\(\s*APPLICATION_UPDATE_URL\s+"https://updates\.nextcloud\.org/client/"\s*CACHE STRING "[^"]*"\s*\)', 'set( APPLICATION_UPDATE_URL "https://solustec.info/instalador" CACHE STRING "URL for updater" )'

# Salvar alterações
Set-Content $cmakeFile -Value $content -NoNewline

Write-Host "✓ Configurações aplicadas:" -ForegroundColor Green
Write-Host "  - Nome: Nextcloud - Solustec" -ForegroundColor White
Write-Host "  - Vendor: Solustec" -ForegroundColor White
Write-Host "  - Update URL: https://solustec.info/instalador" -ForegroundColor White

# ========================================
# 3. Verificar pasta theme customizado
# ========================================
Write-Host "`n[3/4] Verificando arquivos de branding..." -ForegroundColor Yellow

$themeSource = "c:\Users\Admin\Desktop\desktop\nextcloud-custom\theme"
$themeDest = "$nextcloudPath\theme"

if (Test-Path $themeSource) {
    Write-Host "✓ Encontrado pasta de branding customizado" -ForegroundColor Green
    
    # Copiar logos/ícones customizados se existirem
    $customIcons = Get-ChildItem $themeSource -Recurse -Include "*.png","*.svg" -ErrorAction SilentlyContinue
    if ($customIcons.Count -gt 0) {
        Write-Host "  Copiando $($customIcons.Count) arquivo(s) de branding..." -ForegroundColor Yellow
        foreach ($icon in $customIcons) {
            $relativePath = $icon.FullName.Substring($themeSource.Length + 1)
            $destPath = Join-Path $themeDest $relativePath
            $destDir = Split-Path $destPath -Parent
            if (-not (Test-Path $destDir)) {
                New-Item -ItemType Directory -Path $destDir -Force | Out-Null
            }
            Copy-Item $icon.FullName $destPath -Force
            Write-Host "    → $relativePath" -ForegroundColor Gray
        }
        Write-Host "  ✓ Arquivos de branding copiados" -ForegroundColor Green
    } else {
        Write-Host "  ⚠ Nenhum arquivo customizado encontrado em theme/" -ForegroundColor Yellow
        Write-Host "    Usando tema padrão Nextcloud" -ForegroundColor Gray
    }
} else {
    Write-Host "  ⚠ Pasta theme customizado não encontrada" -ForegroundColor Yellow
    Write-Host "    Usando tema padrão Nextcloud" -ForegroundColor Gray
}

# ========================================
# 4. Limpar build anterior
# ========================================
Write-Host "`n[4/4] Preparando para recompilação..." -ForegroundColor Yellow

$buildPath = "$nextcloudPath\build"
if (Test-Path $buildPath) {
    Write-Host "  Limpando cache do CMake..." -ForegroundColor Yellow
    Remove-Item "$buildPath\CMakeCache.txt" -Force -ErrorAction SilentlyContinue
    Remove-Item "$buildPath\config.h" -Force -ErrorAction SilentlyContinue
    Write-Host "  ✓ Cache limpo" -ForegroundColor Green
}

# ========================================
# Resumo
# ========================================
Write-Host "`n========================================" -ForegroundColor Green
Write-Host "✓ CUSTOMIZAÇÃO SOLUSTEC APLICADA!" -ForegroundColor Green
Write-Host "========================================`n" -ForegroundColor Green

Write-Host "Próximos passos:" -ForegroundColor Cyan
Write-Host "1. Execute: cd C:\nextcloud-desktop\build" -ForegroundColor White
Write-Host "2. Reconfigure: cmake .." -ForegroundColor White
Write-Host "3. Recompile: cmake --build . --config Release" -ForegroundColor White
Write-Host ""
Write-Host "As alteracoes aplicadas:" -ForegroundColor Yellow
Write-Host "- Nome da aplicacao: Nextcloud - Solustec" -ForegroundColor White
Write-Host "- Vendor: Solustec" -ForegroundColor White
Write-Host "- URL de update: https://solustec.info/instalador" -ForegroundColor White
Write-Host ""
