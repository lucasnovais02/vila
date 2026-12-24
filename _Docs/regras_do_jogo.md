# Regras do jogo

O que o dono já decidiu sobre como o jogo funciona e aparece. O que é escolha do Claude Code, e pode mudar, está no `pendencias.md`.

## Cooperação

É a estrutura principal do jogo: fazer coisas junto com os moradores. O jogador não é mais forte nem mais rápido que eles.

| O que dá para fazer | Situação |
|---|---|
| Chamar uma pessoa para seguir o jogador | Feito |
| Pedir: esperar em um lugar, levar caixas, dar recado | Feito |
| Pedir que jogue o que tem na mão em um lugar, no boneco ou em quem pede | Feito |
| Dar uma ordem com vários passos | Feito |
| Puxar uma pessoa pela mão | Feito |
| Levar em grupo o que uma pessoa sozinha não consegue | Feito, com a caixa grande |
| Abrir caminho em grupo | Falta, tarefa 12 |
| Lutar ao lado dos moradores | Falta. O combate existe, mas os NPCs ainda não atacam nem ajudam |

- **Os moradores vão lembrar do que o jogador fez** (ajudou, bateu, roubou) e tratá-lo de outro jeito, por decisão do dono. Fica para depois do movimento: tarefa 103.
- Por enquanto os NPCs são obedientes e sempre aceitam, para facilitar os testes.
- O foco é a estrutura, e não a história. Morador pedindo ajuda não é o começo do jogo, por decisão do dono em 22/12/2026: tarefa 148.
- Um NPC pode dar a outro a mesma ordem que o jogador daria.
- Ninguém espera para sempre: quem não consegue avançar tenta de outro jeito, desiste e diz o motivo. Esperar em um lugar, seguir quem está perto e segurar a caixa com o jogador duram o quanto ele quiser.

## Olhar

**A cabeça vai antes do corpo,** por sugestão do dono, a partir do Overgrowth. A pessoa olha, nesta ordem: o oponente na luta, quem conversa com ela, quem fala perto, para onde vai virar, **quem está bem perto** e, parada, o que está em volta, de vez em quando. De costas, não torce o pescoço.

- **Sensor de proximidade, ideia do dono:** quem está a menos de 3 m, e ao alcance do pescoço, prende o olhar por 2,5 a 5 segundos. Depois a pessoa descansa o olhar um pouco, para não parecer que encara. Na fila, lado a lado, ninguém fica se olhando, porque o vizinho está fora do alcance do pescoço.
- A cabeça vira como uma mola, como no Overgrowth: calma no dia a dia, rápida na luta e nas curvas. Falando, ela balança de leve. O 6 mostra, em amarelo, para onde cada uma olha.

## Combate

**Vai existir. O jogo é adulto e violento, e cooperar com os NPCs é essencial,** por decisão do dono. O jogador não é mais forte que eles.

O que já funciona, com regras provisórias, escolhidas pelo Claude Code:

