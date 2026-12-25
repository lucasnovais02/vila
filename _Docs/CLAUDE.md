# Vila (nome provisório)

Jogo 3D voxel, câmera isométrica, um jogador, feito na Godot. Projeto de hobby, sem venda.

**A ideia do jogo:** cooperar com os moradores (NPCs). O jogador não é mais forte nem mais rápido que eles, e depende deles para fazer as coisas.

**O foco de hoje:** a infraestrutura, reaproveitável em outros jogos de voxel. Pessoas, objetos e mapa atuais são provisórios e existem para testar.

**O dono** decide tudo e não é programador. Muitas vezes acompanha pelo celular, sem poder jogar na hora.

## Onde está cada coisa

Ler só o que a tarefa pede.

| Arquivo | Conteúdo | Quando ler |
|---|---|---|
| `_Docs/regras_do_jogo.md` | O que o dono já decidiu sobre o jogo e o visual | Antes de mudar como o jogo funciona ou aparece |
| `_Docs/estrutura.md` | Peças do código, pastas, tabelas, receitas, modelos, medidas e testes | Antes de mexer em código, cena, dados ou modelo |
| `_Docs/personagens.md` | O estilo de arte das pessoas, como fazer uma nova e as partes do corpo | Antes de criar, adaptar ou escolher um personagem |
| `_Docs/erros_e_licoes.md` | Onde já se errou ao fazer personagem, por quê, e a ordem de conferência | Antes de gerar, julgar ou consertar um personagem, e antes de culpar o desenho ou gastar crédito |
| `_Docs/gosto.md` e `gosto.png` | O que o dono acha bonito e feio, em fotos | Antes de julgar um corpo, um rosto ou uma pose |
| `_Docs/ferramentas_da_ia.md` | Qual ferramenta responde a cada dúvida: estúdio, vigia, relato, aprovadas | Antes de procurar um defeito ou de criar uma ferramenta |
| `_Docs/movimento_novo.md` | Por que um movimento sai estranho, como medir e o roteiro para o próximo entrar certo | Antes de pôr, trocar ou consertar um movimento |
| `_Docs/mao_e_rosto.md` | Segurar ferramentas e as expressões do rosto: pesquisa e proposta | Ao mexer em mão, objeto na mão ou rosto |
| `_Docs/relatos/` | O que o dono marcou com a tecla 9. `node testes/rodar.mjs relato` lista | Ao começar, se houver algum. Resolvido, apagar a pasta dele |
| `_Docs/relatorio.md` | O que cada bloco da fila fez, e as perguntas para o dono | Ao começar e ao terminar um bloco |
| `_Docs/pendencias.md` | Tarefas numeradas e o que falta o dono conferir | Ao começar e ao terminar uma tarefa |
| `_Docs/modo_editor.md` | Manual do editor de mapa (F1) | Ao mexer no editor ou no mapa |
| `_Docs/pesquisa.md` | O que achamos na internet: projetos parecidos, movimentos, roupas e desempenho | Antes de pesquisar de novo, ou de mexer em um desses assuntos |
| `_Docs/pesquisa2.md` | Código de outros jogos lido por dentro: combate, IA, percepção | Antes de mexer em luta, IA dos NPCs ou movimentação |
| `_Docs/ideias e sugestoes.md` | Ideias não aprovadas | Só se o dono citar |
| `_Docs/protocolo_modo_super.md` | O Modo Super: como coordenar ajudantes, do prompt à junção. Serve para outros projetos | Antes de abrir um ajudante, e ao juntar o trabalho dele |
| `_Docs/prompt/` | Recados entre o Claude Code e o Claude Web. É histórico: pode estar vencido | Só se o dono citar |

Se dois arquivos discordarem sobre uma decisão do jogo, vale o `regras_do_jogo.md`. Se um texto discordar do código, vale o código: corrigir o texto e avisar.

**Texto pode estar vencido.** Antes de agir por um número, uma tecla, um "hoje", um "falta" ou um "o mais novo" lido em documento, conferir na tabela ou no código. `relatorio.md`, `pesquisa.md`, `pesquisa2.md` e `prompt/` valem só na data em que foram escritos.

## Nunca

