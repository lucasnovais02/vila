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
- **A defesa** põe os punhos na altura da têmpora, com os cotovelos fechados, como um boxeador. Da npc55 em diante é uma postura do corpo todo, gravada, que sente o golpe e se abre com o forte. Segura qualquer golpe que venha da frente. Pelas costas, não. Golpe forte não fere quem defende, mas abre a guarda por um instante.
- **Vida de teste, pedida pelo dono:** dez golpes, de qualquer tipo, matam. O número aparece em cima de quem se feriu. O morto fica no chão, larga tudo e não responde.
- **F5 a F8 não servem para o jogo,** por decisão do dono: com o jogo aberto dentro da Godot, elas são da Godot. As ferramentas de teste usam os números: 5 revive, 6 desenhos, 8 troca de pessoa, 9 guarda o que está estranho. O 7 e o 0 estão livres.
- **O 5 cura e revive todo mundo,** jogando ou no Modo Editor. É ferramenta de teste.
- Quem golpeia dá um passo até o alvo, e quem apanha é empurrado. **Nada de fila de movimentos, por decisão do dono em 22/12/2026:** cada golpe no seu tempo e no seu clique. Clique dado cedo demais não conta; só vale o do fim do golpe. Chute e soco forte não se repetem sozinhos. A sequência de socos continua, para quem clica no ritmo. O mesmo vale para os outros movimentos. Depois do acerto, andar, defender ou esquivar interrompe a volta do golpe. Antes, defender ou esquivar corta só o golpe comum: o forte não tem volta.
- **O golpe vai para onde o jogador aponta;** sem apontar, em quem ele já encara. Um anel no chão mostra quem é.
- **O chute é com o outro pé no chão,** aprovado pelo dono em 24/12/2026. A voadora pode voltar um dia, como combate avançado.
- Os NPCs apanham e não revidam. **Inimigos, aliados e neutros ficam para depois, por decisão do dono:** primeiro o combate básico tem de estar bom.
- **Combate avançado, para depois do básico, por decisão do dono:** barra de desequilíbrio e tontura, aparar no tempo certo e golpe pelas costas que mata de uma vez. Como funcionam em outro jogo: `pesquisa2.md`, achados A6 a A10.
- Cair de mais de 1 m amortece, e de mais de 3 m derruba.
- Agachada, a pessoa tem 1,2 m e anda devagar. Só fica em pé se couber.

## Pessoas

- O jogador é um NPC como os outros. Ser o jogador é só quem o teclado controla. **Quem começa jogando é a npc60,** por decisão do dono em 24/12/2026. No mapa, é a linha com "jogador": true; troca-se no Modo Editor, com 8.
- **O homem veio do desenho que o dono escolheu,** `_Arquivo/Referencias/chatGPT 3 - Turnaround de Personagem em Boxer Cinza.png`: olhos e nariz no semi anime da mulher. O corte `curto_franja` é o padrão do homem. Mamilos só pintados, sem relevo, e o corpo não muda de tamanho sem ele pedir.
- **As pernas aceleram no máximo 1,3 vez** sobre o movimento gravado, por decisão do dono. Vale da npc29 em diante (`ritmo_maximo`).
- **Quem tem o quê.** Cada pessoa tem tudo o que as de cima têm, menos onde está dito. "Fora" é fora do mapa.

