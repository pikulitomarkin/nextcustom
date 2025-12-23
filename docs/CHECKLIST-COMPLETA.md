# ✅ Checklist Completa - Nextcloud Desktop Solustec

## Resumo Executivo
Este documento garante que todos os passos foram executados corretamente para compilar, customizar e distribuir o Nextcloud Desktop com branding Solustec.

---

## Fase 1: Preparação do Ambiente

### ✅ Pré-requisitos Instalados
- [ ] Windows 10/11 64 bits
- [ ] Visual Studio 2022 ou 2026 (com C++ Desktop Development)
- [ ] CMake 3.16+ (adicionado ao PATH)
- [ ] Git 2.x
- [ ] Qt 6.10.1 MSVC 2022 64-bit em `C:\Qt\6.10.1\msvc2022_64`
- [ ] vcpkg em `C:\vcpkg` (integrado com Visual Studio)
- [ ] NSIS instalado em `C:\Program Files (x86)\NSIS`
- [ ] Inkscape (para conversão de ícones SVG)

### ✅ Verificação do Ambiente
```powershell
cd C:\Users\Admin\Desktop\desktop\nextcloud-custom\scripts
.\01-verificar-ambiente.ps1
```
**Resultado esperado:** Todos os itens marcados como OK

---

## Fase 2: Compilação Vanilla

### ✅ Dependências via vcpkg
```powershell
.\02-instalar-dependencias-vcpkg.ps1
```
**Instalado:**
- [ ] openssl:x64-windows
- [ ] zlib:x64-windows
- [ ] sqlite3:x64-windows
- [ ] xz-utils:x64-windows (liblzma)

### ✅ Código-fonte do Nextcloud
```powershell
.\03-baixar-nextcloud.ps1
```
**Resultado:** `C:\nextcloud-desktop` com código-fonte 3.14.3

### ✅ Compilação Manual de QtKeychain
```powershell
cd C:\
git clone https://github.com/frankosterfeld/qtkeychain.git
cd qtkeychain\build
cmake -G "Visual Studio 18 2026" -A x64 -DCMAKE_PREFIX_PATH="C:\Qt\6.10.1\msvc2022_64" -DCMAKE_INSTALL_PREFIX="C:\qtkeychain-install" -DBUILD_SHARED_LIBS=ON ..
cmake --build . --config Release
cmake --install . --config Release
```
**Verificar:** `C:\qtkeychain-install\bin\qt6keychain.dll` existe

### ✅ Compilação Manual de KF6Archive
```powershell
cd C:\
git clone https://invent.kde.org/frameworks/karchive.git
cd karchive\build
cmake -G "Visual Studio 18 2026" -A x64 -DCMAKE_PREFIX_PATH="C:\Qt\6.10.1\msvc2022_64" -DCMAKE_INSTALL_PREFIX="C:\karchive-install" -DCMAKE_TOOLCHAIN_FILE=C:\vcpkg\scripts\buildsystems\vcpkg.cmake -DBUILD_SHARED_LIBS=ON ..
cmake --build . --config Release
cmake --install . --config Release
```
**Verificar:** `C:\karchive-install\bin\KF6Archive.dll` existe

### ✅ Compilação do Nextcloud Desktop
```powershell
cd C:\Users\Admin\Desktop\desktop\nextcloud-custom\scripts
.\04-compilar-nextcloud.ps1
```
**Resultado:** `C:\nextcloud-desktop\build\bin\Release\nextcloud.exe` (~5 MB)

### ✅ Copiar DLLs Necessárias
```powershell
.\06-copiar-dlls.ps1
```
**DLLs copiadas:**
- [ ] 17 DLLs do Qt (incluindo Qt6QmlMeta, Qt6QmlModels, Qt6QmlWorkerScript, Qt6OpenGL, Qt6Core5Compat)
- [ ] 6 DLLs do vcpkg (bz2, liblzma, zstd, sqlite3, zlib1, libcrypto-3-x64)
- [ ] 2 DLLs manuais (qt6keychain, KF6Archive)
- [ ] Plugins: platforms/, styles/, imageformats/

