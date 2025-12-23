# Script para criar pacote ZIP do Nextcloud Desktop Solustec
# Data: 21/12/2025

Write-Host "=====================================" -ForegroundColor Cyan
Write-Host "  Criar Pacote ZIP - Solustec       " -ForegroundColor Cyan
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host ""

$version = "3.14.3"
$buildPath = "C:\nextcloud-desktop\build\bin\Release"
$distPath = "C:\nextcloud-desktop\dist"
$packageName = "NextcloudSolustec-$version-win64"
$packagePath = Join-Path $distPath $packageName

# Criar pasta de distribuição
if (Test-Path $distPath) {
    Write-Host "Limpando pasta de distribuição existente..." -ForegroundColor Yellow
    Remove-Item $distPath -Recurse -Force
}

New-Item -ItemType Directory -Path $packagePath -Force | Out-Null
Write-Host "✓ Pasta de distribuição criada: $packagePath" -ForegroundColor Green

# Copiar executável principal
Write-Host ""
Write-Host "Copiando executável principal..." -ForegroundColor Green
Copy-Item "$buildPath\nextcloud.exe" -Destination $packagePath -Force
Write-Host "✓ nextcloud.exe" -ForegroundColor Gray

# Copiar DLLs do Nextcloud
Write-Host ""
Write-Host "Copiando DLLs do Nextcloud..." -ForegroundColor Green
$nextcloudDlls = Get-ChildItem "$buildPath\*.dll" -Include "nextcloud*.dll", "NC*.dll", "CfApi*.dll"
foreach ($dll in $nextcloudDlls) {
    Copy-Item $dll.FullName -Destination $packagePath -Force
    Write-Host "✓ $($dll.Name)" -ForegroundColor Gray
}

# Copiar DLLs de dependências
Write-Host ""
Write-Host "Copiando DLLs de dependências..." -ForegroundColor Green
$depDlls = Get-ChildItem "$buildPath\*.dll" -Exclude "nextcloud*.dll", "NC*.dll", "CfApi*.dll"
foreach ($dll in $depDlls) {
    Copy-Item $dll.FullName -Destination $packagePath -Force
    Write-Host "✓ $($dll.Name)" -ForegroundColor Gray
}

# Copiar plugins do Qt
Write-Host ""
Write-Host "Copiando plugins do Qt..." -ForegroundColor Green
$pluginFolders = @("platforms", "styles", "imageformats", "iconengines", "sqldrivers")
foreach ($folder in $pluginFolders) {
    $sourcePath = Join-Path $buildPath $folder
    if (Test-Path $sourcePath) {
        $destPath = Join-Path $packagePath $folder
        Copy-Item $sourcePath -Destination $destPath -Recurse -Force
        Write-Host "✓ $folder/" -ForegroundColor Gray
    }
}

# Criar README
Write-Host ""
Write-Host "Criando README.txt..." -ForegroundColor Green
$readmeContent = @"
=====================================
 Nextcloud Desktop - Solustec
 Versão: $version
=====================================

INSTALAÇÃO:
1. Extraia todos os arquivos para uma pasta de sua escolha
   Exemplo: C:\Program Files\Nextcloud Solustec

2. Execute nextcloud.exe

3. Configure sua conta Nextcloud

REQUISITOS:
- Windows 10/11 64 bits
- Conexão com internet
- Servidor Nextcloud configurado

SUPORTE:
Email: suporte@solustec.info
Web: https://solustec.info

VERSÃO: $version
DATA: $(Get-Date -Format 'dd/MM/yyyy')

=====================================
(c) 2025 Solustec - Todos os direitos reservados
"@

$readmeContent | Out-File -FilePath (Join-Path $packagePath "README.txt") -Encoding UTF8
Write-Host "✓ README.txt criado" -ForegroundColor Gray

# Criar script de inicialização opcional
Write-Host ""
Write-Host "Criando script de inicialização..." -ForegroundColor Green
$startScript = @"
@echo off
echo =====================================
echo  Nextcloud Desktop - Solustec
echo =====================================
echo.
echo Iniciando Nextcloud Desktop...
start "" "%~dp0nextcloud.exe"
"@

$startScript | Out-File -FilePath (Join-Path $packagePath "Iniciar-Nextcloud.bat") -Encoding ASCII
Write-Host "✓ Iniciar-Nextcloud.bat criado" -ForegroundColor Gray

# Criar arquivo ZIP
Write-Host ""
Write-Host "Criando arquivo ZIP..." -ForegroundColor Green
$zipPath = Join-Path $distPath "$packageName.zip"

# Remover ZIP anterior se existir
if (Test-Path $zipPath) {
    Remove-Item $zipPath -Force
}

# Comprimir
Compress-Archive -Path $packagePath -DestinationPath $zipPath -CompressionLevel Optimal
Write-Host "✓ ZIP criado: $zipPath" -ForegroundColor Green

# Calcular tamanho
$zipSize = (Get-Item $zipPath).Length / 1MB
Write-Host ""
Write-Host "=====================================" -ForegroundColor Green
Write-Host "  Pacote ZIP criado com sucesso!    " -ForegroundColor Green
Write-Host "=====================================" -ForegroundColor Green
Write-Host ""
Write-Host "Arquivo: $zipPath" -ForegroundColor Cyan
Write-Host "Tamanho: $([math]::Round($zipSize, 2)) MB" -ForegroundColor Cyan
Write-Host ""
Write-Host "Próximos passos:" -ForegroundColor Yellow
Write-Host "1. Teste o ZIP em uma máquina virtual limpa" -ForegroundColor White
Write-Host "2. Hospede em https://solustec.info/instalador/" -ForegroundColor White
Write-Host "3. Distribua aos usuários" -ForegroundColor White
Write-Host ""
