# Pedido dos corpos padrão

Para o dono levar ao ChatGPT. Objetivo: uma mulher e um homem adultos, no estilo da Cargo Girl, só de roupa de baixo lisa, para servirem de corpo base. O corpo precisa aguentar câmera de perto e por trás.

| | Mulher | Homem |
|---|---|---|
| Alto da cabeça, com cabelo | 1,76 m | 1,80 m |
| Pescoço, onde a cabeça encaixa | 1,45 m | 1,50 m |
| Quadril | 0,86 m | 0,90 m |

## Situação

**Decisões do dono, em 20/12/2026:** assinou o **Tripo Pro** com desconto de estudante, 3.000 créditos por mês. O masculino só vem depois de o feminino estar pronto.

- [x] **Corpo da mulher no P2.0.** É a npc24, `mulher_p2`. O dono aprovou: é a base. O rosto ainda pode melhorar.
- [x] **Cabeça careca, com rosto melhor.** É a npc25, `careca_mulher`, no corpo da npc24. Os desenhos estão em `mulher/careca/`. Falta o dono conferir.
- [x] **O primeiro cabelo separado.** O `coque`, na npc26. O desenho está em `cabelos/coque/`. Os outros três desenhos foram para o Arquivo Morto.
- [ ] **Um cabelo de outro tipo,** como rabo de cavalo ou solto no ombro.
- [ ] **A primeira roupa feita por nós.**
- [ ] **O homem,** pelo mesmo caminho, com a imagem que já temos em `homem/`.

### A receita do Tripo, que deu certo na npc24

1. Gerar, **Malha Smart**, modelo **P2.0**, aba de várias vistas, com as quatro imagens. `2_direita.png` vai em Direita, a que olha para a direita.
2. Topologia **Quad**. Corpo inteiro, 5.000 polígonos, que dão uns 10.000 triângulos. Só a cabeça ou só o cabelo, 2.000. Privacidade: Privado.
3. **Uma geração ou quatro custam os mesmos 100 créditos,** então pedir sempre quatro. A que falha é descontada. Comparar as quatro sem pintura, e escolher a de anéis mais limpos em joelho, cotovelo e ombro.
4. Textura, 4K, 20 créditos. **No corpo, tirar as vistas de lado:** nelas o braço tapa o quadril, e o contorno dele sai pintado na cintura. Na cabeça e no cabelo, usar as quatro. Se sair borrada, tentar outra versão.
5. Exportar em GLB, guardar em `_Arquivo/Arquivo Novo-vindo de fora/` e seguir "Do desenho ao NPC", em `estrutura.md`.

**O que se aprendeu com os links do dono:**

- [Cabeça careca](https://studio.tripo3d.ai/3d-model/a2010ae1-ab7b-40ef-a09b-352048b89dab): P2.0 com quatro vistas, só da cabeça. O olho fica pintado em uma superfície quase lisa. No corpo inteiro, o olho sai fundo, com lascas na pálpebra.
- [Cabelo sozinho](https://studio.tripo3d.ai/3d-model/9a445913-eb7f-4748-a0a3-f8d7936e84db): também P2.0 com quatro vistas, sem cabeça. É o caminho para os cabelos.

**Imagens:** o Pro dá 100 de graça no GPT Image. Pedir as quatro vistas em uma folha só, 16:9, com o rosto aprovado de referência.

O modelo HD não serve para personagem: vem com milhões de faces. A galeria do site é só inspiração.

**Meshy e Rodin** ficam de reserva. No grátis, o Meshy foi bom para corpo, e o Rodin, para rosto e pés.

Um pedido por conversa no ChatGPT.

## A primeira roupa, na mulher

Um modelo vestido rende três peças: camisa, calça e calçado. Anexar só `mulher/1_frente.png`. As cores são fortes de propósito: o script separa o pano pela cor, e o jogo muda depois.

> Dress the woman of this image. Keep her body, face, hair, pose, scale, position, background and art style exactly the same, in the same square image, front view only.
>
> Clothes: a plain short-sleeved shirt in flat saturated blue, slightly loose, with a simple round neck, ending at the waist just over the trousers; plain straight trousers in flat saturated green, ending at the ankles; simple ankle boots in flat dark purple.
>
> The clothes are simple low poly game clothing: faceted flat planes, few large folds, hand-painted texture. Each piece has one single color, clearly different from the skin and the hair. No belt, no pockets, no buttons, no prints, no jewelry. Hair tied back, not touching the clothes. Arms away from the body.

## O fazendeiro

Fica para depois das primeiras roupas. Com as peças separadas, ele deve ser só o homem base, vestido.

## Antes de aprovar

- [ ] As três vistas têm a mesma altura, e é a mesma pessoa
- [ ] As costas estão completas: cabelo, orelhas, ombros e pés
- [ ] Planos retos visíveis nos braços e nas pernas
- [ ] Pescoço inteiro à mostra
- [ ] Braços longe do corpo, mãos abertas
- [ ] Espaço entre as pernas
- [ ] Parece do mesmo jogo que a npc24