| Pessoa | Corpo, cabelo | O que ela trouxe |
|---|---|---|
| npc31, mulher | `mulher_p4`, preto | Anda de lado e de costas (Alt); o ombro sobe com o braço; a pele não entra no chão |
| npc32, fora | `homem_p2` | O primeiro homem do zero. Rosto realista demais: substituído |
| npc33, fora | `homem_p3` | O homem do desenho certo |
| npc34, fora, mulher | `mulher_p5`, azul | A primeira mulher padrão. Peito e costas ficam no lugar com o braço para cima; punho fechado |
| npc35, fora | `homem_p4` | O mesmo da npc34, no homem |
| npc36, fora | `homem_p5` | Braços soltos ao lado do corpo, e o parado que troca o peso de perna |
| npc37, fora | `homem_p6` | Ombro liso ao empurrar; pulo e pouso discretos |
| npc38, fora | `homem_p7` | Parado próprio: pés na largura dos ombros, tronco reto |
| npc39, fora | `homem_p8` | O primeiro homem padrão (molde `homem`, que os testes usam). Andar de homem, pele no tom da mulher, sombra do queixo |
| npc40, fora | `homem_p8`, ruivo | Pula a cerca sem perder a velocidade e sai da cambalhota andando |
| npc41, fora | `homem_p8`, loiro | O golpe encosta em quem apanha |
| npc42, fora | `homem_p9`, ruivo | Arremessa por cima do ombro. Os outros também jogam, com o movimento de balançar |
| npc43, fora | `homem_p10`, verde | Mão nova, bloqueio de boxeador, guarda própria com arma |
| npc44, fora | `homem_p11`, azul | Escalada e escada. Não tem a mão da npc43 |
| npc45 | `homem_p12`, roxo | Junta a 43 e a 44; bloqueio com os dois olhos livres; corrida que freia ao virar e parar; mira andando |
| npc46, fora | `homem_p13`, dourado | Dedos soltos, cada um dobra por conta própria. Só ela tem a capina gravada, que ainda não está no jogo |
| npc47, fora | `homem_p14`, verde-azulado | Começa, anda e para com movimentos da mesma gravação |
| npc48, fora | `homem_p15`, ruivo | O mesmo, correndo |
| npc49, fora | `homem_p15`, castanho-claro | Expressões no rosto |
| npc50, fora | `homem_p16`, azul-escuro | Vira dando passos; senta, levanta e agacha por movimento; mexe-se parada |
| npc51, fora | `homem_p16`, laranja | Duas mãos na enxada; balde e lampião pela alça; flor nas pontas dos dedos |
| npc52, fora | `homem_p17`, verde | Pula andando e correndo por movimento gravado |
| npc53, fora | `homem_p18`, roxo | Pega e põe conforme a altura. **O dono não aprovou** ombros, braços, mãos e rosto (23/12/2026) |
| npc54, fora | `homem_p19`, loiro-escuro | Refaz o que ele não aprovou. Ele andou com ela em 24/12/2026: a travada sumiu, e sobrou um micro defeito (230). **Falta ele jogar o resto** |
| npc55 | `homem_p20`, prateado | Igual à npc54, com a luta inteira do npc_z08 no nosso corpo. **O dono aprovou a luta** em 24/12/2026, com a mão, o rosto e a posição; não o rolar nem o pescoço, refeitos na npc56. Cavar, empurrar e guardar no bolso só para ver, na ficha |
| npc56, fora | `homem_p21`, azul | Igual à npc55, com o rolar da npc53, o pescoço erguido, a coxa sem dente, o agachar na mesma altura parada e andando, e a mão com cada dedo por si. O dono jogou em 24/12/2026: "está muito bom" |
| npc57, fora | `homem_p22`, ruivo | Igual à npc56, com a interação com objetos refeita: apoia a mão no banco e na cerca sem quebrar o pulso; luta com graveto e espada em um conjunto só, com guarda, passos, defesa e três golpes seguidos; pega do chão sem o dedo entrar nele; e leva o balde longe da perna. **Aprovada pelo dono** em 24/12/2026 |
| npc58, fora do mapa | `homem_p22`, cor de mel | Igual à npc57, escrita por molde e pacotes. É a prova da 211 |
| npc59 | `homem_p23`, verde | **O homem padrão** (molde `homem_padrao`). Igual à npc57, com três consertos: as pernas certas ao levar a caixa grande de costas e de lado, o ombro sem "dente" no chute, e a enxada longe do peito ao capinar. **Aprovada pelo dono** em 24/12/2026: "muito bom, e muito polido". Ele achou um calo no ombro em guarda (249) |
| npc60 | `mulher_p6`, vermelho | **A mulher padrão** (molde `mulher_padrao`) **e quem o jogador controla ao começar.** A primeira com tudo o que o homem tem: luta, armas, objetos, passagens e expressões, no corpo da npc34. Mão mais fina; andar, começar e parar gravados por mulher; rosto sem marca embaixo das expressões. **Aprovada pelo dono** em 24/12/2026. Ele achou um defeito na coxa ao chutar (250) |
| npc61 | `mulher_p6`, roxo | Igual à npc60, com olhos vivos (a íris se move e encolhe no susto), trocas de golpe sem salto, a mão por fora da face ao subir no muro, a descida da escada da vara ao degrau, e a caixa grande levada pela alça de corda. **Falta o dono jogar** |
| npc62 | `homem_p23`, azul | Igual à npc59, com o mesmo que a npc61 trouxe. **Falta o dono jogar** |
| npc63 | `mulher_p7`, loiro-mel | Igual à npc61, com o ombro sem calo na guarda e a coxa sem degrau no chute. **Falta o dono jogar** |
| npc64 | `homem_p24`, vinho | Igual à npc62, com o ombro sem calo e o andar mais firme: o joelho que apoia cede menos, e cada pé segue a sua linha. **Falta o dono jogar** |
| npc65 | `homem_p25`, verde-azulado | **O homem mais novo.** Igual à npc64, com o ombro que acompanha os cinco socos, como na npc55, pedido do dono. **Falta o dono jogar** |
| npc66 | `mulher_p8`, rosa | **A mulher mais nova.** Igual à npc63, com o ombro mais solto nos socos, mas não tanto quanto o dele: solto de todo, encostava no queixo (escolha do Claude). **Falta o dono jogar** |
| npc67 | `homem_p26`, loiro-escuro | **Teste de proporção, só para comparar.** Igual à npc65, mais magro e menos musculoso, com o braço e a perna mais compridos e o ombro mais estreito, inspirado na proporção do Link. As medidas são escolha do Claude. **O dono reprovou a forma em 25/12/2026** |
| npc68 | `mulher_p9`, loiro-escuro | **O par da npc67, só para comparar.** Igual à npc66, com o braço e a perna mais compridos; o resto do corpo é o mesmo. As medidas são escolha do Claude. **O dono jogou e ficou em dúvida:** braço comprido, e quer a proporção mais "humana" |
| npc69 | `homem_p27`, verde-azulado | **Corpo novo, desenhado magro,** com o desenho aprovado pelo dono em 25/12/2026. Cabeça, cabelo, mãos e movimentos da npc65. O rosto novo vem depois. **Falta o dono jogar** |

