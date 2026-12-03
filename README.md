# FindByName

Uma ferramenta para pesquisar ficheiros e pastas por nome em todas as unidades do Windows e criar atalhos para os resultados.

**Autor:** Carlos 'ReSird' Barreiro
**GitHub:** @BarreiroReSird

Se recebeu este projeto de um terceiro, a fonte original e atualizada se encontra no perfil GitHub @BarreiroReSird.

Nota importante sobre permissoes de administrador: todas as 4 variantes da ferramenta (PowerShell ENG, PowerShell PT, Batch ENG e Batch PT) funcionam sem permissoes de administrador para a pesquisa normal. No entanto, algumas pastas protegidas do sistema e pastas de outros utilizadores no mesmo PC so podem ser acedidas com permissoes de administrador. Para obter resultados a 100% em todo o disco, execute o script ou o ficheiro .bat clicando com o botao direito e escolhendo "Executar como administrador".

## Qual ficheiro usar conforme o sistema operativo

- Recomendado para todos: fazer duplo clique em `FindByName.bat` na raiz do projeto. O lancador mostra um menu para escolher Portugues ou Ingles e executa automaticamente a variante mais adequada ao sistema.
- Se tiveres Windows 11, usa PT/PowerShell/FindByName.ps1
- Se tiveres Windows 10, usa PT/PowerShell/FindByName.ps1
- Se tiveres Windows 8 ou 8.1, usa PT/PowerShell/FindByName.ps1
- Se tiveres Windows 7 (com SP1 ou superior), usa PT/PowerShell/FindByName.ps1
- Se tiveres Windows Vista, podes tentar o PowerShell se o tiveres instalado; em alternativa, usa PT/Batch/FindByName.bat
- Se tiveres Windows XP, usa PT/Batch/FindByName.bat. Nao uses a versao PowerShell, o Windows XP tem uma versao muito antiga do PowerShell que nao garante que tudo funciona.
- Se tiveres Windows Server 2003 ou 2008, usa PT/Batch/FindByName.bat
- Se tiveres Windows 2000 ou mais antigo, podes tentar a versao Batch, mas nao foi testada. Algumas funcionalidades como a criacao de atalhos via VBS podem nao existir.
- Se tiveres Linux (qualquer distribuicao), ainda nao foi desenvolvido um ficheiro para isso. Podes abrir uma issue no perfil GitHub @BarreiroReSird para pedir suporte.
- Se tiveres macOS, ainda nao foi desenvolvido um ficheiro para isso. Podes abrir uma issue no perfil GitHub @BarreiroReSird para pedir suporte.
- Se tiveres FreeBSD ou outro sistema tipo Unix, ainda nao foi desenvolvido um ficheiro para isso.

---

# Portugues (Portugal)

## Estrutura do Projeto

O projeto contem duas versoes da ferramenta, cada uma com dois idiomas. A estrutura de pastas e a seguinte:

```
FindByName/
├── FindByName.bat              (Lancador raiz: menu Portugues/Ingles)
├── ENG/
│   ├── Batch/
│   │   └── FindByName.bat      (Versao Batch, idioma Ingles)
│   └── PowerShell/
│       └── FindByName.ps1      (Versao PowerShell, idioma Ingles)
└── PT/
    ├── Batch/
    │   └── FindByName.bat      (Versao Batch, idioma Portugues)
    └── PowerShell/
        └── FindByName.ps1      (Versao PowerShell, idioma Portugues)
```

## Variantes Disponiveis

Existem duas variantes tecnicas da mesma ferramenta, para se adaptarem a diferentes sistemas Windows.

### Variante PowerShell (.ps1)

Indicada para Windows 7, Windows 8, Windows 10 e Windows 11. E a versao mais completa.

Pontos especificos desta variante:

- Mostra a data de criacao e a data de modificacao de cada item encontrado
- Tem saida a cores para melhor leitura
- Cria atalhos diretamente atraves do PowerShell sem ficheiros temporarios adicionais

### Variante Batch (.bat)

Indicada para sistemas mais antigos onde o PowerShell nao esta disponivel ou nao esta atualizado, como o Windows XP.

Pontos especificos desta variante:

