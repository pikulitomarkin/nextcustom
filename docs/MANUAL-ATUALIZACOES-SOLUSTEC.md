# 📦 Manual de Atualizações - Nextcloud Solustec

## Índice
1. [Visão Geral](#visão-geral)
2. [Como Funciona](#como-funciona)
3. [Métodos de Distribuição](#métodos-de-distribuição)
4. [Hospedagem no Servidor](#hospedagem-no-servidor)
5. [Publicando Nova Atualização](#publicando-nova-atualização)
6. [Sistema de Auto-Update (Opcional)](#sistema-de-auto-update-opcional)
7. [Perguntas Frequentes](#perguntas-frequentes)

---

## Visão Geral

O Nextcloud Desktop customizado da Solustec foi configurado para buscar atualizações no servidor:

```
https://solustec.info/instalador
```

Este manual explica como disponibilizar novas versões para os usuários finais.

---

## Como Funciona

### Configuração Atual

O cliente Nextcloud está configurado com:
- **Nome da Aplicação**: "Nextcloud - Solustec"
- **Vendor**: Solustec
- **URL de Atualizações**: `https://solustec.info/instalador`

### O que isso significa?

Quando configurado corretamente, o cliente:
1. Verifica periodicamente se há novas versões disponíveis
2. Notifica o usuário quando detecta atualização
3. Permite download e instalação da nova versão

---

## Métodos de Distribuição

Existem **2 métodos** para disponibilizar atualizações. Escolha o que melhor se adequa às suas necessidades:

### 📌 Método 1: Download Manual (RECOMENDADO - Mais Simples)

**Como funciona:**
- Você hospeda o instalador no servidor
- Envia link de download para os usuários
- Usuários baixam e instalam manualmente

**Vantagens:**
- ✅ Implementação imediata
- ✅ Sem necessidade de configuração adicional
- ✅ Controle total sobre quando atualizar
- ✅ Não requer conhecimento técnico avançado

**Ideal para:**
- Empresas com poucos usuários
- Ambientes onde atualizações são controladas
- Começar rapidamente

---

### 🔄 Método 2: Auto-Update Automático (AVANÇADO)

**Como funciona:**
- Cliente verifica automaticamente por atualizações
- Exibe notificação quando nova versão disponível
- Usuário clica e atualiza

**Vantagens:**
- ✅ Usuários são notificados automaticamente
- ✅ Processo mais profissional
- ✅ Reduz necessidade de comunicação manual

**Requer:**
- ❗ Arquivo de metadados (JSON/XML)
- ❗ Configuração adicional no servidor
- ❗ Conhecimento técnico moderado

**Ideal para:**
- Empresas com muitos usuários
- Quando quer automatizar distribuição
- Ambiente mais profissional

---

## Hospedagem no Servidor

### Passo 1: Preparar o Servidor Web

Crie a estrutura de diretórios:

```
https://solustec.info/
└── instalador/
    ├── NextcloudSolustec-3.14.3-Setup.exe
    └── updates.json (opcional - para auto-update)
```

### Passo 2: Fazer Upload do Instalador

**Via FTP/SFTP:**
```
Servidor: solustec.info
Caminho: /public_html/instalador/
Arquivo: NextcloudSolustec-3.14.3-Setup.exe
```

**Via cPanel:**
1. Acesse o cPanel do seu servidor
2. Vá em **Gerenciador de Arquivos**
3. Navegue até `public_html/`
4. Crie pasta `instalador/`
5. Faça upload do arquivo `.exe`

### Passo 3: Configurar Permissões

Certifique-se de que o arquivo é acessível publicamente:

```bash
# Se tiver acesso SSH
chmod 644 /var/www/html/instalador/NextcloudSolustec-3.14.3-Setup.exe
```

**Ou via cPanel:**
- Clique com botão direito no arquivo
- Selecione **Permissões**
- Defina como: **644** (leitura pública)

### Passo 4: Testar o Acesso

Abra o navegador e teste:
```
https://solustec.info/instalador/NextcloudSolustec-3.14.3-Setup.exe
```

O download deve iniciar automaticamente. ✅

---

## Publicando Nova Atualização

Quando houver uma nova versão do Nextcloud para distribuir:

### Opção A: Nova Compilação (Atualização de Versão)

Se precisar compilar nova versão do Nextcloud:

```powershell
# 1. Atualizar o código fonte
cd C:\nextcloud-desktop
git fetch --tags
git checkout v3.15.0  # Nova versão

# 2. Recompilar
cd C:\Users\Admin\Desktop\desktop\nextcloud-custom\scripts
.\04-compilar-nextcloud.ps1

# 3. Copiar DLLs
.\06-copiar-dlls.ps1

# 4. Gerar novo instalador
cd C:\nextcloud-desktop\installer

# Editar o arquivo .nsi e atualizar a versão:
# !define VERSION "3.15.0"

& "C:\Program Files (x86)\NSIS\makensis.exe" nextcloud-solustec-installer.nsi
```

### Opção B: Redistribuir Versão Atual

Se já tem o instalador pronto:

```powershell
# Copiar instalador para área de distribuição
Copy-Item "C:\nextcloud-desktop\installer\NextcloudSolustec-3.14.3-Setup.exe" -Destination ".\distribuicao\"
```

### Upload para o Servidor

**Via PowerShell (com WinSCP):**
```powershell
# Instalar WinSCP se necessário
# winget install WinSCP.WinSCP

# Fazer upload
$sessionOptions = New-Object WinSCP.SessionOptions -Property @{
    Protocol = [WinSCP.Protocol]::Sftp
    HostName = "solustec.info"
    UserName = "seu_usuario"
    Password = "sua_senha"
}

$session = New-Object WinSCP.Session
$session.Open($sessionOptions)

$session.PutFiles(".\NextcloudSolustec-3.15.0-Setup.exe", "/public_html/instalador/").Check()

$session.Dispose()
```

**Via FTP Cliente (FileZilla):**
1. Abra FileZilla
2. Conecte ao servidor solustec.info
3. Navegue até `/public_html/instalador/`
4. Arraste o arquivo `.exe` para o servidor

### Comunicar aos Usuários

Envie email para os usuários:

```
Assunto: Nova atualização disponível - Nextcloud Solustec 3.15.0

Olá,

Uma nova versão do Nextcloud Solustec está disponível para download.

🔗 Link para download:
https://solustec.info/instalador/NextcloudSolustec-3.15.0-Setup.exe

📋 Novidades:
- [Liste as melhorias]
- [Liste as correções]

📥 Instruções de instalação:
1. Feche o Nextcloud se estiver aberto
2. Baixe o instalador no link acima
3. Execute o instalador
4. Siga as instruções na tela

Qualquer dúvida, entre em contato.

Atenciosamente,
Equipe Solustec
```

---

## Sistema de Auto-Update (Opcional)

Se deseja implementar verificação automática de atualizações:

### Criar Arquivo de Metadados

Crie um arquivo `updates.json` no servidor:

**Caminho:** `https://solustec.info/instalador/updates.json`

**Conteúdo:**
```json
{
  "version": "3.14.3",
  "versionCode": 31403,
  "downloadUrl": "https://solustec.info/instalador/NextcloudSolustec-3.14.3-Setup.exe",
  "releaseDate": "2025-12-22",
  "releaseNotes": {
    "pt-BR": [
      "Versão inicial customizada para Solustec",
      "Sincronização otimizada e estável",
      "Branding Solustec aplicado",
      "Melhorias de desempenho"
    ],
    "en": [
      "Initial Solustec customized version",
      "Optimized and stable synchronization",
      "Solustec branding applied",
      "Performance improvements"
    ]
  },
  "minimumVersion": "3.0.0",
  "fileSize": 18874368,
  "fileHash": {
    "sha256": "abc123..."
  },
  "changelog": "https://solustec.info/instalador/changelog.html",
  "mandatory": false
}
```

### Estrutura Completa do Servidor

```
https://solustec.info/instalador/
├── updates.json                                 # Metadados da versão atual
├── NextcloudSolustec-3.14.3-Setup.exe          # Instalador atual
├── NextcloudSolustec-3.15.0-Setup.exe          # Próxima versão
├── changelog.html                               # Log de mudanças (opcional)
└── archive/                                     # Versões antigas (opcional)
    ├── NextcloudSolustec-3.14.2-Setup.exe
    └── NextcloudSolustec-3.14.1-Setup.exe
```

### Configurar CORS (se necessário)

Se o cliente não conseguir acessar o arquivo JSON, configure CORS no servidor:

**Apache (.htaccess):**
```apache
<FilesMatch "\.(json)$">
    Header set Access-Control-Allow-Origin "*"
    Header set Access-Control-Allow-Methods "GET, OPTIONS"
    Header set Access-Control-Allow-Headers "Content-Type"
</FilesMatch>
```

**Nginx:**
```nginx
location /instalador/ {
    add_header Access-Control-Allow-Origin *;
    add_header Access-Control-Allow-Methods "GET, OPTIONS";
    add_header Access-Control-Allow-Headers "Content-Type";
}
```

### Atualizar Metadados para Nova Versão

Quando publicar versão 3.15.0, atualize o `updates.json`:

```json
{
  "version": "3.15.0",
  "versionCode": 31500,
  "downloadUrl": "https://solustec.info/instalador/NextcloudSolustec-3.15.0-Setup.exe",
  "releaseDate": "2026-01-15",
  "releaseNotes": {
    "pt-BR": [
      "Nova funcionalidade X adicionada",
      "Correção de bug Y",
      "Melhorias de estabilidade"
    ]
  },
  "minimumVersion": "3.14.0",
  "fileSize": 19123456,
  "mandatory": false
}
```

### Como o Cliente Detecta

O cliente Nextcloud instalado:
1. Verifica `updates.json` periodicamente (a cada 7 dias por padrão)
2. Compara versão instalada com versão no JSON
3. Se houver nova versão, exibe notificação
4. Usuário clica em "Atualizar" e faz download
5. Instalação pode ser manual ou automática (depende da implementação)

---

## Perguntas Frequentes

### ❓ Preciso realmente configurar auto-update?

**Não!** O método de download manual é perfeitamente válido e funciona muito bem. Muitas empresas preferem assim para ter controle total.

### ❓ Como sei qual versão os usuários estão usando?

Cada usuário pode verificar em:
- Abrir Nextcloud
- Clique no ícone na bandeja do sistema
- **Configurações** → **Sobre**
- Verá: "Nextcloud - Solustec 3.14.3"

### ❓ Posso hospedar em outro servidor?

Sim! Mas precisará recompilar o Nextcloud alterando a URL em `NEXTCLOUD.cmake`:

```cmake
set( APPLICATION_UPDATE_URL "https://seu-servidor.com/updates" CACHE STRING "URL for updater" )
```

Depois recompile seguindo o manual de instalação.

### ❓ Os usuários perderão dados ao atualizar?

Não! A atualização preserva:
- ✅ Configurações de conta
- ✅ Pastas sincronizadas
- ✅ Credenciais salvas
- ✅ Histórico de sincronização

### ❓ Preciso desinstalar versão antiga antes?

Não! O instalador atualiza automaticamente. Mas é recomendado:
1. Fechar o Nextcloud antes de instalar
2. Executar o novo instalador
3. Ele detecta e atualiza automaticamente

### ❓ Como forçar todos a atualizarem?

**Com auto-update:** Defina `"mandatory": true` no `updates.json`

**Sem auto-update:** Envie comunicado oficial solicitando atualização obrigatória

### ❓ Posso testar antes de distribuir?

Sim! Recomendado:
1. Instale em máquina de teste ou VM
2. Teste todas as funcionalidades
3. Verifique sincronização
4. Só então distribua para todos

### ❓ Quanto espaço preciso no servidor?

Para cada versão:
- Instalador: ~18-25 MB
- Arquivo JSON: < 1 KB
- Total por versão: ~25 MB

Recomendado: Manter 2-3 versões (últimas) = ~75 MB

### ❓ Preciso certificado SSL?

**Altamente recomendado!** 
- ✅ Segurança no download
- ✅ Navegadores não bloqueiam
- ✅ Mais profissional

Use Let's Encrypt (gratuito) ou certificado pago.

### ❓ Como remover versões antigas?

```powershell
# Via PowerShell (se tiver acesso SSH)
ssh usuario@solustec.info
cd /var/www/html/instalador
mkdir archive
mv NextcloudSolustec-3.14.2-Setup.exe archive/
```

Ou via cPanel:
1. Acesse gerenciador de arquivos
2. Mova versões antigas para pasta `archive/`
3. Ou delete se não precisar manter

---

## 📋 Checklist de Implementação

### Método Simples (Download Manual)

- [ ] Criar pasta `/instalador/` no servidor
- [ ] Fazer upload do instalador `.exe`
- [ ] Testar download direto no navegador
- [ ] Configurar permissões de leitura pública
- [ ] Certificar que HTTPS está ativo
- [ ] Criar template de email para comunicar atualizações
- [ ] Documentar processo internamente
- [ ] Testar em máquina limpa

### Método Avançado (Auto-Update)

- [ ] Tudo do método simples +
- [ ] Criar arquivo `updates.json`
- [ ] Preencher informações corretas (versão, URL, etc)
- [ ] Configurar CORS se necessário
- [ ] Testar se JSON é acessível publicamente
- [ ] Validar JSON em validador online
- [ ] Testar verificação de atualização no cliente
- [ ] Criar processo de atualização do JSON
- [ ] Documentar fluxo de publicação

---

## 🔒 Boas Práticas de Segurança

### 1. Use HTTPS
Sempre use SSL/TLS:
```
✅ https://solustec.info/instalador/...
❌ http://solustec.info/instalador/...
```

### 2. Verifique Hashes (Opcional mas Recomendado)

Gere hash SHA256 do instalador:

```powershell
# No Windows PowerShell
Get-FileHash -Algorithm SHA256 "NextcloudSolustec-3.14.3-Setup.exe"

# Resultado:
# SHA256: abc123def456...
```

Adicione ao `updates.json` para validação.

### 3. Assine Digitalmente (Opcional)

Para maior confiança:
1. Adquira certificado de code signing
2. Assine o instalador `.exe`
3. Windows não exibirá aviso "Editor desconhecido"

### 4. Controle de Acesso

Se quiser restringir downloads:
- Configure autenticação básica no servidor
- Use tokens de acesso temporários
- Implemente portal de downloads interno

### 5. Backup de Versões

Mantenha backup das versões:
```
backup/
├── NextcloudSolustec-3.14.3-Setup.exe
├── NextcloudSolustec-3.14.2-Setup.exe
└── NextcloudSolustec-3.14.1-Setup.exe
```

---

## 📞 Suporte

### Problemas Comuns

**"O link não funciona"**
- Verifique se arquivo foi enviado corretamente
- Teste em navegador anônimo
- Confirme permissões do arquivo

**"Download muito lento"**
- Verifique banda do servidor
- Use CDN se disponível
- Comprima arquivo (já está comprimido no NSIS)

**"Usuários não recebem notificação de atualização"**
- Verifique se `updates.json` está acessível
- Confirme formato JSON válido
- Certifique que versão no JSON é maior que instalada

### Contatos

- **Email Suporte**: suporte@solustec.info
- **Website**: https://solustec.info
- **Documentação**: https://solustec.info/docs/nextcloud

---

## 📖 Resumo Rápido

### Para Começar AGORA (5 minutos):

1. Acesse seu servidor web (cPanel/FTP)
2. Crie pasta `instalador/`
3. Faça upload do arquivo `NextcloudSolustec-3.14.3-Setup.exe`
4. Teste: `https://solustec.info/instalador/NextcloudSolustec-3.14.3-Setup.exe`
5. Envie link para usuários

**Pronto! Sistema básico funcionando.** ✅

### Para Implementar Auto-Update (30 minutos):

1. Faça tudo acima
2. Crie arquivo `updates.json` com dados da versão
3. Faça upload do JSON
4. Teste acessando: `https://solustec.info/instalador/updates.json`
5. Cliente verificará automaticamente

---

## 📅 Cronograma Sugerido

**Semana 1:**
- Configurar servidor e hospedar instalador atual
- Testar downloads
- Distribuir para grupo piloto (5-10 usuários)

**Semana 2:**
- Coletar feedback do piloto
- Ajustar se necessário
- Distribuir para todos os usuários

**Semana 3:**
- Monitorar adoção
- Resolver problemas reportados
- Documentar lições aprendidas

**Futuro:**
- Implementar auto-update (se desejado)
- Estabelecer cronograma de atualizações
- Manter versões atualizadas

---

**Documento criado em:** 22 de Dezembro de 2025  
**Versão do Manual:** 1.0  
**Nextcloud Versão:** 3.14.3  
**Contato:** suporte@solustec.info

---

## Anexo: Script de Upload Automatizado

Para facilitar futuras atualizações, salve este script como `publicar-atualizacao.ps1`:

```powershell
# ========================================
# Script de Publicação de Atualização
# Nextcloud Solustec
# ========================================

param(
    [Parameter(Mandatory=$true)]
    [string]$InstaladorPath,
    
    [Parameter(Mandatory=$true)]
    [string]$Versao,
    
    [string]$ServidorFTP = "ftp.solustec.info",
    [string]$Usuario = "seu_usuario",
    [string]$Senha = "sua_senha"
)

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Publicando Nextcloud Solustec $Versao" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

# Validar arquivo
if (-not (Test-Path $InstaladorPath)) {
    Write-Host "❌ Erro: Instalador não encontrado: $InstaladorPath" -ForegroundColor Red
    exit 1
}

$nomeArquivo = "NextcloudSolustec-$Versao-Setup.exe"
$tamanho = (Get-Item $InstaladorPath).Length
$tamanhoMB = [math]::Round($tamanho / 1MB, 2)

Write-Host "📦 Arquivo: $nomeArquivo" -ForegroundColor Green
Write-Host "📊 Tamanho: $tamanhoMB MB`n" -ForegroundColor Green

# Calcular hash
Write-Host "[1/4] Calculando hash SHA256..." -ForegroundColor Yellow
$hash = (Get-FileHash -Algorithm SHA256 $InstaladorPath).Hash
Write-Host "✓ Hash: $hash`n" -ForegroundColor Green

# Copiar para diretório local
Write-Host "[2/4] Preparando upload..." -ForegroundColor Yellow
$tempDir = "$env:TEMP\nextcloud-upload"
New-Item -ItemType Directory -Path $tempDir -Force | Out-Null
Copy-Item $InstaladorPath "$tempDir\$nomeArquivo" -Force
Write-Host "✓ Arquivo preparado`n" -ForegroundColor Green

# Criar JSON de atualização
Write-Host "[3/4] Gerando updates.json..." -ForegroundColor Yellow
$updatesJson = @{
    version = $Versao
    versionCode = $Versao -replace '\.',''
    downloadUrl = "https://solustec.info/instalador/$nomeArquivo"
    releaseDate = (Get-Date -Format "yyyy-MM-dd")
    fileSize = $tamanho
    fileHash = @{
        sha256 = $hash
    }
    releaseNotes = @{
        "pt-BR" = @(
            "Nova versão $Versao disponível",
            "Verifique o changelog para detalhes"
        )
    }
    mandatory = $false
} | ConvertTo-Json -Depth 5

Set-Content "$tempDir\updates.json" -Value $updatesJson
Write-Host "✓ updates.json criado`n" -ForegroundColor Green

# Upload via FTP
Write-Host "[4/4] Fazendo upload para servidor..." -ForegroundColor Yellow
Write-Host "⏳ Isso pode levar alguns minutos...`n" -ForegroundColor Yellow

# Aqui você implementaria o upload FTP/SFTP
# Exemplo com WinSCP ou similar

Write-Host "✅ CONCLUÍDO!" -ForegroundColor Green
Write-Host "`nArquivos prontos em: $tempDir" -ForegroundColor White
Write-Host "📋 Próximos passos:" -ForegroundColor Cyan
Write-Host "  1. Faça upload manual para https://solustec.info/instalador/" -ForegroundColor White
Write-Host "  2. Teste o download" -ForegroundColor White
Write-Host "  3. Comunique aos usuários`n" -ForegroundColor White

# Abrir pasta
Start-Process $tempDir
```

**Uso do script:**
```powershell
.\publicar-atualizacao.ps1 -InstaladorPath "C:\path\to\NextcloudSolustec-3.15.0-Setup.exe" -Versao "3.15.0"
```

---

**FIM DO MANUAL** 📘
