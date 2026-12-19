# Personagens

Como um personagem do jogo deve ser e como fazer um novo.

- **Decidido pelo dono:** o estilo de arte, a pose, o cabelo, a roupa e o chapéu separado.
- **Proposta, ainda em aberto:** a lista de partes do corpo, no fim.

## Regra nº 1: um estilo só

**Todo NPC segue o estilo descrito aqui. No futuro não haverá NPC com outro estilo de arte.** Por enquanto, o npc01, o npc02 e o npc03, que são voxel, continuam andando pela vila.

A referência é a npc04, a `cargo_pants_girl`, na pasta `02` da biblioteca de personagens, em `_Arquivo/`.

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
| 3 | Dono | Guarda o arquivo em uma pasta numerada da biblioteca de personagens, em `_Arquivo/` |
| 4 | Claude Code | Esqueleto, animações, contato com os objetos e entrada no jogo. Ver "Personagem de fora", em `estrutura.md` |

Este caminho ainda não foi testado do começo ao fim.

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

### Para as peças se encaixarem

- **O mesmo esqueleto** em todas.
- **O mesmo corte:** pescoço, cintura, pulso e tornozelo, sempre na mesma altura e largura. É o que faz qualquer cabeça servir em qualquer corpo.
- **O corte fica escondido** por gola, cinto, manga e bota.
- **Macacão e vestido** ocupam duas partes, tronco e pernas.

### O que já se sabe

- Os modelos do Vault são uma malha só. Embaixo da roupa e do chapéu não há corpo: ao tirar uma peça, aparece um buraco.
- Dá para cortar e fechar o buraco. Foi feito com o chapéu dos fazendeiros.
- Vários têm a mesma altura e quase o mesmo esqueleto. A troca mais fácil para começar é a da **cabeça inteira**, com cabelo, cortando no pescoço.
