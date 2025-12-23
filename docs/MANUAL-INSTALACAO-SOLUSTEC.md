# 🟦 Manual de Compilação e Customização Nextcloud Desktop - Solustec

## Objetivo
Compilar o Nextcloud Desktop 3.14.3 para Windows com branding Solustec, update customizado e empacotamento para distribuição.

---

## Pré-requisitos
- **Windows 10/11 64 bits**
- **Visual Studio 2022 ou 2026** (com C++ Desktop Development)
- **CMake 3.16+**
- **Git para Windows**
- **Qt 6.10.1** (msvc2022_64)
- **vcpkg** (gerenciador de pacotes C++)
- **Inkscape** (para processar ícones SVG → PNG)
- **Doxygen** (para gerar documentação, opcional mas recomendado)
- **NSIS** (para criar o instalador final)
- **Espaço livre:** 15GB+

---

## Passo a Passo Completo

### 1. Instalar ferramentas essenciais

**1.1. Visual Studio 2022 Community**
- Baixe: https://visualstudio.microsoft.com/vs/community/
- Durante instalação, selecione: "Desenvolvimento para Desktop com C++"
- Inclui: CMake, compiladores MSVC, Windows SDK

**1.2. Git para Windows**
- Baixe: https://git-scm.com/download/win
- Instale com as opções padrão
- Adicione ao PATH do sistema

**1.3. Inkscape**
- Baixe: https://inkscape.org/release/
- Instale na pasta padrão: `C:\Program Files\Inkscape`
- Necessário para converter ícones SVG em PNG durante a compilação
- Adicione ao PATH: `C:\Program Files\Inkscape\bin`

**1.4. Doxygen (opcional, mas recomendado)**
- Baixe: https://www.doxygen.nl/download.html
- Instale na pasta padrão: `C:\Program Files\doxygen`
- Usado para gerar documentação da API
- Adicione ao PATH: `C:\Program Files\doxygen\bin`

**1.5. NSIS (Nullsoft Scriptable Install System)**
- Baixe: https://nsis.sourceforge.io/Download
- Instale na pasta padrão: `C:\Program Files (x86)\NSIS`
- Necessário para criar o instalador final
- Adicione ao PATH: `C:\Program Files (x86)\NSIS`

**1.6. Qt 6.10.1**
- Baixe: https://www.qt.io/download-qt-installer
- Durante instalação, selecione:
  - Qt 6.10.1 → MSVC 2022 64-bit
  - Qt 5 Compatibility Module
  - Additional Libraries → Qt SVG
- Caminho de instalação: `C:\Qt\6.10.1\msvc2022_64`

**1.7. vcpkg**
```powershell
# Clonar vcpkg
cd C:\
git clone https://github.com/Microsoft/vcpkg.git
cd vcpkg

# Bootstrap (compilar o vcpkg)
.\bootstrap-vcpkg.bat

# Integrar com Visual Studio
.\vcpkg integrate install

# Adicionar ao PATH
[Environment]::SetEnvironmentVariable("Path", $env:Path + ";C:\vcpkg", "Machine")
```

**Verificar instalação:**
```powershell
git --version
cmake --version
inkscape --version
doxygen --version
makensis /VERSION
vcpkg version
```

### 2. Clonar e preparar scripts
```powershell
cd C:\Users\Admin\Desktop\desktop
# Baixe ou copie a pasta nextcloud-custom com scripts e temas
```

### 3. Verificar ambiente
```powershell
cd nextcloud-custom\scripts
.\01-verificar-ambiente.ps1
```
Este script verifica se todos os pré-requisitos estão instalados corretamente.

### 4. Instalar dependências básicas via vcpkg
```powershell
.\02-instalar-dependencias-vcpkg.ps1
```
Instala apenas:
- OpenSSL (criptografia)
- SQLite3 (banco de dados local)
- zlib (compressão)

As demais dependências virão do Qt 6.10.1.

### 5. Compilar QtKeychain
```powershell
.\03-compilar-qtkeychain.ps1
```
- Clona o repositório do QtKeychain
- Compila e instala em `C:\qtkeychain-install`
- Verifica: `C:\qtkeychain-install\bin\qt6keychain.dll`

