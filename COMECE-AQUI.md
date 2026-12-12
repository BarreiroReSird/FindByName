# COMECE AQUI

Guia simples para quem só quer usar o FindByName, sem programar, sem instalar nada.

O FindByName procura ficheiros e pastas **pelo nome** em todas as unidades do computador e junta os resultados numa pasta de atalhos no Ambiente de Trabalho. É útil para:

- encontrar um ficheiro de que já não sabes o caminho;
- descobrir pastas que ficaram de programas já desinstalados.

> [!IMPORTANT]
> O FindByName **não apaga nada**. Apenas procura e cria atalhos. Quem decide o que apagar és tu.

## O que precisas

- Um computador com Windows.
- O projeto FindByName (uma pasta com vários ficheiros).
- Não precisas de instalar nada.

## Passo 1: Descarregar

1. Abre a página do projeto no GitHub.
2. Clica no botão verde **Code** e depois em **Download ZIP**.
3. Vai à pasta **Transferências**, clica com o botão direito no ficheiro ZIP e escolhe **Extrair tudo**.
4. Guarda a pasta extraída onde for fácil de encontrar (por exemplo, no Ambiente de Trabalho).

## Passo 2: Abrir

1. Entra na pasta `FindByName`.
2. Faz **duplo clique** em `FindByName.bat`.
3. Vai aparecer uma janela preta com um menu.

Se o Windows mostrar um aviso azul do SmartScreen, clica em **Mais informações** e depois em **Executar mesmo assim**. O projeto é de código aberto e podes confirmar a origem em github.com/BarreiroReSird/FindByName.

## Passo 3: Pesquisar

1. No menu, escreve `1` e prime **Enter** para Português (ou `2` para inglês).
2. Escreve o nome que procuras. Por exemplo: `documentos` ou `adobe`.
3. Prime **Enter** e espera. Em discos grandes pode demorar alguns minutos.
4. No fim, responde `S` para abrir a pasta de atalhos.

## O que vais ver

<img src="assets/demo.svg" alt="Exemplo do FindByName a procurar por documentos" width="100%">

No Ambiente de Trabalho aparece uma pasta chamada `Resultados_Pesquisa_AAAAMMDD_HHMMSS`. Dentro dela há um atalho para cada item encontrado e um ficheiro `results.csv` com a lista completa (nome, tipo e caminho), que podes abrir no Excel.

## Como limpar restos com segurança

1. Abre a pasta de resultados.
2. Clica com o botão direito num atalho e escolhe **Abrir local do ficheiro** (ou **Abrir local da pasta**).
3. Confirma que aquilo é mesmo lixo de um programa que já desinstalaste.
4. Se tiveres a certeza, apaga para a **Reciclagem** (nunca com `Shift`+`Delete`).
5. Se não tiveres a certeza, **não apagues**. Fecha a janela e pede ajuda.

> [!WARNING]
> Não apagues pastas como `Windows`, `Program Files`, `Program Files (x86)`, `System32` ou pastas de outros utilizadores. Se estiveres em dúvida, não apagues. A Reciclagem permite recuperar enganos, mas não todos.

## Se aparecer um aviso de antivírus

É normal. A versão Batch cria um ficheiro temporário para conseguir criar atalhos, e isso pode parecer suspeito. O FindByName:

- não apaga ficheiros;
- não move ficheiros;
- não envia nada para a Internet.

Se o aviso aparecer, confirma que descarregaste o projeto de github.com/BarreiroReSird/FindByName.

## Preciso de permissões de administrador?

Para pesquisas normais, **não**. Algumas pastas protegidas do sistema só aparecem se executares como administrador:

1. Clica com o botão direito em `FindByName.bat`.
2. Escolhe **Executar como administrador**.

## Perguntas rápidas

**Apaguei um atalho. Perdi o ficheiro?**
Não. O atalho é apenas um atalho. O ficheiro original continua no mesmo sítio.

**Posso usar numa pen USB?**
Sim. Copia a pasta do projeto para a pen e abre `FindByName.bat` a partir dela.

**Não encontrou o ficheiro. O que faço?**
Experimenta escrever apenas parte do nome, verifica a ortografia, ou executa como administrador.

**Isto funciona no telemóvel ou no Mac?**
Não. Neste momento é só para Windows.

## Quero saber mais

- [README.pt.md](README.pt.md): documentação completa em português
- [README.md](README.md): documentação em inglês
- [SECURITY.md](SECURITY.md): segurança e como reportar problemas