- Utiliza apenas ferramentas nativas do DOS: `dir`, `findstr`, `find`
- Cria atalhos atraves de um ficheiro VBS temporario (porque o batch puro nao cria ficheiros .lnk)
- Nao mostra as datas de criacao e modificacao (o comando `dir /b` em modo simples nao as devolve de forma pratica)
- No final a janela fica pausada para o utilizador ler os resultados

## Como Utilizar

### Inicio rapido (recomendado)

A forma mais simples de usar a ferramenta e fazer duplo clique no ficheiro `FindByName.bat` que esta na raiz do projeto:

1. Aparece um menu com `[1] Portugues`, `[2] English` e `[0] Sair`.
2. Escolher `1` para Portugues ou `2` para Ingles.
3. O lancador executa automaticamente a variante PowerShell (contornando a politica de execucao) ou, se o PowerShell nao estiver disponivel, a variante Batch.

### PowerShell

1. Abrir o PowerShell
2. Navegar ate a pasta onde se encontra o script. Por exemplo, se a pasta for `PT\PowerShell`:
   ```
   cd C:\caminho\para\FindByName\PT\PowerShell
   ```
3. Executar o script:
   ```
   .\FindByName.ps1
   ```
   Nota: se aparecer um erro sobre politica de execucao de scripts, experimente primeiro executar:
   ```
   Set-ExecutionPolicy -Scope Process Bypass
   ```
   Esta alteracao aplica-se apenas a janela atual do PowerShell e fecha quando a janela fechar.
4. Quando solicitado, escrever o nome que quer pesquisar e pressionar Enter
5. A pesquisa decorre em todas as unidades. Em discos grandes pode demorar alguns minutos.
6. Quando terminar, o script cria uma pasta no Ambiente de Trabalho com atalhos para todos os itens encontrados.
7. No final, perguntar se quer abrir a pasta de atalhos. Responder S para abrir ou N para fechar.

### Batch (.bat)

1. Abrir o Prompt de Comando (cmd.exe)
2. Navegar ate a pasta onde se encontra o ficheiro .bat
3. Executar o ficheiro escrevendo o nome:
   ```
   FindByName.bat
   ```
   Em alternativa, pode fazer duplo clique no ficheiro diretamente no Explorador do Windows.
4. Quando solicitado, escrever o nome que quer pesquisar e pressionar Enter
5. A pesquisa decorre em todas as letras de unidade de A a Z.
6. Quando terminar, o script cria uma pasta no Ambiente de Trabalho com atalhos para todos os itens encontrados.
7. No final, perguntar se quer abrir a pasta de atalhos. Responder S para abrir ou N para fechar.
8. A janela fica pausada. Premir qualquer tecla para fechar.

## O Que A Ferramenta Faz

- Percorre todas as unidades de armazenamento disponiveis (C:, D:, E:, etc.)
- Procura ficheiros e pastas cujo nome contenha o termo de pesquisa
- A pesquisa nao distingue maiusculas de minusculas
- Ignora pastas de sistema do Windows para ser mais rapida:
  - `\Windows\`
  - `\Program Files\`
  - `\Program Files (x86)\`
  - `\ProgramData\`
- O termo de pesquisa e tratado como texto literal: caracteres como `*`, `?`, `[` e `]` sao procurados como carateres normais e nao funcionam como coringas, evitando resultados inesperados
- Antes de criar os atalhos, se forem encontrados mais de 200 itens, avisa e pede confirmacao (S/N) antes de continuar. Isto evita criar milhares de atalhos sem querer
- Mostra os resultados encontrados no ecra
- Cria uma pasta no Ambiente de Trabalho com o nome `Resultados_Pesquisa_AAAAMMDD_HHMMSS` (na versao PT) ou `Search_Results_AAAAMMDD_HHMMSS` (na versao ENG)
- Dentro dessa pasta, cria um atalho (.lnk) para cada item encontrado
- Se existirem itens com o mesmo nome, adiciona um numero entre parentesis para evitar sobreposicao: `Documentos(1).lnk`, `Documentos(2).lnk`, etc.
- No final, pergunta se quer abrir a pasta de atalhos

## Requisitos

### Para a variante PowerShell

- Windows com PowerShell instalado (Windows 7 SP1 ou superior ja traz por defeito)
- Permissoes de administrador recomendadas para aceder a todas as pastas sem restricoes

### Para a variante Batch

- Qualquer versao do Windows com Prompt de Comando (inclui Windows XP)
- Windows Script Host ativado (vem por defeito em todas as versoes do Windows). Necessario para a criacao de atalhos.
- A data e a hora sao obtidas primeiro pelo PowerShell (`Get-Date`). Se o PowerShell nao estiver disponivel, o script tenta o comando `wmic` como alternativa. Em instalacoes muito minimas do Windows XP Home nenhum destes pode existir; se for esse o caso, a pasta de resultados fica sem o carimbo de data e hora, mas o resto do script funciona normalmente.

## Exemplo de Utilizacao (versao PT)

Quando o script arranca, aparece este ecra:

```
  ============================================
            F I N D B Y N A M E
  ============================================
  Pesquisa de Ficheiros/Pastas
  por Carlos 'ReSird' Barreiro
  ============================================

