# Guia de Instalacao - Fase 1
# Nextcloud Desktop Customizado - Solustec

## Status Atual (detectado em 21/12/2025)

Instalar:
- Git 2.51.0
1. Visual Studio 2019/2022
2. CMake
3. Qt Framework
4. vcpkg

[!] Avisos (podem ser instalados via vcpkg depois):
- OpenSSL
- Python

## Ordem de Instalacao Recomendada

### 1. Visual Studio 2022 Community (MAIS IMPORTANTE)
**Link:** https://visualstudio.microsoft.com/downloads/

**Componentes obrigatorios durante instalacao:**
- Desenvolvimento para Desktop com C++
- Kit de desenvolvimento do Windows 10/11 SDK
- Ferramentas CMake para Windows
- Pacote do Windows Universal CRT SDK

**Tempo estimado:** 30-60 minutos (download + instalacao)
**Espaco necessario:** ~7GB

### 2. CMake
**Link:** https://cmake.org/download/
**Arquivo:** cmake-3.X.X-windows-x86_64.msi (escolha a versao mais recente)

**Durante instalacao:**
- Marque: "Add CMake to the system PATH for all users"

**Tempo estimado:** 5 minutos

### 3. Qt 6 Framework (OPCIONAL - vcpkg instala depois)
**Link:** https://www.qt.io/download-qt-installer
**Arquivo:** qt-unified-windows-x64-online.exe

**IMPORTANTE:** O vcpkg vai instalar Qt6 automaticamente!
Voce pode PULAR esta etapa e deixar o vcpkg fazer tudo.

**OU se preferir instalar manualmente:**
- Qt 6.5.x ou superior
- MSVC 2019 64-bit (ou MSVC 2022 64-bit)
- Qt Creator (IDE, opcional)

**OBS:** Qt SVG sera instalado via vcpkg automaticamente no proximo script.

**Tempo estimado:** 30-60 minutos
**Espaco necessario:** ~10GB

### 4. vcpkg (Gerenciador de bibliotecas)
**Instrucoes:**

```powershell
# 1. Clonar repositorio
cd C:\
git clone https://github.com/Microsoft/vcpkg.git

# 2. Bootstrap (compilar vcpkg)
cd vcpkg
.\bootstrap-vcpkg.bat

# 3. Integrar com Visual Studio
.\vcpkg integrate install

# 4. Adicionar ao PATH do sistema (ESCOLHA UMA OPCAO)

# OPCAO A - Script Automatico (RECOMENDADO):
# Execute como Administrador:
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
cd C:\Users\Admin\Desktop\desktop\nextcloud-custom\scripts
.\adicionar-vcpkg-path.ps1

# OPCAO B - Manual (passo a passo):
# 1. Pressione Win + Pause/Break (ou Win + X > Sistema)
# 2. Clique em "Configuracoes avancadas do sistema"
# 3. Clique em "Variaveis de Ambiente"
# 4. Em "Variaveis do sistema", selecione "Path" e clique em "Editar"
# 5. Clique em "Novo" e adicione: C:\vcpkg
# 6. Clique em "OK" em todas as janelas
# 7. Feche e reabra o PowerShell
```

**Tempo estimado:** 10 minutos
**Espaco necessario:** ~500MB (inicial, vai crescer com as bibliotecas)

## Proximos Passos

Apos instalar tudo:

1. **REINICIE** o computador
2. Execute novamente: `.\01-verificar-ambiente.ps1`
3. Se tudo estiver OK, execute: `.\02-instalar-dependencias-vcpkg.ps1`

## Dicas Importantes

- **Internet:** Mantenha conexao estavel durante todas as instalacoes
- **Disco:** Garanta 30GB+ de espaco livre
- **Admin:** Execute instaladores como Administrador
- **Antivirus:** Pode ser necessario desativar temporariamente durante compilacoes

## Tempo Total Estimado

- Download: 1-2 horas (depende da internet)
- Instalacao: 1-2 horas
- **TOTAL: 2-4 horas para Fase 1 completa**

## Suporte

Se encontrar problemas:
1. Verifique os logs de erro
2. Certifique-se que todos os componentes obrigatorios foram marcados
3. Reinicie o computador apos instalacoes
