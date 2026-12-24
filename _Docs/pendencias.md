# Pendências

O que falta fazer e o que falta o dono conferir.

## Como funciona

1. As etapas estão em ordem de dependência: cada uma decide a seguinte. Dentro dela, a ordem é a sugerida.
2. O dono escolhe uma tarefa pelo número. O Claude Code faz, testa e passa para **Conferir no PC**.
3. O dono joga o roteiro e diz os números que falharam. Os outros contam como aprovados e saem da lista.

O número é fixo e nunca é reaproveitado. A próxima tarefa nova é a **223**. O porquê de cada tarefa está no `pesquisa.md`.

**O objetivo de agora, decidido pelo dono:** um bom padrão de corpo, feminino e masculino, no estilo da Cargo Girl. As características vêm depois dele.

## A base primeiro: a ordem de agora

O dono decidiu em 23/12/2026: a base antes de salvar, ferramentas e cooperação. No mesmo dia pediu um plano de ação até a base ficar completa. **O dono aprovou os passos 1, 2 e 3 em 23/12/2026, antes de jogar a base:** ele não pode testar agora, e a regra das camadas fica quebrada só neles. Os outros esperam o sim dele.

**Prontas, faltando ele jogar:** 195, 196 e 207 (andar, correr, virar, sentar, agachar), 191 (mão), 202, 203 e 206 (pegada, duas mãos, alça e pinça, na npc51), 210 (silhueta no banco), 204 (pular, na npc52), 205 e 213 (pegar, carregar e pôr, na npc53). A 212 está pronta e não depende dele. **O dono jogou em 23/12/2026 e não aprovou o andar nem a corrida.** Refeitos na npc54: ver "Antes de tudo", abaixo. O passo 4 espera.

### Quando a base está completa

1. **Toda ação tem começo, meio e fim gravados:** nenhum `falta` que o jogo use em `movimentos.json`, e nenhum objeto que voa sozinho até a mão.
2. **Tudo combina com tudo:** cada pegada em cada estado do corpo, sem mão solta, objeto dentro do corpo nem tranco. Quem diz é a 212.
3. **Homem e mulher** têm o mesmo.
4. **Pessoa, objeto ou movimento novo é só uma linha de tabela.**
5. **100 pessoas** a mais de 50 quadros por segundo, com `medir`.
6. **O dono jogou e aprovou** cada camada.

### Antes de tudo: o que o dono viu jogando (23/12/2026)

Ele testou a npc53 e a npc31 e marcou 11 relatos (18-09-57 a 18-20-30). **Decisão dele: não avançar para objetos enquanto os passos simples não estiverem bons.** Consertados na **npc54**, falta ele jogar. **O passo 4 em diante espera a aprovação dela.**

| Nº | O que era | O que foi feito |
|---|---|---|
| 215 | Ombros caídos, braços colados, mãos moles | Ombro na nossa altura; braços da caminhada e da corrida de antes, com as pernas novas; mão fechada na corrida |
| 216 | Boca horrível no esforço, na dor e na raiva | Boca fechada e tensa, sem a tira de dentes; pálpebra nova. Vale para todos com a `careca_homem_2` e a `careca_mulher` |
| 217 | Punho com dedo solto | Cada dedo fecha com os seus graus; polegar por fora, nas duas mãos |
| 218 | Coxa fina com a perna alta | A frente da coxa segue a coxa, e não o quadril |
| 219 | Chute duro | Outra gravação, com peso no pé de apoio |
| 220 | Subir em mesa e muro | Com alguém em cima, vai para o lado e sobe, ou diz que não há lugar. A npc31 e a npc34 sobem como o homem |
| 221 | Pulo de quem senta no ar; levantar de pernas abertas | Pulo de um pé só, por outra gravação; agachar e levantar construídos |
| 222 | Achado meu, no filme: dente no alto do ombro com os braços erguidos | A pele ali segue a clavícula. **Resta** um canto pequeno com os braços na vertical, pendurada na beirada |

### O plano de ação

| Passo | Nº | O que é | Pessoa | O dono |
|---|---|---|---|---|
| **1** | 212 | **A prova da base: pronta.** Teste `97`: cada objeto em cada estado do corpo | Todas | Nada |
| **2** | 204 | **Pular completo: pronto** | npc52 | Jogar |
| **3** | 205, 213 | **Carregar completo,** e **pegar e pôr** conforme a altura: **pronto** | npc53 | Jogar |
| **Parada A** | 195, 196, 207, 191, 203, 206 | **Ele joga a base de hoje:** npc47 a npc51. Pode ser a qualquer momento | | **Aprovar** |
| **Parada B** | 215 a 222, 204, 205, 213 | **Ele joga a npc54,** que tem tudo da npc52 e da npc53 | | **Aprovar** |
| **4** | 214, 193 | **Empurrar e puxar completo,** e **trabalhar** (capinar, varrer, serrar) com a ferramenta na mão | npc55 | Aprovar |
| **5** | 211 | **A tabela pai das pessoas:** as habilidades aprovadas vão para o molde, e quem é novo já nasce com elas | Todas | Sim: muda moradores antigos |
| **6** | 188, 199 | **Mulher com tudo,** expressões incluídas, com as gravações dela | Próxima | Aprovar |
| **7** | 198, 212 | **Fechar a base:** peso com 100 pessoas, a prova da base inteira, `novo_jogo` | | Dizer que está completa |
| Depois | 141, 135 | Salvar em qualquer momento, e ferramenta que age no mundo | | **Permissão para começar** |
| Depois | 150, 149, 154 | Cooperação: entregar na mão, ações em dupla, portão de dois | | **Permissão para começar** |

- **Por que a prova (212) vem primeiro:** hoje cada teste confere um caso. Os defeitos vieram das combinações (sentar com a enxada, agachar com o balde). Com ela, os passos 2 a 6 ganham conferência sem escrever teste novo.
- **Por que dá para adiantar 2 e 3 sem ele jogar:** a regra é não avançar sem a camada de baixo aprovada. O risco aqui é pequeno, porque os movimentos são **do mesmo homem** do andar e da corrida (ACCAD). Se ele não gostar do andar, refaz-se só a emenda. Precisa do sim dele, como foi com a 202 e a 203.
- **Por que a 211 vem antes das mulheres:** senão cada habilidade seria repetida à mão em cada uma.
- **Nada para baixar.** O que falta já está em `_Arquivo/`, medido em `pesquisa.md`, "O que completa a base".
- **Só se o dono notar falta:** 208 (diagonais e andar cansado) e 209 (meia-volta gravada). **Sobras pequenas,** entre um passo e outro: 200 e 201.

### As tarefas do plano

| Nº | Tarefa | Pronta quando |
|---|---|---|
| 204 | **Pular completo,** na **npc52**: pronto, falta o dono jogar. O que foi feito está no `relatorio.md` | O dono prefere ao da npc49 |
| 205 | **Carregar completo,** na **npc53**: pronto, falta o dono jogar. Ficaram de fora `B19`, `B20` e `B21`, que pegam e põem sem parar de andar: o de hoje para, pega e já sai | O dono prefere ao de antes |
| 213 | **Pegar e pôr conforme a altura,** na **npc53**: pronto, falta o dono jogar. **Fica como era:** acima de 1,6 m o objeto ainda voa até a mão, e sem lugar à frente ela solta | O dono prefere ao de antes |
| 214 | **Empurrar e puxar completo,** camada 3, na **npc55**. Hoje é um movimento só (`segurar`). Há `Push_Loop` (Quaternius) e `A_Vend_Push_Cart` (Kalungis). Começar, andar, parar e puxar de costas, com as mãos presas na alça. É a base da carga em grupo | As mãos não saem da alça, o pé não patina na velocidade da carga, teste `46` igual |
| 211 | **A tabela pai das pessoas.** `anda_de_lado`, `ritmo_maximo`, `no_embalo`, `golpe_no_alvo`, `firma_o_pe`, `mira_andando`, `expressoes` e `pega_firme` se repetem em cada npc nova. Passam ao molde (`moldes.json`), e a linha só diz a diferença. Só as que o dono aprovou. Quem fica no jeito antigo diz isso na linha dele | Pessoa nova com uma linha de aparência já faz tudo; `aprovar comparar` só muda quem o dono disser |
| 208 | **O que ainda falta na tabela pai,** marcado com `falta` em `movimentos.json` (o teste `92` lista): diagonais gravadas e andar cansado. As diagonais: hoje o corpo gira até 45° e cobre; só se o dono notar. O cansado precisa antes de uma regra do jogo que diga quando alguém se cansa. | Nenhum `falta` que o jogo use |
| 209 | **Meia-volta andando e correndo, gravada.** O ACCAD tem `B15_WalkTurnAround` e `C16_RunTurnAround`. Hoje é por código (`firma_o_pe`). Só se o dono estranhar a de hoje | O dono prefere à da npc48 |

