# 🟦 Nextcloud Desktop Solustec - Build Customizado para Windows

[![Nextcloud](https://img.shields.io/badge/Nextcloud-3.14.3-0082C9?logo=nextcloud)](https://github.com/nextcloud/desktop)
[![Windows](https://img.shields.io/badge/Windows-10%20%7C%2011-0078D6?logo=windows)](https://www.microsoft.com/windows)
[![Qt](https://img.shields.io/badge/Qt-6.10.1-41CD52?logo=qt)](https://www.qt.io/)

Este repositório contém scripts automatizados e documentação completa para compilar, customizar e distribuir o **Nextcloud Desktop Client** para Windows com branding **Solustec**.

---

## 📦 O que você vai obter

- ✅ **Nextcloud Desktop 3.14.3** compilado para Windows 64-bit
- ✅ **Branding Solustec**: Nome, vendor e URL de atualização customizados
- ✅ **Instalador NSIS profissional** (~18 MB) pronto para distribuição
- ✅ **Scripts PowerShell automatizados** para todo o processo
- ✅ **Documentação completa** com checklist passo a passo

---

## 🚀 Início Rápido

### Se o ambiente já estiver preparado (15 minutos):

```powershell
# 1. Verificar ambiente
cd scripts
.\01-verificar-ambiente.ps1

# 2. Instalar dependências
.\02-instalar-dependencias-vcpkg.ps1

# 3. Baixar código-fonte
.\03-baixar-nextcloud.ps1

# 4. Compilar (build inicial - demora ~1-2h)
.\04-compilar-nextcloud.ps1

# 5. Copiar DLLs
.\06-copiar-dlls.ps1

# 6. Aplicar customização Solustec
.\05-aplicar-customizacao-solustec.ps1

# 7. Recompilar com customizações
cd C:\nextcloud-desktop\build
cmake --build . --config Release

# 8. Copiar DLLs novamente
cd ..\scripts
.\06-copiar-dlls.ps1

# 9. Criar instalador - ver docs/GUIA-INSTALACAO-FASE4.md
# Resultado: NextcloudSolustec-3.14.3-Setup.exe
```

---

## 📋 Estrutura do Repositório

```
nextcloud-custom/
├── README.md                                    # Este arquivo
├── NextcloudSolustec-3.14.3-Setup.exe          # ✅ Instalador pronto (18 MB)
├── scripts/
│   ├── 01-verificar-ambiente.ps1               # Verificar pré-requisitos
│   ├── 02-instalar-dependencias-vcpkg.ps1      # Instalar via vcpkg
│   ├── 03-baixar-nextcloud.ps1                 # Download do código-fonte
│   ├── 04-compilar-nextcloud.ps1               # Compilação inicial
│   ├── 05-aplicar-customizacao-solustec.ps1    # Branding Solustec
│   ├── 06-copiar-dlls.ps1                      # Copiar DLLs automaticamente
│   ├── 07-criar-pacote-zip.ps1                 # Alternativa: criar ZIP
│   └── adicionar-vcpkg-path.ps1                # Configurar PATH vcpkg
├── docs/
│   ├── MANUAL-INSTALACAO-SOLUSTEC.md           # 📘 Manual completo
│   ├── CHECKLIST-COMPLETA.md                   # ✅ Checklist passo a passo
│   ├── GUIA-INSTALACAO-FASE1.md                # Preparação do ambiente
│   ├── GUIA-INSTALACAO-FASE4.md                # Empacotamento
│   └── QT6-SVG-INSTALACAO.md                   # Instalação Qt6 SVG
└── theme/
    └── (arquivos de tema - ícones, cores, etc.)
```

---

## 📚 Documentação Completa

### 📖 Para iniciantes
1. **[GUIA-INSTALACAO-FASE1.md](docs/GUIA-INSTALACAO-FASE1.md)** - Preparação do ambiente (Visual Studio, CMake, Qt, vcpkg)
2. **[MANUAL-INSTALACAO-SOLUSTEC.md](docs/MANUAL-INSTALACAO-SOLUSTEC.md)** - Manual completo do início ao fim
3. **[CHECKLIST-COMPLETA.md](docs/CHECKLIST-COMPLETA.md)** - Checklist com todos os passos validados

### 📦 Para distribuição
4. **[GUIA-INSTALACAO-FASE4.md](docs/GUIA-INSTALACAO-FASE4.md)** - Criar instalador NSIS, MSI ou ZIP

---

## 🛠️ Pré-requisitos

### Software Obrigatório

| Software | Versão Mínima | Link | Espaço |
|----------|---------------|------|--------|
| **Windows** | 10/11 64-bit | - | - |
| **Visual Studio** | 2022 (2026) | [Download](https://visualstudio.microsoft.com/) | ~7 GB |
| **CMake** | 3.16+ | [Download](https://cmake.org/download/) | ~100 MB |
| **Qt Framework** | 6.10.1 | [Download](https://www.qt.io/download-qt-installer) | ~10 GB |
| **vcpkg** | Latest | [GitHub](https://github.com/Microsoft/vcpkg) | ~500 MB |
| **Git** | 2.x | [Download](https://git-scm.com/) | ~300 MB |
| **NSIS** | 3.x | [Download](https://nsis.sourceforge.io/) | ~10 MB |

### Espaço em Disco
- **Total necessário:** ~15-20 GB
- Build: ~5 GB
- Qt: ~10 GB
- Visual Studio: ~7 GB

### Dependências Manuais
- **QtKeychain** - Compilado manualmente em `C:\qtkeychain-install`
- **KF6Archive** - Compilado manualmente em `C:\karchive-install`

---

## ✨ Customizações Aplicadas

### Branding Solustec
```
APPLICATION_NAME:        "Nextcloud - Solustec"
APPLICATION_VENDOR:      "Solustec"
APPLICATION_UPDATE_URL:  "https://solustec.info/instalador"
BUILD_UPDATER:           OFF (auto-update desativado)
```

### Recursos do Instalador
- ✅ Interface em Português (BR)
- ✅ Instalação em `C:\Program Files\Nextcloud Solustec`
- ✅ Atalhos no Menu Iniciar e Área de Trabalho
- ✅ Desinstalador integrado
- ✅ Compressão LZMA (~70% de redução: 64MB → 18MB)
- ✅ Todas as 26 DLLs incluídas (17 Qt + 6 vcpkg + 2 manuais + plugins)

---

## 🎯 Testes Realizados

- ✅ Compilação bem-sucedida (Visual Studio 18 2026)
- ✅ Todas as 26 DLLs presentes e funcionando
- ✅ Plugins do Qt funcionando (platforms, styles, imageformats)
- ✅ Execução sem erros de DLL faltando
- ✅ Customizações aplicadas e verificadas
- ✅ Instalador NSIS criado e testado
- ✅ Aplicação instalada e funcional
- ✅ Título correto: "Nextcloud - Solustec"

---

## 🐛 Troubleshooting

### DLL faltando ao executar
```powershell
cd scripts
.\06-copiar-dlls.ps1
```

### Customizações não aplicadas
```powershell
.\05-aplicar-customizacao-solustec.ps1
cd C:\nextcloud-desktop\build
cmake --build . --config Release
cd ..\scripts
.\06-copiar-dlls.ps1
```

### NSIS não encontrado
```powershell
winget install NSIS.NSIS
```

### QtKeychain ou KF6Archive não encontrados
Consulte [MANUAL-INSTALACAO-SOLUSTEC.md](docs/MANUAL-INSTALACAO-SOLUSTEC.md) seção 5 para instruções de compilação manual.

---

## 📞 Contato e Suporte

**Solustec**
- 📧 Email: suporte@solustec.info
- 🌐 Website: https://solustec.info
- 🔄 Update Server: https://solustec.info/instalador

---

## 📝 Licença

Este projeto customiza o Nextcloud Desktop Client, que é licenciado sob GPLv2+.

**Nextcloud Desktop:**
- Repositório: https://github.com/nextcloud/desktop
- Licença: GPLv2+

**Customização Solustec:**
- (c) 2025 Solustec - Todos os direitos reservados
- Uso interno

---

## 🙏 Créditos

- **Nextcloud GmbH** - Desenvolvimento do cliente desktop original
- **Qt Project** - Framework Qt
- **Microsoft** - vcpkg e Visual Studio
- **NSIS** - Nullsoft Scriptable Install System
- **KDE Project** - KF6Archive (KArchive)
- **Frank Osterfeld** - QtKeychain
- **Solustec** - Customização e branding

---

**Última atualização:** 21/12/2025  
**Versão Nextcloud:** 3.14.3  
**Status:** ✅ Completo e testado  
**Instalador:** NextcloudSolustec-3.14.3-Setup.exe (18.33 MB)
