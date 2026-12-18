# Regras do jogo

Decisões do dono sobre como o jogo funciona. Só entra aqui o que ele já decidiu. Ideias em discussão ficam em `prompt/`.

## Ideia central

A ideia central são os moradores. O jogador não é mais forte nem mais rápido que eles e depende da ajuda deles para fazer as coisas.

## Cooperação

É a estrutura principal do jogo: fazer coisas junto com os moradores. O dono quer poder:

- pedir ajuda a alguém (feito: esperar em um lugar, levar caixas e dar recado)
- chamar uma pessoa para seguir o jogador (feito)
- puxar uma pessoa pela mão e levá-la junto (feito)
- fazer em grupo o que uma pessoa sozinha não consegue

Por enquanto os NPCs são robóticos e obedientes, para facilitar os testes. Sempre aceitam.

Um NPC pode levar a outro a mesma ordem que o jogador daria.

O que falta está em `pendencias.md`.

## Movimento

O rapaz anda com WASD, corre com Shift, e pula com Espaço. Os NPCs ainda não respondem aos gestos.

## Personagens

Quem a pessoa é fica separado de como ela é. Os NPCs são numerados, npc01, npc02 e npc03, e cada um aponta para um molde: rapaz, moça ou velho. O número nunca é reaproveitado. Nomes e aparência são provisórios.

O jogador é um NPC como os outros, hoje o npc01. Ser o jogador é só quem o teclado controla.

Por enquanto todos têm as mesmas velocidades e o mesmo corpo. As características físicas detalhadas ficam por último.

No futuro, os NPCs serão gerados proceduralmente, e alguns terão nome e missões importantes.

Trocar a aparência de uma pessoa não pode quebrar nada do código.

## Interação

Dois botões, separados pelo que a pessoa faz, para ninguém pegar um balde quando queria sentar:

| Botão | Regra | Exemplos |
|---|---|---|
| E, mãos | Pegar e soltar. Com algo nas mãos, sempre solta | Caixa, balde, puxar uma pessoa |
| F, usar | Interagir sem tirar do lugar | Sentar, encher o balde, abrir porta, falar |

**Rodas de opções.** Uma tecla para cada ação não escala, então os botões têm dois usos:

| Botão | Tocar | Segurar |
|---|---|---|
| F | A ação principal, como sentar ou falar | Roda com tudo o que dá para fazer com o alvo |
| G | Acena | Roda de gestos |

Ação nova entra em uma roda, e não em uma tecla nova.

Um objeto pode aceitar os dois. Cada um responde do seu jeito:

- Banco: a pessoa senta. Cabem duas. Outros móveis também terão número de lugares.
- Caixa grande: uma pessoa sozinha segura e fica travada nela, sem conseguir levantar, até soltar com E. Com duas, ela sobe e o grupo anda junto, com o jogador na direção. Se faltar gente, ela desce.
- Mandar uma pessoa só pegar a caixa grande: ela tenta, desiste, procura quem pediu, para na frente dele e conta que não consegue sem ajuda. Se a ajuda chegar a tempo, ela não desiste.
- Mandar alguém chamar ajuda e levar a caixa grande a um lugar: os dois fazem tudo sozinhos. Se o jogador segurar junto, a direção passa a ser dele.
- Poço: exige um balde nas mãos.
- Puxar uma pessoa: o jogador pega a mão dela e a leva, com ela um pouco atrás, no ritmo dele. É puxar, e não andar de mãos dadas como namorados. Solta com E, ao pular, se ficar longe ou se ela receber outra ordem. Puxando, não dá para pegar nem sentar. Sentada, ela levanta. Fechar o jogo solta. O jeito de mãos dadas fica guardado no código, para quando as pessoas tiverem características.
- Pessoas: ela para o que fazia, se vira e responde com uma fala curta. Foi escolha do Claude Code, e o dono ainda vai confirmar.

O pulo alcança o assento de um banco.

## Estilo visual

**Não é chibi.** O estilo cabeçudo não combina com a temática do jogo. Vale para personagens, objetos e cenário. Por enquanto vale o atual: voxel com proporção de gente.

O dono gostou do estilo da imagem em `zOutros/Referencias`: voxel anime, cabeça maior, corpo alongado, cores chapadas. É inspiração, porque o autor ainda é desconhecido.

**Também não é o low poly de jeito realista**, como o Modular Character Outfits do Quaternius. O dono está procurando algo entre anime e gente, voxel ou low poly facetado, de cores chapadas.

**O que o visual escolhido precisa permitir:** criar muitos NPCs diferentes de verdade a partir da mesma base. Trocar só a cor do cabelo não conta como NPC novo.

## Mapa

A vila tem uma pequena praça no centro. Para testes, há três tapetes com nome, **X**, **Y** e **Z**, e caixas em X. As casas e o resto da vila vêm depois.
