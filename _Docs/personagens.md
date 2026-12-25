# Personagens

Como um personagem do jogo deve ser e como fazer um novo.

- **Decidido pelo dono:** o estilo de arte, a pose, o cabelo, a roupa e o chapéu separado.
- **Proposta, ainda em aberto:** a lista de partes do corpo, no fim.

## Regra nº 1: um estilo só

**Todo NPC segue o estilo descrito aqui. No futuro não haverá NPC com outro estilo de arte.** Por enquanto, o npc01, o npc02 e o npc03, que são voxel, ficam na vila para teste, e os visitantes (npc_z01 a npc_z08), para comparar.

A referência do estilo é a npc04, a `cargo_pants_girl`, na pasta `02` da biblioteca de personagens, em `_Arquivo/`. Os corpos padrão, já feitos nele, são a npc60 (mulher) e a npc59 (homem).

## O estilo

O nome que os artistas entenderiam é:

> **Stylized low poly, semi-anime, hand-painted textures**

Em português: **low poly estilizado, meio anime, com textura pintada à mão**. "Semi-anime" ou "anime-inspired" é o "não muito anime" do dono.

### O que define esse estilo

| Parte | Como é | Termo em inglês |
|---|---|---|
| **Forma** | Dobras e contornos em planos retos, visíveis na calça e nos braços | *faceted, low poly* |
| **Rosto** | Olhos um pouco grandes, nariz e boca mínimos | *anime-inspired face* |
| **Corpo** | Proporção de gente, umas 6 cabeças de altura. Não é cabeçudo | *semi-realistic proportions* |
| **Cor** | Poucas e sóbrias, quase lisas | *muted color palette* |
| **Sombra** | Suave, já pintada na textura, sem contorno preto | *hand-painted, soft shading, no outlines* |
| **Roupa** | Comum, do dia a dia, com dobras grandes e simples | *simple chunky folds* |

### O que ele não é

Vale dizer, porque as ferramentas de IA erram para esses lados:

- **Chibi:** cabeça enorme. O dono já descartou.
- **Cel shading:** sombra dura e linha preta, como desenho animado.
- **Low poly puro:** só polígonos de uma cor, sem rosto pintado.
- **Realista:** pele com poros e tecido detalhado.

## Como gerar um modelo por IA

Use este texto, trocando a parte em maiúsculas:

> Stylized low poly 3D game character, semi-anime face, semi-realistic proportions about 6 heads tall, faceted shapes, hand-painted texture, muted colors, soft shading, no outlines. **MIDDLE-AGED VILLAGE BLACKSMITH, MALE, BEARD, LEATHER APRON, ROLLED SLEEVES**. Full body, front view, A-pose, arms slightly away from body, empty hands, plain background. Not chibi, not realistic, not cel-shaded.

Para os **corpos padrão,** usar o pedido pronto, com imagens e medidas, em `_Docs/material_corpos/pedido.md`.

### Três pedidos obrigatórios

Facilitam muito o trabalho do Claude Code:

- **A-pose e mãos vazias,** a pose da imagem de referência. É a que os nossos esqueletos já conhecem.
- **Cabelo curto ou preso, e roupa sem capa.** Tecido solto é o que mais dá defeito ao andar.
- **Sem chapéu no corpo.** Melhor gerar o chapéu separado, porque o nosso já é um item de tirar e pôr.

### Do desenho ao jogo

O material dos modelos do Vault se chama "tripo". É bem possível que eles tenham nascido assim: uma imagem nesse estilo, transformada em 3D no **Tripo**, um site de IA.

| Passo | Quem | O que faz |
|---|---|---|
| 1 | ChatGPT | A imagem, com o texto acima |
| 2 | Dono, no Tripo | A imagem vira um modelo 3D, em `.glb` |
| 3 | Dono | Guarda o arquivo em `_Arquivo/Arquivo Novo-vindo de fora/` |
| 4 | Claude Code | Esqueleto, movimentos, contato com os objetos e entrada no jogo. A receita é "Do desenho ao NPC", em `estrutura.md` |

**O que deu mais certo na mulher:** o Tripo P2.0, com as quatro vistas e a malha Smart. É a `mulher_p2`. O passo a passo está em `_Docs/material_corpos/pedido.md`.

## Os dois tipos de corpo

**Decisão do dono:** há dois tipos, **masculino** e **feminino**, cada um com a sua linha em uma tabela, e nada disso fixo no código.

O que varia dentro de cada tipo, como ser gordinho, peituda, alto ou forte, não vira um tipo novo. Vira um número, que vale para qualquer pessoa.

| Medida | Mulher | Homem |
|---|---|---|
| Altura | 0,92 a 1,06 | 0,92 a 1,08 |
| Peso | -0,5 a 1 | -0,5 a 1 |
| Barriga | 0 a 1 | 0 a 1 |
| Busto | -1 a 1 | 0 a 0,3 |
| Quadril | -0,6 a 1 | -0,6 a 0,4 |
| Força | -0,4 a 1 | -0,6 a 1 |

