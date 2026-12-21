# Pendências

O que falta fazer e o que falta o dono conferir.

## Como funciona

1. As etapas estão em ordem de dependência: cada uma decide a seguinte. Dentro dela, a ordem é a sugerida.
2. O dono escolhe uma tarefa pelo número. O Claude Code faz, testa e passa para **Conferir no PC**.
3. O dono joga o roteiro e diz os números que falharam. Os outros contam como aprovados e saem da lista.

O número é fixo e nunca é reaproveitado. A próxima tarefa nova é a **105**. O porquê de cada tarefa está no `pesquisa.md`.

**O objetivo de agora, decidido pelo dono:** um bom padrão de corpo, feminino e masculino, no estilo da Cargo Girl. As características vêm depois dele.

## Etapa 1: provar, com testes pequenos

**É aqui que estamos.** São dois testes que decidem como será o corpo padrão. Cada um em uma cópia, sem mudar o jogo, e o dono vê a foto antes de qualquer coisa entrar.

| Ordem | Nº | Tarefa | O que decide | Pronta quando |
|---|---|---|---|---|
| 1º | 59 | **Engrossar o corpo pelo osso,** com `set_bone_skin_scale`, da Godot 4.8. **Testado e funcionou,** parado e sentado, na mulher e no homem. Só a barriga redonda continua precisando de deformação. Falta o dono escolher pelas fotos | Se as roupas engordam sozinhas, ou se cada uma precisa guardar as deformações | Fotos lado a lado com o jeito de hoje, e o dono escolhe |
| 2º | 64 | **Medir o peso.** 100 pessoas com 2, com 5 e com 5 peças juntadas em uma malha | Se as peças precisam ser juntadas. Ninguém publicou essa medida | Os três números estão no `pesquisa.md` |

**No fim da etapa:** o dono e o Claude Code escolhem o jeito definitivo.

## Etapa 2: preparar, antes de construir

Ficam caras se vierem depois das roupas.

| Ordem | Nº | Tarefa | Por que antes | Pronta quando |
|---|---|---|---|---|
| 1º | 60 | **Progresso que aguenta mudanças.** Hoje, mudar a versão joga o progresso fora. Passos de versão, tabela de nomes trocados e 3 cópias | Modelos vão sair e mudar de nome | Um progresso antigo, guardado em `testes/`, abre inteiro |
| 2º | 61 | **Folha única de imagens** para as peças de pessoa | Mudar com 2 modelos é fácil, com 50 roupas não | Dois modelos dividem a mesma folha, sem diferença na tela |

## Etapa 3: construir o corpo padrão

Precisa das etapas 1 e 2.

| Ordem | Nº | Tarefa | Pronta quando |
|---|---|---|---|
| 2º | 67 | **A altura não pode depender do cabelo.** Hoje um coque alto encolhe a pessoa inteira: o pescoço das mulheres vai de 1,41 a 1,47 m, e deveria ser 1,45 em todas. O homem deveria ter 1,50, e tem 1,47 | O pescoço de todos fica na altura de `corpos.json`, e um teste confere |
| 3º | 65 | **Os dois corpos padrão,** feminino e masculino, com escala, pescoço e tamanho do crânio fixados. A mulher caminha para ser a npc25, com cabelo. O homem usa a imagem que já temos, e falta gerar o rosto e o corpo como os dela. Ver `_Docs/material_corpos/pedido.md` | O dono aprova os dois, parados e em movimento |
| 4º | 66 | **As primeiras roupas.** A `calca_larga` já serve nos dois corpos, em gordo e magro, e muda de cor. Faltam a camisa e separar o calçado da calça, feitos no Tripo. Os pedidos estão no `_Docs/material_corpos/pedido.md`. Depois, vestir e tirar pelo jogo | Camisa, calça e calçado trocados um a um, pelo jogo |

## Etapa 4: o movimento padrão

Não depende das etapas 2 e 3, e pode ser feita no meio delas.

