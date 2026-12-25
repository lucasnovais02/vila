# O gosto do dono

Uma linha por assunto que o dono recusou ou escolheu, com foto em `gosto.png` (vermelho: não; verde: sim). **Olhar antes de julgar um corpo ou uma pose, e comparar com a coluna do sim.**
Refazer: `node testes/rodar.mjs aprovar gosto`. A lista é `gosto`, em `testes/estudio.json`: cada linha vira duas fotos.

| Nº na foto | Não | Sim | De onde vem |
|---|---|---|---|
| 1 | Rosto realista (npc32) | Meio anime, olho grande (npc35) | Dono: "fora do estilo" |
| 2 | Perfil com queixo recuado e nuca comprida. Sem foto: o conserto valeu para todas | Queixo à frente, nuca curta (npc35) | Dono: "perfil esquisito" |
| 3 | O peito sobe junto com o braço (npc30) | Só o ombro sobe (npc34) | Achado do Claude Code, confirmado pelo dono em 21/12/2026 |
| 4 | Mão mole na guarda (npc31) | Punho fechado (npc34) | Dono pediu mãos em punho. Punho da npc34 confirmado em 21/12/2026; as mãos melhoraram depois: ver a npc54 |
| 5 | Braços duros e abertos (npc35) | À vontade (npc39) | Dono pediu nova pose. Confirmado em 21/12/2026: à vontade, braços soltos. Na npc37 "alguma coisa não soa natural"; a npc39 resolveu, e o dono a aprovou em 22/12/2026 |
| 6 | O fazendeiro como homem padrão (npc06) | Homem do zero, no estilo da mulher (npc39) | Dono recusou o fazendeiro e aprovou a npc37, depois a npc39 |

## Sem foto

- **Sim, de 24/12/2026:** Link e Zelda, "muito bonitos e bem feitos": foram a inspiração dele para o estilo. **Sim:** o movimento do npc_z09 e do npc_z10, "bem fluido". **Ideia dele, ainda não decisão:** homem padrão menos musculoso, na linha do Link, e mais no futuro o mundo e as pessoas mais parecidos com isso.
- **Não:** chibi, realista, linha preta de desenho animado, low poly sem rosto pintado.
- **Não:** pouso de super-herói em pulo comum; ombro pontudo ao empurrar.
- **Não, de 23/12/2026, na npc53:** ombros caídos, braços colados ao corpo, mãos moles andando, boca com uma tira de dentes, punho com um dedo solto, coxa que afina com a perna alta, chute duro. A npc54 refaz tudo isso. Em 24/12/2026 ele andou com ela, e a travada sumiu; falta ele julgar o resto.
- **Sim, de 24/12/2026, nos visitantes:** mãos e cavar do npc_z06; combate, bloqueio e pegar do chão pondo no bolso do npc_z08; olhos do npc_z05.
- **Sim, de 24/12/2026, na npc55:** a luta ("gostosa"), a mão, o rosto lutando, a posição, e o chute com o pé no chão. **Não:** o rolar dela (melhor o da npc53) e o pescoço na guarda: refeitos na npc56, que ele achou "muito boa".
- **Não, no mesmo dia:** andar calculado, liso demais (npc_z05); golpe feito de poucas poses; travada na volta do laço; animação acelerada para disfarçar.
- **Regra do dono:** "se você olhar e parecer esquisito ou feio, precisa de conserto". Vale mesmo que a medida passe.

Quando o dono disser "ficou bom" ou "feio", acrescentar a linha aqui e em `estudio.json` na mesma hora. "Ficou bom" também pede `node testes/rodar.mjs aprovar npcNN`.