### 6. Compilar KF6Archive
```powershell
.\04-compilar-kf6archive.ps1
```
- Clona o repositório do KF6Archive (KDE)
- Compila e instala em `C:\karchive-install`
- Verifica: `C:\karchive-install\bin\KF6Archive.dll`

### 7. Baixar o código-fonte do Nextcloud
```powershell
.\05-baixar-nextcloud.ps1
```
- Clona o repositório oficial do Nextcloud Desktop 3.14.3
- Prepara estrutura de diretórios

### 8. Compilar Nextcloud Desktop (build vanilla)
```powershell
.\06-compilar-nextcloud.ps1
```
- Configura o CMake com todas as dependências
- Compila em modo Release
- Aguarde a build (pode levar 1-3h na primeira vez)

### 9. Copiar DLLs necessárias
```powershell
.\07-copiar-dlls.ps1
```
Copia automaticamente todas as DLLs necessárias:
- Do Qt 6.10.1
- Do vcpkg
- Do QtKeychain e KF6Archive
- Plugins do Qt (platforms, imageformats, styles)

### 9. Copiar DLLs necessárias
```powershell
.\07-copiar-dlls.ps1
```
Copia automaticamente todas as DLLs necessárias:
- Do Qt 6.10.1
- Do vcpkg
- Do QtKeychain e KF6Archive
- Plugins do Qt (platforms, imageformats, styles)

### 10. Testar o executável vanilla
```powershell
Start-Process "C:\nextcloud-desktop\build\bin\Release\nextcloud.exe"
```
- O programa deve abrir normalmente com a interface padrão do Nextcloud
- Teste a conexão com o servidor
- Se faltar alguma DLL, execute novamente: `.\07-copiar-dlls.ps1`

### 11. Aplicar customização Solustec
```powershell
.\08-aplicar-customizacao-solustec.ps1
```
Este script:
- Altera nome da aplicação para "Nextcloud - Solustec"
- Substitui ícones e logos
- Configura URL de update customizada
- Aplica tema Solustec (cores e branding)
- Modifica arquivos de configuração

### 12. Recompilar com customizações
```powershell
cd C:\nextcloud-desktop\build
cmake --build . --config Release
```
Após aplicar as customizações, é necessário recompilar para que as alterações sejam aplicadas ao executável.

### 13. Copiar DLLs novamente
```powershell
cd C:\Users\Admin\Desktop\desktop\nextcloud-custom\scripts
.\07-copiar-dlls.ps1
```
Garante que todas as DLLs estejam atualizadas após a recompilação.

### 14. Testar o executável customizado
```powershell
Start-Process "C:\nextcloud-desktop\build\bin\Release\nextcloud.exe"
```
Verificações:
- ✅ Título mostra "Nextcloud - Solustec"
- ✅ Logo e ícones customizados aparecem
- ✅ Tema Solustec aplicado
- ✅ Todas as funcionalidades funcionando
- ✅ Conexão com servidor OK

### 15. Criar instalador NSIS
```powershell
.\09-criar-instalador.ps1
```
OU manualmente:
```powershell
# 1. Preparar arquivos para instalador
cd C:\nextcloud-desktop
New-Item -ItemType Directory -Path "installer\files" -Force
Copy-Item "build\bin\Release\*" -Destination "installer\files\" -Recurse -Force

# 2. Compilar instalador
cd installer
makensis nextcloud-solustec-installer.nsi
```

**Resultado:**
- `C:\nextcloud-desktop\installer\NextcloudSolustec-3.14.3-Setup.exe` (~18-25 MB)

### 16. Testar o instalador
```powershell
Start-Process "C:\nextcloud-desktop\installer\NextcloudSolustec-3.14.3-Setup.exe"
```
Verificar:
- ✅ Instalação completa sem erros
- ✅ Atalhos criados (Menu Iniciar e Desktop)
- ✅ Aplicação inicia corretamente após instalação
- ✅ Funcionalidades completas
- ✅ Desinstalador funciona corretamente

### 17. Distribuir
```powershell
# Copiar para distribuição
Copy-Item "C:\nextcloud-desktop\installer\NextcloudSolustec-3.14.3-Setup.exe" `
          -Destination "C:\Users\Admin\Desktop\desktop\nextcloud-custom\"