## Fila: o Claude Code faz sem o dono por perto

Montada em 22/12/2026, a pedido do dono, com foco na estrutura. **O dono liberou em 22/12/2026:** um bloco por vez, e seguir direto para o próximo, porque ele não pode testar agora. Isso vale depois do sim dele para a ordem de agora. O que só ele confere fica em "Conferir no PC". O que cada bloco fez está em `relatorio.md`. Prontos: 116, 117, 118, 119, A, a 121, a 131, a 136, 140, a 143, a 84, a 98, a 112, a 113, a 155, a 159, a 160, a 163, a 164, a 165, a 166, a 63, a 133, a 137, a 146, a 147, a 156, a 158, a 162, a 167, a 168, a 169, a 170 e B. **Ordem do que falta:** "A base primeiro", acima. Dentro do bloco, a ordem das linhas. Linha sem "pronta quando" tem o detalhe na linha do mesmo número, mais abaixo.

### Trabalho sem o dono por perto (aprovado em 22/12/2026)

O dono pode ficar bastante tempo fora e não quer o projeto parado.

- **Um bloco por vez.** Antes de cada um, cópia de `dados/` e `scripts/` em `_Copias/bloco_X/`, para poder voltar atrás. A pasta `_Copias/` precisa ter o `.gdignore`: sem ele, a Godot acha as classes repetidas e o jogo não inicia (aconteceu em 22/12/2026; os testes não viram, porque rodam sem ela). O `conferir_organizacao.mjs` confere.
- **Só passa ao próximo** com a suíte inteira passando e `aprovar comparar` sem mudança.
- **Travou?** Depois da terceira tentativa, desfazer aquela tarefa, anotar o que se sabe e ir para a próxima que não dependa dela.
- **Dúvida que é do dono:** não decidir por ele. Anotar em "Perguntas para o dono" e seguir com outra tarefa.
- **Não mexer** no que ele aprovou: corpo e rosto das pessoas de hoje, praça, norte. Mudança de movimento, só na próxima pessoa numerada.
- **Nada de** baixar, gastar crédito, pagar, publicar ou usar Git. Exceção, do dono, em 23/12/2026: na mão (173), a principal pode gerar no Tripo se precisar. Os ajudantes, não.
- **No fim de cada bloco,** um relato curto em `_Docs/relatorio.md`: o que mudou, até três fotos, como testar, e as perguntas.

### Ajudantes

A principal coordena até três. As regras estão no `CLAUDE.md`, "Quem faz o quê". O critério para dividir é quais arquivos cada tarefa muda. As rodadas 1, 2 e 2b, de 22 e 23/12/2026, estão prontas. As rodadas 3 e 4 viraram as etapas 6 e 7 de "A base primeiro". Sem etapa marcada: o resto dos blocos E e F, e a 148.

- **Mapa maior (132) ainda não é necessário,** por decisão dele em 22/12/2026: a vila tem espaço de sobra para os testes da estrutura.
- **Tecla nova** entra no Mapa de Entrada, em `CONTROLES` (`menu_pausa.gd`) e em `TROCAVEIS` (`tela_de_opcoes.gd`).
- **`medir`** só com os ajudantes parados: todos dividem o mesmo processador.

### J. Combate e arremesso (pedido do dono em 22/12/2026)

A 155, resposta rápida, está pronta.

| Ordem | Nº | Tarefa | Pronta quando |
|---|---|---|---|

**Pedidos do dono, jogando, em 22/12/2026.** Os relatos dele estão em `_Docs/relatos/`.

