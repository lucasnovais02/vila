# Pendências

O que falta fazer e o que falta o dono conferir.

## Como funciona

1. O dono escolhe uma tarefa pelo número.
2. O Claude Code faz, testa e passa a tarefa para **Conferir no PC**.
3. O dono joga o roteiro e diz os números que falharam. Os outros contam como aprovados e saem da lista.

O número é fixo e nunca é reaproveitado. A próxima tarefa nova é a **54**.

## Prontas para começar

O foco é a estrutura. Aqui a ordem é a sugerida pelo Claude Code, e não a dos números.

| Nº | Tarefa | O que a estrutura ganha | Pronta quando |
|---|---|---|---|
| 27 | **Testes mais práticos.** Tirar só a foto pedida, como `rodar.mjs fotos 26`, e um arquivo de clique duplo que roda os testes e grava o resultado | Conferir gasta menos tempo e tokens | Pedir um número tira só aquela foto, e o clique duplo grava o resultado em um texto |
| 31 | **O grupo com a caixa grande gira e desvia.** Hoje ele só anda sem girar e para em caixas pequenas | Grupos andam por lugares com casas e muros. Mais útil quando houver mais casas | O grupo dá a volta em uma caixa pequena no caminho |
| 32 | **Ver quem está atrás de uma casa.** Com casas altas, a câmera perde o jogador de vista | O cenário alto não atrapalha mais, seja qual for o modelo | Ao passar atrás de uma casa, ela fica transparente ou o contorno da pessoa aparece |
| 33 | **Entrar em casas.** As de hoje são maciças. Os NPCs não sobem degrau maior que 0,1 m. O pacote 04 traz um quarto mobiliado que pode servir de base: o dono está avaliando | Porta e interior que servem para qualquer casa | Jogador e NPC entram e saem. O dono decide se o interior é no mesmo lugar ou em outra cena |
| 49 | **Separar roupa e pele.** Hoje são a mesma malha, e embaixo da roupa é oco. Estudar como fazer, talvez com um programa como o Blender | Roupa vira item de vestir, como já é o chapéu | O dono e o Claude Code escolhem o caminho, com um teste de uma peça só |
| 47 | **Cortar gola alta:** a `gothic_nun` e a `forest_elf`, de gola colada no queixo | Mais modelos servem para misturar | As duas estão em `vila_modelos/pessoas/` e passam nos testes |
| 45 | **A segunda troca: cortar na cintura.** Tronco e pernas passam a ser peças separadas | A prova de que a tomada padrão vale para outra parte do corpo | Duas pessoas com o mesmo tronco e pernas diferentes |

## Em espera

| Nº | Tarefa | Pronta quando | O que falta |
|---|---|---|---|
| 12 | Abrir caminho em grupo. A primeira parte, com a caixa grande, está feita | Um obstáculo só sai com mais de uma pessoa | **O dono mandou esperar.** Antes, ele quer um teste com duas barreiras: uma baixa, que se passa pulando, e outra que só se passa dando a volta |
| 15 | Escolher as animações | O dono escolhe, para cada ação: as nossas, as do Quaternius ou as do Mixamo | As pessoas do npc04 em diante já usam as do Mixamo em parado, correr e levar caixa. Andar, sentar e pular ainda são do Quaternius. O dono dizer se ficam |
| 19 | Som curto ao falar, como em Zelda, diferente para homem, mulher, idoso, criança e monstro | Cada tipo tem a sua voz, em uma coluna `voz` dos moldes | Só anotada, ainda é cedo |
| 34 | Escolher o estilo das construções e dos móveis. Ideia do dono, ainda em aberto: chão e ambiente em voxel; pessoas, construções e móveis em low poly | A escolha está no `regras_do_jogo.md` | O dono ver as duas casinhas no jogo. A voxel tem 113 mil triângulos e a low poly, 18 mil. Se a voxel ganhar, precisa emagrecer |
| 36 | Versões alternativas de cada modelo do Vault, da pasta `02`, guardadas na pasta `03 - Vault Models Low Poly Style - Versao alternativas` com o mesmo número | Cada modelo tem pelo menos uma versão | **Sem prioridade, por decisão do dono.** Prontas: 07, fazendeiro, e 10, que ganhou esqueleto. Melhor começar por quem tem roupa larga e cabelo curto |
| 40 | Mãos que se ajustam sozinhas a objetos de qualquer tamanho, calculadas na hora | Um objeto novo marca onde as mãos vão, e qualquer pessoa acerta | Ainda é cedo. Vale a pena quando houver muitos objetos de tamanhos diferentes |

**Bem mais para a frente**, por decisão do dono: rotina por hora, com dormir, trabalhar e passear (13), e as características físicas das pessoas.

## Conferir no PC

Feitas e testadas pelo Claude Code. Falta o dono jogar. Dá para fazer uma parte por dia.

**1. Só olhar**, sem tocar em nada por uns minutos