- A sequência tem quatro socos, e o último derruba. Soco forte e chute também derrubam. Quem cai larga o que tinha nas mãos e levanta sozinho. Pelas costas, cai de bruços.
- Em guarda, a pessoa anda para todo lado sem tirar os olhos do outro. Quem rola não é acertado. A esquiva vai para onde a pessoa anda, ou para trás, e só livra no começo. Quem levanta tem 0,5 s sem apanhar.
- **Hitstop, pedido do dono, no lugar do tremor de câmera:** no acerto, os dois param um instante, e quem apanha treme. Golpe forte para mais. Voam lascas vermelhas quando o golpe fere, e claras quando a defesa segura.
- **Em guarda, as mãos fecham em punho.**
- **A defesa** põe os antebraços na frente do rosto, com os cotovelos fechados, como um boxeador. Segura qualquer golpe que venha da frente. Pelas costas, não. Golpe forte não fere quem defende, mas abre a guarda por um instante.
- **Vida de teste, pedida pelo dono:** dez golpes, de qualquer tipo, matam. O número aparece em cima de quem se feriu. O morto fica no chão, larga tudo e não responde.
- **F5 a F8 não servem para o jogo,** por decisão do dono: com o jogo aberto dentro da Godot, elas são da Godot. As ferramentas de teste usam os números: 5 revive, 6 desenhos, 8 troca de pessoa, 9 guarda o que está estranho. O 7 e o 0 estão livres.
- **O 5 cura e revive todo mundo,** jogando ou no Modo Editor. É ferramenta de teste.
- Quem golpeia dá um passo até o alvo, e quem apanha é empurrado. **Nada de fila de movimentos, por decisão do dono em 22/12/2026:** cada golpe no seu tempo e no seu clique. Clique dado cedo demais não conta; só vale o do fim do golpe. Chute e soco forte não se repetem sozinhos. A sequência de socos continua, para quem clica no ritmo. O mesmo vale para os outros movimentos. Depois do acerto, andar, defender ou esquivar interrompe a volta do golpe. Antes, defender ou esquivar corta só o golpe comum: o forte não tem volta.
- **O golpe vai para onde o jogador aponta;** sem apontar, em quem ele já encara. Um anel no chão mostra quem é.
- Os NPCs apanham e não revidam. **Inimigos, aliados e neutros ficam para depois, por decisão do dono:** primeiro o combate básico tem de estar bom.
- **Combate avançado, para depois do básico, por decisão do dono:** barra de desequilíbrio e tontura, aparar no tempo certo e golpe pelas costas que mata de uma vez. Como funcionam em outro jogo: `pesquisa2.md`, achados A6 a A10.
- Cair de mais de 1 m amortece, e de mais de 3 m derruba.
- Agachada, a pessoa tem 1,2 m e anda devagar. Só fica em pé se couber.

## Pessoas

