# Regras do jogo

Decisões do dono sobre como o jogo funciona. Só entra aqui o que ele já decidiu. Ideias em discussão ficam em `prompt/`.

## Ideia central

A ideia central são os moradores. O jogador não é mais forte nem mais rápido que eles e depende da ajuda deles para fazer as coisas.

## Movimento

O rapaz anda com WASD, corre com Shift, pula com Espaço e acena com G. Os NPCs ainda não respondem ao aceno.

## Personagens

Os personagens são numerados: 1-rapaz, 2-moca e 3-velho. Por enquanto, o jogável é o 1-rapaz. Nomes e aparência são provisórios.

No futuro, os NPCs serão gerados proceduralmente, e alguns terão nome e missões importantes. Ainda não foi decidido como. Uma ideia é ter tipos de corpo, como um componente "humano velho", de movimentos mais lentos.

Por enquanto todos têm as mesmas velocidades e o mesmo corpo. A ordem daqui para a frente é: criar mais NPCs, depois um modelo padrão de NPC e, por último, a tabela de características físicas.

Trocar a aparência de uma pessoa não pode quebrar nada do código.

## Interação

Dois botões, separados pelo que a pessoa faz, para ninguém pegar um balde quando queria sentar:

| Botão | Regra | Exemplos |
|---|---|---|
| E, mãos | Pegar e soltar. Com algo nas mãos, sempre solta | Caixa, balde |
| F, usar | Interagir sem tirar do lugar | Sentar, encher o balde, abrir porta, falar |

Um objeto pode aceitar os dois. Cada um responde do seu jeito:

- Banco: a pessoa senta. Cabem duas. Outros móveis também terão número de lugares.
- Poço: exige um balde nas mãos.
- Pessoas: a interação existe, mas ainda não está decidido o que acontece. Hoje as duas só se viram uma para a outra.

O pulo alcança o assento de um banco.

## Mapa

A vila tem uma pequena praça no centro. As casas e o resto da vila vêm depois.
