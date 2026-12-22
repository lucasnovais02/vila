# Relatório da fila

Um trecho por bloco pronto, do mais novo ao mais antigo. A cópia de antes de cada bloco fica em `_Copias/bloco_X/`.

## As duas branches juntas, em teste (22/12/2026)

- Uma cópia com a `main` e a `branch01` misturadas, sem usar o Git: nenhum conflito, 55 testes e o `novo_jogo` passam. **Falta o dono juntar de verdade.**
- **Defeito antigo achado e consertado na `main`:** quem olhava para alguém apagado no Modo Editor continuava olhando para quem já não estava no mapa. Em `atencao.gd`, `_no_mapa`; teste `38`. Aparecia só às vezes, na parte 0 da suíte.

## 166: o pé que escorrega (22/12/2026)

Eram duas causas, e nenhuma era o pulo.

- **De raspão em parede ou pedra:** a pessoa olhava para um lado e deslizava para outro. Agora o corpo que se vê vira para onde ela vai. Vale para todos.
- **A corrida dos homens patinava depois de 5 s:** o movimento foi gravado de alguém acelerando em uma esteira. Agora é um ciclo só, no trecho em que o pé anda a 3,4 m/s, que é a velocidade do jogo. Os 22 corpos que usam essa corrida foram refeitos, e só ela mudou neles.
- **Vigia, em todas as pessoas:** de 31 para 15 casos de pé escorregando, os que sobram com até 12 quadros. A `em_objeto` da npc26 subiu de 74 para 123 quadros: não investigado.
- **Testes:** `50` (de raspão) e `51` (correr o clipe todo), provados com o código e o modelo antigos. No `40`, cinco limites subiram 2 ou 3 triângulos em 2600, porque as poses medidas são outras.
- **Aprovadas:** a da npc39 correndo mudou de pose. A nova está guardada, e a antiga, em `_Docs/aprovadas/antigas/`.
- **Não entrou:** de raspão carregando algo.
- Cópia de antes: `_Copias/bloco_166/`. **O bloco C terminou.**

## 116: ferramentas para achar defeito (22/12/2026)

- **Cena escrita na hora:** um arquivo curto diz quem, onde, com o quê e que comandos. Sai a tira de fotos e as medidas.
- **Tecla 9 guarda os comandos.** A cena repetida terminou a 0,00 m do lugar gravado.
- **Colisões nas fotos** do relato, transparentes.
- **Vigia maior:** todas as pessoas, várias sementes, medida do joelho e comparação com a última vez.
- **Defeito achado e consertado:** em golpe perto de parede, o joelho da frente dobrava ao contrário, até 17 cm. O teste 50 acusa o código antigo e passa no novo. Em troca, a canela entra na parede por instantes: na npc41, de 44 para 100 quadros em duas partidas de um minuto.
- Suíte inteira passou. Aprovadas: as mesmas 3 da npc34, da 117. Cópia do desvio antigo: `_Copias/bloco_C4/desvio_antes.gd`.
- **Não entrou:** a folha de comparação de movimentos, que fica para a 161.

## 119 e 117: o ombro (22/12/2026)

- **119, na npc34 e em quem usa o `homem_p8` (39, 40 e 41):** no segundo golpe de espada, o braço cruzava o peito 46 graus além do meio, e o ombro virava uma bola. Agora para em 22, com a clavícula ajudando. Os corpos antigos continuam como eram.
- **117, na npc34:** o dente no alto do ombro quase sumiu. Sobra uma quina de poucos milímetros. O corpo todo dela melhorou: 1174 para 1071 defeitos somados.
- **Aprovadas:** 3 da npc34 mudaram, só na linha do ombro. As fotos aprovadas foram trocadas em 22/12/2026, com o ok do dono. As antigas estão em `_Docs/aprovadas/antigas/`.
- Suíte inteira passou. Cópia de antes: `_Copias/bloco_C4/`. Cena nova no estúdio: `espada_cruzada`.

## 98 e 165: golpe no alvo, na npc41 (22/12/2026)

- O corpo que colide vai com o quadril: no soco forte ficava 76 cm para trás, e agora 5. Ninguém entra em ninguém.
- O punho, ou o pé, encosta na pele: 0 a 0,2 cm nos seis golpes, em pessoas de 0,85, 1 e 1,12 de altura. O gancho da npc40 pega no ombro, e o da npc41, no rosto. As armas ainda não miram.
- **Em todos:** o `direto` contava o acerto com o braço já voltando. Agora acerta 0,05 s antes.
- **Tranco do corpo no fim de um golpe:** 8,6 m/s, visto só no `percurso`, com janela. Consertado (5,3). O teste 53 mede a rapidez, mas não reproduz o defeito antigo: depois de mexer em golpe, rodar também `percurso npc41`.
- **Fila:** do bloco C faltam a 119 e a 117. Depois, 116, J, D, E, F.
- Mapa: a npc41 entrou no fim do `mundo.json`. Cópia de antes: `_Copias/bloco_C3/mundo_antes_npc41.json`.
- Teste novo: 53. Cenas novas: `direto_no_rival`, `gancho_no_rival`, `soco_forte_no_rival`.