| Ordem | Nº | Tarefa | Pronta quando |
|---|---|---|---|
| 1º | 57 | **Naturalidade barata,** por cima dos movimentos que já temos: cada pessoa começa em um ponto diferente, olha em volta, inclina ao arrancar, frear e virar, e olha para quem fala | Duas pessoas paradas não respiram juntas, e a cabeça vira para quem fala |
| junto | 62 | Quem está parado não calcula a inclinação na curva | O `medir` não piora, e a curva continua igual |
| 2º | 54 | **Enxugar os movimentos:** guardar só os quadros que fazem falta | Cada corpo guarda menos da metade dos quadros, e os testes 20, 21 e 22 passam |
| 3º | 56 | **Jeitos de se mexer:** uma tabela diz, ação por ação, de onde vem o movimento, e cada pessoa tem o seu | Duas pessoas com o mesmo corpo andam diferente, e a ficha troca o jeito |
| 4º | 15 | **Escolher o movimento padrão de cada ação.** É do dono, comparando na fila. Para ter mais opções, baixar do Mixamo os da lista do `pesquisa.md` | O dono escolheu cada ação |

## Etapa 5: a vila

Nenhuma depende das outras etapas. Servem para variar.

| Nº | Tarefa | Pronta quando |
|---|---|---|
| 32 | **Ver quem está atrás de uma casa.** É pequena: a receita está no `pesquisa.md` | A silhueta da pessoa aparece atrás de qualquer casa |
| 31 | **O grupo com a caixa grande gira e desvia,** e testa se há caminho antes de chamar alguém | O grupo dá a volta em uma caixa pequena no caminho |
| 33 | **Entrar em casas.** Sugestão: mesmo lugar, escondendo telhado e parede da frente. As de hoje são maciças, e os NPCs não sobem degrau maior que 0,1 m. Precisa da escolha 34 | Jogador e NPC entram e saem. O dono decide se o interior é no mesmo lugar ou em outra cena |
| 55 | **Parar a animação de quem está fora da tela** | O `medir` mostra ganho, e quem volta à tela está na pose certa |
| 27 | **Testes mais práticos.** Tirar só a foto pedida, como `rodar.mjs fotos 26`, e um arquivo de clique duplo que roda os testes. Serve para delegar | Pedir um número tira só aquela foto, e o clique duplo grava o resultado em um texto |

## Antes de pagar um gerador

| Nº | Tarefa | Pronta quando |
|---|---|---|
| 68 | **Aproveitar o Tripo Pro,** já assinado. A lista do que gerar está no `_Docs/material_corpos/pedido.md` | Os créditos do mês viraram peças usadas no jogo |
| 69 | **Provar o Hunyuan3D no PC do dono,** grátis, com as quatro vistas da mulher. Precisa baixar programas grandes: pedir antes | Uma foto ao lado da do Tripo, e o dono escolhe |

## Ideias que nasceram da npc21

| Nº | Tarefa | Pronta quando |
|---|---|---|
| 74 | **Usar os movimentos novos do Mixamo,** já baixados e descritos em `assets.md`: sentar, virar, conversar e trabalhar | Cada ação da vila tem o seu, e o dono escolheu vendo |
| 75 | **Pesquisa funda de braços, ombros e pescoço:** como outros jogos pequenos resolvem as dobras. Pedido do dono | O `pesquisa.md` diz o que copiar, com os links |
| 86 | **As regras do combate.** Se a morte é de vez, quem são os inimigos, os aliados e os neutros, e como os moradores ajudam na luta. **O dono mandou esperar** o combate básico ficar bom | O dono respondeu, e está no `regras_do_jogo.md` |
| 87 | **NPC que luta:** revida, defende quem está com ele e ataca o inimigo. Modelo: a inteligência do Overgrowth, no `pesquisa.md`, e o `pesquisa2.md` (achados A12, V11 a V14). Precisa da 86 | Um morador e o jogador vencem juntos quem um sozinho não venceria |
| 88 | **O que falta na movimentação básica:** andar de lado e de costas fora da guarda, virar no lugar, começar e parar de correr, sentar e levantar com movimento, e pôr a caixa no chão se abaixando. Parte já está no `assets.md`. Como o ALS faz: `pesquisa2.md`, achados L1 a L8. Entra só na npc28. Já medido: o ritmo da animação acompanha a velocidade, e andando o pé apoiado escorrega só 3 a 9 cm/s | Nenhuma ação comum troca de pose de uma vez |
| 84 | **Mão dada e puxar,** com a palma certa, como nos objetos | Vistas de perto, as mãos se encontram |
| 98 | **O golpe procura o alvo:** o braço se ajusta um pouco para chegar à cabeça ou ao corpo de quem está na frente, como as mãos na caixa  **Como o Overgrowth faz:** três versões do golpe, alta, média e baixa, misturadas pela altura do alvo. Ver `pesquisa.md` | O punho encosta em quem apanha, em qualquer altura |
| 101 | **O resto do olhar do Overgrowth:** correndo, alternar entre o caminho e o alvo, e o corpo se ajeitar para não perder o equilíbrio depois de virar a cabeça. A mola, o balanço ao falar e o sensor de proximidade já estão feitos | Correndo, a pessoa olha o caminho e o alvo, alternando |
| 78 | **O teste 12 acusa, ao acaso, um erro de dentro da Godot** (`slot >= slot_max`), logo depois de reabrir o jogo, com as conferências certas. Com vários testes ao mesmo tempo, aparece em metade das vezes. Desligar o desvio das pessoas (`avoidance_enabled`) antes de trocar de mapa **não resolveu** | A causa foi achada, e o teste passa 50 vezes seguidas |
## Pesquisas

