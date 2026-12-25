# Pedido dos corpos padrão

Para o dono levar ao ChatGPT. Objetivo: uma mulher e um homem adultos, no estilo da Cargo Girl, só de roupa de baixo lisa, para servirem de corpo base. O corpo precisa aguentar câmera de perto e por trás.

| | Mulher | Homem |
|---|---|---|
| Alto da cabeça, com cabelo | 1,76 m | 1,80 m |
| Pescoço, onde a cabeça encaixa | 1,45 m | 1,50 m |
| Quadril | 0,86 m | 0,90 m |

## Situação

**Decisões do dono:** em 20/12/2026, assinou o **Tripo Pro** com desconto de estudante, 3.000 créditos por mês. Em 21/12/2026, mandou começar o homem já, sem esperar a mulher ficar pronta: corpo da pasta `homem/` (combina mais com a mulher que a versão 2 do ChatGPT, que fica de referência para um homem mais forte), e a cabeça à parte, com o nariz pequeno do semi anime.

- [x] **Corpo da mulher no P2.0.** É a npc24, `mulher_p2`. O dono aprovou: é a base. O rosto ainda pode melhorar.
- [x] **Cabeça careca, com rosto melhor.** É a npc25, `careca_mulher`, no corpo da npc24. Os desenhos estão em `mulher/careca/`. Falta o dono conferir.
- [x] **O primeiro cabelo separado.** O `coque`, na npc26. O desenho está em `cabelos/coque/`. Os outros três desenhos foram para o Arquivo Morto.
- [ ] **Um cabelo de outro tipo,** como rabo de cavalo ou solto no ombro.
- [ ] **A primeira roupa feita por nós.**
- [x] **O corpo do homem.** É a npc32, `homem_p2`, em 21/12/2026: versão 1 de 4 (anéis mais limpos; a 3 tinha redemoinhos nas coxas), textura 4K só com frente e costas, 120 créditos. Falta o dono conferir. A cabeça dele é provisória.
- [x] **O homem no estilo da mulher.** O dono trouxe do ChatGPT `_Arquivo/Referencias/chatGPT 3 - Turnaround de Personagem em Boxer Cinza.png` (a versão 1 tinha cueca diferente em cada vista; foi corrigida com um pedido só para a cueca). É a npc33, `homem_p3`, careca, em 21/12/2026: versão B de 4 (anéis mais regulares; a D tinha redemoinhos nos joelhos), 120 créditos. As vistas recortadas estão em `homem_v3/` (a folha veio na ordem frente, direita, esquerda, costas, e o `recortar_folha.mjs` espera frente, esquerda, costas, direita: renomear depois de recortar).
- [x] **O cabelo do homem:** `curto_franja`, gerado sozinho (`cabelos/curto_homem/`), 120 créditos. Serve também na mulher.

### A receita do Tripo, que deu certo na npc24

1. Gerar, **Malha Smart**, modelo **P2.0**, aba de várias vistas, com as quatro imagens. `2_direita.png` vai em Direita, a que olha para a direita.
2. Topologia **Quad**. Corpo inteiro, 5.000 polígonos, que dão uns 10.000 triângulos. Só a cabeça ou só o cabelo, 2.000. Privacidade: Privado.
3. **Uma geração ou quatro custam os mesmos 100 créditos,** então pedir sempre quatro. A que falha é descontada. Comparar as quatro sem pintura, e escolher a de anéis mais limpos em joelho, cotovelo e ombro.
4. Textura, 4K, 20 créditos. **No corpo, tirar as vistas de lado:** nelas o braço tapa o quadril, e o contorno dele sai pintado na cintura. Na cabeça e no cabelo, usar as quatro. Se sair borrada, tentar outra versão.
5. Exportar em GLB, guardar em `_Arquivo/Arquivo Novo-vindo de fora/` e seguir "Do desenho ao NPC", em `estrutura.md`.

**Homem v4 (25/12/2026), com a mesma receita:** 120 créditos. A versão B é a mais regular em ombro, cotovelo e virilha, e a única sem borda aberta no corpo. As larguras ficaram a menos de 1% da altura das do desenho, menos no alto do ombro (2%). Uma folha de três vistas basta: o outro lado é a de lado espelhada.

**Editar malha (P2.0, "Edit Mesh"):** refaz só a parte selecionada e deixa o resto. Na tela aparece "x3". Ainda não usado por nós.

**O que se aprendeu com os links do dono:**

- [Cabeça careca](https://studio.tripo3d.ai/3d-model/a2010ae1-ab7b-40ef-a09b-352048b89dab): P2.0 com quatro vistas, só da cabeça. O olho fica pintado em uma superfície quase lisa. No corpo inteiro, o olho sai fundo, com lascas na pálpebra.
- [Cabelo sozinho](https://studio.tripo3d.ai/3d-model/9a445913-eb7f-4748-a0a3-f8d7936e84db): também P2.0 com quatro vistas, sem cabeça. É o caminho para os cabelos.

**Imagens:** o Pro dá 100 de graça no GPT Image. Pedir as quatro vistas em uma folha só, 16:9, com o rosto aprovado de referência.

O modelo HD não serve para personagem: vem com milhões de faces. A galeria do site é só inspiração.

**Meshy e Rodin** ficam de reserva. No grátis, o Meshy foi bom para corpo, e o Rodin, para rosto e pés.

Um pedido por conversa no ChatGPT.

## A cabeça do homem

`careca_homem`, na npc33 (21/12/2026). Não precisou de imagem nova: as 4 cabeças foram recortadas da folha do corpo e ampliadas 4x (`homem_v3/careca/`), e geradas sozinhas, P2.0, 2.000 polígonos. 140 créditos, 20 deles perdidos. O que deu errado e o que conferir antes de pagar: `_Docs/erros_e_licoes.md`.

## Cabelo novo, passo a passo

Provado no `curto_franja` (21/12/2026). Tudo no Tripo, sem ChatGPT.

1. Duas folhas de referência, 4 vistas na ordem frente, esquerda, costas, direita: a careca (`cabelos/curto_homem/ref_careca.png`) e alguém com o corte desejado (`ref_cabelo.png`).
2. Tripo, Imagem, GPT Image, 16:9, 4 imagens: de graça, 100 por mês. O pedido, trocando só o trecho do penteado:

> Image 1 is a turnaround of a bald game character head: front, left profile, back, right profile. Image 2 shows a man with a short haircut, in the same four views. Draw ONLY THE HAIR of image 2, fitted to the head of image 1, as a separate game asset, like a wig floating in the air: no head, no face, no skin, no ears, no neck, no eyebrows. Four views side by side in one row, in the same order, same scale and same positions as image 1. Leave empty space between the views, nothing cropped. Orthographic, no perspective. Hairstyle: [penteado]. In the front view the face opening is empty and shows only the plain dark inside of the back of the hair. The hair is one solid closed shape with chunky simple locks, faceted flat planes, semi-anime hand-painted low poly style, few soft highlights, no thin strands, no loose hairs. Plain light gray background, soft even light, no text.

3. O arquivo baixado é WebP transparente com nome de PNG: converter pela Godot e pôr fundo cinza antes do `recortar_folha.mjs`.
4. Malha Smart, 4 vistas, 2.000 polígonos, 100 créditos. Escolher a de malha regular por dentro. Pintura com as 4 vistas, 20 créditos.
5. Uma linha em `cabelos.json`, com `veste`. Acertar `lugar` olhando a costeleta contra a orelha: `estudio npc35 npc31+nome cabeca parado:0`, e `outros`.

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
