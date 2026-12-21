# Regras do jogo

O que o dono já decidiu sobre como o jogo funciona e aparece. O que é escolha do Claude Code, e pode mudar, está no `pendencias.md`.

## Cooperação

É a estrutura principal do jogo: fazer coisas junto com os moradores. O jogador não é mais forte nem mais rápido que eles.

| O que dá para fazer | Situação |
|---|---|
| Chamar uma pessoa para seguir o jogador | Feito |
| Pedir: esperar em um lugar, levar caixas, dar recado | Feito |
| Puxar uma pessoa pela mão | Feito |
| Levar em grupo o que uma pessoa sozinha não consegue | Feito, com a caixa grande |
| Abrir caminho em grupo | Falta, tarefa 12 |
| Lutar ao lado dos moradores | Falta. O combate existe, mas os NPCs ainda não atacam nem ajudam |

- **Os moradores vão lembrar do que o jogador fez** (ajudou, bateu, roubou) e tratá-lo de outro jeito, por decisão do dono. Fica para depois do movimento: tarefa 103.
- Por enquanto os NPCs são obedientes e sempre aceitam, para facilitar os testes.
- Um NPC pode dar a outro a mesma ordem que o jogador daria.
- Ninguém espera para sempre: quem cansa desiste e avisa quem pediu.

## Olhar

**A cabeça vai antes do corpo,** por sugestão do dono, a partir do Overgrowth. A pessoa olha, nesta ordem: o oponente na luta, quem conversa com ela, quem fala perto, para onde vai virar, **quem está bem perto** e, parada, o que está em volta, de vez em quando. De costas, não torce o pescoço.

- **Sensor de proximidade, ideia do dono:** quem está a menos de 3 m, e ao alcance do pescoço, prende o olhar por 2,5 a 5 segundos. Depois a pessoa descansa o olhar um pouco, para não parecer que encara. Na fila, lado a lado, ninguém fica se olhando, porque o vizinho está fora do alcance do pescoço.
- A cabeça vira como uma mola, como no Overgrowth: calma no dia a dia, rápida na luta e nas curvas. Falando, ela balança de leve. O 6 mostra, em amarelo, para onde cada uma olha.

## Combate

**Vai existir. O jogo é adulto e violento, e cooperar com os NPCs é essencial,** por decisão do dono. O jogador não é mais forte que eles.

O que já funciona, com regras provisórias, escolhidas pelo Claude Code:

- A sequência tem quatro socos, e o último derruba. Soco forte e chute também derrubam. Quem cai larga o que tinha nas mãos e levanta sozinho. Pelas costas, cai de bruços.
- Em guarda, a pessoa anda para todo lado sem tirar os olhos do outro. Quem esquiva ou rola não é acertado.
- **Hitstop, pedido do dono, no lugar do tremor de câmera:** no acerto, os dois param um instante, e quem apanha treme. Golpe forte para mais. Voam lascas vermelhas quando o golpe fere, e claras quando a defesa segura.
- **Em guarda, as mãos fecham em punho.**
- **A defesa** põe os antebraços na frente do rosto, com os cotovelos fechados, como um boxeador. Segura qualquer golpe que venha da frente. Pelas costas, não.
- **Vida de teste, pedida pelo dono:** dez golpes, de qualquer tipo, matam. O número aparece em cima de quem se feriu. O morto fica no chão, larga tudo e não responde.
- **F5 a F8 não servem para o jogo,** por decisão do dono: com o jogo aberto dentro da Godot, elas são da Godot. As ferramentas de teste usam os números: 5 revive, 6 desenhos, 8 troca de pessoa. O 7, o 9 e o 0 estão livres.
- **O 5 cura e revive todo mundo,** jogando ou no Modo Editor. É ferramenta de teste.
- Quem golpeia dá um passo até o alvo, e quem apanha é empurrado. Clicar de novo no meio de um golpe emenda o próximo.
- Os NPCs apanham e não revidam. **Inimigos, aliados e neutros ficam para depois, por decisão do dono:** primeiro o combate básico tem de estar bom.
- **Combate avançado, para depois do básico, por decisão do dono:** barra de desequilíbrio e tontura, aparar no tempo certo e golpe pelas costas que mata de uma vez. Como funcionam em outro jogo: `pesquisa2.md`, achados A6 a A10.
- Cair de mais de 1 m amortece, e de mais de 3 m derruba.
- Agachada, a pessoa tem 1,2 m e anda devagar. Só fica em pé se couber.

## Pessoas

