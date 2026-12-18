# Para o Claude Web: animação de correr

**FEITO pelo Claude Code, a pedido do dono. Nada a fazer aqui. O texto abaixo é só histórico.**

## Estado do projeto
- A cena principal funciona: andar, zoom, pegar e soltar a caixa. Moça e velho estão parados, só com colisão.
- O Git é cuidado só pelo dono. As regras estão no CLAUDE.md.

## Como entregar
Quem mexe no código é o Claude Code, então escreva em `zDocs/prompt/` o trecho alterado de `vila_modelos/ferramentas/gerar_modelos.mjs`, dizendo o que substituir. Não mande o arquivo inteiro nem os .glb: o script ganhou a geração do cenário no final, e uma cópia antiga apagaria essa parte. Eu aplico, gero os modelos e testo.

## O que a animação precisa ter
- Nome `correr`, em loop, para os três personagens, na lista de animações no fim do laço `for(const o of people)`.
- As quatro animações atuais devem continuar iguais. A função `pose` é compartilhada por todas, então a corrida precisa de um parâmetro próprio que valha zero nas outras.
- Mesmos nós de hoje: `quadril`, `tronco`, `cabeca`, `coxa_`, `canela_`, `pe_`, `braco_` e `antebraco_` (`_d` e `_e`). Não criar nem renomear nós.
- Na corrida há um momento com os dois pés no ar. Hoje `pose` calcula a altura do quadril pela perna mais esticada, o que mantém sempre um pé no chão.
- O modelo não sai do lugar: quem desloca o personagem é o código.

## O que preciso saber junto
- A velocidade em m/s em que o pé não desliza, para cada personagem. Uso esse número para ajustar `speed_scale`.

## Fica comigo
Tecla de correr, velocidades, transição entre animações e a regra de não correr carregando a caixa.

## Decisões do dono, ainda em aberto
1. Ele quer corrida, ou basta andar um pouco mais rápido?
2. Os NPCs correm mais que o rapaz? É sugestão sua e combina com a ideia do jogo, mas ele ainda não confirmou.
