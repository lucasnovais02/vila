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

- Por enquanto os NPCs são obedientes e sempre aceitam, para facilitar os testes.
- Um NPC pode dar a outro a mesma ordem que o jogador daria.
- Ninguém espera para sempre: quem cansa desiste e avisa quem pediu.

## Pessoas

- O jogador é um NPC como os outros. Ser o jogador é só quem o teclado controla.
- Quem a pessoa é fica separado de como ela é. Trocar a aparência não pode quebrar nada.
- Cada pessoa tem um número fixo (npc01, npc02...) e usa um molde: rapaz, moça ou velho.
- O npc06 é o fazendeiro, adaptado por nós a partir da fazendeira, que é o npc07. Os dois ficam parados em frente às casinhas, para comparar.
- O npc04 e o npc05 são testes de visual com modelos de fora. Ficam na praça com os três primeiros, que não mudam.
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

- E e F são separados para ninguém pegar um balde quando queria sentar.
- Ação nova entra em uma roda, e não em uma tecla nova. O chapéu, no R, é exceção pedida pelo dono, que ainda vai pensar melhor nos botões.
- W A S D anda, Shift corre e Espaço pula. O pulo alcança o assento de um banco.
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

## Direções

**Norte é reto para cima na tela.** Leste é para a direita, sul para baixo e oeste para a esquerda. Vale para tudo: conversa, mapa, bússola, placas, falas e monstros.

## Mapa

Uma pequena praça no centro, e uma estrada pavimentada reta dela até a ponta norte do mapa. As trilhas de terra continuam. Para testes, há três tapetes com nome, **X**, **Y** e **Z**, com caixas em X. **O norte é a área de testes** de construções e objetos novos, por decisão do dono. O que se compara fica lado a lado, do mesmo lado da estrada e a uma distância pequena da praça. Hoje as duas casinhas estão a oeste da estrada. A vila definitiva vem depois.