- O jogador é um NPC como os outros. Ser o jogador é só quem o teclado controla. **Quem começa jogando é a npc31,** por decisão do dono em 21/12/2026 (antes era a npc26). No mapa, é a linha com "jogador": true; troca-se no Modo Editor, com 8.
- **A npc31 é a do ombro que sobe:** a npc26 com o cabelo preto e o corpo `mulher_p4`. Anda de lado e de costas (Alt) e, nesses passos e em guarda, as pernas aceleram no máximo 1,3 vez sobre o movimento gravado, por decisão do dono. A pele logo abaixo do ombro é do braço (coluna `ombro`), a clavícula sobe quando o braço passa da altura do peito (`ombro_acompanha`), e deitada ou ajoelhada a pele não entra no chão (`pele_no_chao`). As pessoas seguintes herdam tudo isso.
- **A npc32 é o homem novo:** o primeiro homem do zero, no estilo da mulher padrão, ao lado da npc31. Corpo e cabeça `homem_p2`, gerado no Tripo da pasta `material_corpos/homem/`, com as mesmas regras da npc31 (`ombro`, `ombro_acompanha`, `pele_no_chao`). O rosto saiu realista demais: foi substituído pela npc33. Tarefa 65.
- **A npc33 é o homem do desenho certo:** ao lado da npc32. Corpo `homem_p3` e cabeça `careca_homem` (gerada sozinha), do desenho `_Arquivo/Referencias/chatGPT 3 - Turnaround de Personagem em Boxer Cinza.png` (o dono escolheu: olhos e nariz no semi anime da mulher), recortado em `material_corpos/homem_v3/`. Mesmas regras da npc31. Usa o cabelo `curto_franja`, no corte da npc32, que o dono aceitou como o padrão do homem.
- **A npc34 é a das costas livres:** a npc31 de cabelo azul, ao lado da npc33, com o corpo `mulher_p5`: com o braço para cima, o peito e as costas ficam no lugar (`axila`), e o punho fecha (`punho`).
- **A npc35 é o homem das costas livres:** a npc33 com o corpo `homem_p4`, com as mesmas duas mudanças.
- **A npc36 é o homem à vontade:** a npc35 com os braços soltos ao lado do corpo, corpo `homem_p5` (`postura` `solta` e o conjunto de movimentos `homem`, com o parado que troca o peso de perna, o mesmo da mulher).
- **A npc37 é o homem que pousa leve:** a npc36 com o corpo `homem_p6`: ombro liso ao empurrar e puxar (`torcao_do_braco`), e pulo e pouso discretos, os da mulher (conjunto `homem_leve`).
- **A npc38 é o homem de pé firme:** a npc37 com um parado só dele, no corpo `homem_p7`: pés na largura dos ombros, joelhos quase retos, tronco reto e braços soltos, um pouco afastados. O tamanho do corpo é o mesmo: o dono aprovou não mexer nele antes de ver a pose.
- **A npc39 é o homem que anda leve:** a npc38 com andar de homem do Mixamo, pele no tom da mulher, sombra embaixo do queixo, sombras dos músculos mais suaves e mamilos só pintados, sem relevo (decisão do dono). Corpo `homem_p8`, cabeça `careca_homem_2`. É o homem padrão, e o molde `homem` cria outros iguais.
- **A npc40 é o homem que salta no embalo:** a npc39 com cabelo ruivo, que pula a cerca sem perder a velocidade e sai da cambalhota andando (`no_embalo`). Falta o dono comparar.
- **A npc41 é o homem que acerta o alvo:** a npc40 com cabelo loiro. Nos golpes, o corpo vai junto e o punho encosta no rosto ou no peito de quem apanha, alto ou baixo (`golpe_no_alvo`). Falta o dono comparar.
- **A npc42 é o homem que arremessa:** a npc41 com cabelo ruivo e o corpo `homem_p9`, que joga por cima do ombro. Os outros também jogam, com o movimento de balançar. Falta o dono comparar.
- **A npc43 é o homem da mão nova:** a npc42 com cabelo verde e o corpo `homem_p10`: mão refeita, pulso reto nos golpes, bloqueio de boxeador e guarda própria com arma. Falta o dono comparar.
- **A npc44 é o homem que escala:** a npc42 com cabelo azul e o corpo `homem_p11`, com a escalada e a escada novas. Falta o dono comparar.
- **A npc45 é o homem com tudo:** a npc42 com cabelo roxo e o corpo `homem_p12`. Junta a mão da npc43 e a escalada da npc44, e traz o bloqueio com os dois olhos livres, a pele corrigida, o levantar com as mãos no chão, a corrida que freia ao virar e parar (`firma_o_pe`) e a mira andando (`mira_andando`). O dono vai testar com ela.
- **A npc46 é o homem que trabalha:** a npc45 com cabelo dourado e o corpo `homem_p13`, com movimentos de trabalho gravados com pessoas (pacote da Kalungis) e a mão com os dedos soltos: cada um dobra por conta própria. Em teste, no mapa ao lado da npc45. Ainda não capina no jogo.
- **A npc47 é o homem que anda:** a npc46 com cabelo verde-azulado e o corpo `homem_p14`. Começa a andar, anda e para com movimentos gravados com a mesma pessoa (ACCAD), e vira andando com o pé firme. É a camada 1 em teste, no mapa ao lado da npc46.
- **A npc48 é o homem que corre:** a npc47 com cabelo ruivo e o corpo `homem_p15`. Larga, corre e para de correr com movimentos da mesma gravação. Em teste, no mapa ao lado da npc47.
- **A npc49 é o homem que sente:** a npc48 com cabelo castanho-claro e expressões no rosto (`expressoes`): luta, esforço, dor, susto, conversa, sorriso, alegria, cansaço e desmaio. Em teste, no mapa ao lado da npc48.
- **A npc50 é o homem que se vira:** a npc49 com cabelo azul-escuro e o corpo `homem_p16`. Parada, vira dando passos; senta, levanta e agacha por movimento gravado; agachada, anda de lado e de costas; e, parada, de vez em quando olha em volta ou solta os braços. Em teste, no mapa ao lado da npc49.
- **A npc51 é o homem da enxada:** a npc50 com cabelo laranja e `pega_firme`. Segura a enxada com as duas mãos em qualquer movimento, leva o balde e o lampião pela alça e a flor nas pontas dos dedos. Em teste, no mapa ao lado da npc50.
- **A npc52 é o homem que pula:** a npc51 com cabelo verde e o corpo `homem_p17`. Pula andando e correndo por movimento gravado e continua no mesmo passo. Em teste, no mapa ao lado da npc51.
- **A npc53 é o homem que pega:** a npc52 com cabelo roxo e o corpo `homem_p18`. Abaixa-se ou estica o braço até o objeto, conforme a altura, e põe do mesmo jeito no chão ou na mesa. Com a caixa, vira dando passos. Em teste, no mapa ao lado da npc52.
- **A npc54 é o homem de ombros largos:** a npc53 com cabelo loiro-escuro e o corpo `homem_p19`. Refaz o que o dono não aprovou na npc53: ombros, braços e mãos ao andar e correr, punho, coxa, chute, pulo e agachar. Em teste, no mapa ao lado da npc53.
- **A npc31 e a npc34 sobem em mesa, muro e escada como o homem,** a pedido do dono em 23/12/2026.
- **Os movimentos crescem em camadas,** ideia do dono, aprovada em 23/12/2026: uma "tabela pai" com os básicos (parado, começar, andar, correr, parar, virar), e os mais avançados em outras, por cima. Uma camada só avança quando a de baixo está aprovada por ele. As camadas estão no `movimento_novo.md`.
- **A base vem primeiro,** decisão do dono em 23/12/2026: movimento e pegada antes de salvar em qualquer momento, de ferramentas que mudam o mundo e de cooperação.
- **A pegada também tem uma tabela pai,** ideia do dono em 23/12/2026: o objeto diz a sua classe (espada, balde), a classe diz a pegada, e o objeto só fala quando é diferente, como um espadão de duas mãos.
- Quem a pessoa é fica separado de como ela é. Trocar a aparência não pode quebrar nada.
- Cada pessoa tem um número fixo (npc01, npc02...) e usa um molde, como `feminino` ou `masculino`.
- O npc06 é o fazendeiro, adaptado por nós a partir da fazendeira, que é o npc07.
- **Por enquanto, todos ficam parados, lado a lado, em frente às casinhas,** para escolher o corpo e os movimentos padrão. Ficar parado é o padrão de quem for criado. As características vêm depois do padrão escolhido.
- **O fazendeiro (npc06) não serve de padrão masculino.** O dono não aprovou. Fica só até existir um homem feito do zero.
- **Os corpos padrão são a npc34 (mulher) e a npc39 (homem),** por decisão do dono. As fotos estão em `_Docs/aprovadas/`.
- **O corpo padrão** é o corpo inteiro, só com roupa de baixo lisa, sem detalhe anatômico. Precisa estar certo também de perto e por trás: um evento pode usar outra câmera.
- O npc10, do 12 ao 25, do 27 ao 30, o 32, o 33 e do 35 ao 37 saíram do mapa a pedido do dono (os 15 últimos em 22/12/2026). As pessoas seguintes herdaram o que eles tinham de bom, por isso as descrições acima continuam. Continuam na lista "FORA DO MAPA" do Modo Editor.
- O npc04 e o npc05 são testes de visual com modelos de fora.
- Por enquanto todas têm o mesmo corpo e as mesmas velocidades.
- No futuro, os NPCs serão gerados por código, e alguns terão nome e missões importantes.
- Personalidade e características físicas ficam bem mais para a frente.