| Nº | Tarefa | Pronta quando |
|---|---|---|
| 175 | **Subir muro correndo sem perder o embalo.** Falta um movimento de quem vem correndo. Procurar no Mixamo "Running Jump To Hang" ou "Run To Climb" (nomes de memória). Baixar é com o dono. Só se ele sentir falta, depois de jogar a npc44 | Correndo, sobe o muro baixo sem parar |
| 179 | **Buscar material no nosso estilo, de verdade.** Pedida pelo dono em 23/12/2026, para quando o resto acabar e sobrar tempo; ele deixou a escolha do que buscar com o Claude. A busca de 22/12 foi pequena: nove palavras, só a primeira tela, só a galeria do Tripo. Molde: `_Docs/material_corpos/homem_v3/0_folha.png`. Ordem: 1) expressões (servem à 115); 2) rostos e cabeças variados; 3) cabelos; 4) corpos base e roupas. Onde: itch.io, Sketchfab, OpenGameArt, Quaternius, a Vault e o Tripo. Palavras: "anime low poly base mesh", "stylized hand painted base mesh", "anime head expressions blendshapes". Só olhar e anotar o link; baixar, só com o sim dele **Onde mais olhar** (23/12/2026): Fab (fab.com, o dono já entrou com a conta dele; sempre com "Only show free products"), em FBX ou glTF, para movimentos do UE5 Mannequin; modelos VRM, para rostos e cabelos de anime. **ActorCore não:** o dono viu os preços e descartou | Uma folha com os 10 melhores achados, o link de cada um e para que serve, e o dono escolhe |
| 187 | **Sobras da 185 e da 186.** Meia-volta correndo de mão dada: por um instante os corpos se encostam (0,43 m) e o pulso de quem vai torce até uns 135°. Mirando com a caixa e andando na diagonal, o pé escorrega 0,54 m/s. Só se o dono notar | Na meia-volta, 0,6 m entre os dois e pulso até 90°; na diagonal, pé abaixo de 0,2 m/s |
| 188 | **Mulheres com o que a npc45 tem.** Só depois que o dono aprovar a npc45. Receita: linha própria em `maos.json` (mão mais fina) e `encaixar`; `gola`, `meio_do_ombro` e `clareia`; `assenta` no conjunto de movimentos delas; bloqueio `com_a_cabeca` medido no corpo delas | O teste `84` passa também com o corpo novo da mulher |
| 189 | **Resto da axila na npc45:** borda serrilhada ao mirar o arremesso, e uma pontinha atrás do braço direito no bloqueio. Já tentado sem sucesso: separar mais o braço (deforma o peito) e alisar os pesos. Só se o dono notar | O estúdio mostra a borda lisa |
| 191 | **A mão passa uma sensação estranha.** O dono, com a npc45 de perto, em 23/12/2026: "ainda melhor que antes", mas estranha, sem saber explicar. No Mixamo achou os dedos melhores. **Causa provável, achada em 23/12/2026:** no Mixamo cada dedo tem três ossos; na nossa, os quatro dividiam os mesmos e dobravam iguais, como uma concha. **Feito na npc46** (`universal_solta`, em `maos.json`): três ossos por dedo, o mínimo dobra mais que o indicador, as pontas se abrem, e a mão tem o tom do pulso. Punho e pegadas mediram o mesmo de antes. **Falta:** o dono comparar com a npc45. Se ainda estranhar, olhar a quina do pulso, que não mudou | O dono olha de perto e não estranha |
| 192 | **O Mixamo como fonte de movimentos.** O esqueleto automático dele funciona no nosso corpo (`para_o_mixamo.mjs`). **Medido em 23/12/2026,** "Getting Up" baixado no `homem_p12`: as mãos entram de 5 a 9 cm no chão, e o pé fica de 28 a 42 graus fora do joelho sentado; no `levantar` com o `assentar.mjs`, até 1 cm e 15 graus. O nosso encaixe fica, e não vale baixar os movimentos já no nosso corpo. **Falta:** procurar lá parada de corrida, meia-volta correndo e subir muro correndo (175) | Os três procurados, e o que servir está na biblioteca |
| 194 | **A tabela pai dos movimentos. Feita em 23/12/2026:** `base`, `mundo`, `maos` e `acoes`, no `animacoes.json`. Os 12 conjuntos de antes dão o mesmo resultado. Ver `movimento_novo.md`, "As camadas" | Nenhum conjunto antigo muda |
| 195 | **Andar completo na npc47: pronto em 23/12/2026, falta o dono jogar.** Corpo `homem_p14`, conjunto `homem_base`, gravações do ACCAD. Começar e parar são movimentos gravados (`arranques.json`, peça `Arranque`), e ao virar andando o pé fica preso (`Passo.girar`). **Limites:** para 0,33 m depois de soltar a tecla (antes, 0,11), e sai 0,05 s mais tarde; na meia-volta, o pé que vinha no ar pousa em uns três quadros rente ao chão. As viradas gravadas (B9 a B16) não foram usadas: levam 1 s ou mais, e a tecla esperaria. **Se o dono não gostar:** `ritmo` e `desde` do `arranques.json` | O dono prefere à npc45 |
| 196 | **Corrida completa na npc48: pronta em 23/12/2026, falta o dono jogar.** Corpo `homem_p15`, conjunto `homem_corre`, por cima do andar da 195. Largada inclinada e parada em passinhos, gravadas; a curva e a meia-volta continuam as do `firma_o_pe`. **Limites:** em linha reta, o pé roça 0,37 m/s (a corrida antiga, 0,28); para em 0,72 m (antes, 0,61). **Se o dono preferir a corrida antiga** e gostar da largada e da parada, tirar só a linha `correr` do `homem_corre` e conferir a emenda pelo raio-x | O dono prefere à npc47 |
| 198 | **Aliviar a mão nova com muita gente.** 100 pessoas andando: `homem_p12`, 13 ms por quadro; `homem_p13`, 15,5; `homem_p15`, 18. Ideia: tirar dos movimentos as trilhas dos dedos que não se mexem. Só se fizer falta: 100 pessoas ainda passam de 50 quadros por segundo | `medir corpos homem_p12 homem_p15` mostra menos de 1 ms de diferença |
| 199 | **Relevo da sobrancelha e da boca na `careca_mulher`.** A malha tem as duas em relevo, e com expressão a marca antiga aparece de perto. Alisar a malha ali, em um modelo novo | De perto, em `estudio npc34=susto rosto`, não se vê a marca |
| 200 | **Silhueta nos bonecos inteiros** (rapaz, moça e velho): só as pessoas de peças têm. Mexe em `pessoas.gd` | Os antigos aparecem atrás da casa |
| 201 | **Rolar contra o poço:** mão e antebraço ainda passam 11 de 60 quadros dentro (eram 17) | Teste `90` com limite 3 também para rolar |
| 193 | **Depois da 195, da 196 e de segurar com as duas mãos: é da camada 4.** **Movimentos de trabalho para os moradores.** O pacote do Fab, da Kalungis, está na pasta `06` da biblioteca (ver `assets.md`). **Lê e converte (23/12/2026):** `kalungis.mjs`, conjunto `homem_trabalha`, corpo `homem_p13`, **npc46**, no mapa ao lado da npc45 desde 23/12/2026, ainda sem capinar no jogo. `capinar` (20 s inteiros) no estúdio ficou natural. **Tentado em 23/12/2026 e desfeito:** só ligar o movimento ao uso não serve. Na gravação a esquerda vai à frente, com o polegar para longe da lâmina, e a direita na ponta do cabo, a 40 cm. Espelhado, a enxada fica de ponta-cabeça; sem espelhar, a lâmina bate na altura da cintura, virada para cima. **Falta:** na `Empunhadura`, a ferramenta seguir a linha entre as duas mãos, com a lâmina para baixo, a direita escorregar para a ponta do cabo, e a esquerda ir para a frente dela; o bom trecho é de 3,5 a 9,75 s, com dois golpes. Só então trocar as três poses do uso, em `objetos_de_mao.json`, para quem tem o movimento; `virar_90` só fica certo com o jogo girando o corpo no mesmo ritmo. Depois: varrer, serrar, foice, bigorna | A npc46 capina com a enxada nas duas mãos, começa e para sem salto |

### D. O mapa que cresce

| Ordem | Nº | Tarefa | Pronta quando |
|---|---|---|---|
| 19 | 132 | **Só fica montado o que está perto.** O resto do mundo continua existindo nos dados. Só vale com o mapa bem maior: medir antes. `Cenario`, `Enfeites` e `Caminhos` montam tudo ao abrir: falta montar e desmontar por quadrado | Com 9 quadrados, o jogo abre e roda como com 1 |

### E. Muita gente

| Ordem | Nº | Tarefa | Pronta quando |
|---|---|---|---|
| 24 | 54 | Enxugar os movimentos | |
| 25 | 130 | **Conferir todas as peças antes de desmontar a pessoa,** e trocar uma peça sem refazer a pessoa. Prepara as roupas | Peça que falta não muda nada na pessoa, e avisa |
| 26 | 61 | Folha única de imagens. Prepara as roupas | |

### F. Vida nas pessoas

| Ordem | Nº | Tarefa | Pronta quando |
|---|---|---|---|
| antes | 161 | **Provar movimentos novos,** da lista do `pesquisa.md`, "Movimentos para experimentar". Primeiro os que já estão baixados | Uma tira de cada um na npc39, e o dono risca os que não quer |
| 27 | 57 | Naturalidade barata | |
| 28 | 88 | O que falta na movimentação básica, na próxima pessoa numerada | |
| 29 | 101 | O resto do olhar | |

### G. Aprovadas pelo dono em 22/12/2026

| Ordem | Nº | Tarefa | Pronta quando |
|---|---|---|---|
| 30 | 135 | **Ferramenta que age no mundo.** Uma tabela diz o que cada objeto faz em cada coisa. Primeiros casos: a caneca enche no poço, a enxada muda a terra | Os dois casos funcionam para o jogador e para um morador, ficam no progresso, e um caso novo é só uma linha |

### H. Base reaproveitável e segurança (aprovado pelo dono em 22/12/2026, menos a 142)

| Ordem | Nº | Tarefa | Pronta quando |
|---|---|---|---|
| 34 | 171 | **Pessoa fora do chão, muito de vez em quando.** Achado pela 168: teste `16`, semente 32, uma pessoa a 1,0 e a 1,7 m de altura, uma vez com a caixa grande. 1 em 40 repetições. Reproduzir antes de mexer **Em observação desde 23/12/2026:** depois da 157, 174 e 134, 61 repetições com vigia de altura a cada passo, e nada. O teste `16` acusa quem passar de 0,9 m: só mexer se ele acusar de novo. **Acusou em 23/12/2026,** depois da 184: a 1,0 m, em (3.6, 2.7), rotina `ajudar`; não voltou em 11 repetições. | Causa explicada, e 100 repetições sem o defeito |
| 35 | 141 | **Salvar em qualquer momento:** fechar na escada, no golpe, com ferramenta na mão, no meio de uma ordem e com a caixa grande erguida, e reabrir | Um teste salva e reabre em cada situação, e ninguém fica preso nem perde objeto |

### I. Cooperação: o coração do jogo (aprovadas em 22/12/2026: 148, 149, 150 e 154. As outras esperam o dono estar por perto)

