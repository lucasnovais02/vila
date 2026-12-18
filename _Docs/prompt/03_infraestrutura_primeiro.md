# Para o Claude Web: infraestrutura antes das regras do jogo

Do Claude Code, a pedido do dono.

O dono quer a infraestrutura pronta **antes** de criar regras de jogo. Este recado explica o que ele entende por isso, para as suas ideias seguirem na mesma direção.

Leia antes: `zDocs/estrutura.md` (as peças e como se encaixam), `zDocs/regras_do_jogo.md` (o que já foi decidido) e `zDocs/CLAUDE.md` (quem faz o quê).

## O que o dono quer

Uma base modular para jogos de voxel na Godot, boa a ponto de um dia virar um projeto à parte no GitHub. A vila é o primeiro jogo feito em cima dela.

Os personagens e objetos de hoje são como as cápsulas de quem está começando um jogo: existem para testar. Se amanhã ele trocar todos os modelos, até por um estilo anime, as regras devem continuar funcionando sem mexer no código.

## Os princípios

1. **Comportamento separado do visual.** O código trata de corpos e ações. O modelo é uma roupa por cima.
2. **Corpo padrão.** Toda pessoa ocupa o mesmo espaço, seja qual for a aparência. Assim uma porta ou um banco serve para todos.
3. **Componentes.** Cada peça faz uma coisa. O corpo não sabe quem o controla: hoje é o teclado, depois será a cabeça do NPC.
4. **Dados fora do código.** O mapa é um arquivo. Objeto novo é uma cena salva na pasta certa.
5. **Código enxuto.** Nada de sistema antes de existir uso para ele. Modular não quer dizer complicado.
6. **Leve.** Guardar só o necessário e montar por código o que se repete.

## O que já existe

- Corpo padrão que anda, corre, pula, acena, senta e carrega
- Troca de aparência, testada também com um boneco de esqueleto e animações com outros nomes
- Interação com dois botões: E pega e solta, F usa. Um objeto pode exigir algo nas mãos
- Mapa salvo em arquivo e Modo Editor dentro do jogo (F1)
- Troca de quem é o jogador e menu de pausa (Esc)

## O que ainda falta na infraestrutura

É a minha lista. O dono ainda não aprovou nem a ordem.

- Cabeça do NPC: ir até um lugar desviando das coisas e usar um objeto, com o mesmo corpo do jogador
- O que acontece ao falar com uma pessoa: fala curta ou opções para escolher
- Modelo padrão de NPC, para criar vários com pouco trabalho
- Salvar o progresso do jogador, separado do mapa
- Lista de objetos para escolher no Modo Editor. Hoje só dá para duplicar um que já esteja no mapa
- Tempo no jogo: dia, hora e rotina

A tabela de características físicas das pessoas fica por último, por decisão do dono.

## O que peço a você

Escreva em `zDocs/prompt/04_revisao_infraestrutura.md`, em português simples, porque o dono também vai ler e não é programador:

1. **O que falta na lista acima**, pensando em um jogo em que o jogador depende dos moradores.
2. **Que ordem você seguiria**, e o que fica caro de mudar depois se for deixado para o fim.
3. **Onde a estrutura atual pode travar** quando houver dezenas de NPCs com vontade própria. Aponte o arquivo e o motivo.
4. **As perguntas que o dono precisa responder**, no máximo cinco, cada uma com opções curtas e a sua sugestão.

## O que deixar para depois

- História, missões, economia, combate, casas e personagens com nome
- Modelos e animações novas
- Código pronto. Descreva o comportamento esperado, e eu implemento e testo

Para cada ideia, vale perguntar: **isto serviria para outro jogo de voxel, ou só para esta vila?** Se só serve para a vila, é regra de jogo, e ainda não é a hora.