## Jogos salvos

- O jogo abre direto, no último jogo usado, por pedido do dono em 23/12/2026: a tela inicial atrasava os testes. Ela continua em Esc, "Sair para a tela inicial", com três jogos separados. O mapa e as pessoas são os mesmos nos três; só o progresso é separado.
- Apagar pede confirmação e põe o arquivo de lado. "Recomeçar" vale só para o jogo aberto. O nome "Vila" na tela é provisório, em `dados/jogo.json`.

## Botões

| Botão | Tocar | Segurar |
|---|---|---|
| E, mãos | Pega. Com as mãos ocupadas, sempre solta | |
| Botão esquerdo, fora da guarda | Usa o que está na mão | |
| F, usar | Senta, fala, enche o balde. Sem nada perto, usa o que está na mão | Roda com o que dá para fazer com o alvo |
| G, gestos | Acena | Roda de gestos |
| R, chapéu | Põe o que está na mão. Se já usa um, tira para a mão | |
| C, agachar | Agacha e levanta. Correndo, rola | |
| Q, guarda | Entra e sai da guarda | |
| T, arremessar | | Mira o que está nas mãos. Soltar joga, E ou o botão direito desiste |
| Em guarda, botão esquerdo | Sai ao apertar. Cada toque é o próximo da sequência: curto, direto, gancho e gancho de baixo | Soco forte |
| Em guarda, botão direito | | Defende |
| Em guarda, Espaço | Chute | |
| Em guarda, Shift | Esquiva para trás | |