| Nº | Assunto | Situação |
|---|---|---|
| 63 | **O que ainda está raso:** som e voz, interface, e como outros jogos ensinam o jogador a cooperar | Aberta. Nenhuma trava as etapas. A de ensinar a cooperar vem antes de o NPC propor ajuda |
| | Os 5 links no alto do `pesquisa.md`, que o Claude não conseguiu abrir | Com o dono, sem pressa. A palestra do Overgrowth ajuda a etapa 4 |

## Em espera

| Nº | Tarefa | O que falta |
|---|---|---|
| 12 | Abrir caminho em grupo: um obstáculo que só sai com mais de uma pessoa. A primeira parte, com a caixa grande, está feita | **O dono mandou esperar.** Antes, ele quer um teste com duas barreiras: uma baixa, que se passa pulando, e outra que só se passa dando a volta |
| 34 | Escolher o estilo das construções e dos móveis. Ideia do dono, em aberto: chão e ambiente em voxel; pessoas, construções e móveis em low poly | O dono olhar as duas casinhas. A voxel tem 113 mil triângulos, e a low poly, 18 mil. Se a voxel ganhar, precisa emagrecer |
| 47 | Cortar gola alta: a `gothic_nun` e a `forest_elf` | A etapa 1. Se o corpo virar partes, o corte muda |
| 19 | Voz: som curto ao falar, diferente para homem, mulher, idoso, criança e monstro | A pesquisa 63, e os corpos padrão |
| 36 | Versões alternativas de cada modelo do Vault, na pasta `03`. Prontas: 07 e 10 | **Sem prioridade, por decisão do dono** |
| 104 | **As velocidades do jogo e as dos movimentos.** A medida dos passos da guarda foi corrigida para todos. A regra do dono (as pernas aceleram no máximo 1,3 vez) está só na npc29, pela coluna `ritmo_maximo`. Falta o dono jogar e dizer se passa para todos. Se ficar lento, baixar passos de guarda maiores no Mixamo | **O dono confere a npc29** |
| 103 | **Os moradores lembram do que o jogador fez:** ajudou, bateu, roubou, e passam a tratá-lo de outro jeito. Modelo: o Veloren, no `pesquisa2.md` (achados V6, V7 e V13) | **O dono aprovou a ideia e mandou esperar:** o foco agora é o movimento |
| 70 | O Vault como guarda-roupa: tirar roupas dos modelos dele e vestir no corpo padrão | **O dono mandou esperar.** Antes, o corpo padrão pronto |

**Bem mais para a frente**, por decisão do dono: rotina por hora, com dormir, trabalhar e passear (13), e as características físicas das pessoas.

## Conferir no PC

Feitas e testadas pelo Claude Code. Falta o dono jogar. **Só o primeiro grupo ajuda a etapa de agora.** Os outros podem esperar. Todos estão parados na fila: para alguém andar, F1 e a caixinha "Anda".

**1. Ajuda a decidir o corpo padrão**