O estudo no `pesquisa.md`, "Cooperar sem irritar", diz que o preferido é combinar antes e fazer junto. Hoje o jogo só tem ordens.

| Nº | Ideia | O que permite |
|---|---|---|
| 148 | **O morador propõe e pede ajuda:** oferta ou pergunta, com sim ou não. Recusou, aceita sem insistir. **O dono, em 22/12/2026:** ainda é cedo. Não é o começo do jogo; pode virar um cenário de teste | Sair do "só dou ordens" |
| 149 | **Ações em dupla por tabela:** quem começa, quem acompanha, onde cada um fica. Serve para pezinho no muro, erguer e entregar | Ação nova em dupla sem código novo |
| 150 | **Entregar um objeto na mão de outra pessoa,** e pedir o que ela tem | Dividir ferramentas |
| 151 | **Baú e estoque:** guardar, tirar e contar. O morador sabe onde buscar | Obras e plantio com material |
| 152 | **Obra em etapas:** cada etapa pede material e pessoas. Começar com uma cerca ou uma ponte | O primeiro objetivo de verdade do jogo |
| 153 | **Plantar:** terra capinada, semente, água e tempo. Depende da 135 | O primeiro ciclo de trabalho |
| 154 | **Portão que precisa de dois:** um segura a alavanca, o outro passa. O portão precisa avisar os `Caminhos` ao abrir. É a tarefa 12, depois da 126 | Um obstáculo que ninguém passa sozinho |

### Para depois

| Nº | Tarefa | Por que espera |
|---|---|---|
| 138 | **Som** | Decisão do dono em 22/12/2026: só quando houver várias coisas prontas, para fazer de uma vez. Até lá, anotar aqui o que vai precisar de som: passos por tipo de chão, golpes, pegar e largar, água do poço, enxada, vozes |
| 142 | **Prova de resistência:** a vila rodando sozinha por horas, sem a memória crescer e sem ninguém preso | Decisão do dono em 22/12/2026: ainda é muito cedo |
| 139 | **Gerar o jogo como programa** | Precisa baixar os arquivos de exportação da Godot. Fica para quando o dono voltar |

## Etapa 1: provar, com testes pequenos

A ordem de hoje é a da Fila, no alto. Desta etapa, falta só o dono escolher na 59. São dois testes que decidem como será o corpo padrão. Cada um em uma cópia, sem mudar o jogo, e o dono vê a foto antes de qualquer coisa entrar.

| Ordem | Nº | Tarefa | O que decide | Pronta quando |
|---|---|---|---|---|
| 1º | 59 | **Engrossar o corpo pelo osso,** com `set_bone_skin_scale`, da Godot 4.8. **Testado e funcionou,** parado e sentado, na mulher e no homem. Só a barriga redonda continua precisando de deformação. Falta o dono escolher pelas fotos | Se as roupas engordam sozinhas, ou se cada uma precisa guardar as deformações | Fotos lado a lado com o jeito de hoje, e o dono escolhe |

**No fim da etapa:** o dono e o Claude Code escolhem o jeito definitivo.

## Etapa 2: preparar, antes de construir

Ficam caras se vierem depois das roupas.

| Ordem | Nº | Tarefa | Por que antes | Pronta quando |
|---|---|---|---|---|
| 2º | 61 | **Folha única de imagens** para as peças de pessoa | Mudar com 2 modelos é fácil, com 50 roupas não | Dois modelos dividem a mesma folha, sem diferença na tela |

## Etapa 3: construir o corpo padrão

Precisa das etapas 1 e 2.

| Ordem | Nº | Tarefa | Pronta quando |
|---|---|---|---|
| 3º | 65 | **Os dois corpos padrão,** feminino e masculino, com escala, pescoço e tamanho do crânio fixados. **O homem padrão é a npc39 (`homem_p8`); a mulher, a npc34 (`mulher_p5`).** O que segue é a história da npc33, `homem_p3`, careca, do desenho no estilo da mulher. **A cabeça:** gerada junto com o corpo, o rosto saiu chato, com o olho pintado na borda. Agora é a `careca_homem`: só a cabeça, gerada das 4 vistas da folha do dono recortadas e ampliadas 4x (`homem_v3/careca/`), com `tamanho_da_cabeca` 1,13 como a da mulher e `tapar` (põe o branco do olho, que faltava na malha). As sobrancelhas inclinadas e a boca séria vêm do desenho. A npc32 (`homem_p2`) tem o rosto fora do estilo. O cabelo é o `curto_franja`. **O ombro da npc33 erra mais que o da npc32** no teste `40` (1839 contra 751, quase tudo no osso `Ombro`), por ser mais musculoso: a junta do ombro foi testada em 3 lugares, e o melhor ficou em `UpperArm` 0,765 e 0,112. A "virilha" que errava muito no teste `40` eram triângulos menores que 1 cm² nas dobras do pano da cueca, que se desdobram quando a perna sobe (achado em 21/12/2026: 85 cm de altura, atrás, quase tudo "estica" em triângulos de 0,1 a 1 cm²). O `40` passou a ignorar triângulos menores que 1 cm²; aí o homem tem o corpo com menos erro dos novos (751, contra 1001 da npc31) e a virilha igual à da mulher. Ver `_Docs/material_corpos/pedido.md` | O dono aprova os dois, parados e em movimento |
| 4º | 66 | **As primeiras roupas.** A `calca_larga` já serve nos dois corpos, em gordo e magro, e muda de cor. Faltam a camisa e separar o calçado da calça, feitos no Tripo. Os pedidos estão no `_Docs/material_corpos/pedido.md`. Depois, vestir e tirar pelo jogo | Camisa, calça e calçado trocados um a um, pelo jogo |

## Etapa 4: o movimento padrão

Não depende das etapas 2 e 3, e pode ser feita no meio delas.

| Ordem | Nº | Tarefa | Pronta quando |
|---|---|---|---|
| 1º | 57 | **Naturalidade barata,** por cima dos movimentos que já temos: cada pessoa começa em um ponto diferente, olha em volta, inclina ao arrancar, frear e virar, e olha para quem fala. **Já feito:** olhar em volta e para quem fala (`atencao.gd`) e inclinar na curva (`passo.gd`). Falta o ponto de partida diferente e a inclinação ao arrancar e frear | Duas pessoas paradas não respiram juntas, e a cabeça vira para quem fala |
| junto | 62 | Quem está parado não calcula a inclinação na curva | O `medir` não piora, e a curva continua igual |
| 2º | 54 | **Enxugar os movimentos:** guardar só os quadros que fazem falta | Cada corpo guarda menos da metade dos quadros, e os testes 20, 21 e 22 passam |
| 3º | 56 | **Jeitos de se mexer:** uma tabela diz, ação por ação, de onde vem o movimento, e cada pessoa tem o seu | Duas pessoas com o mesmo corpo andam diferente, e a ficha troca o jeito |
| 4º | 15 | **Escolher o movimento padrão de cada ação.** É do dono, comparando na fila. Para ter mais opções, baixar do Mixamo os da lista do `pesquisa.md` | O dono escolheu cada ação |

## Etapa 5: a vila

Nenhuma depende das outras etapas. Servem para variar.

| Nº | Tarefa | Pronta quando |
|---|---|---|
| 33 | **Entrar em casas.** Sugestão: mesmo lugar, escondendo telhado e parede da frente. As de hoje são maciças, e os NPCs não sobem degrau maior que 0,1 m. Precisa da escolha 34 | Jogador e NPC entram e saem. O dono decide se o interior é no mesmo lugar ou em outra cena |
| 55 | **Parar a animação de quem está fora da tela** | O `medir` mostra ganho, e quem volta à tela está na pose certa |

## Antes de pagar um gerador