Introduza o nome da pasta/ficheiro a procurar (nao distingue maiusculas): _
```

Se escrevermos `documentos` e pressionarmos Enter, a pesquisa comeca:

```
Pesquisa por 'documentos' em todas as unidades em curso...
Pode demorar alguns minutos...

Pesquisa em C:\ em curso...
Pesquisa em D:\ em curso...
```

Depois de encontrar resultados:

```
=== RESULTADOS DA PESQUISA ===
Foram encontrados 3 itens que correspondem a 'documentos':

Pasta : C:\Users\Carlos\Documentos
Ficheiro : D:\Trabalho\documentos_contrato.pdf
Pasta : D:\Backup\documentos_2024

=== CRIACAO DE ATALHOS ===
Atalhos a criar em: C:\Users\Carlos\Ambiente de trabalho\Resultados_Pesquisa_20260923_190512

Atalho criado: Documentos.lnk
Atalho criado: documentos_contrato.pdf.lnk
Atalho criado: documentos_2024.lnk

=== CONCLUIDO ===
Total de atalhos criados: 3
Pasta de atalhos: C:\Users\Carlos\Ambiente de trabalho\Resultados_Pesquisa_20260923_190512
Ja pode aceder a todos os itens encontrados a partir da pasta de atalhos.

Abrir pasta de atalhos? (S/N): _
```

## Notas Importantes

- Seguranca e antivirus: a ferramenta pede privilegios de administrador apenas para conseguir ler todas as pastas e criar os atalhos. A variante Batch gera um pequeno ficheiro VBS temporario em `%temp%` para criar os atalhos `.lnk` (e a unica forma de o fazer em batch puro). Este comportamento e legitimo, mas por ser semelhante ao de alguns programas maliciosos pode fazer o Windows Defender ou o SmartScreen mostrar um aviso. Se isso acontecer, confirma apenas que obtiveste o projeto a partir do perfil GitHub @BarreiroReSird.
- Permissoes: algumas pastas do sistema estao protegidas e nao podem ser lidas sem permissoes de administrador. O script ignora essas pastas em vez de parar com erro. Se precisar de pesquisar tudo, execute o script como administrador.
- Unidades de rede e USB: o script percorre todas as letras de unidade disponiveis, incluindo unidades de rede mapeadas e pen drives USB que estejam ligadas no momento.
- Pastas do sistema excluidas: a pesquisa nao entra em `\Windows\`, `\Program Files\` e semelhantes. Isto por duas razoes: primeiro acelera muito a pesquisa, segundo os resultados dessas pastas raramente sao uteis para o utilizador comum. Se de facto precisar de pesquisar dentro dessas pastas, tera que editar o script e remover as linhas que fazem a exclusao.
- Nomes longos de atalhos: se um nome de ficheiro tiver mais de 50 carateres, o nome do atalho e encurtado com reticencias no final. Isto para nao ultrapassar o limite de 260 carateres do caminho completo do Windows.
- Deduplicacao de nomes: se dois resultados tiverem o mesmo nome (por exemplo, dois ficheiros chamados `foto.jpg` em pastas diferentes), os atalhos recebem um numero: `foto.jpg.lnk`, `foto.jpg(1).lnk`, etc. Nenhum resultado se perde.

## Documentacao Tecnica

Para uma explicacao detalhada de cada comando, funcao e decisao de desenho, consulte o ficheiro [DESIGN.md](DESIGN.md).

---

# English

## Which file to use depending on your operating system

- Recommended for everyone: double-click `FindByName.bat` at the project root. The launcher shows a menu to choose Portuguese or English and runs the most suitable variant automatically.
- If you have Windows 11, use ENG/PowerShell/FindByName.ps1
- If you have Windows 10, use ENG/PowerShell/FindByName.ps1
- If you have Windows 8 or 8.1, use ENG/PowerShell/FindByName.ps1
- If you have Windows 7 (with SP1 or newer), use ENG/PowerShell/FindByName.ps1
- If you have Windows Vista, you can try PowerShell if it is installed. As an alternative, use ENG/Batch/FindByName.bat
- If you have Windows XP, use ENG/Batch/FindByName.bat. Do not use the PowerShell version, Windows XP ships with a very old PowerShell version that does not guarantee everything works.
- If you have Windows Server 2003 or 2008, use ENG/Batch/FindByName.bat
- If you have Windows 2000 or older, you can try the Batch version, but it has not been tested. Some features such as shortcut creation through VBS may not exist.
- If you have Linux (any distribution), a file for it has not been developed yet. You can open an issue on the GitHub profile @BarreiroReSird to request support.
- If you have macOS, a file for it has not been developed yet. You can open an issue on the GitHub profile @BarreiroReSird to request support.
- If you have FreeBSD or another Unix-like system, a file for it has not been developed yet.

## Project Structure

The project contains two versions of the tool, each with two languages. The folder structure is as follows:

```
FindByName/
├── FindByName.bat              (Root launcher: Portuguese/English menu)
├── ENG/
│   ├── Batch/
│   │   └── FindByName.bat      (Batch version, English language)
│   └── PowerShell/
│       └── FindByName.ps1      (PowerShell version, English language)
└── PT/
    ├── Batch/
    │   └── FindByName.bat      (Batch version, Portuguese language)
    └── PowerShell/
        └── FindByName.ps1      (PowerShell version, Portuguese language)