- [ ] **88, primeira parte:** a **npc28**, ao lado da npc26 na fila. 8 até ela. Segurando **Alt**, andar com W A S D, também na diagonal (duas teclas): ela fica virada e anda de lado e de costas. A diagonal foi corrigida depois do relato do dono: o pé escorregava 1,1 m/s, agora menos de 0,25. E andar contra ela parada, com outra pessoa: ela sai da frente olhando para quem vem. Parece natural?
- [ ] **104:** a **npc29**, de cabelo loiro, ao lado da npc28. Em guarda perto de alguém, andar para os lados e para trás: as pernas no ritmo certo, e mais devagar. Segurando Alt, de lado. Comparar com a npc28. Lento demais?
- [ ] **58:** as 17 pessoas em fila, em frente às casinhas. A última, a npc24, foi aprovada pelo dono como base. A npc25 é ela com uma cabeça nova, careca, e a npc26, com cabelo. **O rosto está bom?** F1 e botão direito em uma delas abre a ficha, com os movimentos primeiro
- [ ] **45:** o cabelo separado do rosto. F1, botão direito na npc26, e clicar no cabelo da ficha para trocar entre `coque`, `coque_baixo` e `curto`
- [ ] **79:** F2, F3 e F4, jogando, sem o Modo Editor
- [ ] **81:** na npc26, pular, correr, sentar, acenar e comemorar. Ombro, cotovelo e coxa parecem de gente?
- [ ] **85:** na npc26, de perto (F4): o pescoço ainda tem linha? Segurando a caixa, parada e andando, a mão parece certa? Na ficha (F1, botão direito nela), clicar em cada movimento "só para ver" e dizer quais ficam.
- [ ] **89:** a luta. 8 até chegar na npc26: os de cubos não sabem lutar. Q, soco, chute e defesa, perto da npc25. Os botões são bons? O tombo está lento?
- [ ] **92:** no tatame branco, depois do fim da fila: dez golpes matam? O número em cima da cabeça ajuda? 5 revive todos? E clicar rápido emenda os socos?
- [ ] **93:** na guarda, andar para os lados e para trás, a sequência de quatro socos, a esquiva e as lascas. O golpe tem peso? Agora com mãos fechadas, soco forte novo e a câmera tremendo de leve quando o golpe acerta
- [ ] **94:** a pista, agora com o pulo da cerca corrigido, na estrada leste, com a npc26: Espaço na cerca e nos muros, C correndo na barra, F na escada. E com alguém seguindo: ele passa também?
- [ ] **95:** pegar a caixa do chão: a pessoa se abaixa. Ficou lento?
- [ ] **96:** segurar o botão direito e arrastar gira a câmera, e as teclas acompanham. 8 troca de pessoa, jogando e no Modo Editor
- [ ] **99 e 100:** o olhar e os desenhos de conferência. Com o 6 ligado, conversar com alguém, lutar no tatame, chegar perto da cerca e pegar a caixa. A cabeça parece de gente? Os desenhos ajudam?
- [ ] **102:** a defesa nova, com os antebraços na frente do rosto, e o sensor de proximidade do olhar: chegar perto de alguém, de frente e de lado. Encara demais? Olha pouco?
- [ ] **97:** o punho fechado, de perto (F4), em guarda e socando. E as mãos andando e paradas, que agora dobram os dedos de leve
- [ ] **90:** as mãos na caixa, no balde, no chapéu e na caixa grande, parada e andando
- [ ] **77:** todos olham para a frente ao andar, e a cabeça balança pouco. Ficou natural?. E a npc04 acenando: a regata não estica mais. O homem, npc15, perdeu o olho repetido na bochecha
- [ ] **73:** todos piscam, do npc04 ao npc26. Alguma mecha de cabelo some quando o olho fecha?
- [ ] **71:** a terceira pessoa, agora no F4. Segurar a roda do mouse e arrastar gira. Ainda atravessa paredes
- [ ] **49:** o npc15 veste a primeira roupa de verdade, a `calca_larga`. Com F1, um clique nele e 8, andar e sentar com ele. A pele atravessa o pano em algum lugar?
- [ ] **53:** do npc04 ao npc08, agora feitos por peças. Continuam com a mesma cara?
- [ ] **43, 44, 46 e 48:** do npc09 ao npc11, misturas de cabeça, corpo, cor e peso. Dá para ver a emenda no pescoço?
- [ ] **35:** o npc06, ao lado do npc07. Convence como homem?
- [ ] **38:** o npc08, a alfaiate. F1, clicar nela e 8 para jogar com ela. Andar, correr e sentar. A saia convence?
- [ ] **39:** com alguém do npc04 em diante, levar uma caixa, segurar a caixa grande e sentar. Alguma mão ou perna atravessa?
- [ ] **29:** jogar com o npc04 ou o npc05. Andar, correr, acenar e puxar

