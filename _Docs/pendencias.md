# Pendências

O que falta fazer e o que falta o dono conferir.

## Como funciona

1. O dono escolhe uma tarefa pelo número.
2. O Claude Code faz, testa e passa a tarefa para **Conferir no PC**, com o que testar.
3. Se o dono aprovar, a tarefa sai da lista. Se não, volta para **A fazer**.

O número é fixo e nunca é reaproveitado. A próxima tarefa nova é a **28**.

## A fazer

| Nº | Tarefa | Pronta quando | Situação |
|---|---|---|---|
| 12 | Abrir caminho em grupo. A primeira parte, com a caixa grande, está feita | Um obstáculo só sai com mais de uma pessoa | **Em espera, por ordem do dono.** Antes, ele quer um teste com duas barreiras: uma baixa, que se passa pulando, e outra que só se passa dando a volta |
| 15 | Escolher as animações | O dono escolhe: as nossas, as prontas do Quaternius ou uma mistura | **Em espera.** O dono gostou das prontas, mas quer antes um corpo melhor para vê-las. Comparação em `comparacoes/` |
| 16 | Escolher o visual das pessoas. A troca por coleções está pronta | Um modelo novo anda no jogo como coleção | **Em espera.** O dono está juntando modelos em `_Outros/`. O estilo procurado está no `regras_do_jogo.md` |
| 19 | Som curto ao falar, como em Zelda, diferente para homem, mulher, idoso, criança e monstro | Cada tipo tem a sua voz, em uma coluna `voz` dos moldes | Só anotada, ainda é cedo |
| 26 | Trocar o nome antigo das pastas nos scripts: `zDocs` e `zOutros` viraram `_Docs` e `_Outros` | `testes/rodar.mjs`, `vestir_esqueleto.mjs`, `modo_editor.gd` e `.gitignore` usam os nomes novos | **Autorizada, para delegar ao Codex** (detalhes abaixo). Até lá, as fotos dos testes saem em `zDocs/fotos`, e `vestir_esqueleto.mjs` não acha as animações |
| 27 | Tirar só as fotos pedidas, como `rodar.mjs fotos 26`. Hoje tira as 28 de uma vez | Pedir um número tira só aquela foto | **Falta o dono autorizar.** Economiza tempo e tokens |

### Detalhes da 26, para quem for fazer

Trocar `zDocs` por `_Docs` e `zOutros` por `_Outros`, só nestes arquivos:

- `testes/rodar.mjs`: 3 lugares, no comentário do topo, em `FOTOS` e na mensagem final
- `vila_modelos/ferramentas/vestir_esqueleto.mjs`: 2 lugares, no comentário e em `PACOTES`
- `scripts/interface/modo_editor.gd`: 1 lugar, no comentário do topo
- `.gitignore`: 1 lugar, em `/zDocs/fotos/`

Não mexer em `_Docs/prompt/`, que é histórico, nem em `_Outros/`. Não rodar `vestir_esqueleto.mjs`.

Deu certo se a busca por `zDocs` e `zOutros` não achar mais nada nesses quatro arquivos, e se `node testes/rodar.mjs` terminar com "Tudo certo".

**Se a 15 der nas prontas, falta acertar:** a corrida parece câmera lenta, as mãos não encaixam na caixa, os gestos são só "sim" e "não", e o braço não faz a pose de puxar.

**Bem mais para a frente**, por decisão do dono: rotina por hora, com dormir, trabalhar e passear (13), e as características físicas das pessoas.

## Conferir no PC

Feitas e testadas pelo Claude Code. Falta o dono jogar. O 12, o 15 e o 16 aparecem aqui pela parte que já está pronta.

