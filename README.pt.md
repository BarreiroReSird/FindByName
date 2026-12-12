<div align="center">

<img src="assets/banner.svg" alt="FindByName - encontrar ficheiros desaparecidos e restos de programas no Windows" width="100%">

<h1>FindByName</h1>

<p><strong>Encontre ficheiros desaparecidos e restos de programas desinstalados em todas as unidades do Windows.</strong></p>

<p>
  <a href="LICENSE"><img src="https://img.shields.io/badge/licen%C3%A7a-GPL--3.0-blue.svg" alt="Licença: GPL-3.0"></a>
  <a href="#sistemas-suportados"><img src="https://img.shields.io/badge/plataforma-Windows%207%2B-0ea5e9.svg" alt="Plataforma: Windows 7+"></a>
  <a href="#sistemas-suportados"><img src="https://img.shields.io/badge/PowerShell-3.0%2B-5391FE.svg" alt="PowerShell 3.0+"></a>
  <a href="README.md"><img src="https://img.shields.io/badge/idiomas-PT%20%7C%20EN-22c55e.svg" alt="Idiomas: PT e EN"></a>
  <a href="#in%C3%ADcio-r%C3%A1pido-windows"><img src="https://img.shields.io/badge/instala%C3%A7%C3%A3o-nenhuma-8b5cf6.svg" alt="Sem instalação"></a>
</p>

<p><strong>English:</strong> <a href="README.md">Read in English</a> · <strong>Guia para principiantes:</strong> <a href="COMECE-AQUI.md">COMECE-AQUI.md</a></p>

</div>

---

## Porquê o FindByName?

Quando desinstalas um programa, muitas vezes ficam pastas e ficheiros para trás. E quando um ficheiro "desaparece", normalmente lembras-te do nome mas não de onde foi parar.

O FindByName procura **em todas as unidades, pelo nome**, e cria uma pasta de **atalhos** no Ambiente de Trabalho. Assim podes inspecionar e limpar com segurança, sem mover nem apagar nada automaticamente.

> [!NOTE]
> O FindByName nunca apaga nem move os teus ficheiros. Apenas lê nomes e cria atalhos. O controlo fica sempre contigo.

## Veja em ação

<img src="assets/demo.svg" alt="Exemplo de saída do FindByName na consola" width="100%">

## Início rápido (Windows)

1. Descarrega o projeto: **Code → Download ZIP** e extrai a pasta para onde quiseres.
2. Faz duplo clique em **`FindByName.bat`**.
3. Escolhe **`1` para Português** ou **`2` para English**, escreve o nome que procuras e prime **Enter**.

Os resultados aparecem no ecrã e é criada no Ambiente de Trabalho uma pasta com atalhos e data/hora.

> [!TIP]
> Para resultados completos em pastas protegidas do sistema, clica com o botão direito em `FindByName.bat` e escolhe **Executar como administrador**. As pesquisas normais não precisam de permissões de administrador.

## O que a ferramenta faz