## 84: mão dada (22/12/2026)

- **Em todos:** `aperto.gd` leva as duas mãos ao mesmo ponto, palma com palma, com os dedos fechados (`outra_mao`, em `pegadas.json`). Distância entre as palmas, parados, andando, correndo e na curva: zero, com pessoas de alturas diferentes.
- Quem é puxado vem a 0,62 m, e não 0,75: de longe, as mãos ficavam na altura do peito.
- Teste novo: 52. Cenas novas no estúdio: `mao_dada`, `mao_puxando`, `de_maos_dadas`, `puxando_correndo`.

## 113: pé no chão nas trocas (22/12/2026)

- **Em todos:** `pisada.gd` prende o pé apoiado enquanto um movimento vira outro. Em 0,4 s de troca, o pé deslizava de 12 a 108 cm. Agora, até 6, e até 15 na mulher que entra em guarda correndo, quase o que a corrida dela já marca sozinha.
- **Virar parado,** que rodava com os pés colados, agora muda um pé de cada vez.
- **Caminho abandonado:** acertar a fase do passo por corpo. Medido, piorava. Nada ficou no projeto.
- **Sobra no vigia:** poucos quadros, a maior parte no soco forte, que é a 165. O "salto ao pousar andando" da lista não é salto: é a passada rápida, com o pé no ar.
- Teste novo: 51. Aprovadas: 0 mudaram. 100 pessoas: 4,4 ms de física. Falta o vigia olhar joelho ao contrário (com a 116).

## 159, 112 e 164: cerca, paredes e mão aberta (22/12/2026)

- **159, na npc40.** Na npc39, correndo a 3,4 m/s, a velocidade caía para 1,5 ao pular a cerca, disparava a 4,5 e saía a 0,5. Na npc40 fica em 3,4 e nunca menos de 3,0. A mão apoiada anda menos de 3 cm, e ela aterrissa já no passo. Causas, em `movimento_novo.md`. Vindo devagar, ela acelera de 1,5 para 2,5 durante o salto.
- **Cambalhota,** na npc40: com a tecla de andar apertada, ela sai andando antes de 1,1 s.
- **112, em todos:** `desvio.gd` recua tronco, braços e pernas que entrariam em parede. Vigia: de 42 achados para 11, e o pior, de 298 quadros para 26. Os que sobram são quase todos no corredor largo, depois de agachar.
- **164, em todos:** a mão aberta de cada corpo, na linha `aberta` de `encaixes.json`. Na npc34, os dedos entravam 14 mm na caixa, e agora 2. No balde, nada entra mais de 4 mm.
- **Pedido do dono no meio do trabalho:** o documento `movimento_novo.md` e a ferramenta `rodar.mjs movimento`. No primeiro uso, ela achou a 165.
- **Mapa:** a npc40 entrou no fim do `mundo.json`. Cópia de antes em `_Copias/bloco_C2/`.
- **Testes novos:** 49 e 50. Aprovadas: 0 mudaram. 100 pessoas: 4,5 ms de física.

## 163: subir degrau baixo andando (22/12/2026)

- Andando, jogador e morador sobem até 0,2 m, sem pular e sem parar. De 0,3 m para cima, só pulando. Só vale para o que não sai do lugar: em caixa e em gente, ninguém sobe.
- O corpo que se vê sobe aos poucos, menos de 5 cm por quadro. Os caminhos dos NPCs também contam com 0,2 m.

## 160: as mãos em cada objeto (22/12/2026)

- **Causa:** um só conjunto de números para mãos de tamanhos diferentes. A ponta dos dedos entrava até 15 mm no cabo, e na npc39 o cabo ficava longe da palma.
- **Agora** cada corpo tem os seus, em `dados/encaixes.json`, achados por `rodar.mjs encaixar npc34 npc39`, e não à mão. Feito para `mulher_p4`, `mulher_p5`, `homem_p5` e `homem_p8`. Os outros corpos seguem com os números comuns.
- **Medido:** os dedos entram até 3,2 mm (npc39, caneca), e quase sempre menos de 2.
- **O que não chegou ao combinado:** na npc39, a palma ainda fica de 16 a 28 mm do cabo, e o polegar entra 4,7 mm na guarda da espada. A mão dela é grande para cabos de 3 cm, e os dedos só dobram em dois pontos, todos juntos. Cabo mais grosso ou mais juntas resolveriam.
- **Balde e caixa:** só fotografados e medidos. Na npc34, os dedos entram 14 mm na caixa e 8,5 mm no balde. Não mexi: usam outra peça, a `Maos`. Virou a 164.
- **Parada e usando a enxada** foram conferidas de perto. Andando e usando os outros, só pelo teste 45.
- **Suíte depois da 160 e da 163:** 48 de 48. Aprovadas: 0 mudaram. Percurso: a npc39 passa em tudo. Vigia: 47 achados, todos dos tipos da 112 e da 113.