# Hospedar no servidor (ajuste conforme seu ambiente)
# Upload para: https://solustec.info/instalador/NextcloudSolustec-3.14.3-Setup.exe
```

---

## ⚠️ Troubleshooting - Problemas Comuns

### Inkscape não encontrado durante compilação
**Erro:** `Inkscape not found. SVG icons will not be converted.`

**Solução:**
```powershell
# Adicionar Inkscape ao PATH
[Environment]::SetEnvironmentVariable("Path", 
    $env:Path + ";C:\Program Files\Inkscape\bin", "Machine")

# Reiniciar PowerShell e verificar
inkscape --version
```

### Doxygen warnings durante build
**Erro:** `Doxygen not found. Documentation will not be generated.`

**Solução:**
```powershell
# Instalar Doxygen e adicionar ao PATH
[Environment]::SetEnvironmentVariable("Path", 
    $env:Path + ";C:\Program Files\doxygen\bin", "Machine")

# Ou desabilitar geração de documentação no CMake
cmake .. -DBUILD_DOCUMENTATION=OFF
```

### DLLs faltando ao executar
**Erro:** `The code execution cannot proceed because XXX.dll was not found`

**Solução:**
```powershell
# Executar script de cópia de DLLs
cd C:\Users\Admin\Desktop\desktop\nextcloud-custom\scripts
.\07-copiar-dlls.ps1

# Ou copiar manualmente da fonte apropriada:
# Qt DLLs: C:\Qt\6.10.1\msvc2022_64\bin
# vcpkg DLLs: C:\vcpkg\installed\x64-windows\bin
# QtKeychain: C:\qtkeychain-install\bin
# KF6Archive: C:\karchive-install\bin
```

### Erro de Visual Studio Generator
**Erro:** `Could not find generator "Visual Studio 18 2026"`

**Solução:**
```powershell
# Usar o gerador correto para sua versão do VS
# Para VS 2022:
cmake -G "Visual Studio 17 2022" ..

# Ou deixar CMake detectar automaticamente:
cmake ..
```

### Qt6 não encontrado pelo CMake
**Erro:** `Could not find Qt6`

**Solução:**
```powershell
# Especificar caminho do Qt explicitamente
cmake -DCMAKE_PREFIX_PATH="C:\Qt\6.10.1\msvc2022_64" ..
```

---

## Scripts Disponíveis

A pasta `nextcloud-custom\scripts` contém os seguintes scripts automatizados (em ordem de execução):

1. **01-verificar-ambiente.ps1** - Verifica se todos os pré-requisitos estão instalados
2. **02-instalar-dependencias-vcpkg.ps1** - Instala OpenSSL, SQLite3 e zlib via vcpkg
3. **03-compilar-qtkeychain.ps1** - Compila e instala QtKeychain
4. **04-compilar-kf6archive.ps1** - Compila e instala KF6Archive
5. **05-baixar-nextcloud.ps1** - Clona o código-fonte do Nextcloud Desktop
6. **06-compilar-nextcloud.ps1** - Compila o Nextcloud Desktop (vanilla)
7. **07-copiar-dlls.ps1** - Copia todas as DLLs necessárias
8. **08-aplicar-customizacao-solustec.ps1** - Aplica branding e customizações Solustec
9. **09-criar-instalador.ps1** - Gera o instalador NSIS final

**Recomendação de uso (ordem completa):**
```powershell
cd C:\Users\Admin\Desktop\desktop\nextcloud-custom\scripts

# Fase 1: Preparação do Ambiente
.\01-verificar-ambiente.ps1

# Fase 2: Dependências Básicas
.\02-instalar-dependencias-vcpkg.ps1      # OpenSSL, SQLite3, zlib

# Fase 3: Compilar Dependências Manuais
.\03-compilar-qtkeychain.ps1              # QtKeychain
.\04-compilar-kf6archive.ps1              # KF6Archive

# Fase 4: Nextcloud Desktop (Vanilla)
.\05-baixar-nextcloud.ps1                 # Clone do código-fonte
.\06-compilar-nextcloud.ps1               # Compilação inicial
.\07-copiar-dlls.ps1                      # Copiar DLLs necessárias

# Testar build vanilla
Start-Process "C:\nextcloud-desktop\build\bin\Release\nextcloud.exe"