### ✅ Teste do Build Vanilla
```powershell
Start-Process "C:\nextcloud-desktop\build\bin\Release\nextcloud.exe"
```
**Verificar:** Aplicação abre sem erros de DLL faltando

---

## Fase 3: Customização Solustec

### ✅ Aplicar Branding
```powershell
.\05-aplicar-customizacao-solustec.ps1
```
**Configurações aplicadas:**
- [ ] APPLICATION_NAME = "Nextcloud - Solustec"
- [ ] APPLICATION_VENDOR = "Solustec"
- [ ] APPLICATION_UPDATE_URL = "https://solustec.info/instalador"
- [ ] BUILD_UPDATER desativado (auto-update OFF)

### ✅ Recompilar com Customizações
```powershell
cd C:\nextcloud-desktop\build
cmake -G "Visual Studio 18 2026" -A x64 -DCMAKE_PREFIX_PATH="C:\Qt\6.10.1\msvc2022_64;C:\qtkeychain-install;C:\karchive-install" -DCMAKE_TOOLCHAIN_FILE=C:\vcpkg\scripts\buildsystems\vcpkg.cmake -DCMAKE_BUILD_TYPE=Release -DBUILD_TESTING=OFF -DTOKEN_AUTH_ONLY=OFF -DBUILD_WITH_WEBENGINE=OFF ..
cmake --build . --config Release
```

### ✅ Copiar DLLs Novamente
```powershell
cd C:\Users\Admin\Desktop\desktop\nextcloud-custom\scripts
.\06-copiar-dlls.ps1
```

### ✅ Verificar Customizações
```powershell
Get-Content "C:\nextcloud-desktop\build\config.h" | Select-String -Pattern "APPLICATION_NAME|APPLICATION_VENDOR|APPLICATION_UPDATE"
```
**Resultado esperado:**
```
#define APPLICATION_NAME "Nextcloud - Solustec"
#define APPLICATION_VENDOR "Solustec"
#define APPLICATION_UPDATE_URL "https://solustec.info/instalador"
```

### ✅ Teste do Build Customizado
```powershell
Start-Process "C:\nextcloud-desktop\build\bin\Release\nextcloud.exe"
```
**Verificar:**
- [ ] Título da janela: "Nextcloud - Solustec"
- [ ] Funcionalidades básicas OK
- [ ] Sem erros de DLL

---

## Fase 4: Empacotamento e Distribuição

### ✅ Preparar Arquivos do Instalador
```powershell
cd C:\nextcloud-desktop\installer
New-Item -ItemType Directory -Path "files" -Force
Copy-Item "C:\nextcloud-desktop\build\bin\Release\*" -Destination "files\" -Recurse -Force
```