## 155: resposta imediata (22/12/2026)

- **Causa principal do soco:** ele só saía ao soltar o botão, porque o jogo esperava para saber se era toque ou soco forte. Agora começa ao apertar, e continuar segurando o troca pelo forte. De 0,12 para 0,02 s.
- **Depois do acerto,** andar, defender e esquivar interrompem a volta do braço, em 0,08 a 0,25 s, conforme o peso do golpe (`solta`, em `golpes.json`). Antes do acerto, o golpe continua.
- **Pedido guardado** vale 0,45 s, e o mais novo apaga o anterior. O combinado era 0,25 s: ver as perguntas.
- **Defendendo, o soco sai,** e a defesa volta se o botão continuar apertado.
- **Agachado, entrar em movimento de pousar** não atrasa mais a postura: de 0,18 para 0,02 s.
- **Fora da luta,** até andar depois de: gesto 0,10 s, largar caixa 0,10, pular 0,25, pegar caixa 0,58, rolar 1,30. Rolar foi para a 159.
- **Teste novo:** 48. Suíte: 48 de 48. Aprovadas: 0 mudaram. Não foi filmado nem jogado: a sensação só o dono confere.

## Bloco B: ferramentas e limpeza (22/12/2026)

- **27:** `rodar.mjs fotos 26 28` tira só essas. `testes/testar.bat`, com clique duplo, roda tudo e abre o resultado em texto.
- **78, era defeito do jogo:** ao fechar ou reabrir com o mapa de caminhos largo ainda em cálculo, a Godot chamava uma função sem nome de uma peça já apagada. Reproduzido em 35 de 48 rodadas com 12 ao mesmo tempo; depois do conserto, 0 em 60.
- **129:** `humano.gd` passou de 495 para 324 linhas (saíram `Passo`, `Estatura` e `ProgressoDaPessoa`), e `modo_editor.gd`, de 449 para 346 (`PessoasDoEditor` e `MiraDoEditor`). Os testes não mudaram.
- **116:** adiada para depois da 155.

## 140: a base serve para outro jogo (22/12/2026)

- `node novo_jogo/criar.mjs "pasta" "Nome"` cria um jogo novo com 114 arquivos da base: chão liso, um homem, uma mulher, uma caixa e um lugar.
- **Provado** por `rodar.mjs novo_jogo`: anda, pega a caixa, o morador obedece e leva, luta, Modo Editor, menu, salvar e voltar. 12 conferências.
- Nenhum script precisou mudar: a separação já existia. O corpo padrão, homem e mulher, conta como base.
- Sobra: a pasta dos modelos ainda se chama `vila_modelos` no jogo novo.

## Bloco A: a área de testes no leste (22/12/2026)

- **122:** oito coisas da natureza saíram do retângulo (x de 8 a 44, z de -14 a 6) e foram para perto. Nada foi apagado.
- **123:** piso claro sem capim, com régua de 1 e de 5 m. É uma linha de `areas_de_teste`, em `voxel.json`.
- **124 a 126:** dez obstáculos novos (`teste_*.tscn`), bonecos de 1,2, 1,7 e 2,1 m, e os lugares Largo e Estreito. A luta agora acerta tudo o que está no grupo `Luta.ALVOS`, e não só gente.
- **127:** 17 placas e "Ir para..." no menu de pausa, só ao rodar pela Godot.
- **128:** `rodar.mjs percurso npc39`. A npc34 e a npc39 passam por todas as estações.
- **Teste novo:** 47. Suíte: 47 de 47. Aprovadas: 0 mudaram.
- **Achado:** ninguém sobe andando nem um degrau de 10 cm. Virou a 163.
- **Fotos:** `28_area_de_testes` e `29_ir_para`, em `_Docs/fotos`.

## 118: a npc39 é o homem padrão (22/12/2026)

- Molde novo `homem`, que cria outros iguais. O molde `masculino` continua o do fazendeiro, porque as pessoas antigas dependem dele.
- Fotos aprovadas da npc37 trocadas pelas da npc39. As antigas e os cinco relatos resolvidos estão em `_Copias/bloco_118/`.

## Perguntas para o dono

- **157, combate:** o dono não quis decidir as três perguntas da 156 (22/12/2026) e pediu o padrão de mercado. A própria 156 responde a 1 e a 2 com fontes; a 3 tem fonte só para a direção importar. Proposta do Claude Code, ainda sem o ok dele: sim para as três, no fim da 157, cada uma ligada por um valor em tabela, para ele comparar jogando.
- **155:** o clique dado no meio de um golpe vale por 0,45 s, e não pelos 0,25 combinados, porque o soco curto leva 0,43 s para acertar: com 0,25, clicar duas vezes bem rápido daria um soco só, e a regra é emendar. Fica assim, ou prefere 0,25? É um número só, `VALIDADE_DO_PEDIDO`, em `luta.gd`. Não segura o trabalho.