| Nº | Tarefa | Pronta quando |
|---|---|---|
| 68 | **Aproveitar o Tripo Pro,** já assinado. A lista do que gerar está no `_Docs/material_corpos/pedido.md` | Os créditos do mês viraram peças usadas no jogo |
| 69 | **Provar o Hunyuan3D no PC do dono,** grátis, com as quatro vistas da mulher. Precisa baixar programas grandes: pedir antes | Uma foto ao lado da do Tripo, e o dono escolhe |

## Ideias que nasceram da npc21

| Nº | Tarefa | Pronta quando |
|---|---|---|
| 74 | **Usar os movimentos novos do Mixamo,** já baixados e descritos em `assets.md`: sentar, virar, conversar e trabalhar | Cada ação da vila tem o seu, e o dono escolheu vendo |
| 75 | **Pesquisa funda de braços, ombros e pescoço:** como outros jogos pequenos resolvem as dobras. Pedido do dono | O `pesquisa.md` diz o que copiar, com os links |
| 86 | **As regras do combate.** Se a morte é de vez, quem são os inimigos, os aliados e os neutros, e como os moradores ajudam na luta. **O dono mandou esperar** o combate básico ficar bom | O dono respondeu, e está no `regras_do_jogo.md` |
| 87 | **NPC que luta:** revida, defende quem está com ele e ataca o inimigo. Modelo: a inteligência do Overgrowth, no `pesquisa.md`, e o `pesquisa2.md` (achados A12, V11 a V14). Precisa da 86 | Um morador e o jogador vencem juntos quem um sozinho não venceria |
| 88 | **O que falta na movimentação básica:** andar de lado e de costas fora da guarda, virar no lugar, começar e parar de correr, sentar e levantar com movimento, e pôr a caixa no chão se abaixando. **Já feito:** virar no lugar e parar de correr sem arrastar o pé (113), em todos, e se abaixar para pegar a caixa (95). Parte já está no `assets.md`. Como o ALS faz: `pesquisa2.md`, achados L1 a L8. Entra só na próxima pessoa numerada. Já medido: o ritmo da animação acompanha a velocidade, e andando o pé apoiado escorrega só 3 a 9 cm/s | Nenhuma ação comum troca de pose de uma vez |
| 101 | **O resto do olhar do Overgrowth:** correndo, alternar entre o caminho e o alvo, e o corpo se ajeitar para não perder o equilíbrio depois de virar a cabeça. A mola, o balanço ao falar e o sensor de proximidade já estão feitos | Correndo, a pessoa olha o caminho e o alvo, alternando |
## Pesquisas

| Nº | Assunto | Situação |
|---|---|---|
| | Os 5 links no alto do `pesquisa.md`, que o Claude não conseguiu abrir | Com o dono, sem pressa. A palestra do Overgrowth ajuda a etapa 4 |

## Em espera

| Nº | Tarefa | O que falta |
|---|---|---|
| 12 | Abrir caminho em grupo: um obstáculo que só sai com mais de uma pessoa. A primeira parte, com a caixa grande, está feita | **O dono mandou esperar.** Antes, ele quer um teste com duas barreiras: uma baixa, que se passa pulando, e outra que só se passa dando a volta |
| 34 | Escolher o estilo das construções e dos móveis. Ideia do dono, em aberto: chão e ambiente em voxel; pessoas, construções e móveis em low poly | O dono olhar as duas casinhas. A voxel tem 113 mil triângulos, e a low poly, 18 mil. Se a voxel ganhar, precisa emagrecer |
| 47 | Cortar gola alta: a `gothic_nun` e a `forest_elf` | A etapa 1. Se o corpo virar partes, o corte muda |
| 19 | Voz: som curto ao falar, diferente para homem, mulher, idoso, criança e monstro | A pesquisa 63, e os corpos padrão |
| 36 | Versões alternativas de cada modelo do Vault, na pasta `03`. Prontas: 07 e 10 | **Sem prioridade, por decisão do dono** |
| 110 | **O bloqueio e a pista. Feito (21/12/2026),** para todas as pessoas. Bloqueio: `_por_de_frente`, em `maos.gd`. Pista: a mão fica apoiada na cerca e na beirada, sem escorregar (até 6 cm; antes, de 12 a 80), os pés não entram na parede, e na escada cada mão parada está em um degrau. Causa da escada: o movimento estava 81 cm alto demais e os degraus não tinham o passo dele. Teste `36`. Sobram, por um instante, até 7 cm da ponta do pé no topo do muro alto e 4 a 6 cm de dedo na beirada | O dono confere |
| 111 | **Dois movimentos do homem. Feito na npc37 (21/12/2026):** ombro liso ao empurrar (`torcao_do_braco`) e pouso leve (`homem_leve`) | O dono confere a npc37 |
| 109 | **Defeitos achados pelo estúdio. Feito (21/12/2026):** mão em garra (`punho`, npc34 e npc35); mamilos soltos (`axila`); lasca da mandíbula; queixo recuado e pescoço fino do homem (`pescoco`); cabelo do homem refeito, gerado sozinho | O dono confere a npc35 de perfil |
| 108 | **Ombro e axila com o braço para cima. Feito na npc34 e na npc35 (21/12/2026):** coluna `axila`. Causa provada: a pele do lado do peito e das costas tinha 50 a 90% de peso no braço. Medida do ombro ao comemorar: mulher 0,03 → 0,16; homem 0,20 → 0,39. A contagem de triângulos subiu (homem 1830 → 2440) porque o estiramento se juntou na axila; na foto não incomoda. Sobra um degrau pequeno no alto do ombro da npc34, em guarda, visto de costas | O dono confere a npc34 e a npc35 |
| 106 | **Um catálogo único de movimentos,** de todas as fontes: Mixamo (`00` e `01`), Quaternius (`02` e `03`) e KinemIQ (`05`), em `_Arquivo/Biblioteca de animacoes/`. Juntar os parecidos por ação (andar, parar, socar...) para o dono escolher o melhor de cada grupo, vendo lado a lado. Pedido do dono: às vezes o Mixamo faz melhor, às vezes outro. Depois da 105, para comparar já no corpo certo | Cada ação da vila tem uma lista de candidatos, e o dono escolheu |
| 105 | **Corpo que aceita qualquer movimento,** sem conserto por movimento. Plano em `pesquisa.md`, "Corpo que aceita qualquer movimento": 1) **feito:** o teste `40` mede a pele da npc26 em todos os movimentos. Na medida atual, que ignora triângulos menores que 1 cm²: mulher_p2 688, mulher_p3 910, mulher_p4 1001, homem_p2 751. O ombro murcha até 4% da distância normal ao osso ao acenar e 17% em guarda, quando parada fica em 80%. 11 movimentos põem a pele de 5 a 12 cm abaixo do chão (pular, pousar, rolar, levantar), sem contar os de subir. Mão dentro de objeto ainda não é medida; 2) **feito em parte, na npc30:** a causa achada não era só a cópia: a pele de cima do braço vinha do doador com 45% no tronco, e o `meia_dobra.mjs` (`repartir`) transformava isso em ~97% no osso `Ombro`, que gira metade. A regra `ombro` do `dar_esqueleto.mjs` deu essa pele ao braço. Medida do ombro (parte da distância ao osso, parada ~0,7): direto 0,18 → 0,31; guarda 0,10 → 0,40; gancho 0,06 → 0,12. **Piorou com o braço acima do ombro:** comemorar 0,16 → 0,03, e o total do `40` subiu de 947 para 1256, quase tudo no `Chest`. Duas tentativas de número não resolvem: com o braço alto, quase todo o giro cai na junta do ombro. **npc31 (`mulher_p4`):** a clavícula sobe 1/3 da subida do braço além de 0,5 rad (`ombro_acompanha`, `acompanharOmbro` no `animar_pecas.mjs`). Ombro: direto 0,31 → 0,45; gancho 0,12 → 0,26; guarda 0,40. Comemorar 0,03 e acenar 0,06 continuam baixos na medida, e é defeito real, visto de perto: tarefa 108. Total do `40`: 1351. A troca da cópia pelo preenchimento (Epic) fica para depois, se o teste ainda apontar o doador; 3) **feito na npc31:** `pele_no_chao` (`animar_pecas.mjs`) sobe o corpo quando a pele fica abaixo do chão. Movimentos com pele no chão: 11 → 5 (os 3 de subir, com `fora_do_chao`, e pular e pousar, com a ponta do pé 8 a 11 cm abaixo, porque `no_chao` não deixa o corpo subir e no jogo ela está no ar). Rolar, cair, levantar, levantar de bruços, morrer e pular a cerca ficaram certos; filmado o levantar. Falta, se o chão deixar de ser plano: pés no chão com `TwoBoneIK3D` no jogo; 4) comparar a nossa adaptação de movimentos com a da Godot. O ombro murcho das fotos do dono, num soco, já está no teste | Os números do `40` caem a cada passo, e o ombro não passa de metade da distância ao osso em nenhum movimento |
| 104 | **As velocidades do jogo e as dos movimentos.** A medida dos passos da guarda foi corrigida para todos. A regra do dono (as pernas aceleram no máximo 1,3 vez) está só na npc29, pela coluna `ritmo_maximo`. Falta o dono jogar e dizer se passa para todos. Se ficar lento, baixar passos de guarda maiores no Mixamo | **O dono confere a npc31** |
| 103 | **Os moradores lembram do que o jogador fez:** ajudou, bateu, roubou, e passam a tratá-lo de outro jeito. Modelo: o Veloren, no `pesquisa2.md` (achados V6, V7 e V13) | **O dono aprovou a ideia e mandou esperar:** o foco agora é o movimento |
| 70 | O Vault como guarda-roupa: tirar roupas dos modelos dele e vestir no corpo padrão | **O dono mandou esperar.** Antes, o corpo padrão pronto |