```

## Available Variants

There are two technical variants of the same tool, to match different Windows systems.

### PowerShell Variant (.ps1)

Recommended for Windows 7, Windows 8, Windows 10 and Windows 11. It is the most complete version.

Specific points of this variant:

- Shows creation date and modification date of each found item
- Has coloured output for better reading
- Creates shortcuts directly through PowerShell without extra temporary files

### Batch Variant (.bat)

Recommended for older systems where PowerShell is not available or not updated, such as Windows XP.

Specific points of this variant:

- Uses only native DOS tools: `dir`, `findstr`, `find`
- Creates shortcuts through a temporary VBS file (pure batch cannot create .lnk files)
- Does not show creation and modification dates (the `dir /b` command in simple mode does not return them in a practical way)
- At the end the window stays paused so the user can read the results

## How to Use

### Quick start (recommended)

The simplest way to use the tool is to double-click the `FindByName.bat` file at the project root:

1. A menu appears with `[1] Portugues`, `[2] English` and `[0] Sair` (Exit).
2. Pick `1` for Portuguese or `2` for English.
3. The launcher automatically runs the PowerShell variant (bypassing the execution policy) or, if PowerShell is not available, the Batch variant.

### PowerShell

1. Open PowerShell
2. Navigate to the folder where the script is located. For example, if the folder is `ENG\PowerShell`:
   ```
   cd C:\path\to\FindByName\ENG\PowerShell
   ```
3. Run the script:
   ```
   .\FindByName.ps1
   ```
   Note: if you get an error about script execution policy, try running this first:
   ```
   Set-ExecutionPolicy -Scope Process Bypass
   ```
   This change applies only to the current PowerShell window and closes when the window closes.
4. When prompted, type the name you want to search for and press Enter
5. The search runs on all drives. On large disks it can take a few minutes.
6. When finished, the script creates a folder on the Desktop with shortcuts to all found items.
7. At the end it asks if you want to open the shortcuts folder. Press Y to open or N to close.

### Batch (.bat)

1. Open Command Prompt (cmd.exe)
2. Navigate to the folder where the .bat file is located
3. Run the file by typing its name:
   ```
   FindByName.bat
   ```
   Alternatively, you can double-click the file directly in Windows Explorer.
4. When prompted, type the name you want to search for and press Enter
5. The search runs on all drive letters from A to Z.
6. When finished, the script creates a folder on the Desktop with shortcuts to all found items.
7. At the end it asks if you want to open the shortcuts folder. Press Y to open or N to close.
8. The window stays paused. Press any key to close.

## What the Tool Does

- Goes through all available storage drives (C:, D:, E:, etc.)
- Looks for files and folders whose name contains the search term
- The search is case insensitive
- Skips Windows system folders to be faster:
  - `\Windows\`
  - `\Program Files\`
  - `\Program Files (x86)\`
  - `\ProgramData\`
- The search term is treated as literal text: characters such as `*`, `?`, `[` and `]` are searched as normal characters and do not act as wildcards, avoiding unexpected results
- Before creating shortcuts, if more than 200 items are found, it warns and asks for confirmation (Y/N) before continuing. This avoids creating thousands of shortcuts by accident
- Shows the results found on screen
- Creates a folder on the Desktop named `Search_Results_YYYYMMDD_HHMMSS` (ENG version) or `Resultados_Pesquisa_AAAAMMDD_HHMMSS` (PT version)
- Inside that folder, creates a shortcut (.lnk) for each found item
- If items share the same name, a number in parentheses is added to avoid overwriting: `Documents(1).lnk`, `Documents(2).lnk`, etc.
- At the end, asks if the user wants to open the shortcuts folder

## Requirements

### For the PowerShell variant

- Windows with PowerShell installed (Windows 7 SP1 or newer includes it by default)
- Administrator rights recommended to access all folders without restrictions

### For the Batch variant

- Any Windows version with Command Prompt (includes Windows XP)
- Windows Script Host enabled (comes by default on all Windows versions). Needed for shortcut creation.
- The date and time are obtained first through PowerShell (`Get-Date`). If PowerShell is not available, the script tries the `wmic` command as a fallback. On very minimal installations of Windows XP Home neither may exist; if that is the case, the results folder will be without the timestamp, but the rest of the script works normally.

## Usage Example (ENG version)

When the script starts, this screen appears:

```
  ============================================
            F I N D B Y N A M E
  ============================================
  Enhanced File/Folder Search
  by Carlos 'ReSird' Barreiro
  ============================================