- **A npc31 e a npc34 sobem em mesa, muro e escada como o homem,** a pedido do dono em 23/12/2026.
- **Os movimentos crescem em camadas,** ideia do dono, aprovada em 23/12/2026: uma "tabela pai" com os básicos (parado, começar, andar, correr, parar, virar), e os mais avançados em outras, por cima. Uma camada só avança quando a de baixo está aprovada por ele. As camadas estão no `movimento_novo.md`.
- **A base vem primeiro,** decisão do dono em 23/12/2026: movimento e pegada antes de salvar em qualquer momento, de ferramentas que mudam o mundo e de cooperação.
- **A pegada também tem uma tabela pai,** ideia do dono em 23/12/2026: o objeto diz a sua classe (espada, balde), a classe diz a pegada, e o objeto só fala quando é diferente, como um espadão de duas mãos.
- **As pessoas também:** o que o dono aprova sobe para o pai, e a pessoa nova já nasce com ele. Proposta do Claude, aprovada em 24/12/2026 (`estrutura.md`, `pacotes.json`).
- Quem a pessoa é fica separado de como ela é. Trocar a aparência não pode quebrar nada.
- Cada pessoa tem um número fixo (npc01, npc02...) e usa um molde, como `feminino` ou `masculino`.
- O npc06 é o fazendeiro, adaptado por nós a partir da fazendeira, que é o npc07.
- **Por enquanto, todos ficam parados, lado a lado, em frente às casinhas,** para escolher o corpo e os movimentos padrão. Ficar parado é o padrão de quem for criado. As características vêm depois do padrão escolhido.
- **O fazendeiro (npc06) não serve de padrão masculino.** O dono não aprovou. O homem feito do zero já existe (npc39), mas o molde `masculino` ainda é o fazendeiro.
- **As pessoas padrão são a npc60 (mulher) e a npc59 (homem),** aprovadas pelo dono em 24/12/2026. Antes eram a npc34 e a npc39. As fotos das aprovadas estão em `_Docs/aprovadas/`.
- **O corpo padrão** é o corpo inteiro, só com roupa de baixo lisa, sem detalhe anatômico. Precisa estar certo também de perto e por trás: um evento pode usar outra câmera.
- **npc_z01 a npc_z10 são os visitantes:** personagens prontos de outros autores, com numeração própria, para comparar. Decisão do dono em 23/12/2026: ficam o mais virgens possível, sem as nossas correções. Ele jogou com os quatro primeiros: nenhum deforma; os do Quaternius são mais redondos, com alguns movimentos exagerados; os do catprisbrey foram os piores, e ele não acha que sirvam de referência. O que achou dos quatro seguintes está no `relatorio.md`. O npc_z09 e o npc_z10 ele ainda não viu.
- **Velocidade de andar e correr:** ainda não decidida. O dono notou que os nossos (1,5 e 3,4 m/s) são lentos perto dos visitantes (correm a 3,9 a 5,3).
- **No mapa, por escolha do dono em 24/12/2026:** npc01 a 04, 07, 08, 11, 26, 31, 45, 55 e da 59 à 64, em uma fila só, a oeste da estrada, do número menor ao maior; e os oito primeiros visitantes, ao norte dela, a leste da estrada. Depois entraram a npc65, a npc66, os manequins, o npc_z09, o npc_z10, a npc67 e a npc68, no fim da mesma fila, e a npc69, à frente dela, perto da npc64. Os outros saíram a pedido dele. As tabelas e os modelos ficam: os corpos novos são feitos a partir dos antigos, e os testes usam a npc39. Continuam na lista "FORA DO MAPA" do Modo Editor.
- O npc04 e o npc05 são testes de visual com modelos de fora.
- Todas têm o mesmo tamanho de corpo que colide e as mesmas velocidades. Só a npc55 em diante anda mais depressa em guarda (1,9 m/s, contra 1,3), para o pé não patinar.
- No futuro, os NPCs serão gerados por código, e alguns terão nome e missões importantes.
- Personalidade e características físicas ficam bem mais para a frente.