## Antes das roupas, por decisão do dono (21/12/2026)

| Ordem | Nº | Tarefa | Pronta quando |
|---|---|---|---|
| feita | 114 | **Segurar ferramentas. Feito (21/12/2026):** graveto, caneca, enxada e espada, para o jogador e para os moradores. Teste 45 | O dono confere |
| feita | 31 | **O grupo com a caixa grande gira e desvia. Feito (21/12/2026):** e diz que não há caminho antes de chamar alguém. Teste 46 | O dono confere |
| 2º | 115 | **Expressões do rosto: prontas na npc49 em 23/12/2026, falta o dono jogar.** Dez formas em `dados/expressoes.json`. **Falta:** o olho arregalado do susto (precisa de íris separada), o sinal acima da cabeça, e pôr nas mulheres: a forma já funciona na `careca_mulher`, mas o relevo da sobrancelha dela aparece quando o desenho sai do lugar (199) | O dono gosta, de perto e na câmera normal |

**Bem mais para a frente**, por decisão do dono: rotina por hora, com dormir, trabalhar e passear (13), e as características físicas das pessoas.

## Conferir no PC

**Primeiro, a npc54, logo abaixo: ela tem tudo das outras.** O resto da base, nesta ordem: andar (195), corrida (196), virar e sentar (207), mão (191), pegada (203, 206): é a "Parada A" do plano. Depois, pular (204) e pegar (205, 213): a "Parada B". O resto pode esperar.

**Das 215 a 222 (23/12/2026), a mais nova:** com a **npc54**, de cabelo loiro-escuro, ao lado da npc53. Comparar as duas:
1. Andar e correr: os ombros, os braços e as mãos estão bons?
2. Pular andando e correndo. Agachar e levantar (C).
3. Em guarda (Q): socar e chutar, e olhar de perto (F4) o punho, a coxa e o rosto. Apanhar, e olhar a boca.
4. Subir em mesa, muro e escada. Mandar alguém para cima da mesa e subir também: ela vai para o lado?
5. Com a npc31, de cabelo preto: subir na mesa e no muro. É a subida do homem.
6. Acenar e comemorar: o ombro está liso?

**Das 205 e 213 (23/12/2026):** com a **npc53**, de cabelo roxo, ao lado da npc52. Perto dela há uma caixa e uma mesa. Pegar (E) a caixa, virar parada, andar e pôr (E) no chão e na mesa. O mesmo com a enxada, o lampião, a flor e o balde, que estão ao lado da npc51. Do chão leva uns 2 s, e da mesa, até 3: demora demais? O passo para trás ao tirar da mesa parece natural? Soltar perto de uma mesa põe nela: é o que se espera?

**Da 204 (23/12/2026):** com a **npc52**, de cabelo verde, ao lado da npc51. Pular (espaço) parada, andando e correndo, e comparar com a npc50. O pé sai e pousa sem arrastar? Ela continua andando sem tranco? Pular na beirada da plataforma, um pouco atrasado: agora vale. Pular correndo com a enxada.

**Das 203 e 206 (23/12/2026):** com a **npc51**, de cabelo laranja, ao lado da npc50. Ao lado dela estão uma enxada, um lampião, uma flor e um balde. Pegar cada um e andar, correr, virar, agachar (C) e sentar. As duas mãos na enxada parecem naturais? O jeito de levá-la atravessada na frente do corpo agrada, ou melhor no ombro? O balde e o lampião pendurados balançam bem? A flor nas pontas dos dedos se vê? O lampião ainda não ilumina.

**Da 210 (23/12/2026):** sentar no banco: sem azul no corpo nem no banco. Atrás da casa e da árvore, o azul continua.

**Da 207 (23/12/2026):** com a **npc50**, de cabelo azul-escuro, ao lado da npc49. Pedir algo a ela pelas costas e ver se ela se vira dando passos; sentar e levantar de um banco; agachar e levantar (C), e andar agachado de lado e de costas; e deixá-la parada uns 20 s. Demora demais para virar, sentar ou levantar? O agachado novo, mais baixo, agrada mais que o da npc49?

**Da 195 (23/12/2026):** andar com a **npc47**, de cabelo verde-azulado, ao lado da npc46, e comparar com a npc45: começar, parar, virar para todo lado e a meia-volta. Ela responde bem às teclas? Parar um pouco adiante (uns 20 cm a mais) incomoda? O primeiro passo parece largo demais?

**Da 191 (23/12/2026):** com a câmera de perto (F4), a mão da **npc46**, de cabelo dourado, ao lado da npc45: parada, andando, em punho (Q), com a espada e com a enxada. Os dedos soltos tiram a sensação estranha?

**Da rodada de 23/12/2026, do mais importante ao menos:**

1. **Rosto (115):** com a **npc49**, ao lado da npc48, entrar no F4 e olhar de frente: parado, falar com ela, acenar, comemorar, entrar em guarda, socar, apanhar, e com pouca vida. As caras agradam? Alguma está exagerada ou fraca? Na câmera normal dá para ler?
2. **Silhueta (145):** andar atrás da árvore, da rocha e da casa, de dia e de noite. A cor e a força agradam?
3. **Encostado em objeto (176):** agachar, pegar algo e rolar junto da casinha, do poço e de uma pedra. O corpo recua sem parecer estranho?
4. **Textos (144):** abrir o menu, os controles, as opções e o Modo Editor. Tudo escrito como antes?

**Da 196 (23/12/2026):** correr com a **npc48**, de cabelo ruivo, ao lado da npc47: largar, correr reto, parar e voltar. A largada e a parada convencem? E a corrida em si, mais curvada e com os braços baixos: melhor ou pior que a da npc47?

**Das 170 e 136 (22/12/2026):** dar a espada a um morador e pedir: F segurado, "Na mão...", "Arremesse...", Z. Depois, ficar no meio e ver se ele muda de lado. E F segurado, "Vários passos...": pegue a enxada, vá até Z, use, "É só isso". Fechar o jogo no meio e reabrir: ele continua do mesmo passo.

**Das 121, 131 e 143 (22/12/2026):** o mapa está igual? F1, mudar uma pedra de lugar, sair, e ver um morador dar a volta nela. Mandar alguém levar, seguir ou dar recado com o caminho fechado: o tempo até desistir (uns 40 s) parece natural?

