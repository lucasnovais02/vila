# Mão com ferramentas, e rosto

Pedido do dono em 21/12/2026: vem **antes das roupas**. Como a mão segura graveto, espada, enxada e caneca; e como fica o rosto lutando, apanhando e conversando. **Os dois estão feitos;** a mão mais nova é a da npc56, que a npc57 também usa. **O que vem agora,** no `pendencias.md`: a boca (229, sem prioridade) e trabalhar com a ferramenta (193). Os olhos vivos (228) estão prontos na npc61 e na npc62: `estrutura.md`, "Olhos vivos".

# Parte 1: a mão

## O que já temos

- **Do `homem_p13` em diante, cada dedo tem três ossos** e dobra por conta própria. As linhas estão em `maos.json`: `universal_solta` (dedos soltos) `universal_firme` (o mesmo, com o punho bem fechado) e `universal_viva` (o punho da firme, os dedos quase sem leque, e cada um dobrando como na gravação; a mais nova).
- As mulheres e os corpos antigos têm quatro ossos por mão: `Hand`, `Fingers` (os quatro dedos juntos), `Pontas` e `Thumb`.
- **A mão nova (22/12/2026), no `homem_p10` e do `homem_p12` em diante:** a do Universal Base Characters (Quaternius, biblioteca de animações `04`), soldada no pulso, com a cor da pele do corpo. São 900 triângulos por mão, contra uns 590 da antiga.
- **Por que a antiga não fechava:** duas juntas não enrolam um dedo, e o polegar tinha um eixo só. O punho fechado precisa de três fileiras (85, 105 e 55 graus) e de um polegar que gire em três eixos para deitar sobre os dedos.
- **O bloqueio (23/12/2026), da npc45 em diante:** os punhos ficam na têmpora, a 16 cm do meio, e giram com a cabeça (`com_a_cabeca`). Contados do pescoço, sem a inclinação da cabeça, um deles tapava um olho. O teste `84` olha de frente e conta os pontos dos olhos com pele na frente.
- **O pulso reto:** `Dedos`, a `Investida` e as poses endireitam a mão até o limite da tabela. O teste `81` mede em cada quadro dos socos, da defesa e da guarda com arma.
- **Para levar a outro corpo:** pôr `"mao":"universal_viva"` na linha dele em `modelos.json`, refazer com `fazer_pecas.mjs`, e pôr `{"como": "homem_p21"}` na linha dele no `encaixes.json` e no `poses_das_maos.json`. Se a mão tiver outro tamanho, rodar `encaixar`. O tamanho (`escala`) e o corte são da linha de `maos.json`: um corpo mais fino precisa de uma linha própria.
- `maos.gd`: leva a palma a um ponto, com o cotovelo certo. Serve à segunda mão. As contas estão no `braco.gd`. Mão aberta em caixa (21/12/2026). `dedos.gd`: fecha cada mão em uma pegada de `dados/pegadas.json`.
- **Objeto em uma mão (21/12/2026):** graveto, caneca, enxada e espada. As peças, as tabelas e a receita de objeto novo estão no `estrutura.md`.
- **Movimentos, já baixados** (`_Arquivo/Biblioteca de animacoes/`), sem precisar de nada novo:

| Uso | Quaternius 1 (`02`) | Quaternius 2 (`03`) | Mixamo (`00`) |
|---|---|---|---|
| Espada | `Sword_Idle`, `Sword_Attack` | `Sword_Regular_A`, `_B`, `_C` e as voltas `_Rec`, `Sword_Regular_Combo`, `Sword_Heavy_Combo`, `Sword_Block`, `Sword_Dash` | |
| Escudo | | `Idle_Shield_Loop`, `Idle_Shield_Break`, `Shield_OneShot`, `Shield_Dash` | |
| Machado | | `TreeChopping_Loop` | |
| Roça | | `Farm_Harvest`, `Farm_PlantSeed`, `Farm_Watering` | `Dig And Plant Seeds`, `Pick Fruit` |
| Luz | `Idle_Torch_Loop` | `Idle_Lantern_Loop` | |
| Beber e comer | | `Consume` | |
| Consertar, arremessar | `Fixing_Kneeling` | `OverhandThrow` | |

**Enxada, foice, serrote, martelo e outros:** no pacote da Kalungis (`06`), gravados com pessoas. No jogo, a capina ainda é feita por poses do braço e do tronco (193).