- **C, Q, T e os botões do mouse são escolha do Claude Code,** para testar. O dono ainda vai pensar nos botões.
- **Na roda da pessoa, "Vários passos..." ficou no lugar de "Falar",** que continua no toque do F. A roda só tem 8 lugares. Escolha do Claude Code.
- E e F são separados para ninguém pegar um balde quando queria sentar.
- Ação nova entra em uma roda, e não em uma tecla nova. O chapéu, no R, é exceção pedida pelo dono, que ainda vai pensar melhor nos botões.
- W A S D anda, Shift corre e Espaço pula. **Com um obstáculo na frente, Espaço passa por ele:** salta cerca e sobe em muro de até 2,3 m. O pulo comum alcança o assento de um banco. Escada é com F. **Da npc31 em diante, segurando Alt,** a pessoa fica virada para onde estava e anda de lado e de costas, sem correr. Na diagonal, usa o passo mais perto (frente, lado ou costas) e gira o corpo até 45° para as pernas irem para onde ela vai; a cabeça continua no olhar.
- Os NPCs ainda não reagem aos gestos.
- **Som e voz:** cedo demais, por decisão do dono em 22/12/2026. Voz por letras ou som curto, como em Breath of the Wild, decide-se depois, pela arte dos personagens.

## Como cada coisa reage

- **Graveto, caneca, enxada e espada** vão na mão direita, e a pessoa anda, corre, pula, conversa e senta com eles. Subir muro e escada, não: precisa das duas mãos. Dá para pular a cerca. Escolhas do Claude Code, para testar.
  - Usar: balança o graveto e a espada, bebe da caneca (pode andar) e capina com a enxada, com as duas mãos.
  - **Na guarda,** a espada e o graveto golpeiam no lugar dos socos. A espada fere o dobro ou mais. Com a caneca ou a enxada não se luta.
  - **Morador:** segurando F nele, "Pegue...", e depois "Na mão..." para usar, arremessar ou largar. Ele não joga se há alguém no caminho: tenta de outro lado ou diz por quê. Escolha do Claude Code: "Em mim" acerta e machuca quem pediu. Ele fica com o objeto enquanto faz outras coisas, e larga se precisar das duas mãos.
- **Arremessar,** pedido do dono em 22/12/2026: a força é igual para todos, e por isso o pesado vai perto e o leve vai longe. O dano vem do peso e da velocidade na hora da batida. Quem está na frente reage, e quem defende de frente para o objeto. Parede, chão e caixa rebatem. Parado ou rolando devagar, não machuca.
  - Escolhas do Claude Code, para testar: quem mira fica parado, menos a npc45, que anda devagar e mira só com o mouse; a curva fica vermelha quando vai acertar alguém, com uma ajuda de 12 graus; o dano vai de 1 a 4. Os números estão em `dados/arremesso.json`.