## Jogos salvos

- O jogo abre direto, no último jogo usado, por pedido do dono em 23/12/2026: a tela inicial atrasava os testes. Ela continua em Esc, "Sair para a tela inicial", com três jogos separados. O mapa e as pessoas são os mesmos nos três; só o progresso é separado.
- Apagar pede confirmação e põe o arquivo de lado. "Recomeçar" vale só para o jogo aberto. O nome "Vila" na tela é provisório, em `dados/jogo.json`.

## Botões

| Botão | Tocar | Segurar |
|---|---|---|
| E, mãos | Pega. Com as mãos ocupadas, só as abre: o objeto cai dali, e a pessoa segue o que fazia (pedido do dono, 24/12/2026) | Com algo nas mãos: escolhe onde pôr. O mouse aponta, a roda dele gira, soltar põe, o botão direito desiste |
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
| Em guarda, Shift | Esquiva: rola para o lado ou para a frente, conforme a tecla. Sem direção, ou para trás, salta para trás | |

- **C, Q, T e os botões do mouse são escolha do Claude Code,** para testar. O dono ainda vai pensar nos botões.
- **Na roda da pessoa, "Vários passos..." ficou no lugar de "Falar",** que continua no toque do F. A roda só tem 8 lugares. Escolha do Claude Code.
- **Os visitantes** usam as mesmas teclas, só para o que o autor deles fez. O G passa um a um os movimentos sem tecla.
- E e F são separados para ninguém pegar um balde quando queria sentar.
- Ação nova entra em uma roda, e não em uma tecla nova. O chapéu, no R, é exceção pedida pelo dono, que ainda vai pensar melhor nos botões.
- W A S D anda, Shift corre e Espaço pula. **Com um obstáculo na frente, Espaço passa por ele:** salta cerca e sobe em muro de até 2,3 m. O pulo comum alcança o assento de um banco. Escada é com F. **Da npc31 em diante, segurando Alt,** a pessoa fica virada para onde estava e anda de lado e de costas, sem correr. Na diagonal, usa o passo mais perto (frente, lado ou costas) e gira o corpo até 45° para as pernas irem para onde ela vai; a cabeça continua no olhar.
- Os NPCs ainda não reagem aos gestos.
- **Som e voz:** cedo demais, por decisão do dono em 22/12/2026. Voz por letras ou som curto, como em Breath of the Wild, decide-se depois, pela arte dos personagens.