- [ ] **2 e 3:** a moça e o velho passeiam, desviam e sentam. O jeito de andar parece natural?

**2. Uma pessoa**

- [ ] **5:** F perto de alguém, mais de uma vez. Ela se vira e responde
- [ ] **20:** segurar F perto de alguém, e segurar G. Soltar no meio cancela. O tempo de segurar está bom?
- [ ] **17:** E perto de alguém ("Puxar"). Andar, correr e virar de repente. Solta com E, pulando ou indo para longe. Sentada, ela levanta
- [ ] **18:** "Siga-me" na moça e no velho. Correr, passar entre os bancos e dar a volta no poço

**3. Ordens**, segurando F na moça

- [ ] **11:** "Espere em...", "Leve caixas..." de X para Y e "Dê um recado..." ao velho. Com a mesma ordem, os dois dividem as caixas

**4. Caixa grande**, abaixo e à direita da praça

- [ ] **12:** segurar sozinho com E, e soltar. Depois, "Caixa grande...", "Ajude a erguer", e andar com ela
- [ ] **23:** "Caixa grande...", "Pegue". Sair de perto e ver se ela te acha para contar que não consegue
- [ ] **24:** "Caixa grande...", "Chame alguém e leve...", escolher o velho e o lugar
- [ ] **25:** o mesmo que o 24, com a pessoa chamada sentada
- [ ] **21:** "Ajude a erguer" e não ir ajudar. Em até 40 segundos ela larga e diz "Cansei de esperar."

**5. Modo Editor**, com F1

- [ ] **4 e 6:** clicar em um objeto da lista e arrastar. Escolher em PESSOA NOVA, salvar com Ctrl + S e reabrir
- [ ] **8 e 14:** T várias vezes. A noite está escura demais? O dia de 24 minutos está bom?
- [ ] **15 e 16:** V troca as animações. Sair com F1 e ver a vila andando

- [ ] **51:** a lista tem grupos que abrem e fecham, com rolagem. Na caixinha "Anda", ou com M, deixar uma pessoa parada, e depois todas. Salvar, reabrir e ver se continuam assim
- [ ] **52:** em PESSOA NOVA, clicar em `feminino` e em `masculino`. Nascem os dois corpos padrão. São esses os modelos que você quer de base?

- [ ] **53:** do npc04 ao npc08, agora feitos por peças como os outros. Continuam com a mesma cara? Tirar o chapéu do npc06 e do npc07

- [ ] **29:** o npc04 e o npc05 estão na praça. F1 e J para jogar com um deles. Andar, correr, sentar, levar caixa, acenar e puxar.

- [ ] **30:** F1 e olhar a lista: há 21 peças novas de natureza, como árvores de outono, ciprestes, flores e cogumelos. Colocar algumas e dizer quais ficam
- [ ] **41:** andar pela estrada reta, para cima na tela, até a ponta norte do mapa
- [ ] **34:** as duas casinhas e as duas mesas ao norte, a oeste da estrada: low poly à esquerda, voxel à direita. Qual combina mais com as pessoas?

- [ ] **35:** ver o npc06, o fazendeiro, ao lado do npc07, a personagem original, em frente às casinhas. F1 e J para jogar com ele. Andar, correr, levar caixa e puxar. Convence como homem?

- [ ] **37:** chegar perto de um chapéu no chão, E para pegar, R para pôr e tirar. Para tirar o dos fazendeiros: F1, selecionar um deles, J, F1 e R. Passar o chapéu de uma pessoa para outra, fechar e abrir o jogo

- [ ] **38:** na lista, em FORA DO MAPA, clicar no npc08, a alfaiate que ganhou esqueleto. Andar, correr e sentar. A saia convence?

- [ ] **39:** com alguém do npc04 em diante, levar uma caixa, segurar a caixa grande e sentar. Alguma mão ou perna atravessa?

- [ ] **43, 44, 46 e 48:** na lista, em FORA DO MAPA, colocar do npc09 ao npc13: misturas de cabeça, corpo, cor e peso, com dois homens. Andar, correr, sentar, levar caixa e pôr chapéu. Dá para ver a emenda no pescoço?

**6. Sair e voltar**

- [ ] **7 e 9:** levar uma caixa para longe, Esc, Sair e abrir de novo. Ela ficou lá? Testar também Recomeçar

**7. Nos arquivos**

- [ ] **10:** em `dados/npcs.json`, trocar `rapaz` por `moca` no npc01 e apertar F5. Depois, desfazer
- [ ] **28:** em `_Docs/assets.md`, preencher o link que falta: cenário 04

## Escolhas do Claude Code que o dono pode mudar

- Os corpos padrão: `cargo_pants_girl` no feminino e `fazendeiro` no masculino, o único homem que temos
- Os limites de cada medida do corpo, como até onde alguém pode ser gordo ou alto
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

## Com o dono

- [ ] Aulas de Godot: mudar a velocidade do rapaz, trocar o texto "Sentar" e criar uma pedra de outro tamanho