Enter folder/file name to search for (case insensitive): _
```

If we type `documents` and press Enter, the search starts:

```
Search for 'documents' on all drives in progress...
It can take a few minutes...

Search in C:\ in progress...
Search in D:\ in progress...
```

After finding results:

```
=== SEARCH RESULTS ===
3 items were found that match 'documents':

Folder : C:\Users\Carlos\Documents
File   : D:\Work\documents_contract.pdf
Folder : D:\Backup\documents_2024

=== SHORTCUT CREATION ===
Shortcuts to be created in: C:\Users\Carlos\Desktop\Search_Results_20260923_190512

Created shortcut: Documents.lnk
Created shortcut: documents_contract.pdf.lnk
Created shortcut: documents_2024.lnk

=== COMPLETED ===
Total shortcuts created: 3
Shortcuts folder: C:\Users\Carlos\Desktop\Search_Results_20260923_190512
You can now access all found items from the shortcuts folder.

Open shortcuts folder? (Y/N): _
```

## Important Notes

- Security and antivirus: the tool asks for administrator privileges only to be able to read all folders and create the shortcuts. The Batch variant generates a small temporary VBS file in `%temp%` to create the `.lnk` shortcuts (the only way to do it in plain batch). This behaviour is legitimate, but because it resembles that of some malware, Windows Defender or SmartScreen may show a warning. If that happens, just confirm you obtained the project from the GitHub profile @BarreiroReSird.
- Permissions: some system folders are protected and cannot be read without administrator rights. The script skips those folders instead of stopping with an error. If you need to search everything, run the script as administrator.
- Network drives and USB: the script goes through all available drive letters, including mapped network drives and USB pen drives connected at the time.
- Excluded system folders: the search does not enter `\Windows\`, `\Program Files\` and similar. There are two reasons for this: first it makes the search much faster, second results from those folders are rarely useful for a regular user. If you really need to search inside those folders, you have to edit the script and remove the lines that do the exclusion.
- Long shortcut names: if a file name is longer than 50 characters, the shortcut name is shortened with ellipsis at the end. This is done to stay within the 260 character limit of the full Windows path.
- Name deduplication: if two results have the same name (for example, two files called `photo.jpg` in different folders), the shortcuts get a number: `photo.jpg.lnk`, `photo.jpg(1).lnk`, etc. No result is lost.

## Technical Documentation

For a detailed explanation of each command, function and design decision, see the [DESIGN.md](DESIGN.md) file.
