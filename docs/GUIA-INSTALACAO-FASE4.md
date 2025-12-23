# 🟦 Fase 4: Empacotamento e Distribuição - Nextcloud Solustec

## Objetivo
Criar um instalador MSI ou pacote ZIP para distribuir o Nextcloud Desktop customizado com branding Solustec.

---

## Opções de Empacotamento

### Opção 1: Pacote ZIP (Mais Simples)
Criar um arquivo ZIP com todos os executáveis e DLLs para distribuição manual.

### Opção 2: Instalador NSIS (Recomendado)
Usar o NSIS (Nullsoft Scriptable Install System) para criar um instalador .exe profissional.

### Opção 3: Instalador MSI (Avançado)
Usar WiX Toolset para criar um instalador .msi nativo do Windows.

---

## Opção 1: Pacote ZIP

### Passo 1: Preparar pasta de distribuição
```powershell
cd C:\Users\Admin\Desktop\desktop\nextcloud-custom\scripts
.\07-criar-pacote-zip.ps1
```

O script criará:
- `C:\nextcloud-desktop\dist\NextcloudSolustec-3.14.3-win64.zip`
- Contendo: executável, DLLs, plugins, ícones e README

### Vantagens:
- ✅ Simples e rápido
- ✅ Não requer instalação
- ✅ Portátil (pode rodar de qualquer pasta)

### Desvantagens:
- ❌ Usuário precisa descompactar manualmente
- ❌ Sem integração com menu iniciar ou área de trabalho

---

## Opção 2: Instalador NSIS (Recomendado)

### Pré-requisitos:
1. **Instalar NSIS:**
   ```powershell
   winget install NSIS.NSIS
   # ou baixe em: https://nsis.sourceforge.io/Download
   ```

### Passo 1: Preparar arquivos
```powershell
cd C:\Users\Admin\Desktop\desktop\nextcloud-custom\scripts
.\08-preparar-instalador-nsis.ps1
```

### Passo 2: Compilar o instalador
```powershell
cd C:\nextcloud-desktop\installer
makensis nextcloud-solustec-installer.nsi
```

### Resultado:
- `NextcloudSolustec-3.14.3-Setup.exe` (~80-100MB)

### Recursos do instalador:
- ✅ Instalação em `C:\Program Files\Nextcloud Solustec`
- ✅ Atalhos no Menu Iniciar e Área de Trabalho
- ✅ Desinstalador integrado
- ✅ Detecção de instalações anteriores
- ✅ Execução automática no startup (opcional)

---

## Opção 3: Instalador MSI com WiX

### Pré-requisitos:
1. **Instalar WiX Toolset:**
   ```powershell
   winget install WiX.Toolset
   # ou baixe em: https://wixtoolset.org/
   ```

### Passo 1: Gerar arquivos WiX
```powershell
cd C:\Users\Admin\Desktop\desktop\nextcloud-custom\scripts
.\09-preparar-instalador-wix.ps1
```

### Passo 2: Compilar o MSI
```powershell
cd C:\nextcloud-desktop\installer\wix
candle.exe nextcloud-solustec.wxs
light.exe -ext WixUIExtension -out NextcloudSolustec-3.14.3.msi nextcloud-solustec.wixobj
```

### Resultado:
- `NextcloudSolustec-3.14.3.msi` (~80-100MB)

### Recursos:
- ✅ Instalador nativo Windows
- ✅ Integração com GPO (Group Policy)
- ✅ Silent install suportado
- ✅ Upgrade automático de versões anteriores
- ✅ Remoção limpa via Painel de Controle

---

## Personalização Avançada

### 1. Adicionar ícone customizado ao instalador
Substitua o ícone padrão:
```powershell
Copy-Item "C:\Users\Admin\Desktop\desktop\nextcloud-custom\theme\Nextcloud.ico" `
          -Destination "C:\nextcloud-desktop\installer\app-icon.ico"
```

### 2. Incluir documentação
```powershell
Copy-Item "C:\Users\Admin\Desktop\desktop\nextcloud-custom\docs\*" `
          -Destination "C:\nextcloud-desktop\dist\docs\" -Recurse
```

### 3. Adicionar licença
Crie um arquivo `LICENSE.txt` com os termos de uso e inclua no pacote.

---

## Testes Recomendados

### 1. Testar em máquina limpa (VM)
- Windows 10/11 sem Visual Studio ou Qt instalado
- Instalar o pacote/instalador
- Verificar se todas as DLLs estão presentes
- Testar funcionalidades básicas:
  - Login
  - Sincronização
  - Upload/Download de arquivos
  - Configurações

### 2. Verificar assinatura digital (opcional)
Para distribuição profissional, assine o executável:
```powershell
signtool sign /f "seu-certificado.pfx" /p "senha" /tr http://timestamp.digicert.com `
             "C:\nextcloud-desktop\dist\nextcloud.exe"
```

---

## Distribuição

### Upload para servidor
```powershell
# Exemplo: copiar para servidor web
Copy-Item "C:\nextcloud-desktop\dist\NextcloudSolustec-3.14.3-Setup.exe" `
          -Destination "\\servidor\compartilhamento\instaladores\"
```

### Hospedagem
Coloque o instalador em:
- `https://solustec.info/instalador/NextcloudSolustec-3.14.3-Setup.exe`
- Configure o servidor web para permitir downloads diretos

### Atualização automática
Se o `APPLICATION_UPDATE_URL` estiver configurado, o cliente irá buscar atualizações em:
- `https://solustec.info/instalador/` (arquivo de metadados necessário)

---

## Próximos Passos

1. ✅ Escolher opção de empacotamento (ZIP, NSIS ou MSI)
2. ✅ Executar o script correspondente
3. ✅ Testar em máquina virtual limpa
4. ✅ Assinar digitalmente (opcional mas recomendado)
5. ✅ Hospedar em servidor web
6. ✅ Distribuir aos usuários

---

## Troubleshooting

### Problema: "NSIS não encontrado"
**Solução:** Adicione NSIS ao PATH:
```powershell
$env:Path += ";C:\Program Files (x86)\NSIS"
```

### Problema: "WiX não encontrado"
**Solução:** Adicione WiX ao PATH:
```powershell
$env:Path += ";C:\Program Files (x86)\WiX Toolset v3.14\bin"
```

### Problema: Instalador muito grande
**Solução:** Use compressão LZMA no NSIS:
```nsis
SetCompressor /SOLID lzma
SetCompressorDictSize 64
```

---

**Contato Solustec:** suporte@solustec.info

**Guia gerado automaticamente - Fase 4**