- **Git:** fazer commit, push, pull request ou merge. Criar branch, só com permissão. O dono cuida de tudo isso: não lembrar, não cobrar e não segurar tarefa por causa de commit. O projeto usa só a conta pessoal do dono, nunca a institucional.
- **`_Arquivo/`:** alterar, apagar, renomear, mover ou descompactar o que está lá. É o backup do dono, fora do Git: cada arquivo fica exatamente como foi baixado. É só para leitura. Para mudar qualquer coisa, **copiar antes** e mexer só na cópia: dentro do projeto, se for para o jogo, ou em `_Copias/` (criar quando precisar), se for experiência. **A principal pode procurar e baixar asset grátis de qualquer site, sem pedir,** por decisão dele em 23/12 (Fab) e 24/12/2026 (todos): uma pasta numerada por pacote, sem misturar com Mixamo, Quaternius ou outro, e uma linha no `assets.md` com o link. Pagar, criar conta, aceitar termos e pôr senha ou e-mail continuam com ele. O que não serve vai para `_Arquivo/Arquivo Morto/`, com o motivo no `LEIA-ME.txt` de lá: não usar nem sugerir o que está nele. Exceção: `03 - Vault Models Low Poly Style - Versao alternativas`, na biblioteca de personagens, é nossa. Lá entram os modelos que adaptamos, com o mesmo número do original.
- **`dados/mundo.json`:** sobrescrever. É o mapa que o dono arruma pelo Modo Editor. Quando a tarefa pede, só acrescentar no fim, com cópia antes, e avisar o dono para fechar o jogo sem salvar o mapa.
- **Arquivos `.glb` de `vila_modelos/`:** editar direto. São gerados por script.
- **O jogo de verdade:** rodar para testar, porque grava no progresso do dono. Os testes usam uma cópia.

## Como trabalhar

- Fazer uma tarefa por vez, e só o que foi pedido. Uma pergunta se responde sem mudar nada.
- **Antes de sugerir os próximos passos: a base primeiro.** Perguntar o que falta na base (as camadas do `movimento_novo.md`), e só dentro disso o que dá para fazer sem o dono. Rever se a lista antiga ainda faz sentido, em vez de repeti-la. Regra aprovada pelo dono em 23/12/2026, depois de o Claude propor salvar e cooperação com a base incompleta.
- Código simples, em GDScript com tipos. Nada de sistema sem uso agora.
- **Nada fixo no código que seja dado.** Nome de modelo, cor, medida de um caso ou lista que cresce vai para uma tabela: `dados/`, para o jogo, e `vila_modelos/tabelas/`, para os modelos. Pedido do dono.
- O código não depende do visual. Só `aparencia.gd` procura coisas dentro de um modelo.
- Defeito relatado pelo dono vira teste antes de ser corrigido.
- **Mudança grande ou dúvida em pessoa ou movimento:** criar o próximo NPC numerado a partir do último, sem mexer nos anteriores. O dono compara a evolução lado a lado. Conserto de defeito pode ir no próprio NPC. Qual NPC tem o quê está no `regras_do_jogo.md`.

**Assets:** só gratuitos. Nada de pagar ou doar. Testar, adaptar e transformar personagens existentes é permitido. Revender, não. Anotar o link de origem quando houver e não levantar o assunto licença.

## Uso consciente de tokens

O plano do dono tem limite. Economizar no que se repete, nunca no que evita erro: refazer um trabalho errado custa mais que um teste.

**A conferência é do tamanho do risco:**

| O que mudou | O que rodar |
|---|---|
| Só texto ou documento | Nada do jogo |
| Uma peça, sem efeito nas outras | O teste do assunto, e a suíte inteira uma vez no fim |
| Peça que muitas usam: `humano`, `cabeca`, `carregador`, `mundo`, progresso | O mesmo, mais um teste novo para o caso |
| Algo que aparece na tela | O mesmo, mais as fotos, uma vez no fim |
| Desempenho ou muitas pessoas | O mesmo, mais `medir` |

- **Testes:** juntar as mudanças e testar de uma vez. Não repetir o que passou, se nada mudou depois. Exceção: defeito que só aparece às vezes.
- **Personagem, roupa ou movimento:** antes de entregar, jogar com ele e filmar: `node testes/rodar.mjs filmar npcNN`, com o número do NPC. O dono pediu para não depender só do olho dele. O que parecer defeito na imagem se confirma com medida. Mexendo em corpo ou movimento, também `aprovar comparar` e `vigiar npcNN`.
- **Olhar os quadros e julgar,** regra do dono em 23/12/2026: em pessoa ou movimento, fotografar no estúdio, abrir os quadros um a um, ao lado da pessoa anterior, e perguntar "isto está bom, ou é trabalho preguiçoso?". Olhar ombro, braço, mão, coxa, pé e rosto, e não só o que mudou. Se parece ruim, não entregar, mesmo com todo teste passando. Aqui não vale o limite de três fotos.
- **Fotos:** abrir só as que mostram a mudança, no máximo três. Posição, distância e estado se conferem por teste, não por foto.
- **Leitura:** procurar antes de abrir, ler só o trecho e não reler o que está na conversa. Nunca listar ou vasculhar o `_Arquivo/` inteiro.
- **Comandos:** juntar em um só o que for possível e mostrar só a parte útil da resposta.
- **Sem loop:** se a mesma correção falhar duas vezes, parar, achar a causa e mudar de caminho. Se a terceira falhar, contar ao dono o que se sabe e perguntar.
- **Ajudantes (agentes):** autorizados pelo dono em 22/12/2026: três ao mesmo tempo, ou quatro com tarefas bem separadas. Regras em "Quem faz o quê".
- **Procurar pronto antes de fazer,** pedido do dono em 24/12/2026: movimento, objeto ou corpo novo começa por ver o que já está guardado (`assets.md`, `pesquisa.md`, `visitantes/`) e depois a internet. O que promete vira um visitante, o dono joga e escolhe, e só o escolhido vem para o nosso corpo. Foi assim que o npc_z06 e o npc_z08 pouparam semanas. Baixar grátis não precisa de pedido (ver "Nunca", `_Arquivo/`).
- **Pedido grande ou ambíguo:** perguntar antes de fazer, se a resposta mudar o trabalho.