### ✅ Arquivos NSIS Criados
- [ ] `C:\nextcloud-desktop\installer\nextcloud-solustec-installer.nsi`
- [ ] `C:\nextcloud-desktop\installer\LICENSE.txt`
- [ ] `C:\nextcloud-desktop\installer\files\` (pasta com todos os arquivos)

### ✅ Compilar Instalador NSIS
```powershell
cd C:\nextcloud-desktop\installer
& "C:\Program Files (x86)\NSIS\makensis.exe" nextcloud-solustec-installer.nsi
```
**Resultado:** `NextcloudSolustec-3.14.3-Setup.exe` (~18 MB)

### ✅ Verificar Instalador
```powershell
Get-ChildItem "C:\nextcloud-desktop\installer\NextcloudSolustec-3.14.3-Setup.exe" | Select-Object Name, Length
```
**Tamanho esperado:** ~18-20 MB

### ✅ Testar Instalador
```powershell
Start-Process "C:\nextcloud-desktop\installer\NextcloudSolustec-3.14.3-Setup.exe"
```
**Verificar durante instalação:**
- [ ] Wizard em Português (BR)
- [ ] Página de licença exibida
- [ ] Instalação em `C:\Program Files\Nextcloud Solustec`
- [ ] Atalhos criados no Menu Iniciar e Área de Trabalho
- [ ] Aplicação executa após instalação
- [ ] Título: "Nextcloud - Solustec"

### ✅ Copiar para Workspace
```powershell
Copy-Item "C:\nextcloud-desktop\installer\NextcloudSolustec-3.14.3-Setup.exe" -Destination "C:\Users\Admin\Desktop\desktop\nextcloud-custom\"
```

---

## Testes Finais

### ✅ Teste em Máquina Limpa (Recomendado)
- [ ] Criar VM com Windows 10/11 limpo (sem Visual Studio, Qt, etc.)
- [ ] Executar `NextcloudSolustec-3.14.3-Setup.exe`
- [ ] Instalar normalmente
- [ ] Testar login no servidor Nextcloud
- [ ] Testar sincronização de arquivos
- [ ] Verificar se não há erros de DLL faltando

### ✅ Testes Funcionais
- [ ] Login com credenciais
- [ ] Sincronização de pastas
- [ ] Upload de arquivos
- [ ] Download de arquivos
- [ ] Compartilhamento
- [ ] Notificações
- [ ] Menu de contexto (clique direito em arquivos)
- [ ] Ícones de overlay (status de sincronização)

---

## Distribuição

### ✅ Hospedagem
- [ ] Upload para servidor web: `https://solustec.info/instalador/`
- [ ] Arquivo disponível: `NextcloudSolustec-3.14.3-Setup.exe`
- [ ] Testar download do servidor

### ✅ Documentação para Usuários
- [ ] Manual de instalação
- [ ] Guia de configuração
- [ ] FAQ / Troubleshooting
- [ ] Informações de suporte: suporte@solustec.info

---

## Arquivos Importantes no Workspace

### Scripts (nextcloud-custom/scripts/)
- [x] `01-verificar-ambiente.ps1` - Verificação de pré-requisitos
- [x] `02-instalar-dependencias-vcpkg.ps1` - Instalação via vcpkg
- [x] `03-baixar-nextcloud.ps1` - Download do código-fonte
- [x] `04-compilar-nextcloud.ps1` - Compilação inicial
- [x] `05-aplicar-customizacao-solustec.ps1` - Branding Solustec
- [x] `06-copiar-dlls.ps1` - Cópia automática de DLLs
- [x] `07-criar-pacote-zip.ps1` - Alternativa: pacote ZIP
- [x] `adicionar-vcpkg-path.ps1` - Configurar PATH do vcpkg

### Documentação (nextcloud-custom/docs/)
- [x] `MANUAL-INSTALACAO-SOLUSTEC.md` - Manual completo
- [x] `GUIA-INSTALACAO-FASE1.md` - Preparação do ambiente
- [x] `GUIA-INSTALACAO-FASE4.md` - Empacotamento
- [x] `CHECKLIST-COMPLETA.md` - Este documento
- [x] `QT6-SVG-INSTALACAO.md` - Instalação do Qt6 SVG

### Instalador Final
- [x] `NextcloudSolustec-3.14.3-Setup.exe` - Instalador pronto para distribuição

---

## Troubleshooting Rápido

### Problema: DLLs faltando ao executar
**Solução:**
```powershell
cd C:\Users\Admin\Desktop\desktop\nextcloud-custom\scripts
.\06-copiar-dlls.ps1
```

### Problema: Customizações não aplicadas
**Solução:**
```powershell
.\05-aplicar-customizacao-solustec.ps1
cd C:\nextcloud-desktop\build
cmake --build . --config Release
.\06-copiar-dlls.ps1
```

### Problema: Instalador não compila
**Solução:**
```powershell
# Verificar NSIS instalado
Test-Path "C:\Program Files (x86)\NSIS\makensis.exe"
# Se retornar False, instalar NSIS:
winget install NSIS.NSIS
```

---

## Contato e Suporte

**Solustec**
- Email: suporte@solustec.info
- Website: https://solustec.info
- Update Server: https://solustec.info/instalador

---

**Versão deste documento:** 1.0
**Data:** 21/12/2025
**Nextcloud Desktop:** 3.14.3
**Status:** ✅ Completo e testado