- Percorre todas as unidades disponíveis (C:, D:, E:, pen drives USB, unidades de rede mapeadas)
- Procura ficheiros e pastas pelo **nome**, sem distinguir maiúsculas de minúsculas
- Na variante PowerShell, trata `*`, `?`, `[` e `]` como carateres literais; a variante Batch usa os coringas normais do `dir`
- Ignora pastas de sistema pesadas para ser mais rápida (`\Windows\`, `\Program Files\`, `\Program Files (x86)\`, `\ProgramData\`)
- Mostra o caminho de cada item e, na variante PowerShell, as datas de criação e modificação
- Cria no Ambiente de Trabalho uma pasta com data/hora (`Resultados_Pesquisa_AAAAMMDD_HHMMSS` ou `Search_Results_YYYYMMDD_HHMMSS`)
- Cria um atalho `.lnk` por resultado, sem sobrepor nomes repetidos (`foto.jpg.lnk`, `foto.jpg(1).lnk`, …)
- Exporta a lista completa de resultados para `results.csv` dentro da pasta de atalhos, pronta a abrir no Excel
- Pede confirmação antes de criar mais de 200 atalhos

## Sistemas suportados

| Versão do Windows | Variante recomendada |
| --- | --- |
| Windows 11, 10, 8.1, 8 | PowerShell 3.0+ (escolhida automaticamente) |
| Windows 7 SP1 | PowerShell 3.0+ com WMF 3.0 ou mais recente, caso contrário Batch |
| Windows Vista | Batch, ou PowerShell 3.0+ com WMF |
| Windows XP, Server 2003/2008 | Batch |
| Windows 2000 ou mais antigo | Batch (não testado) |
| Linux, macOS, FreeBSD | Ainda não suportado |

O lançador da raiz verifica se existe PowerShell 3.0 ou mais recente e recorre automaticamente ao Batch quando o PowerShell não existe ou é mais antigo. A variante PowerShell é a mais completa; a variante Batch existe para sistemas antigos onde o PowerShell não está disponível ou está desatualizado.

## Como usar em detalhe

### Lançador (recomendado)

1. Duplo clique em `FindByName.bat`.
2. Escolhe o idioma no menu.
3. Escreve o termo de pesquisa e prime Enter.
4. No fim, responde `S` para abrir a pasta de atalhos ou `N` para fechar.

### Variante PowerShell

1. Abre o PowerShell.
2. Navega até à pasta do script, por exemplo:
   ```powershell
   cd C:\caminho\para\FindByName\PT\PowerShell
   ```
3. Executa:
   ```powershell
   .\FindByName.ps1
   ```
   Se aparecer um erro de política de execução, executa primeiro:
   ```powershell
   Set-ExecutionPolicy -Scope Process Bypass
   ```
   Esta alteração aplica-se apenas à janela atual e desaparece quando a fechares.
4. Escreve o nome a procurar e prime Enter.
5. No fim, responde `S` para abrir a pasta de atalhos ou `N` para fechar.

### Variante Batch

1. Abre o Prompt de Comando (`cmd.exe`).
2. Navega até à pasta do ficheiro `.bat` ou faz duplo clique nele no Explorador.
3. Executa:
   ```bat
   FindByName.bat
   ```
4. Escreve o nome a procurar e prime Enter.
5. No fim, responde `S` para abrir a pasta de atalhos ou `N` para fechar.
6. A janela fica pausada; prime qualquer tecla para sair.

## Estrutura do projeto

```text
FindByName/
├── FindByName.bat              # Lançador bilingue (PT/EN)
├── PT/
│   ├── PowerShell/FindByName.ps1
│   └── Batch/FindByName.bat
├── ENG/
│   ├── PowerShell/FindByName.ps1
│   └── Batch/FindByName.bat
├── assets/                     # Banner e imagem de demonstração
├── DESIGN.md                   # Documentação técnica
├── COMECE-AQUI.md              # Guia para principiantes (Português)
├── README.pt.md                # Este ficheiro
├── README.md                   # Documentação em inglês
├── CONTRIBUTING.md
├── SECURITY.md
├── CHANGELOG.md
├── CODE_OF_CONDUCT.md
└── LICENSE
```

## Segurança e antivírus

- A variante Batch escreve um pequeno ficheiro `.vbs` temporário em `%temp%` para criar os atalhos `.lnk`. É a forma prática de o fazer em batch puro, mas pode parecer suspeita ao Windows Defender ou ao SmartScreen.
- Se aparecer um aviso, confirma que descarregaste o projeto de **github.com/BarreiroReSird/FindByName**.
- O FindByName **não** apaga, move nem envia ficheiros. Não faz ligações à rede.

Consulta o [SECURITY.md](SECURITY.md) para a política de segurança e para reportar um problema em privado.

## Perguntas frequentes

**Apaga alguma coisa?**
Não. Apenas pesquisa e cria atalhos.

**Porque cria atalhos em vez de mover ficheiros?**
Os atalhos não são destrutivos: apagar um atalho nunca afeta o ficheiro original.

**Pesquisa dentro do conteúdo dos ficheiros?**
Não, apenas nomes de ficheiros e pastas.

**Porque ignora `Windows` e `Program Files`?**
Por velocidade e porque os resultados dessas pastas raramente são úteis ao utilizador comum. Podes editar o script para as incluir.

**Posso usar a partir de uma pen USB?**
Sim. Copia a pasta do projeto para a pen e executa `FindByName.bat`; ele pesquisa todas as unidades ligadas no momento.

**Onde ficam os resultados?**
Numa pasta com data/hora no Ambiente de Trabalho: um atalho `.lnk` por resultado e uma lista `results.csv` que podes abrir no Excel.

## Documentação

- [COMECE-AQUI.md](COMECE-AQUI.md): guia passo a passo para quem não é técnico
- [README.md](README.md): documentação completa em inglês
- [DESIGN.md](DESIGN.md): explicação técnica de cada comando e decisão de desenho
- [CHANGELOG.md](CHANGELOG.md): histórico de versões
- [SECURITY.md](SECURITY.md): como reportar um problema de segurança

## Contribuir

Contribuições são bem-vindas, em português ou inglês. Lê primeiro o [CONTRIBUTING.md](CONTRIBUTING.md) e o [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md).

## Licença

Distribuído sob a [GNU General Public License v3.0](LICENSE). © 2026 Carlos 'ReSird' Barreiro.
