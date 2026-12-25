# Ferramentas que ajudam a IA

O que a IA usa para ver, medir e achar defeito sem depender do olho do dono, e o que ainda vale fazer. Os detalhes de uso estão no começo de cada arquivo.

## Qual usar

| Pergunta | Ferramenta |
|---|---|
| O dono viu algo estranho jogando | Tecla 9 → `_Docs/relatos/`. `rodar.mjs relato` lista; `rodar.mjs relato NOME` refaz a cena de 4 lados |
| O defeito relatado sumiu? | `cena relato=NOME`: repete as teclas gravadas com o código de agora, e mede |
| E se ela fizer isto, aqui, com aquilo na frente? | `cena ARQUIVO.json [npcNN]`: quem, onde, com que objetos e que comandos. Sai a tira e as medidas, sem escrever teste. Formato no começo de `testes/cena.gd` |
| Foi a colisão? | `relato NOME colisoes`: laranja, o que é parado; azul, gente e o que se move |
| Este corpo está bom? | `estudio`: ronda, `amplitude`, `piores`, zona de perto |
| A mão encosta no objeto sem entrar? | `estudio ... vivo mao_graveto` (e `mao_caneca`, `mao_enxada`, `mao_enxada_outra`, `mao_espada`, `mao_flecha`, `mao_machadinha`, `mao_balde`, `mao_caixa`; de duas pessoas, sem medida: `mao_dada`, `mao_puxando`; de golpe em alguém: `direto_no_rival`, `gancho_no_rival`, `soco_forte_no_rival`): oito ângulos de perto e, em milímetros, quanto cada parte da mão falta ou entra. Para consertar um objeto de mão, `encaixar npcNN` |
| A mão, a defesa ou a pista estão certas? | `estudio ... vivo` (também com a caixa, e com graveto, caneca, enxada e espada, na coluna `na_mao`) |
| O punho e os dedos estão certos? | `mao npcNN punho espada`: 8 ângulos, a direita em cima e a esquerda embaixo. Aceita um arquivo com graus, para comparar antes de escolher |
| Os ombros, os pés e os joelhos ficam no lugar ao andar, correr, chutar e agachar? | Teste `54`: compara o `homem_p19` com o `homem_p13`. Corpo novo: trocar o `CORPO`, no começo do arquivo |
| A luta do corpo todo tem tranco, mão no peito ou defesa mole? | Teste `56`, para quem tem o conjunto `homem_luta` |
| A luta, contra alguém? | `estudio npcA npcB vivo` e `soco_curto_no_rival`, `direto_no_rival`, `gancho_de_baixo_no_rival`, `soco_forte_no_rival`, `chute_no_rival`, `leva_soco`, `defende_soco`, `defesa_abre`, `cai`, `levanta`, `esquiva`, `rola`, `guarda_andando`, `guarda_de_lado`. Uns 20 s por cena |
| Subir na mesa, livre ou com alguém em cima? | `estudio npcA npcB vivo mesa` e `mesa_ocupada` |
| Este movimento novo vai ficar natural? | `movimento npcNN NOME`: velocidade, apoios, emendas e avisos. Roteiro: `movimento_novo.md` |
| O que está errado que ninguém viu? | `vigiar`: joga sozinho e mede. Cada achado se refaz com `relato` |
| Os olhos olham para o lado certo? | `estudio npc61=neutra@0.24,0 rosto`: a íris para um lado e para cima, em metades da largura do olho |
| Tirar algo da mesa? | `estudio npcNN vivo mesa_caneca` e `mesa_espada` |
| As mãos na caixa grande | `estudio npcNN vivo mao_caixa_grande` |
| A entrega grande piorou alguém? | `vigiar todas sementes=1,2 minutos=1`: compara com `testes/vigia_antes.json`. Aceita a mudança, repetir com `guardar`. Só joga quem está no mapa. Leva alguns minutos |
| Esta pessoa ainda passa por tudo: cerca, muros, escada, quedas, golpes? | `percurso npcNN`: tiras e o que falhou |
| Estraguei algo já aprovado? | `aprovar comparar` |
| O dono gosta disto? | `gosto.png` e `gosto.md` |
| Trava alguma combinação? | Teste `16` |
| Cada objeto combina com cada estado do corpo? | A prova da base: `node testes/rodar.mjs 97 [npcNN...] [objeto...]`. Mostra uma grade com a letra do que falhou. Sem nome, a pessoa mais nova. Objeto novo entra sozinho |
| Documento ou código envelheceu? | `node testes/conferir_organizacao.mjs` |

## O que cada uma já pagou

- **Vigia (21/12/2026), no primeiro uso:** mãos saltando 38 cm em um quadro ao soltar a defesa; gesto cortado de repente; pernas em disparada ao entrar em guarda correndo (40 m/s, hoje 15); mão e canela dentro de casa e pedra. Daí veio o `Desvio`.
- **Comparar aprovadas:** sem mudar nada, acusou diferença. Era o estúdio: a câmera ainda estava chegando na hora da foto, e os olhos piscavam. Fotos de lado do estúdio, antes desta data, saíram deslocadas até 3 cm.
- **Cena da caixa no estúdio:** a mão segurava a caixa de punho fechado. A foto da pose, sem a caixa, não mostrava.
- **Vigia com a medida do joelho, e a `cena` (22/12/2026):** joelho dobrado ao contrário, até 17 cm, em golpe perto de parede. O vigia achou, a `cena` com e sem o muro provou a causa em segundos, e o teste `50` ficou com a medida.

**Lição:** ferramenta que nunca acusa nada precisa de prova. Estragar algo de propósito e ver se ela aponta.

## O que a pesquisa diz (21/12/2026)

- **[GameDevBench](https://arxiv.org/html/2602.11103):** 333 tarefas de Godot feitas por IA. **[medido]**
  - Dar imagem ajuda: o melhor ganho foi de 41% para 52% das tarefas certas.
  - **Vídeo sozinho costuma ajudar mais que foto parada,** e mais que os dois juntos. As nossas tiras de quadros (`filmar`, `vivo`, `relato`) são o caminho certo; foto única engana.
  - A IA acerta mais em lógica (51%) que em 3D (38%), animação 2D e interface (32 a 33%). É onde medida e foto valem mais.
- **[Relato com a Godot](https://dev.to/abagames/godot-is-well-suited-for-game-development-with-ai-coding-agents-2lcm):** descrever um erro de colisão em texto falhou; ligar o desenho das colisões e mandar a foto resolveu de primeira. **[um caso só]**
- **Servidores MCP para a Godot** ([Beckett](https://forum.godotengine.org/t/beckett-zero-sidecar-mcp-server-for-godot-4-2-the-ai-sees-and-optionally-playtests-your-game/141177), [Godot MCP Runtime](https://github.com/Erodenn/godot-mcp-runtime)): deixam a IA fotografar o jogo aberto, apertar teclas e ler os nós. **Não instalar por agora:** o `rodar.mjs` já faz isso em uma cópia, sem tocar no progresso do dono, e eles mexem no jogo aberto. O que têm a mais é a conversa ao vivo (ideia 1).
- Ninguém mediu quanto registros, repetição de partida ou verificações ajudam a IA.

## O que ainda vale fazer

Em ordem de retorno. Escolha do Claude Code; o dono decide. Entra com a 161 e a 106.

| Nº | Ideia | O que resolve |
|---|---|---|
| 4 | **Folha de comparação de movimentos:** o mesmo movimento de várias fontes, lado a lado | A tarefa 106, o catálogo, e o dono escolhe pelo celular |