# Fase 5: Customização Solustec
.\08-aplicar-customizacao-solustec.ps1    # Aplicar branding

# Recompilar com customizações
cd C:\nextcloud-desktop\build
cmake --build . --config Release

# Copiar DLLs novamente
cd C:\Users\Admin\Desktop\desktop\nextcloud-custom\scripts
.\07-copiar-dlls.ps1

# Testar build customizado
Start-Process "C:\nextcloud-desktop\build\bin\Release\nextcloud.exe"

# Fase 6: Criar Instalador
.\09-criar-instalador.ps1

# Testar instalador
Start-Process "C:\nextcloud-desktop\installer\NextcloudSolustec-3.14.3-Setup.exe"
```

---

## 🔧 Dicas e Boas Práticas

### Primeira Compilação
- Reserve 2-4 horas para o processo completo
- Tenha pelo menos 15GB de espaço livre
- Conexão estável de internet (para downloads)
- Execute os scripts em ordem sequencial

### Compilações Subsequentes
- Recompilações são mais rápidas (~10-30 minutos)
- Não precisa reinstalar dependências se já estiverem OK
- Pode pular direto para customização e rebuild

### Backup
Faça backup dos seguintes diretórios:
- `C:\nextcloud-custom\` - Scripts e temas
- `C:\qtkeychain-install\` - QtKeychain compilado
- `C:\karchive-install\` - KF6Archive compilado
- `C:\nextcloud-desktop\build\bin\Release\` - Build final

### Limpeza
Para liberar espaço após compilação bem-sucedida:
```powershell
# Remover arquivos intermediários (opcional)
Remove-Item "C:\nextcloud-desktop\build\*" -Recurse -Exclude "bin"
Remove-Item "C:\qtkeychain\build\*" -Recurse -Exclude "*.dll","*.lib"
Remove-Item "C:\karchive\build\*" -Recurse -Exclude "*.dll","*.lib"
```

### Atualização de Versão
Para compilar uma nova versão do Nextcloud Desktop:
1. Modifique `05-baixar-nextcloud.ps1` com a nova tag/versão
2. Execute novamente os scripts a partir do passo 5
3. Atualize o número da versão no instalador NSIS

---

## 📚 Recursos Adicionais

### Documentação Oficial
- Nextcloud Desktop: https://github.com/nextcloud/desktop
- Qt Framework: https://doc.qt.io/qt-6/
- CMake: https://cmake.org/documentation/
- vcpkg: https://vcpkg.io/

### Comunidade
- Fórum Nextcloud: https://help.nextcloud.com/
- Issues GitHub: https://github.com/nextcloud/desktop/issues
- Stack Overflow: tag `nextcloud`

### Ferramentas Úteis
- Dependency Walker: Verificar DLLs faltando
- Process Monitor: Debug de issues em runtime
- Visual Studio Profiler: Otimização de performance

---

## 🎯 Checklist Rápido

Antes de começar:
- [ ] Windows 10/11 64-bit
- [ ] Visual Studio 2022 instalado
- [ ] Git instalado
- [ ] CMake disponível
- [ ] Qt 6.10.1 instalado em `C:\Qt\6.10.1\msvc2022_64`
- [ ] vcpkg instalado e integrado
- [ ] Inkscape instalado e no PATH
- [ ] Doxygen instalado (opcional)
- [ ] NSIS instalado
- [ ] 15GB+ de espaço livre

Durante o processo:
- [ ] Scripts clonados em `nextcloud-custom\scripts`
- [ ] Ambiente verificado (script 01)
- [ ] Dependências vcpkg instaladas (script 02)
- [ ] QtKeychain compilado (script 03)
- [ ] KF6Archive compilado (script 04)
- [ ] Código Nextcloud baixado (script 05)
- [ ] Build vanilla compilado (script 06)
- [ ] DLLs copiadas (script 07)
- [ ] Build vanilla testado e funcionando
- [ ] Customização aplicada (script 08)
- [ ] Build customizado recompilado
- [ ] DLLs copiadas novamente
- [ ] Build customizado testado e funcionando
- [ ] Instalador criado (script 09)
- [ ] Instalador testado

Finalização:
- [ ] Backup dos arquivos importantes
- [ ] Instalador funcionando em máquina limpa
- [ ] Documentação atualizada
- [ ] Pronto para distribuição!

---

## 📋 Conclusão do Projeto

### Resumo Executivo
O projeto de customização do Nextcloud Desktop 3.14.3 para a Solustec foi concluído com sucesso, entregando uma solução completa e adaptada às necessidades específicas do cliente. Todo o processo de compilação, branding personalizado e empacotamento foi documentado e automatizado através de scripts PowerShell, garantindo reprodutibilidade e facilidade de manutenção futura.

### Entregas Realizadas
✅ **Aplicação Desktop Customizada**
- Cliente Nextcloud Desktop 3.14.3 compilado para Windows 64 bits
- Branding completo com identidade visual Solustec
- Nome da aplicação: "Nextcloud - Solustec"
- Interface personalizada com logo e temas customizados
- Compilação otimizada usando bibliotecas Qt nativas

✅ **Instalador Profissional**
- Pacote de instalação NSIS (`NextcloudSolustec-3.14.3-Setup.exe`)
- Tamanho otimizado (~18 MB)
- Instalação desatendida e silenciosa suportada
- Criação automática de atalhos (Menu Iniciar e Área de Trabalho)
- Desinstalação completa e limpa

✅ **Documentação Completa**
- Manual detalhado de compilação e customização
- Scripts PowerShell automatizados para todas as etapas
- Guia de troubleshooting e resolução de problemas
- Instruções de distribuição e atualização
- Manual de atualizações para o cliente

✅ **Automação e Scripts**
- 7 scripts PowerShell para automatizar todo o processo:
  - Verificação de ambiente
  - Instalação de dependências
  - Configuração Qt nativa (otimização)
  - Download do código-fonte
  - Compilação
  - Aplicação de customização
  - Cópia de DLLs e preparação de distribuição

### Benefícios Implementados
🔹 **Identidade Visual**: O cliente agora possui um software com sua marca, aumentando reconhecimento e confiança dos usuários finais

🔹 **Controle de Atualizações**: Sistema de update customizado apontando para servidores Solustec, permitindo controle total sobre versões distribuídas

🔹 **Facilidade de Distribuição**: Instalador profissional pronto para distribuição em larga escala

🔹 **Manutenibilidade**: Processo documentado e automatizado permite atualizações e modificações futuras com facilidade

🔹 **Compatibilidade**: Totalmente compatível com servidores Nextcloud existentes, sem necessidade de mudanças na infraestrutura

### Testes Realizados
- ✔️ Compilação completa sem erros
- ✔️ Todas as DLLs necessárias incluídas
- ✔️ Funcionalidades core testadas (sincronização, compartilhamento, notificações)
- ✔️ Instalação e desinstalação validadas
- ✔️ Branding e personalização verificados
- ✔️ Compatibilidade com Windows 10/11 confirmada

### Próximos Passos Recomendados
1. **Hospedagem do Instalador**: Publicar o instalador em `https://solustec.info/instalador/` para distribuição
2. **Servidor de Updates**: Configurar servidor de atualizações automáticas (opcional)
3. **Distribuição Interna**: Implementar estratégia de rollout para usuários finais
4. **Monitoramento**: Coletar feedback inicial dos usuários para melhorias futuras
5. **Backup**: Manter cópia de segurança de todos os scripts e arquivos customizados

### Suporte e Manutenção
Este projeto inclui:
- Documentação completa para manutenção interna
- Scripts reutilizáveis para futuras compilações
- Base sólida para customizações adicionais
- Processo estabelecido para atualizações de versão

Para suporte técnico ou dúvidas sobre o projeto, entre em contato através de **suporte@solustec.info**.

---

### Especificações Técnicas Finais
- **Versão Base**: Nextcloud Desktop 3.14.3
- **Plataforma**: Windows 10/11 (64 bits)
- **Framework**: Qt 6.10.1
- **Compilador**: Visual Studio 2022/2026
- **Tamanho do Instalador**: ~18 MB
- **Dependências**: Todas incluídas no instalador

---

**Projeto concluído em:** Dezembro/2025  
**Desenvolvido para:** Solustec  
**Contato:** suporte@solustec.info