| Nº | Tarefa | O que conferir |
|---|---|---|
| 2 e 3 | NPCs andam sozinhos e usam objetos | Deixar o jogo aberto uns minutos. A moça e o velho passeiam, desviam e sentam. O jeito de andar parece natural? |
| 4 | Lista de objetos no Modo Editor | F1, clicar em um item da lista, arrastar |
| 5 | Falar | F perto de alguém, mais de uma vez |
| 6 | Pessoa nova | F1, escolher em PESSOA NOVA, salvar com Ctrl + S, reabrir |
| 7 | Progresso salvo | Levar a caixa para longe, sair pelo menu, abrir de novo. Testar também Recomeçar |
| 8 | Dia e hora | F1 e T várias vezes. A noite está escura demais? O dia de 24 minutos está bom? |
| 9 | Sair | Esc, Sair |
| 10 | Tabelas | Em `dados/npcs.json`, trocar `rapaz` por `moca` no npc01 e apertar F5 |
| 11 | Pedidos | Segurar F na moça: "Espere em...", "Leve caixas..." de X para Y, e "Dê um recado..." ao velho. Dar a mesma ordem aos dois e ver se dividem as caixas |
| 12 | Treino em grupo, com a caixa grande | Ela fica abaixo e à direita da praça. Segurar com E sozinho, soltar com E. Depois, segurar F em alguém, "Caixa grande...", "Ajude a erguer", e os dois andarem com ela |
| 14 | Luz do dia e da noite | Pôr do sol e noite, com F1 e T. O texto "F Falar" some durante a fala |
| 15 e 16 | Trocar entre as nossas animações e as prontas | F1 e V. Sair com F1 e ver a vila andando com cada uma |
| 17 | Puxar uma pessoa | Chegar perto de alguém e apertar E ("Puxar"). Andar e correr: ela vem atrás, puxada pela mão. Virar de repente. Soltar com E, pulando ou indo para longe. Sentada, ela levanta. Na coleção `prontas` os braços ainda não fazem a pose. |
| 18 | Siga-me | Chamar a moça e o velho e passear: correr, passar entre os bancos, dar a volta no poço, pôr uma caixa no caminho |
| 20 | Rodas de opções | Segurar F perto de alguém e segurar G. Soltar no meio cancela. O tempo de segurar está bom? |
| 21 | Cansar de esperar | "Ajude a erguer" em uma pessoa só, sem ninguém ir ajudar. Em até 40 segundos ela larga e diz "Cansei de esperar." |
| 23 | Pedir a caixa grande a uma pessoa só | Segurar F na moça, "Caixa grande..." e "Pegue". Sair de perto e ver se ela te acha para contar |
| 24 | Dois NPCs levam a caixa grande sozinhos | Segurar F na moça, "Caixa grande...", "Chame alguém e leve...", escolher o velho e o lugar |
| 25 | Pedidos a quem está sentado ou de mãos ocupadas | Com a moça sentada, mandar o velho chamá-la para levar a caixa grande |

As tarefas 1 (testes) e 22 (arrumação do código) não têm o que conferir.

## Escolhas do Claude Code que o dono pode mudar

- Falar mostra uma frase curta, sem opções
- O jogo começa às 8 h, e um dia dura 24 minutos
- Sair não pergunta nada, porque o progresso é salvo. Só avisa se o mapa tiver mudança não salva
- A segunda roda fica aberta sem segurar nada. Clique ou F confirma, Esc ou botão direito cancela
- Depois de levar todas as caixas, a pessoa avisa e volta a passear
- O grupo não gira a caixa, só anda com ela em qualquer direção
- Com "Ajude a erguer", os NPCs esperam alguém dar a direção. Com "Leve para...", um deles guia
- A pessoa tenta por uns 5 segundos antes de desistir
- No recado, quem o leva só entrega e vai embora
- Duplicar uma pessoa cria outra, com o próximo número
- Com quem se fala, a pessoa para o que fazia, se vira e responde

## Limites conhecidos

- O grupo com a caixa grande não desvia de caixas pequenas: diz "A caixa ficou presa"

## Com o dono

- [ ] Aulas de Godot: mudar a velocidade do rapaz, trocar o texto "Sentar" e criar uma pedra de outro tamanho