## O que os outros fazem

- **Uma pose de mão por tipo de pegada, e não por objeto.** Um estúdio com mais de 30 armas e 10 cabos usa uma pose por tipo de cabo e corrige a diferença com um deslocamento ([fórum da Unreal](https://forums.unrealengine.com/t/hand-ik-with-different-grips/1318018)).
- **O objeto diz onde se segura:** um marcador no cabo, e outro para a segunda mão, que vai até ele dobrando ombro e cotovelo ([Unreal](https://forums.unrealengine.com/t/weapon-hand-location-during-animations/210913)). Nós já temos a parte de dobrar.
- **Erros comuns deles:**
  - O pulso vai ao marcador, e não a palma. O nosso `pulso_de`, em `braco.gd`, já resolve.
  - A segunda mão chega um quadro atrasada, por ler o lugar no mundo. Ler o marcador em relação à mão que segura.
  - O objeto fica certo em um movimento e torto em outro, porque cada fonte gira o osso da mão de um jeito, até 130 graus ([fórum da Godot](https://forum.godotengine.org/t/best-practice-for-attaching-weapons-items-to-a-characters-hand-across-many-animations-godot-4/141270)). Os nossos movimentos passam todos pelo `animar_pecas.mjs`, no mesmo esqueleto. **Medir isto primeiro.**
- **Quantas pegadas existem:** a ciência conta [33](https://www.eng.yale.edu/grablab/pubs/Feix_THMS2016.pdf), em três famílias: força, precisão e intermediária. Com os dedos juntos, bastam 6.

## Por que a mão do npc_z06 é melhor (227, medido em 24/12/2026)

As duas no mesmo movimento, sem pintura, com a câmera presa à mão:

| | Nossa (`homem_p20`) | npc_z06 |
|---|---|---|
| Mindinho aberto para fora, parado e andando | 15 a 16° | 4 a 5° |
| Dobra do primeiro nó andando, do indicador ao mindinho | 28, 28, 32, 37° | 29, 39, 44, 48° |
| Dobra do segundo nó, na guarda, do indicador ao mindinho | 53, 57, 60, 62° | 88, 96, 113, 85° |
| Largura da palma, contra o comprimento dela | 0,75 | 0,60 |

- **Dobra:** os dedos dele vêm da gravação, cada um por si. Os nossos seguem um número só, de solta a fechada (`dobrar_maos.mjs`), em toda gravação, mesmo na que traz os dedos.
- **Forma:** o nosso `leque` (`universal_solta`, em `maos.json`) abre o mindinho demais, e as juntas dele são bolas separadas, que não derretem a pele entre os dedos.
- **Feito na npc56:** o leque caiu para uns 7°, e a dobra de cada dedo vem da gravação, medida pelos lugares dos nós (`dedos_gravados.mjs`). Cavando: 53, 51, 50, 51°, contra 52, 50, 50, 50 dele. Andando, em que o braço vem do ACCAD, sem dedos, vale o `leque` da tabela: 30, 34, 38, 45°. O punho dos golpes continua o da npc55, que o dono aprovou. A forma da mão continua a nossa: a dele é de boneco articulado.

## O que se aprendeu fazendo

- **O giro da mão combina** nos movimentos de espada do Quaternius e nos dois corpos: só o cotovelo saía para fora em três, e `vira_cotovelo`, do `animacoes.json`, resolve.
- **`Sword_Attack` e `TreeChopping_Loop` não servem para a enxada.** No primeiro, a mão esquerda atravessa o peito; no segundo, a lâmina não chega ao chão.
- **Correndo, o balanço do homem levava o graveto para dentro da cabeça.** Por isso a pose `arma_correndo`.
- **O fim do cabo entra na barriga** se as mãos seguram longe dele. As da enxada ficam a 13 e 42 cm da ponta de trás.
- **Duas mãos no cabo (23/12/2026):** a pose tem de girar com o peito, senão a esquerda fica a até 20 cm do cabo quando ele vira; e, se ainda faltar braço, a direita traz a ferramenta. Agachada ou sentada precisa de pose própria: a ponta entrava na coxa.
- **Não há gravação** boa de andar com ferramenta de duas mãos na nossa biblioteca: é pose por cima do andar.
- **`por_dedo`,** em `maos.json` e no punho do `encaixes.json`: o que um dedo dobra a mais que os outros, e `abre`, quanto ele vai para o lado do polegar. O punho da `universal_firme` (npc54) usa. **A mão esquerda é o espelho da direita:** ao mudar o polegar, olhar as duas (`rodar.mjs mao npcNN punho`).
- **Falta,** depois da base (135): encher a caneca no poço; a enxada mudar o chão.

# Parte 2: o rosto

**Feito em 23/12/2026, na npc49, pelo plano B:** desenho por cima, da cor da pele, pelo sombreador, sem folha de desenhos nem cabeça nova. O que vale hoje está no `estrutura.md` (`dados/expressoes.json`). A pesquisa abaixo fica para o que falta.

## O que já temos

- O rosto é uma pintura só, na textura da cabeça. A sobrancelha e a boca são pintadas junto da pele. O `pessoa.gdshader` apaga e redesenha as duas quando a expressão pede. A pálpebra é uma folha própria na frente do olho (`palpebra.mjs`).
- A cabeça vira (Olhar), escolhe para onde (Atencao) e balança ao falar.

## O que os outros fazem

| Jeito | Bom | Ruim | Para nós |
|---|---|---|---|
| **Trocar desenhos** de olho, sobrancelha e boca | Barato, combina com anime, a troca seca é aceita. Foi o do Wind Waker: [7 olhos, 6 sobrancelhas e 9 bocas](https://medium.com/@gordonnl/links-expressions-eb7beae2c62c) que se combinam | Não muda o contorno | Era o indicado. Fizemos parecido, sem folha: o plano B, acima |
| Deformar a malha | Suave, dá para misturar | A cabeça precisa ser feita para isso, e as nossas do Tripo não são. Refazer a cada cabeça | Não |
| Ossos no rosto | Bom para o queixo | O mesmo | Talvez só o queixo, um dia |
| [Uma cabeça para cada expressão](https://gamedeveloper.com/design/how-facial-expressions-were-made-in-y2k) (jogo Y2K) | Muda até o contorno | Muito trabalho por pessoa | Não |

- **Na Godot,** o número da expressão pode ser de cada pessoa sem criar um material para cada uma (`instance uniform`, como o `pisca` de hoje), mas a imagem não pode: todas usam a mesma folha de desenhos ([fórum](https://forum.godotengine.org/t/cannot-use-per-instance-for-uniform-sampler2d/86647)).

## O que se aprendeu com os visitantes (24/12/2026)

- **Os olhos da Scarlet (npc_z05), que o dono quer aprender.** Não há osso nem malha: o olho é pintado, e o sombreador (`face.gdshaderinc`) empurra a pintura. A pálpebra pintada desce sobre o olho, a íris anda dentro dele, a sobrancelha sobe e inclina, e a boca estica e curva.
- **O que dá vida é o tempo** (`face.gd`): pisca a cada 2,2 a 5 s, e às vezes duas vezes seguidas; fecha em 0,07 s e abre em 0,14 s; o olhar dá um pulinho a cada 0,8 a 2,6 s; e uma cara vira a outra aos poucos, sem troca seca. Cada cara são 8 números.
- **O que nós já temos:** piscar, sobrancelha e boca redesenhadas. **O que falta (228):** a íris que se move, a pálpebra a meio caminho em cada cara, e a passagem macia.
- **A boca da moça do Manneko (npc_z07)** é osso: queixo, seis nos lábios, língua, pálpebras e sobrancelhas. Tem 9 formatos para a fala. Nas nossas cabeças pediria malha nova com a boca aberta por dentro. O dono acha que talvez não precise de osso: comparar na 229.

## O que falta (115)

Prontas: `alegria`, `cansaco`, três `conversa_`, `desmaiado`, `dor`, `esforco`, `luta`, `sorriso` e `susto`. Faltam `medo`, `triste` e `duvida`, o olho arregalado e o sinal acima da cabeça. Expressão nova é uma forma em `dados/expressoes.json`; o olho arregalado precisa da íris separada.

## Expressões do rosto (tarefa 162, 22/12/2026)

**É a pesquisa de antes de fazer, e não o estado de hoje.** O que está pronto, com os tempos e a ordem de quem ganha, está em `dados/expressoes.json`. **[S]** é sugestão do Claude: não veio de fonte. **[R]** é lido em resumo, não no original. Sem marca, foi lido na fonte. Medium, Animation Mentor e a wiki de Stardew bloquearam a leitura, e o que vem deles é **[R]**. Nenhum jogo foi visto rodando: do código se sabe quando o rosto troca, não como é o desenho.

### O que mais importa

1. **De que tamanho o rosto se lê.** Em um estudo com fotos, a leitura só cai abaixo de 20 × 30 pixels, e em 10 × 15 quase acaba. O nosso rosto tem uns 45 pixels de altura no zoom em que o jogo abre (conta abaixo).
2. **O Wind Waker escolhe o rosto por uma lista em ordem:** vale a primeira situação verdadeira. É simples e serve de modelo para a peça Rosto.
3. **O corpo carrega metade.** Em quase toda situação, o guia de desenho descreve também a cabeça: cai no cansaço, vai para trás no susto.

### 1. Situação por situação

As três colunas do rosto seguem o guia do Tuts+, menos onde há [S]. **Todos os tempos e voltas são [S]**, porque nenhum jogo publicou os seus. Ponto de partida: expressão de gente dura de 0,5 a 4 s **[R]**.

| Situação | Sobrancelha | Olho | Boca | Quanto dura | Como volta |
|---|---|---|---|---|---|
| **Luta** (em guarda) | Baixa, junta no meio | Fixo, um pouco fechado [S] | Reta, apertada | Enquanto encara o inimigo | 1 s depois de acabar |
| **Dor** (apanhou) | Baixa sobre o olho, com a ponta de dentro para cima | Fechado ou apertado | Cantos para baixo, dentes à mostra | A parada do golpe e mais 0,4 s | Para luta, ou cansaço se a vida está baixa |
| **Susto** | Bem alta e redonda | O mais aberto possível | Aberta, estreita | 0,6 s | Para medo, se há perigo. Senão, dúvida por 1 s |
| **Medo** (perigo continua) | Ponta de dentro para cima | Bem aberto, fixo no perigo | Pequena, apertada | Enquanto há perigo | 1 s depois |
| **Esforço** [S] | Baixa | Apertado | Dentes cerrados | No golpe: do impulso ao acerto. Com peso: o tempo todo, mais fraco | No golpe, na hora. Com peso, um sopro de 0,5 s |
| **Alegria** | Alta e redonda | Aberto. No sorriso forte, fechado em arco [S] | Sorriso aberto | 2 s | Sorriso pequeno por 1 s, depois neutro |
| **Tristeza** | Ponta de dentro para cima, a de fora caída | Pálpebra caída por fora | Cantos para baixo | 3 s, ou a conversa toda | Devagar: a boca primeiro, a sobrancelha por último |
| **Dúvida** | Franzida, ou uma mais alta que a outra | Um pouco apertado, olhando para baixo | Pequena, apertada | 1,5 s, ou até responder | Neutro. Se entendeu, sobrancelha alta por 0,3 s |
| **Conversa** | A da emoção | A da emoção | Alterna fechada, meio aberta e aberta | Enquanto o texto aparece | Boca fecha no fim do texto, e a emoção fica mais 1 s |
| **Cansaço** | Ponta de dentro para cima | Meio fechado | Entreaberta | Enquanto a vida ou o fôlego está baixo | Aos poucos, ao descansar |

**Trocar o desenho de uma vez** é o normal com desenhos trocados. Para suavizar sem desenho extra [S]: trocar durante uma piscada nas mudanças calmas, e seco em dor e susto. A sobrancelha quase sempre vem primeiro, e nem tudo muda no mesmo quadro **[R]**: 1 ou 2 quadros antes da boca bastam [S].

### O que os jogos fazem

- **Wind Waker,** a ordem do código, do mais forte ao mais fraco: rosto mandado pela cena; erguendo ou carregando algo; vida baixa ou maldição; logo depois de levar dano; pegando fogo; confuso; peso; vento; inimigo na mira ou arma pronta; música de chefe; olhando fixo para alguém; objeto na mão; ladeira; correndo a 90% ou mais; parado; normal.
  - Vários desses usam **o mesmo rosto**: mira de inimigo, chefe, ladeira e depois do dano são um só. Doze piscadas de base cobrem o dia a dia, e cada uma já pisca com a sua cara.
  - Os rostos de ação são à parte e andam junto do movimento: golpe, dano, queda, pegar, arremessar, escada, beber, alegria, surpresa.
  - O rosto de vida baixa some quando ele se defende ou mira alguém: a luta ganha do cansaço.
  - Parado, às vezes troca o rosto por sorteio, para não parecer estátua.
- **Ocarina of Time:** a tabela de rostos tem dor, com olho apertado e boca aberta, e susto, com olho arregalado e boca meio aberta. O código avisa que essas linhas ficaram sem uso: no jogo, o rosto de ação vem gravado junto do movimento. A piscada tem 2 quadros meio fechado, 2 fechado e 2 meio fechado, com intervalo sorteado de 20 a 99 quadros.
- **Mario 64:** só o olho muda, com aberto, meio fechado, fechado e "morto". Meio fechado faz sono e ofegar com pouca vida. Pisca sempre duas vezes seguidas.
- **Animal Crossing:** toda emoção forte vem com **um sinal acima da cabeça**: exclamação para ideia ou vontade de falar, nuvem escura para triste ou doente, fumaça para raiva, notas para feliz. Conversar pode mudar o humor do morador, e triste ou bravo ele recusa conversa.
- **Stardew Valley:** a conversa usa um retrato grande, com poucos rostos: normal, feliz, triste, amor e raiva **[R]**.

### 2. O que se lê de longe e o que só aparece de perto

Conta nossa, em tela de 1080 de altura, com a cabeça em 29 cm (6 cabeças em 1,76 m) e sem descontar a inclinação da câmera, que encolhe mais. Confirmar em foto.

| Câmera | Altura do rosto | O que esperar |
|---|---|---|
| Mais longe (16) | uns 20 pixels | Quase nada. Só o corpo |
| Limite do estudo (uns 10) | uns 30 pixels | Alegria e susto. O resto confunde |
| Como o jogo abre (7) | uns 45 pixels | As que mudam muito o contorno do olho ou da boca |
| Mais perto (3,5) | uns 90 pixels | Todas |
| F4, ao entrar | uns 110 pixels | Todas, com detalhe |

- **De longe, no estudo:** alegria e susto ganham em qualquer tamanho. Raiva e tristeza são médias. Medo e nojo são ruins até de perto.
- **As confusões:** triste parece neutro, e raiva parece triste ou nojo.
- **O estudo é com foto de gente, de frente.** O nosso rosto é visto de cima, e a franja pode tapar a sobrancelha. Mas o olho é maior e o desenho pode exagerar.
- **Aparece de longe [S]:** boca aberta escura, olho fechado ou arregalado, inclinação forte da sobrancelha. **Só de perto [S]:** uma sobrancelha mais alta, pálpebra um pouco baixa, boca reta contra boca normal, dentes.
- **O que isso muda [S]:** tristeza, medo, dúvida e cansaço precisam do corpo (cabeça baixa, recuo, ombro caído) para valer na câmera normal.

### 3. De onde veio

| Fonte | O que foi tirado |
|---|---|
| [Wind Waker, código refeito por fãs](https://github.com/zeldaret/tww/blob/main/src/d/actor/d_a_player_main.cpp): `checkNormalFace`, `checkRestHPAnime` | A ordem das situações e a luta ganhar do cansaço |
| [Wind Waker, lista dos rostos](https://github.com/zeldaret/tww/blob/main/include/d/actor/d_a_player.h) | Os rostos de base e os de ação. O sentido foi deduzido dos nomes |
| [Ocarina, rostos](https://github.com/zeldaret/oot/blob/main/src/code/z_player_lib.c) e [piscada](https://github.com/zeldaret/oot/blob/main/src/code/z_actor.c) | Dor, susto e os quadros da piscada |
| [Mario 64, piscada](https://github.com/n64decomp/sm64/blob/master/src/game/mario_misc.c) e [parado](https://github.com/n64decomp/sm64/blob/master/src/game/mario_actions_stationary.c) | Piscada dupla, olho meio fechado |
| [Nookipedia, Reaction](https://nookipedia.com/wiki/Reaction) | Sinais acima da cabeça e humor |
| [Estudo do tamanho do rosto](https://pmc.ncbi.nlm.nih.gov/articles/PMC3702732) | O limite em pixels, a ordem e as confusões |
| [Smith e Schyns, 2009](https://eprints.gla.ac.uk/64201) | Há expressões de longe e de perto. Só o resumo foi lido **[R]** |
| [Tuts+, expressões](https://design.tutsplus.com/tutorials/human-anatomy-fundamentals-mastering-facial-expressions--cms-21140) | Sobrancelha, olho, boca e cabeça de cada situação |
| [Duração em gente](https://arxiv.org/pdf/2512.05669) | De 0,5 a 4 s **[R]** |
| [Animation Mentor](https://www.animationmentor.com/?p=3653) | A sobrancelha vem primeiro **[R]** |
| [Códigos dos retratos de Stardew](https://community.playstarbound.com/threads/dialogue-and-portrait-symbols-question.138542/) | Os rostos da conversa **[R]**, de um fórum achado pela busca |

**Procurado e não achado:** quanto dura cada expressão em um jogo, e uma palestra sobre rosto visto de cima.

## Estilo das expressões (22/12/2026)

Pedido do dono, para a 115. Mesmas marcas da seção anterior: **[S]** é sugestão do Claude, **[R]** é lido em resumo.

**O dono decidiu:**
- **Meio-termo, como Genshin Impact:** expressivo, anime, engraçado na hora engraçada e dramático na hora do drama.
- **Sinal acima da cabeça:** gostou da ideia.
- **Cansaço:** quer a expressão. Não conta com um sistema de vida ainda.

**Combinado com a sessão principal, na linha do que o dono disse:** sinal só em emoção forte; cansaço sempre, menos lutando.

**Os rascunhos:** [página de escolha](https://claude.ai/artifact/JBr9GmYfxCzotSQCX2HshZ), só o dono abre. Dez expressões em três níveis, por cima de foto de frente, e não no modelo do jogo. As formas que foram para o jogo são escolha do Claude: **falta ele dizer se gosta,** jogando ("Conferir no PC").

### O que se viu nos jogos

Olhado em miniaturas de busca de imagem, e não jogando.

- **Genshin, no dia a dia:** muda pouco. Olho aberto, meio fechado, fechado ou piscando um só, com boca pequena. No modo foto, cada pessoa tem até 3 rostos ([GameWith](https://gamewith.net/genshin-impact/article/show/28423)).
- **Genshin, no susto:** o olho abre e **a íris encolhe, com branco em volta dela toda**. A sobrancelha sobe e a boca abre pouco. O exagero está no olho.
- **Breath of the Wild,** com proporção mais perto da nossa: o mesmo susto, mais contido, e o corpo ajuda, com as mãos erguidas.
- **Wuthering Waves:** o que um técnico de fora elogia é olho, sobrancelha e boca andarem juntos. Íris, branco e brilho em camadas separadas facilitam mexer cada um ([Automaton](https://automaton-media.com/en/column/wuthering-waves-is-full-of-beautiful-technical-headaches-that-would-make-the-average-ue-developer-say-please-dont-make-me-do-this/)).
- **Astral Chain:** o diretor pediu que o **jogador** não tivesse expressão extrema, para quem joga se ver nele. Os outros podem ([entrevista](https://nintendoeverything.com/?p=621097)).
- **Mangá:** olhos em `> <` para nervoso ou empolgação, e em arco grosso para encanto ([lista](https://en.wikipedia.org/wiki/Manga_iconography)).
- **Galeria do Tripo:** quatro buscas, e quase tudo é estátua de rosto neutro. Não serve de fonte de expressão. Nenhum crédito gasto.

### O que os rascunhos mostraram [S]

- **A cara neutra já tem emoção.** O homem parece bravo (sobrancelha grossa e baixa por dentro), e a mulher, um pouco triste. A mesma expressão precisa de medida diferente em cada um: a tabela guarda **quanto mudar a partir da sobrancelha da pessoa**, e não a posição final.
- **Na miniatura de 52 pixels** leem-se alegria, susto, dor e os olhos fechados. Luta discreta, tristeza discreta e cansaço discreto somem.
- **O olho precisa de camadas:** branco, íris e cílio de cima separados. Só com a pálpebra de hoje não se faz a íris menor, e por isso o susto do jogo não arregala o olho (115, 228).
- **Oito bocas bastam:** reta, para baixo, sorriso fechado, sorriso aberto, dentes, redonda pequena, redonda grande e tremida. A torta da dúvida pode ser a reta inclinada.
- **Sinais:** exclamação, interrogação, gota, nota e estrela de pancada. É peça separada do rosto, e serve também a quem ainda não tem expressão.
- **Forte só em cena ou piada,** como no Genshin. No resto do tempo, meio-termo.
