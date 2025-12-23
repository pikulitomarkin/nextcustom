# Como Instalar Qt SVG no Qt6

## Problema
Qt SVG nao aparece como opcao separada no instalador do Qt6.

## Solucao 1: Verificar se ja esta instalado

Qt SVG pode vir automaticamente com Qt6 Base. Para verificar:

```powershell
# Procurar pelos arquivos do Qt SVG
Get-ChildItem -Path "C:\Qt" -Recurse -Filter "*svg*.dll" -ErrorAction SilentlyContinue | Select-Object FullName
```

Se aparecer arquivos como `Qt6Svg.dll`, ja esta instalado!

## Solucao 2: Instalar via Qt Maintenance Tool

1. Abra o **Qt Maintenance Tool** (geralmente em `C:\Qt\MaintenanceTool.exe`)
2. Escolha "Add or remove components"
3. Expanda a versao do Qt6 que voce instalou (ex: Qt 6.5.3)
4. Procure por:
   - **Qt SVG** (pode estar dentro de "Additional Libraries")
   - Ou dentro de **Qt 6.x.x > MSVC 2019 64-bit**
5. Marque e instale

## Solucao 3: Instalar via vcpkg (RECOMENDADO para Nextcloud)

Esta eh a forma mais confiavel:

```powershell
# Navegar ate o vcpkg
cd C:\vcpkg

# Instalar Qt6 SVG
.\vcpkg install qt6-svg:x64-windows

# Integrar
.\vcpkg integrate install
```

## Solucao 4: Componentes Corretos do Qt6 para Nextcloud

No instalador do Qt6, marque TODOS estes:

```
Qt 6.5.x (ou 6.6.x)
├─ MSVC 2019 64-bit (ou MSVC 2022 64-bit)
├─ Qt 5 Compatibility Module
├─ Sources (opcional, mas util)
└─ Additional Libraries
   ├─ Qt Image Formats
   ├─ Qt Network Authorization
   └─ (Qt SVG deveria estar aqui)

Qt Debug Information Files (opcional)
Developer and Designer Tools
└─ Qt Creator
└─ CMake
```

## Verificar Instalacao

Depois de instalar, execute:

```powershell
# Procurar Qt6SvgConfig.cmake
Get-ChildItem -Path "C:\Qt" -Recurse -Filter "Qt6SvgConfig.cmake" -ErrorAction SilentlyContinue | Select-Object FullName

# Se encontrar, Qt SVG esta instalado corretamente!
```

## Importante

Para o Nextcloud Desktop, vamos usar o script `02-instalar-dependencias-vcpkg.ps1` que JA INCLUI:
- qt6-svg:x64-windows
- qt6-base:x64-windows
- qt6-tools:x64-windows

Entao mesmo que nao instale manualmente, o vcpkg vai instalar tudo automaticamente!

## Resumo

**Nao se preocupe muito agora!**

Quando voce executar o script `02-instalar-dependencias-vcpkg.ps1`, ele vai instalar automaticamente:
- Qt6 Base
- Qt6 SVG
- Qt6 Tools
- Qt6 Translations
- Qt6 5Compat
- Qt6 Keychain

Entao pode seguir para os proximos passos.