**2. Modo Editor**, com F1

- [ ] **51:** grupos que abrem e fecham, com rolagem. Marcar e desmarcar "Anda" em uma pessoa e em todas, e testar M. Salvar, reabrir e ver se continuam assim
- [ ] **52:** em PESSOA NOVA, clicar em `feminino` e em `masculino`. Nascem completos?
- [ ] **4 e 6:** clicar em um objeto da lista e arrastar. Salvar com Ctrl + S e reabrir
- [ ] **30:** colocar algumas das peças de natureza e dizer quais ficam
- [ ] **8 e 14:** T várias vezes. A noite está escura demais? O dia de 24 minutos está bom?
- [ ] **15 e 16:** V troca as animações das pessoas de cubos, do npc01 ao npc03

**3. O cenário**

- [ ] **34:** as duas casinhas e as duas mesas ao norte, a oeste da estrada: low poly à esquerda, voxel à direita. Qual combina mais com as pessoas?
- [ ] **41:** andar pela estrada reta, para cima na tela, até a ponta norte do mapa

**4. Uma pessoa**

- [ ] **2 e 3:** com "Anda" marcado no npc02 e no npc03, ver se passeiam, desviam e sentam. O jeito de andar parece natural?
- [ ] **5:** F perto de alguém, mais de uma vez. Ela se vira e responde
- [ ] **20:** segurar F perto de alguém, e segurar G. Soltar no meio cancela. O tempo de segurar está bom?
- [ ] **17:** E perto de alguém ("Puxar"). Andar, correr e virar de repente. Solta com E, pulando ou indo para longe. Sentada, ela levanta
- [ ] **18:** "Siga-me" no npc02 e no npc03. Correr, passar entre os bancos e dar a volta no poço
- [ ] **37:** chegar perto de um chapéu no chão, E para pegar, R para pôr e tirar. Para tirar o dos fazendeiros: F1, selecionar um deles, J, F1 e R. Passar o chapéu de uma pessoa para outra, fechar e abrir o jogo

**5. Ordens e caixa grande**, segurando F no npc02

- [ ] **11:** "Espere em...", "Leve caixas..." de X para Y e "Dê um recado..." ao npc03. Com a mesma ordem, os dois dividem as caixas
- [ ] **12:** a caixa grande fica abaixo e à direita da praça. Segurar sozinho com E, e soltar. Depois, "Caixa grande...", "Ajude a erguer", e andar com ela
- [ ] **23:** "Caixa grande...", "Pegue". Sair de perto e ver se ela te acha para contar que não consegue
- [ ] **24:** "Caixa grande...", "Chame alguém e leve...", escolher o npc03 e o lugar
- [ ] **25:** o mesmo que o 24, com a pessoa chamada sentada
- [ ] **21:** "Ajude a erguer" e não ir ajudar. Em até 40 segundos ela larga e diz "Cansei de esperar."

**6. Sair, voltar e arquivos**

- [ ] **7 e 9:** levar uma caixa para longe, Esc, Sair e abrir de novo. Ela ficou lá? Testar também Recomeçar
- [ ] **10:** em `dados/npcs.json`, trocar `rapaz` por `moca` no npc01 e apertar F5. Depois, desfazer
- [ ] **28:** em `_Docs/assets.md`, preencher o link que falta: cenário 04

## Escolhas do Claude Code que o dono pode mudar

- Os corpos padrão: `cargo_pants_girl` no feminino e `fazendeiro` no masculino, só até o homem novo chegar. O dono não o aprovou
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