Zero é como o modelo veio. Os limites são escolha do Claude Code, e estão em `corpos.json`.

## As partes do corpo

**Ideia do dono:** classificar e organizar as partes, como na tela de criação de personagem de outros jogos. Um NPC passa a ser uma escolha de peças, feitas com o material que já existe, com o Tripo e com o ChatGPT.

**A lista abaixo é proposta do Claude Code.** O dono ainda vai aprovar.

| Nº | Parte | Exemplos | Obrigatória |
|---|---|---|---|
| 01 | Corpo | Homem, mulher; magro, médio, forte | Sim |
| 02 | Cabeça | Formato, olhos, idade | Sim |
| 03 | Cabelo | Curto, preso, careca | Não |
| 04 | Barba | Cheia, bigode, rala | Não |
| 05 | Tronco | Camisa, regata, camisa com colete | Sim |
| 06 | Pernas | Calça, saia, macacão | Sim |
| 07 | Pés | Bota, tênis, sandália | Sim |
| 08 | Cabeça, por cima | Chapéu, capacete, lenço. **Já existe** para o chapéu | Não |
| 09 | Cintura | Cinto, bolsa, avental | Não |
| 10 | Costas | Mochila, cesto | Não |

As cores não são uma parte: pele, cabelo e tecido mudam de cor em qualquer peça.

### Três tabelas, e não uma

Usam os mesmos nomes de partes, mas não podem se misturar. Senão, trocar a bota curaria o pé.

| Tabela | O que guarda | Exemplo |
|---|---|---|
| **Região do corpo** | O que acontece com a pessoa. É dela, e não muda com a roupa | O pé machucado em uma armadilha, ou ao cair de uma árvore |
| **Roupa** | O que a pessoa veste, e que regiões cobre | A bota cobre os pés. O macacão cobre tronco e pernas |
| **Desenho** | Que modelo aparece para cada roupa ou parte | Bota marrom, modelo 07 |

Dano, proteção e características são exemplos do dono para o futuro. Nada disso existe ainda. A regra para não virar bola de neve: **provar uma parte de cada vez, no menor teste possível, antes de criar a próxima.**

### Para as peças se encaixarem

- **O mesmo esqueleto** em todas.
- **O mesmo corte:** pescoço, cintura, pulso e tornozelo, sempre na mesma altura e largura. É o que faz qualquer cabeça servir em qualquer corpo.
- **O corte fica escondido** por gola, cinto, manga e bota.
- **Macacão e vestido** ocupam duas partes, tronco e pernas.

### O que já se sabe

- Os modelos do Vault são uma malha só. Embaixo da roupa e do chapéu não há corpo: ao tirar uma peça, aparece um buraco.
- Dá para cortar e fechar o buraco. Foi feito com o chapéu dos fazendeiros.
- **A troca de cabeça está no jogo.** Como fazer está em "Montar uma pessoa por peças", em `estrutura.md`.
- Corpo de gola fechada sai mais limpo que decote e alça.
- A `gothic_nun` e a `forest_elf` têm a gola colada no pescoço e capa. Precisam de um corte próprio.
- A `sunny_tail_girl` tinha a cabeça grande demais para o estilo, e foi reduzida para 75%, em `modelos.json`.

### O que evita a bola de neve

1. **Tomada padrão.** Cada modelo é preparado uma vez, para a mesma medida. O décimo modelo dá o mesmo trabalho que o primeiro, e combina com os nove anteriores.
2. **Nada é gravado já misturado.** Cada corpo tem um arquivo só dele, já com os movimentos, e o jogo junta as peças na hora. São uns 4 MB por corpo, e 40 corpos, porque os antigos ficam para comparar.
3. **Imagem do tamanho que a tela mostra.** A imagem era 70% do peso, com o triplo do detalhe visível no zoom mais perto.
4. **Cor é número, e não imagem nova.** Vale para a pele, o cabelo e dois tecidos de cada corpo.
5. **Os movimentos são do corpo.** Foi testado um conjunto só para todos, e a mão de quem tem braço curto não chegava na caixa.

### Como os jogos pequenos conseguem

Foi a pergunta do dono: há jogos de poucos megas com ótima montagem de personagem. Não é um truque só, são vários juntos. Os quatro primeiros já usamos.

| Truque | Aqui |
|---|---|
| Peças que se encaixam, em vez de pessoas prontas | Sim: cabeça, corpo, cabelo, calça e pés |
| Cor aplicada na hora | Sim, na pele, no cabelo e em dois tecidos |
| Um esqueleto igual para todos | Quase: do `homem_p13` em diante, há ossos a mais em cada dedo |
| Imagem pequena | Sim |
| Uma roupa só, que se ajusta ao corpo | A calça (`calca_larga`), nos dois corpos padrão. Faltam as outras (66) |
| Medidas que esticam e encolhem, como altura e peso | Sim, no corpo. Falta no rosto |

A próxima parte só começa quando a anterior estiver aprovada pelo dono.