## Antes de entregar

1. **Limpar.** Tirar código, arquivo, nome e anotação que não servem mais.
2. **Simplificar.** O que se repete vira uma peça. Valor usado em mais de um lugar ganha um nome. Coisas do mesmo tipo viram linhas de tabela.
3. **Organizar.** Ordem numérica para o que tem número e alfabética para o resto, a não ser que a ordem tenha função, como a de um menu. Número é fixo e nunca é reaproveitado.
4. **Pensar em escala.** Funcionaria com 100 no lugar de 3?
5. **Conferir,** conforme a tabela acima. Se arquivo foi criado, apagado ou renomeado: `node testes/conferir_organizacao.mjs`. Um assunto: `node testes/rodar.mjs 08`. Todos: `node testes/rodar.mjs tudo`, uns três minutos. Não lançar as partes à mão: os testes de todas as pastas dividem 8 vagas. Fotos: `node testes/rodar.mjs fotos`, e mandar ao dono as que importam. Não entregar com teste falhando.
6. **Atualizar os documentos** que a mudança deixou vencidos, e o `pendencias.md`. Procurar em `_Docs/` inteiro o nome do que mudou: a mesma coisa costuma estar em mais de um lugar.

Melhoria grande não entra junto: vai para o `pendencias.md`.

## Como falar com o dono

- Português simples e curto, sem código na conversa.
- Dizer o que mudou, como testar, o que só dá para conferir jogando, o que falta decidir e, em poucas linhas, o que foi limpo.
- Se uma cena ou um script mudou, lembrar de recarregar na Godot: Projeto > Recarregar Projeto Atual.

## Como escrever os documentos

- Cada assunto mora em um arquivo só. Os outros apontam para ele.
- Frases curtas e nomes exatos de arquivos, teclas e peças.
- Escrever o que vale hoje. O que já passou sai, porque o Git guarda.
- Separar o que o dono decidiu do que é escolha do Claude ou ideia.

## Quem faz o quê

- **Claude Code:** mexe em código, cenas, modelos e documentos, e testa na Godot.
- **Outros assistentes** (Codex, Copilot, Antigravity): fazem tarefas simples que o dono delegar. As instruções deles estão no `AGENTS.md`, na raiz. Só um assistente mexe em cada pasta por vez. Ao encontrar mudança que não é sua, não desfazer: pode ser deles ou do dono.
- **Ajudantes da principal (o "Modo Super"; passo a passo em `protocolo_modo_super.md`),** autorizados pelo dono em 22/12/2026. A principal passa a tarefa, confere, junta e testa; o dono não leva recado.
  - Cada um trabalha só na cópia dele, em `_Copias/ajudantes/`: `node testes/ajudante.mjs criar NOME`, depois `ver` e `juntar`. Sem Git.
  - Não mudam `CLAUDE.md`, `pendencias.md`, `relatorio.md`, `regras_do_jogo.md` nem `dados/mundo.json`: contam à principal o que precisa entrar. Não abrem outros ajudantes, não usam Git e não vão à internet. **Exceção, pedida pelo dono em 24/12/2026:** ajudante de pesquisa vai à internet, só para ler. Não baixa nem muda arquivo; quem escreve no `pesquisa.md` é a principal.
  - Só em tarefas que não mexem nos mesmos arquivos. Trabalho de ajudante só entra depois de a principal ler a mudança, e com a suíte inteira passando depois de juntar.
- **Rodada aprovada vai até o fim sem parar,** por decisão do dono em 22/12/2026. Dúvida vai para "Perguntas para o dono", no `relatorio.md`. Parar só se algo puder estragar o que ele aprovou. **A ordem de agora é "A base primeiro", no `pendencias.md`,** e cada passo só começa quando ele disser. O que está como "Depois" lá (salvar, ferramentas e cooperação) espera a permissão dele. O que ele precisa jogar se acumula em "Conferir no PC", do mais importante ao menos.
- **Outra sessão no VS Code** (`vila_branch01`, branch `branch01`): parada desde 22/12/2026. A pasta fica; se o dono a usar de novo, cada sessão só escreve na sua.
- **Para delegar,** a tarefa precisa ter resultado fácil de conferir, e o `pendencias.md` precisa dizer quais arquivos mudar e como saber que deu certo. Sugerir ao dono quando uma tarefa servir para isso.
- **Claude Web:** dá ideias e revisa. Lê tudo, mas só escreve em `_Docs/prompt/`. O que está lá é proposta: só executar quando o dono pedir.
- Para avisar o Claude Web, gravar o próximo arquivo numerado em `_Docs/prompt/` e dizer ao dono só "deixei um prompt pro Claude Web".