**Da 158 e da 167 (22/12/2026):** com a **npc42**, ruiva, ao lado da npc41, pegar o graveto, segurar T e soltar. Mirar com as teclas e com o mouse; desistir com E. Jogar em um boneco e em alguém. A força, a distância e o tamanho da curva agradam? O corpo desce demais depois de jogar? Jogar também a caixa pequena. Na caixa grande, sozinho, aparece "1 de 2".

**Da 147 e da 190:** F5 abre direto no jogo, na última vaga. A tela das três vagas fica em Esc, "Sair para a tela inicial".

**Da 166 e da 116 (22/12/2026), com a npc41:** correr reto por uns 10 s, e ver se o pé patina e se o ritmo da corrida agrada; andar e correr de raspão em uma parede e em uma pedra: o corpo vira para acompanhar; socar bem perto de um muro: o joelho não dobra para trás.

Feitas e testadas pelo Claude Code. Falta o dono jogar. **Só o primeiro grupo ajuda a etapa de agora.** Os outros podem esperar. Todos estão parados na fila: para alguém andar, F1 e a caixinha "Anda".

**0. O mais novo: área de testes, mundo, mãos e grupo**

- [ ] **Só com a npc45,** de cabelo roxo, a última da fila. Ela tem tudo, e vale pelas npc43 e npc44:
  - **Mãos (173), de perto (F4):** aberta, em punho (Q), e com graveto e espada: a arma aponta para a frente? Respondido em 23/12/2026: melhor, mas com algo estranho (191)
  - **Bloqueio (178):** Q e botão direito. Os dois olhos aparecem, e se entende de todos os lados?
  - **Pele (181):** pescoço ao virar a cabeça, embaixo do braço no bloqueio, axila ao mirar
  - **Levantar (182) e olhar (183):** cair e levantar; derrubar alguém. A perna está natural, e os dois se olham?
  - **Correr (184): respondido em 23/12/2026,** "ficou bom, não perfeito, mas bem melhor que antes"
  - **Mirar andando (185): respondido em 23/12/2026,** a lentidão está "aceitável"
  - **Mão dada correndo (186):** E em um morador, correr reto e fazer curvas
  - **Escalada (174):** muro baixo, médio e alto, subir e descer a escada. O médio demora 0,4 s a mais: bom, ou lento?
- [ ] **122 a 127, a área de testes no leste:** Esc, "Ir para...", e escolher a estação. As placas se leem? Bater nos três bonecos (Q e clique). Pedir a alguém para levar a caixa grande para Largo, e depois para Estreito: neste, ele avisa que não há caminho. Falta alguma estação?
- [ ] **119 e 117, o ombro:** com a npc34 e a npc39, pegar a espada, Q e clicar duas vezes. No segundo golpe, o ombro direito fica inteiro? E a npc34 em guarda, de costas (F4): o dente no alto do ombro sumiu?
- [ ] **159, a cerca:** a **npc40**, ruiva, ao lado da npc39. Com as duas, correr até a cerca e apertar Espaço, e depois rolar (C correndo). A npc40 mantém a corrida. Ficou natural? Se sim, vale para todos
- [ ] **112 e 164:** encostar em casa ou muro e socar: braço, perna e corpo param na parede. E as mãos na caixa e no balde
- [ ] **98 e 165, golpe no alvo:** a **npc41**, loira, ao lado da npc40. Com as duas, Q e a sequência, o soco forte e o chute, em alguém e nos bonecos. Na npc41 o punho encosta, e ela termina o soco forte onde o corpo chegou, sem escorregar de volta. Ficou melhor? Se sim, vale para todos
- [ ] **84, mão dada:** E em um morador, andar, correr e virar. As mãos se encontram e os dedos fecham? Ele vem 13 cm mais perto que antes: ficou bom?
- [ ] **113, pé no chão, em todos:** parar de andar e de correr, virar parado, mudar de lado em guarda, com F4 de perto. O pé fica onde pisou e dá um passinho, sem arrastar? O passinho agrada?
- [ ] **55, muita gente:** girar e afastar a câmera depressa. Ninguém pode aparecer congelado nem dar um salto
- [ ] **172, recado:** pedir a alguém para mandar uma pessoa longe largar o que tem na mão, ou parar de seguir você. Ela só obedece quando ouve
- [ ] **157, combate** (Q para entrar em guarda):
  - Espaço duas vezes rápido: um chute só. Clicar no ritmo: quatro socos. Ainda parece ter fila?
  - F4, segurar o bloqueio e mexer o mouse: a câmera gira?
  - Com vários em volta, andar para um e bater: o golpe vai nele, e o anel no chão mostra quem é. O anel agrada?
  - Shift com uma direção: rola para lá. Bom, ou só para trás?
  - Bloquear ou esquivar logo depois de clicar corta o soco comum. O soco forte e o chute abrem a guarda de quem bloqueia. Gostou?
  - Apanhar e cair prende por menos tempo: ficou bom?
- [ ] **160, a mão no cabo:** com a npc34 e a npc39, pegar graveto, caneca, enxada e espada, de perto (F4). Os dedos fecham em volta? Na npc39 sobra um vão na palma: incomoda? As fotos são `estudio_vivo_npc34_npc39_mao_*.png`, em `_Docs/fotos`
- [ ] **163, degrau baixo:** na estação dos degraus, andar para os dois primeiros: sobe liso, sem tranco? Daí para cima, só pulando
- [ ] **120:** o mundo reto. W anda reto para o norte, a estrada acaba no meio do lado, e as casinhas aparecem de frente. As casas de frente agradam? A luz e as sombras continuam boas?
- [ ] **114:** graveto, caneca, enxada e espada estão no chão, na frente de quem começa o jogo. E pega e larga, botão esquerdo usa. Andar, correr, pular. Com a espada ou o graveto, Q e golpear. Segurar F em um morador: "Pegue...". Os botões são bons? A capina e o jeito de levar a enxada no ombro convencem?
- [ ] **31:** pedir a alguém "Chame alguém e leve..." com uma caixa pequena no meio do caminho. E levar junto com alguém: o grupo virando atrapalha?

**1. Ajuda a decidir o corpo padrão**