- **Banco:** cabem duas pessoas. Cada móvel terá o seu número de lugares.
- **Caixa:** uma pessoa leva uma por vez.
- **Poço:** exige um balde nas mãos.
- **Caixa grande, com uma pessoa:** ela segura, não consegue erguer e fica presa até soltar com E.
- **Caixa grande, com duas:** ela sobe e o grupo anda junto. Se faltar gente, ela desce. O jogador, se estiver segurando, dá a direção. Andando, o grupo vira aos poucos até um ir atrás do outro.
- **Caixa grande levada por moradores:** eles dão a volta no que estiver no caminho, como uma caixa pequena. Se não há caminho largo, dizem na hora, antes de chamar alguém.
- **NPC sozinho com a caixa grande:** tenta, desiste, procura quem pediu e conta que precisa de ajuda. Se a ajuda chegar a tempo, não desiste.
- **NPC que recebe a ordem de chamar alguém:** os dois levam a caixa grande sozinhos.
- **Puxar:** a pessoa vem atrás, puxada pela mão, no ritmo de quem puxa. Não é andar de mãos dadas como namorados. Solta com E, ao pular, ao ficar longe ou se ela receber outra ordem. Puxando, não dá para pegar nem sentar. Se ela estiver sentada, levanta.
- **Chapéu:** qualquer pessoa pode usar o de qualquer outra. Com outra coisa nas mãos, não dá para pôr nem tirar. Ele não cai ao pular, sentar ou puxar.
- **Mãos dadas, lado a lado:** existe no código e está desligado, guardado para quando as pessoas tiverem características.

## Visual

- **Pessoas: estilo escolhido pelo dono.** Low poly estilizado, meio anime, com textura pintada à mão. Não haverá NPC com outro estilo no futuro. O npc01, o npc02 e o npc03, em voxel, ficam por enquanto. Tudo sobre isso está em `personagens.md`.
- **Chão e ambiente:** voxel. Combina com essas pessoas.
- **Construções e móveis:** ainda sem decisão entre voxel e low poly. O nosso poço e os nossos bancos são os melhores até agora, na opinião do dono. As casas dos pacotes medievais destoavam e estão no Arquivo Morto.
- **Descartado:** chibi (cabeçudo) e low poly de jeito realista, como o Modular Character Outfits do Quaternius.
- **Obrigatório:** permitir muitos NPCs diferentes de verdade a partir da mesma base. Trocar só a cor do cabelo não conta. O caminho escolhido é montar pessoas com partes que se trocam.

## Câmera

- **Segurar o botão direito e arrastar gira a câmera,** jogando e no Modo Editor. Na guarda, o botão direito é da defesa.
- O norte continua sendo o norte do mapa. As teclas andam em relação à tela.

## Direções

**Com a câmera como o jogo abre, o norte é reto para cima na tela.** Leste é para a direita, sul para baixo e oeste para a esquerda. Vale para tudo: conversa, mapa, bússola, placas, falas e monstros.

**O mundo é um quadrado reto, e o norte é um dos lados,** nunca uma ponta: o mesmo norte da Godot. Decisão do dono em 22/12/2026, para ser fácil de entender e de expandir: o mapa cresce encostando outro quadrado em um dos lados. Casas e muros ficam retos com o mapa e aparecem de frente.

## Mapa

O mapa é feito de quadrados iguais, de 90 m, um por linha de `dados/quadrados.json`. Hoje é um só. Trilhas e estradas continuam no quadrado vizinho.

Uma pequena praça no centro, e duas estradas pavimentadas retas, dela até o meio do lado norte e até o meio do lado leste do mapa. **O leste é a área de testes de movimento e combate,** por decisão do dono em 22/12/2026: um piso claro, sem grama nem coisas da natureza, com um risco a cada metro e um mais forte a cada cinco. Na estrada fica a pista de obstáculos: cerca, barra para rolar, muro baixo, muro alto e plataforma com escada. Em volta: corrida, ziguezague, degraus, vãos, teto baixo, quedas, o **tatame branco,** bonecos que apanham, canto com parede, duas barreiras (uma se pula, a outra só se passa dando a volta) e dois corredores para o grupo da caixa grande. Cada estação tem uma placa, e Esc, "Ir para...", leva até ela. As trilhas de terra continuam. Para testes, há os tapetes **X**, **Y** e **Z**, com caixas em X, e **Largo** e **Estreito**, no fundo dos corredores. **O norte é a área de testes** de construções e objetos novos, por decisão do dono. O que se compara fica lado a lado, do mesmo lado da estrada e a uma distância pequena da praça. Hoje as duas casinhas estão a oeste da estrada. A vila definitiva vem depois.