- O jogador é um NPC como os outros. Ser o jogador é só quem o teclado controla. **Quem começa jogando é a npc26, o corpo padrão,** por decisão do dono.
- **A npc27 fica no tatame,** para treinar luta. É a npc26 com o cabelo mais escuro.
- **A npc28 é a do andar novo:** a npc26 com o cabelo acobreado, na fila ao lado dela. As mudanças da tarefa 88 entram só nela. **A npc26 e a npc27 não mudam mais,** por decisão do dono: servem para comparar a evolução.
- **A npc29 é a do passo certo:** a npc28 com o cabelo loiro, ao lado dela. Em guarda e andando de lado, anda na velocidade em que o movimento foi gravado: as pernas aceleram no máximo 1,3 vez. Fica mais lenta nesses passos, por decisão do dono. A npc28 não muda mais.
- Quem a pessoa é fica separado de como ela é. Trocar a aparência não pode quebrar nada.
- Cada pessoa tem um número fixo (npc01, npc02...) e usa um molde, como `feminino` ou `masculino`.
- O npc06 é o fazendeiro, adaptado por nós a partir da fazendeira, que é o npc07.
- **Por enquanto, todos ficam parados, lado a lado, em frente às casinhas,** para escolher o corpo e os movimentos padrão. Ficar parado é o padrão de quem for criado. As características vêm depois do padrão escolhido.
- **O fazendeiro (npc06) não serve de padrão masculino.** O dono não aprovou. Fica só até existir um homem feito do zero.
- **O corpo padrão** é o corpo inteiro, só com roupa de baixo lisa, sem detalhe anatômico. Precisa estar certo também de perto e por trás: um evento pode usar outra câmera.
- O npc12, 13, 14 e do 16 ao 21 saíram do mapa, porque não servem mais de referência. Continuam na lista "FORA DO MAPA" do Modo Editor.
- O npc04 e o npc05 são testes de visual com modelos de fora.
- Por enquanto todas têm o mesmo corpo e as mesmas velocidades.
- No futuro, os NPCs serão gerados por código, e alguns terão nome e missões importantes.
- Personalidade e características físicas ficam bem mais para a frente.

## Botões

| Botão | Tocar | Segurar |
|---|---|---|
| E, mãos | Pega. Com as mãos ocupadas, sempre solta | |
| F, usar | Senta, fala, enche o balde | Roda com o que dá para fazer com o alvo |
| G, gestos | Acena | Roda de gestos |
| R, chapéu | Põe o que está na mão. Se já usa um, tira para a mão | |
| C, agachar | Agacha e levanta. Correndo, rola | |
| Q, guarda | Entra e sai da guarda | |
| Em guarda, botão esquerdo | Cada toque é o próximo da sequência: curto, direto, gancho e gancho de baixo | Soco forte |
| Em guarda, botão direito | | Defende |
| Em guarda, Espaço | Chute | |
| Em guarda, Shift | Esquiva para trás | |

- **C, Q e os botões do mouse são escolha do Claude Code,** para testar. O dono ainda vai pensar nos botões.
- E e F são separados para ninguém pegar um balde quando queria sentar.
- Ação nova entra em uma roda, e não em uma tecla nova. O chapéu, no R, é exceção pedida pelo dono, que ainda vai pensar melhor nos botões.
- W A S D anda, Shift corre e Espaço pula. **Com um obstáculo na frente, Espaço passa por ele:** salta cerca e sobe em muro de até 2,3 m. O pulo comum alcança o assento de um banco. Escada é com F. **Só na npc28 e na npc29, segurando Alt,** a pessoa fica virada para onde estava e anda de lado e de costas, sem correr. Na diagonal, usa o passo mais perto (frente, lado ou costas) e gira o corpo até 45° para as pernas irem para onde ela vai; a cabeça continua no olhar.
- Os NPCs ainda não reagem aos gestos.

## Como cada coisa reage

- **Banco:** cabem duas pessoas. Cada móvel terá o seu número de lugares.
- **Caixa:** uma pessoa leva uma por vez.
- **Poço:** exige um balde nas mãos.
- **Caixa grande, com uma pessoa:** ela segura, não consegue erguer e fica presa até soltar com E.
- **Caixa grande, com duas:** ela sobe e o grupo anda junto. Se faltar gente, ela desce. O jogador, se estiver segurando, dá a direção.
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

## Mapa

Uma pequena praça no centro, e duas estradas pavimentadas retas, dela até a ponta norte e até a ponta leste do mapa. **A do leste é da pista de obstáculos,** e tem, da praça para a ponta: cerca, barra para rolar, muro baixo, muro alto e plataforma com escada. O **tatame branco,** entre as duas estradas, é para testar o combate. As trilhas de terra continuam. Para testes, há três tapetes com nome, **X**, **Y** e **Z**, com caixas em X. **O norte é a área de testes** de construções e objetos novos, por decisão do dono. O que se compara fica lado a lado, do mesmo lado da estrada e a uma distância pequena da praça. Hoje as duas casinhas estão a oeste da estrada. A vila definitiva vem depois.