- [ ] **118:** a **npc39** é o homem padrão. Andando, de perto, no sol: a perna, a sombra do queixo e os mamilos ficaram bons? Ainda parece forte demais?
- [ ] **105, ombro que sobe:** a **npc31**, de cabelo preto, com quem o jogo começa. Em guarda (Q), socar: o ombro parece bem? Segurando **Alt**, andar com W A S D: o passo de lado e de costas parece natural, ou lento demais? Os ombros sobem um pouco ao levantar o braço: parece natural ou parece que ela encolhe os ombros? Caindo, rolando e levantando: nada do corpo entra no chão?
- [ ] **110:** com qualquer pessoa. Em guarda (Q), segurar o botão direito: o bloqueio está natural? Na pista: subir os dois muros, subir e descer a escada e pular a cerca. As mãos seguram onde deviam?
- [ ] **A tecla 9:** jogando, apertar 9, escrever o que está estranho e Enter. Apareceu o aviso de que guardou? Usar sempre que algo parecer errado
- [ ] **Soltar a defesa,** e acenar ou comemorar e sair correndo: os braços voltam sem salto? E a mão na caixa, agora aberta
- [ ] **111:** a **npc39**, a última da fila. Empurrar e puxar a caixa grande: o ombro está liso? Pular: o pouso está natural?
- [ ] **108 e 109:** a **npc34**, de cabelo azul, e a **npc39**. Acenar e comemorar: o peito e as costas ficam no lugar? Em guarda (Q): o punho parece um punho? Pegar a caixa e o balde: a mão ainda segura bem?
- [ ] **45:** o cabelo separado do rosto. F1, botão direito na npc26, e clicar no cabelo da ficha para trocar entre `coque`, `coque_baixo` e `curto`
- [ ] **79:** F2, F3 e F4, jogando, sem o Modo Editor
- [ ] **81:** na npc26, pular, correr, sentar, acenar e comemorar. Ombro, cotovelo e coxa parecem de gente?
- [ ] **85:** na npc26, de perto (F4): o pescoço ainda tem linha? Segurando a caixa, parada e andando, a mão parece certa? Na ficha (F1, botão direito nela), clicar em cada movimento "só para ver" e dizer quais ficam.
- [ ] **89:** a luta. 8 até chegar na npc26: os de cubos não sabem lutar. Q, soco, chute e defesa, perto de alguém. Os botões são bons? O tombo está lento?
- [ ] **92:** no tatame branco, a leste da estrada norte. Está vazio: levar alguém ("Siga-me"). dez golpes matam? O número em cima da cabeça ajuda? 5 revive todos? E clicar rápido emenda os socos?
- [ ] **93:** na guarda, andar para os lados e para trás, a sequência de quatro socos, a esquiva e as lascas. O golpe tem peso? Agora com mãos fechadas, soco forte novo e a câmera tremendo de leve quando o golpe acerta
- [ ] **94:** a pista, agora com o pulo da cerca corrigido, na estrada leste: Espaço na cerca e nos muros, C correndo na barra, F na escada. E com alguém seguindo: ele passa também?
- [ ] **95:** pegar a caixa do chão: a pessoa se abaixa. Ficou lento?
- [ ] **96:** segurar o botão direito e arrastar gira a câmera, e as teclas acompanham. 8 troca de pessoa, jogando e no Modo Editor
- [ ] **99 e 100:** o olhar e os desenhos de conferência. Com o 6 ligado, conversar com alguém, lutar no tatame, chegar perto da cerca e pegar a caixa. A cabeça parece de gente? Os desenhos ajudam?
- [ ] **102:** a defesa nova, com os antebraços na frente do rosto, e o sensor de proximidade do olhar: chegar perto de alguém, de frente e de lado. Encara demais? Olha pouco?
- [ ] **97:** o punho fechado, de perto (F4), em guarda e socando. E as mãos andando e paradas, que agora dobram os dedos de leve
- [ ] **90:** as mãos na caixa, no balde, no chapéu e na caixa grande, parada e andando
- [ ] **77:** todos olham para a frente ao andar, e a cabeça balança pouco. Ficou natural?. E a npc04 acenando: a regata não estica mais.
- [ ] **73:** todos piscam, do npc04 ao npc26. Alguma mecha de cabelo some quando o olho fecha?
- [ ] **71:** a terceira pessoa, agora no F4. Segurar a roda do mouse e arrastar gira. Ainda atravessa paredes
- [ ] **53:** do npc04 ao npc08, agora feitos por peças. Continuam com a mesma cara?
- [ ] **43, 44, 46 e 48:** o npc09 e o npc11, misturas de cabeça, corpo, cor e peso. Dá para ver a emenda no pescoço?
- [ ] **35:** o npc06, ao lado do npc07. Convence como homem?
- [ ] **38:** o npc08, a alfaiate. F1, clicar nela e 8 para jogar com ela. Andar, correr e sentar. A saia convence?
- [ ] **39:** com alguém do npc04 em diante, levar uma caixa, segurar a caixa grande e sentar. Alguma mão ou perna atravessa?
- [ ] **29:** jogar com o npc04 ou o npc05. Andar, correr, acenar e puxar

**2. Modo Editor**, com F1

- [ ] **51:** grupos que abrem e fecham, com rolagem. Marcar e desmarcar "Anda" em uma pessoa e em todas, e testar M. Salvar, reabrir e ver se continuam assim
- [ ] **52:** em PESSOA NOVA, clicar em `feminino` e em `masculino`. Nascem completos?
- [ ] **4 e 6:** clicar em um objeto da lista e arrastar. Salvar com Ctrl + S e reabrir
- [ ] **30:** colocar algumas das peças de natureza e dizer quais ficam
- [ ] **8 e 14:** T várias vezes. A noite está escura demais? O dia de 24 minutos está bom?
- [ ] **15 e 16:** V troca as animações das pessoas de cubos, do npc01 ao npc03

**3. O cenário**

- [ ] **34:** as duas casinhas e as duas mesas ao norte, a oeste da estrada: low poly à esquerda, voxel à direita. Qual combina mais com as pessoas?
- [ ] **41:** andar pela estrada reta, para cima na tela, até o meio do lado norte do mapa

**4. Uma pessoa**

- [ ] **2 e 3:** com "Anda" marcado no npc02 e no npc03, ver se passeiam, desviam e sentam. O jeito de andar parece natural?
- [ ] **5:** F perto de alguém, mais de uma vez. Ela se vira e responde
- [ ] **20:** segurar F perto de alguém, e segurar G. Soltar no meio cancela. O tempo de segurar está bom?
- [ ] **17:** E perto de alguém ("Puxar"). Andar, correr e virar de repente. Solta com E, pulando ou indo para longe. Sentada, ela levanta
- [ ] **18:** "Siga-me" no npc02 e no npc03. Correr, passar entre os bancos e dar a volta no poço
- [ ] **37:** chegar perto de um chapéu no chão, E para pegar, R para pôr e tirar. Para tirar o dos fazendeiros: F1, selecionar um deles, J, F1 e R. Passar o chapéu de uma pessoa para outra, fechar e abrir o jogo

**5. Ordens e caixa grande**, segurando F no npc02

- [ ] **11:** "Espere em...", "Leve caixas..." de X para Y e "Dê um recado..." ao npc03. Com a mesma ordem, os dois dividem as caixas
- [ ] **12:** a caixa grande fica abaixo e à direita da praça. Segurar sozinho com E, e soltar. Depois, "Caixa grande...", "Ajude a erguer", e andar com ela
- [ ] **23:** "Caixa grande...", "Pegue". Sair de perto e ver se ela te acha para contar que não consegue
- [ ] **24:** "Caixa grande...", "Chame alguém e leve...", escolher o npc03 e o lugar
- [ ] **25:** o mesmo que o 24, com a pessoa chamada sentada
- [ ] **21:** "Ajude a erguer" e não ir ajudar. Em até 40 segundos ela larga e diz "Cansei de esperar."

**6. Sair, voltar e arquivos**

- [ ] **7 e 9:** levar uma caixa para longe, Esc, Sair e abrir de novo. Ela ficou lá? Testar também Recomeçar
- [ ] **10:** em `dados/npcs.json`, trocar `rapaz` por `moca` no npc01 e apertar F5. Depois, desfazer
- [ ] **28:** em `_Docs/assets.md`, preencher o link que falta: cenário 04

## Escolhas do Claude Code que o dono pode mudar

- Os corpos padrão: `cargo_pants_girl` no feminino e `fazendeiro` no masculino, só até o homem novo chegar. O dono não o aprovou
- Os limites de cada medida do corpo, como até onde alguém pode ser gordo ou alto
- Falar mostra uma frase curta, sem opções
- O jogo começa às 8 h, e um dia dura 24 minutos
- Sair não pergunta nada, porque o progresso é salvo. Só avisa se o mapa tiver mudança não salva
- A segunda roda fica aberta sem segurar nada. Clique ou F confirma, Esc ou botão direito cancela
- Depois de levar todas as caixas, a pessoa avisa e volta a passear
- O grupo não gira a caixa, só anda com ela em qualquer direção
- Com "Ajude a erguer", os NPCs esperam alguém dar a direção. Com "Leve para...", um deles guia
- A pessoa tenta por uns 5 segundos antes de desistir
- No recado, quem o leva só entrega e vai embora
- Duplicar uma pessoa cria outra, com o próximo número
- Com quem se fala, a pessoa para o que fazia, se vira e responde

## Com o dono

- [ ] Aulas de Godot: mudar a velocidade do rapaz, trocar o texto "Sentar" e criar uma pedra de outro tamanho
