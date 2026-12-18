# Pendências

Lista de afazeres para melhorar a estrutura. Boa parte do trabalho é acompanhada pelo celular, com o PC ligado, sem o dono poder jogar na hora.

## Como funciona

1. O dono escolhe uma tarefa pelo número, por exemplo "faça a 2".
2. O Claude Code faz **uma tarefa por vez**, limpa e organiza o código, testa na Godot e manda fotos do jogo.
3. A tarefa vai para **Conferir no PC**, com o que testar.
4. O dono joga quando estiver no PC. Se aprovar, faz o commit e a tarefa vai para **Feito**.

Os números não mudam quando a ordem muda. Tarefa nova recebe o próximo número.

## A fazer

**A cooperação é a estrutura principal do jogo**, por decisão do dono. Por isso ela vem primeiro. A ordem dentro da lista é sugestão do Claude Code.

| Nº | Tarefa | Pronta quando | Falta o dono decidir |
|---|---|---|---|
| 12 | **Cooperação: trabalho em grupo**, segunda parte. O treino com a caixa grande está feito | Um obstáculo que só sai com mais de uma pessoa, e o caminho abre | Pedra fechando uma trilha? |
| 15 | Teste de animação pronta: feito com o rapaz, ao lado do atual. Ver `zDocs/comparacoes/` | O dono escolhe uma das três: ficar com as nossas, trocar pelas prontas ou misturar | Em espera: o dono vai comparar no PC |
| 16 | Coleções de modelos: a troca está pronta, com `vanilla` e `prontas` | Testar um pacote de personagens voxel com proporção de gente. **Chibi não**, por decisão do dono | Em espera: o dono vai dizer a temática do jogo |
| 19 | Som ao falar, diferente por tipo de pessoa (detalhes abaixo) | Cada tipo tem a sua voz | Só anotado, ainda é cedo |

### Detalhes da 19: a voz das pessoas

- Ideia do dono: um som curto ao falar, como em Zelda, sem dublagem.
- Muda conforme o tipo: homem, mulher, idoso, criança, monstro.
- Cabe em uma coluna `voz` na tabela de moldes, sem mudar mais nada.

**Bem mais para a frente**, por decisão do dono:

- 13: rotina por hora, com dormir, trabalhar e passear
- As características físicas detalhadas das pessoas

## Conferir no PC

Feitas e testadas pelo Claude Code. Falta o dono jogar.

| Nº | Tarefa | O que conferir |
|---|---|---|
| 1 | Testes guardados no projeto | Nada, é ferramenta |
| 2 e 3 | NPCs andam sozinhos e usam objetos | Deixar o jogo aberto uns minutos. A moça e o velho passeiam, desviam e sentam. O jeito de andar parece natural? |
| 4 | Lista de objetos no Modo Editor | F1, clicar em um item da lista, arrastar |
| 5 | Falar | F perto de alguém, mais de uma vez |
| 6 | Pessoa nova | F1, escolher em PESSOA NOVA, salvar com Ctrl + S, reabrir |
| 7 | Progresso salvo | Levar a caixa para longe, sair pelo menu, abrir de novo. Testar também Recomeçar |
| 8 | Dia e hora | F1 e T várias vezes. A noite está escura demais? O dia de 24 minutos está bom? |
| 9 | Sair | Esc, Sair |
| 15 e 16 | Trocar entre as nossas animações e as prontas | F1 e V. Sair com F1 e ver a vila andando com cada uma |
| 21 | Cansar de esperar | "Ajude a erguer" em uma pessoa só, sem ninguém ir ajudar. Em até 40 segundos ela larga e diz "Cansei de esperar." |
| 25 | Pedidos a quem está sentado ou de mãos ocupadas | Com a moça sentada, mandar o velho chamá-la para levar a caixa grande |
| 24 | Dois NPCs levam a caixa grande sozinhos | Segurar F na moça, "Caixa grande...", "Chame alguém e leve...", escolher o velho e o lugar |
| 22 | Arrumação do código das pessoas | Nada deve ter mudado no jogo |
| 23 | Pedir a caixa grande a uma pessoa só | Segurar F na moça, "Caixa grande..." e "Pegue". Sair de perto e ver se ela te acha para contar |
| 12 | Treino em grupo, com a caixa grande | Ela fica abaixo e à direita da praça. Segurar com E sozinho, soltar com E. Depois, segurar F em alguém, "Caixa grande...", "Ajude a erguer", e os dois andarem com ela |
| 11 | Pedidos | Segurar F na moça: "Espere em...", "Leve caixas..." de X para Y, e "Dê um recado..." ao velho. Dar a mesma ordem aos dois e ver se dividem as caixas |
| 20 | Rodas de opções | Segurar F perto de alguém e segurar G. Soltar no meio cancela. O tempo de segurar está bom? |
| 18 | Siga-me | Chamar a moça e o velho e passear: correr, passar entre os bancos, dar a volta no poço, pôr uma caixa no caminho |
| 14 | Luz do dia e da noite | Pôr do sol e noite, com F1 e T. O texto "F Falar" some durante a fala |
| 10 | Tabelas | Em `dados/npcs.json`, trocar `rapaz` por `moca` no npc01 e apertar F5 |
| 17 | Puxar uma pessoa | Chegar perto de alguém e apertar E ("Puxar"). Andar e correr: ela vem atrás, puxada pela mão. Virar de repente. Soltar com E, pulando ou indo para longe. Sentada, ela levanta. Na coleção `prontas` os braços ainda não fazem a pose. A pessoa pode se recusar, gostar ou resistir? Fica para depois |

Escolhas do Claude Code que o dono pode mudar:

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

## Com o dono

- [ ] Apagar a frase de teste do Claude Web no fim do `README.md`
- [ ] Aulas de Godot: mudar a velocidade do rapaz, trocar o texto "Sentar" e criar uma pedra de outro tamanho

## Feito

Nada ainda: as tarefas vêm para cá quando o dono aprovar.