## Como cada coisa reage

- **Graveto, caneca, enxada e espada** vão na mão direita, e a pessoa anda, corre, pula, conversa e senta com eles. Subir muro e escada, não: precisa das duas mãos. Dá para pular a cerca. Escolhas do Claude Code, para testar.
  - Usar: balança o graveto e a espada, bebe da caneca (pode andar) e capina com a enxada, com as duas mãos.
  - **Na guarda,** a espada e o graveto golpeiam no lugar dos socos. A espada fere o dobro ou mais. Com a caneca ou a enxada não se luta.
  - **Morador:** segurando F nele, "Pegue...", e depois "Na mão..." para usar, arremessar ou largar. "Largue" solta na hora; em "Vários passos", põe com cuidado (escolha do Claude). Ele não joga se há alguém no caminho: tenta de outro lado ou diz por quê. Escolha do Claude Code: "Em mim" acerta e machuca quem pediu. Ele fica com o objeto enquanto faz outras coisas, e larga se precisar das duas mãos.
- **Arremessar,** pedido do dono em 22/12/2026: a força é igual para todos, e por isso o pesado vai perto e o leve vai longe. O dano vem do peso e da velocidade na hora da batida. Quem está na frente reage, e quem defende de frente para o objeto. Parede, chão e caixa rebatem. Parado ou rolando devagar, não machuca.
  - Escolhas do Claude Code, para testar: quem mira fica parado; da npc45 em diante, anda devagar e mira só com o mouse; a curva fica vermelha quando vai acertar alguém, com uma ajuda de 12 graus; o dano vai de 1 a 4. Os números estão em `dados/arremesso.json`.
- **Colocar em um lugar exato,** pedido do dono em 24/12/2026: segurar E mostra o objeto transparente onde vai ficar, verde se dá e vermelho se não. Vale no chão, em mesa e em cima de outra caixa, até 2 m de caminhada. Escolhas do Claude Code, para testar: a tecla, os 15 graus por clique da roda, e poder deixar até um quarto da base para fora.
- **Cravar,** pedido do dono em 24/12/2026: objeto cortante ou perfurante jogado com força prende em madeira. Hoje: flecha, machadinha e espada. Pedra rebate. Dá para arrancar com E. Escolhas do Claude Code: a flecha é jogada com a mão, porque ainda não há arco; árvore, móvel, caixa, placa e boneco contam como madeira; em gente não prende, só machuca; a casinha ficou de fora.
- **Mirar em parede:** com o mouse em uma face em pé, joga reto naquele ponto, e não no chão atrás.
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
