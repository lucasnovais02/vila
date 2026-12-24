# Pesquisa 2: código de outros jogos, lido por dentro

Leitura do código-fonte de projetos que o dono baixou. Feita em dezembro de 2026, sem copiar código. **"Nosso", "hoje" e "falta" valem naquela data:** conferir no código antes de usar. As tarefas 84, 88 e 98 já saíram da lista. A pesquisa na internet está em `pesquisa.md`. O Overgrowth também está lá, na seção "O código do Overgrowth".

**Para quem lê (o Claude):** cada repositório tem as mesmas partes: ficha, mapa dos arquivos, achados e "Para o Vila". Os achados trazem o mecanismo, os números e o caminho do arquivo. "Para o Vila" liga o achado a uma tarefa do `pendencias.md` e diz o que vale trazer. Nada disso foi aprovado pelo dono: é material para propor.

Marcas: **[lido]** abri o arquivo e li o trecho. **[visto]** só o nome, a estrutura ou um trecho curto.

Pasta dos repositórios: `_Arquivo/Arquivo Novo-vindo de fora/Repositorio de referencias/` (só leitura). Abaixo, `REPO/` é essa pasta.

## Situação

| Repositório | Estado |
|---|---|
| Godot4ThirdPersonCombatPrototype | Lido |
| veloren | Lido. As duas cópias são iguais (11.850 arquivos); só um ajuste de configuração do Git difere |
| godot-3d-mannequin | Lido. Pouco útil (Godot 3, básico) |
| godot_voxel | Lido. Útil só se houver terreno editável |
| ALS-Community | Lido. Referência da tarefa 88 |
| Lugaru, Cogito | Descartados pelo dono |

## Por tarefa: o que ler

Letras: A = protótipo de combate, V = Veloren, M = mannequin, G = godot_voxel, L = ALS.

| Tarefa | Achados |
|---|---|
| 84 mão dada e puxar | V13 (socorrer: andar até o outro e agir) |
| 86 regras do combate | A1, A5 a A10 (avançado, para depois), V6, V7, V13 |
| 87 NPC que luta | A4, A12, A13, V11 a V14 |
| 88 movimentação básica | L1 a L8 (principal), V15, V16, A14, A15 |
| 98 golpe procura o alvo | A2, A3 |
| 101 resto do olhar | A11, V12, V15 (olhadela ao acaso), L6 |
| Rotinas dos moradores | V2 a V5, V8, V9 |
| Cooperar (ideia do jogo) | V6, V7, V13 |
| Escala (100 pessoas) | A13, V1, V18 |
| Tombo e queda | L8, L9, V13 |
| Pista e parkour | L10 |
| Visual do chão | G4 |
| Terreno editável (futuro) | G1, G2, G5, G6 |

---

## 1. Godot4ThirdPersonCombatPrototype

### Ficha

- **Caminho:** `REPO/Godot4ThirdPersonCombatPrototype-main/`
- **O que é:** protótipo de luta de espada em terceira pessoa, no estilo Sekiro. Godot 4.3, GDScript, cerca de 190 scripts e 13 mil linhas.
- **Movimentos:** do Mixamo, com o caminho do corpo vindo da animação (addon Mixamo-Root). Misturados em árvores de animação (`animations/blend_trees/*.tres`).
- **IA:** árvores de comportamento do addon beehave, montadas como nós de cena.
- **Organização:** um nó por assunto ("componente"), ligados pelo editor. Guarda bem separado o que é dado (recursos `.tres`) do que é código.
- **Veredito:** melhor referência de **regras de combate** e de **IA de luta** que temos. A animação é mais simples que a nossa (cabeça vira sem pescoço e peito; sem contatos das mãos).

### Mapa dos arquivos (pasta `scripts/`)

| Arquivo | Assunto |
|---|---|
| `resources/damage_attributes.gd` | Ficha de um golpe: dano, desequilíbrio, empurrão |
| `resources/secondary_movement.gd` | Empurrão ou avanço: velocidade, tempo, atrito, direção |
| `miscellaneous/damage_source.gd` | A arma: pode ferir agora? Conta de golpes |
| `components/utility/hitbox_component.gd` | Quem recebe: área que detecta armas |
| `components/combat/interaction/` | O que acontece ao ser atingido: lista de reações em ordem |
| `components/wellbeing/instability_component.gd` | Barra de desequilíbrio (postura) |
| `components/abilities/parry_component.gd` | Aparar: janela de tempo e castigo por apertar sem parar |
| `components/abilities/shield_component.gd` | Defesa: anda mais devagar defendendo |
| `components/abilities/melee_component.gd` | Golpe: recebe avisos da animação |
| `animations/subclasses/melee/melee_animations.gd` | Avisos marcados na linha do tempo do golpe |
| `animations/subclasses/melee/attacks/*.gd` | Cada golpe: onde começa a animação e velocidade |
| `components/combat/dizzy_component.gd` | Tonto: depois da barra cheia, fica aberto para o golpe final |
| `components/combat/backstab_component.gd` | Golpe pelas costas |
| `components/notice_component/*.gd` | Percepção: idle → desconfiado → alerta |
| `entities/enemy.gd` | O inimigo: liga tudo e economiza quando está longe |
| `components/movement/dodge_component.gd` | Esquiva |
| `components/movement/locomotion/*.gd` | Andar pela animação ou pelo código, mais empurrões |
| `components/rotation/head_rotation_component.gd` | Cabeça olha um alvo |
| `systems/lock_on_system.gd` | Mira travada da câmera |
| Cenas `scenes/entities/BaseEnemy.tscn`, `enemies/Swordsman.tscn` | Árvores de comportamento e pesos |

### Achados

**A1. Golpe = ficha de dados separada da animação** [lido]
- `DamageAttributes` (recurso): `health` 10, `hit_instability` 20, `block_instability` 20, `parry_instability` 5, `got_parried_instability` 30, `knockback` (um `SecondaryMovement`).
- Cada golpe da animação manda a sua ficha para a arma no início (`melee_animations.gd`, sinal `damage_attributes`). A arma carrega a ficha do golpe atual.
- Uma ficha diz o que acontece em **cada desfecho**: acertou, foi defendido, foi aparado, quem golpeou foi aparado.
- Diagrama: `REPO/Godot4ThirdPersonCombatPrototype-main/diagrams/DamageAttributes.png`.

**A2. Avisos marcados na linha do tempo do golpe** [lido]
- A animação chama funções em momentos marcados (faixa de chamada de função). Os avisos, em ordem: `receive_prevent_rotation` (para de virar), `receive_secondary_movement` (dá o avanço do golpe), `receive_can_damage` / `receive_cannot_damage` (abre e fecha a **janela de dano**, pode citar quais armas), `receive_can_attack_again` (abre a janela do próximo golpe da sequência), `receive_can_play_animation`, `receive_attack_finished`.
- A partir do avanço, o golpe não pode mais ser cancelado (`_can_stop_attack = false`). Antes dele, defender cancela o golpe.
- Os avisos ficam dentro das animações `.res` (binárias); não dá para ler os tempos.
- Cada golpe tem `trim` (onde começa a animação, ex.: 0,3 s) e `speed` (ex.: 1,5). O golpe "inward_slash" mistura as pernas de uma caminhada para frente durante o golpe (`play_legs`, velocidade 0,8, mistura em 0,3 s).
- Duas cópias de cada golpe (`_play_copy` alterna) para poder repetir o mesmo golpe sem cortar a mistura.

**A3. Um golpe acerta uma vez só** [lido]
- A arma tem um contador `instance`, somado a cada golpe novo (`melee_component.increment_weapon_instance`).
- Quem recebe guarda, por arma, o último `instance` que o acertou (`hitbox_component._successful_hits`). Mesmo número = ignora.
- A área de quem recebe filtra por grupos (só inimigos ferem o jogador e vice-versa) e ignora a própria arma.

**A4. Reações em fila, a primeira que aceita para** [lido]
- `interaction_component.gd`: os filhos são tentados em ordem; o primeiro que devolve verdadeiro encerra.
- Ordem no inimigo base: `Backstab` → `Dizzy` → `Outcomes`.
- `Outcomes` sorteia um desfecho com pesos. Espadachim: acertar 0,4, defender 0,4, aparar 0,2. Inimigo base: só acertar.
- Sem estar em alerta, ou tonto: sempre "acertar".
- Todo desfecho: interrompe a árvore de comportamento, aplica o empurrão do golpe e põe o inimigo em alerta.

**A5. Desfechos** [lido]
- **Acertar** (`hit_interaction_handler.gd`): tira vida, soma `hit_instability`, toca reação.
- **Defender** (`block_interaction_handler.gd`): não tira vida, soma `block_instability`. Depois fica **0,3 s imune** a vida e a desequilíbrio (evita somar duas vezes).
- **Aparar** (`parry_interaction_handler.gd`): soma só `parry_instability` (5) em quem aparou e avisa a arma de quem golpeou. Quem golpeou leva `got_parried_instability` (30). Aparar é a defesa boa: custa pouco a quem apara e muito a quem golpeia.

**A6. Barra de desequilíbrio (postura)** [lido] `instability_component.gd`
- Máximo 50 (padrão do componente; o recurso `WellbeingStats` diz 100).
- Cada desfecho soma. Depois de **5 s sem levar nada**, a barra desce **5 % do máximo por segundo**.
- Barra cheia = sinal `full_instability` = fica **tonto**. Ao sair do tonto, a barra fica em **70 %** do que estava (`come_out_of_full_instability(0.7)`).
- Opção "capped": certas fontes enchem até quase o máximo, sem estourar.

**A7. Tonto e golpe final** [lido] `dizzy_component.gd`
- Tonto por aparar: **2 s** (ou 7 s, se o golpe final não estava "pronto"). Tonto por dano: **3 s**, mais **1,5 s** antes de voltar ao normal.
- Ao ficar tonto: interrompe a IA, é empurrado para trás (velocidade 5, atrito 10). No tonto por aparar, o empurrão é maior quanto mais perto (de 0 a 2 m → velocidade 5 a 0).
- Golpe do jogador em inimigo tonto = morte (`deal_max_damage`). Um sistema global guarda **uma** vítima tonta por vez, e enquanto o golpe final acontece os golpes em outros são ignorados.
- Estrelas sobre a cabeça e uma mira indicam que dá para finalizar.

**A8. Aparar: janela que encolhe se apertar sem parar** [lido] `parry_component.gd`
- Apertar defesa abre a janela de aparar: **0,2 s**.
- Apertar de novo antes de **0,4 s**: janelas de **0,1**, depois **0,05**, depois **nenhuma**.
- Castiga quem aperta sem parar; recompensa o tempo certo.

**A9. Defesa** [lido] `shield_component.gd`
- Defendendo no chão, a velocidade cai para **0,8**.

**A10. Golpe pelas costas** [lido] `backstab_component.gd`
- Vale quando: distância < **1,5 m**, o jogador está atrás do inimigo (ângulo > **125°** da frente dele) e o inimigo está na frente do jogador (< **80°**). Só se o inimigo **não percebe** o jogador.
- Mata de uma vez e vira o inimigo para o lado do jogador.

**A11. Percepção em 5 estados** [lido] `components/notice_component/`
- Estados: `idle` → `getting_suspicious` → `suspicious` → `getting_aggro` → `aggro`.
- Cone de visão: interno **50°**, externo **70°**, distância **10 m**, com raio da cabeça até o alvo (parede tapa).
- No cone interno: alerta na hora. No externo: um valor sobe de 0 a 1; fora dele, desce. Passo de **0,15 a 3 por segundo**, maior quanto mais perto e mais de frente (média de distância e ângulo, por uma curva).
- Desconfiado: vai até o último lugar onde viu, "olha em volta" e volta ao normal. Se o alvo está longe (> 80 % da distância), espera **2 s** antes de poder ficar em alerta.
- Em alerta, desiste depois de **20 s** sem ver.
- Ser atingido põe em alerta na hora.
- Um triângulo sobre a cabeça mostra o estado (amarelo desconfiado, vermelho alerta), com um indicador na borda da tela se fora da câmera.

**A12. IA do espadachim (árvore de comportamento)** [lido] `scenes/entities/enemies/Swordsman.tscn`
- Topo, em ordem de prioridade: `Dizzy` (parado) → `GotHit` (vira para o alvo, para, espera, limpa) → `Suspicious` → `Aggro` → `Patrol` → `Idle`.
- Dentro de `Aggro`:
  1. Sempre: vira para o alvo e trava a mira (decorador "sempre falha", então segue para o resto).
  2. `Attack`: se pode atacar, alvo a menos de **2,5 m** e o percebe → para e sorteia **um, dois ou três golpes** seguidos. Entre golpes da sequência, **0,8 s**. Cada golpe sorteia entre dois (pesos 0,5/0,5). Espera acabar.
  3. `ParriedHit`: se o golpe dele foi aparado, libera atacar de novo.
  4. `StayOrChase`:
     - Alvo inalcançável → anda de lado (esquerda ou direita) devagar por 2 s.
     - Alvo a menos de 2,5 m → para **1 s**, depois **anda de lado** (velocidade da animação 0,5) e só libera atacar depois de **2 s**.
     - Alvo longe e alcançável → espera **2 s** antes de perseguir, depois corre (velocidade 3).
     - Perdeu o alvo → vai até a última posição.
- Ou seja: o inimigo **circula de lado** entre ataques; não fica colado batendo.
- O quadro-negro (`blackboard`) guarda o estado em chaves de texto: `can_attack`, `target_dist`, `perceives_player`, `dizzy`, `got_hit`, `parried_hit`, `notice_state`, `move_speed`, `input_direction`, `locomotion_strategy`. Os nós da árvore só leem e escrevem essas chaves. `enemy.gd` traduz as chaves para os componentes a cada quadro.

**A13. Economia para muitos inimigos** [lido] `entities/enemy.gd`
- Fora da tela: troca o andar pela animação por andar por código e trava a troca.
- Parado e sem alerta por **5 s**: desliga a árvore de comportamento inteira.
- Caminho de navegação recalculado a cada **20 quadros**, com começo sorteado para não calcularem todos no mesmo quadro.

**A14. Andar pela animação ou pelo código** [lido] `components/movement/locomotion/`
- Duas estratégias trocáveis: `root_motion` (o corpo anda o que a animação anda) e `programmatic` (o código dá a velocidade).
- Tonto, golpe final e aproximação usam a animação; perseguir usa o código.
- Por cima de qualquer uma, um **movimento secundário**: velocidade inicial que cai pelo atrito por segundo, com tempo máximo. Serve para empurrão e para o avanço do golpe. Só age no chão.

**A15. Esquiva** [lido] `dodge_component.gd`
- Força **7** na direção do movimento (×1,2). Sem direção e com mira travada: para trás. Sem nada: para frente.
- Dura **0,2 s**. Aceita o próximo aperto depois de **0,3 s**. Pode esquivar de novo depois de **0,8 s**.
- Apertar no ar guarda o pedido; vale se pousar em até **0,1 s**.

**A16. Cabeça e mira** [lido]
- `head_rotation_component.gd`: um alvo invisível persegue o ponto a olhar (**2 % por quadro**); só o osso da cabeça gira, com força até **0,8**. Mais simples que o nosso `Olhar`.
- `lock_on_system.gd`: escolhe o alvo mais perto do **centro da tela**; troca para a esquerda ou direita pelo mouse; solta a mais de **25 m**.

### Para o Vila

Comparação com o que já temos: `scripts/pessoas/luta.gd`, `vida.gd`, `dados/golpes.json` (ritmo, acerta_em, distancia, alcance, dano, empurra, reacao, depois, parada). Nosso golpe acerta num instante só (`acerta_em`); não há desequilíbrio, aparar, percepção nem sorteio de desfechos.

| Achado | Tarefa | Proposta |
|---|---|---|
| A1, A5 | 86 (regras do combate) | Pôr em `golpes.json` o que cada desfecho causa: dano, desequilíbrio ao acertar, ao defender, ao aparar. Uma linha por golpe, como já é |
| A6, A7 | 86 | Barra de desequilíbrio ao lado da vida (`vida.gd`). Barra cheia = tonto por alguns segundos, aberto a golpe forte. Os números (5 s, 5 %/s, 70 %) iriam para uma tabela |
| A8 | 86, 102 (defesa nova) | Aparar = defender no tempo certo, com janela que encolhe se apertar sem parar. Combina com o hitstop que já temos |
| A2 | 98 (golpe procura o alvo) | Trocar o instante único `acerta_em` por uma janela de/até, e marcar até quando o golpe pode ser cancelado e quando o próximo da sequência pode entrar. Tudo em `golpes.json`, sem faixa dentro da animação |
| A3 | 98 | Contador por golpe para acertar só uma vez, quando a janela virar intervalo |
| A4, A12 | 87 (NPC que luta) | IA com prioridades fixas: tonto → apanhou → desconfiado → luta → rotina. Na luta: atacar perto (sequência sorteada de 1 a 3), senão **andar de lado** e esperar, senão perseguir. Os pesos de defender/aparar/apanhar por pessoa iriam para `npcs.json` (um lutador experiente defende mais) |
| A11 | 87, 101 (olhar) | Percepção por cone com valor que sobe e desce. Nosso `Atencao`/`Olhar` já tem o sensor; falta o "desconfiado" e o raio que a parede tapa |
| A10 | 86 | Golpe pelas costas com os três números (1,5 m, 125°, 80°). Já temos `pelas_costas` em `luta.gd`; comparar critérios |
| A13 | escala (100 pessoas) | Desligar a decisão de quem está parado e longe; espalhar cálculos caros por quadros diferentes. Vale para as rotinas de hoje |
| A14 | 88 (movimentação) | Nosso `leva`/`levam` já é andar pela animação. O "movimento secundário" (velocidade que cai pelo atrito) é um jeito simples de empurrão e avanço de golpe |
| A15 | 88 | Esquiva com os tempos acima, se o dono quiser esquiva |

**Não trazer:** o addon beehave (árvore em nós de cena é difícil de ler em texto e de pôr em tabela; uma lista de prioridades em código ou tabela resolve), a mira travada (nossa câmera é isométrica) e a cabeça simples (a nossa é melhor).

**Decisão do dono:** desequilíbrio e tontura, aparar e golpe pelas costas são do **combate avançado**: entram depois do básico (`regras_do_jogo.md`, Combate).

---

## 2. Veloren

### Ficha

- **Caminho:** `REPO/veloren/veloren-master/veloren-master/` (a outra cópia, `veloren-master pelo GitHub`, é igual).
- **O que é:** RPG de voxel, mundo aberto, multijogador. Rust. Cerca de 11.850 arquivos; o código lido é uma fração.
- **Partes que importam para nós:**
  - `rtsim/` — "simulação em tempo real": a vida dos moradores no mundo inteiro, mesmo longe do jogador.
  - `server/agent/` e `server/src/sys/agent/` — a inteligência de perto: percepção, luta, fuga, socorro.
  - `voxygen/anim/` — animação **toda por fórmulas**, sem arquivos de animação.
  - `world/src/site/` — geração de vilas.
- **Veredito:** a melhor referência para **a ideia do Vila** (cooperar com os moradores): relações que mudam com o que se faz, socorro a quem caiu, rotina por profissão e hora. Para animação, é um modelo diferente do nosso (fórmulas em vez de Mixamo), mas com truques que servem.

### Mapa dos arquivos

| Arquivo | Assunto |
|---|---|
| `rtsim/src/lib.rs` | A filosofia do rtsim (vale ler o comentário inicial inteiro) |
| `rtsim/src/ai/mod.rs` | A linguagem das ações: `choose`, `then`, `repeat`, `stop_if`, `interrupt_with`, prioridades |
| `rtsim/src/rule/npc_ai/mod.rs` | Rotinas: `villager`, `socialize`, `humanoid`, `think`, reação a eventos |
| `rtsim/src/rule/npc_ai/dialogue.rs` | Conversas |
| `rtsim/src/data/sentiment.rs` | O que cada um sente por cada outro |
| `rtsim/src/rule/simulate_npcs.rs` | Eventos que mudam sentimentos; andar dos que estão longe |
| `rtsim/src/rule/report.rs` | Notícias: morte e roubo viram relatos para quem estava perto |
| `common/src/rtsim.rs` | Personalidade (cinco traços) |
| `common/src/comp/agent.rs` | Percepção (`Awareness`), temperamento (`Psyche`) |
| `server/agent/src/consts.rs` | Números da inteligência |
| `server/src/sys/agent/behavior_tree/mod.rs` | Ordem das decisões de perto |
| `server/agent/src/action_nodes.rs` | Gritar, fugir, seguir sons, escolher alvo, defender |
| `server/agent/src/util.rs` | Quando desistir de perseguir |
| `server/agent/src/attack.rs` | Táticas por arma e por bicho (9 mil linhas; não lido) |
| `voxygen/anim/src/character/*.rs` | 34 animações por fórmula (correr, ficar parado, falar, sentar...) |
| `voxygen/src/scene/figure/mod.rs` | Ritmo do passo e economia de quem está longe |
| `world/src/site/mod.rs` | `generate_city`: monta a vila |

### Achados — vida dos moradores (rtsim)

**V1. Duas resoluções de simulação** [lido] `rtsim/src/lib.rs`, `rule/npc_ai/mod.rs`
- Cada morador está "carregado" (perto, com corpo e física) ou "simulado" (longe, só um ponto andando em linha reta: `simulate_npcs.rs`, `NpcActivity::Goto`).
- A decisão dos simulados roda **1 vez a cada 10 quadros** (`SIMULATED_TICK_SKIP`), com começo espalhado pelo número de cada um. Os carregados decidem todo quadro.
- Regra da casa: todo código tem que funcionar com intervalos variáveis, e cálculo caro se espalha por vários quadros.
- Regra da casa: **não confiar** que algo de um quadro vale no seguinte (o outro pode ter sumido, mudado de profissão, estar longe). Toda relação pode estar quebrada.
- Regra da casa: regras simples que se somam; desligar uma não pode quebrar o resto; amortecer para evitar que algo cresça sem freio.

**V2. Ações que se encaixam, com prioridade** [lido] `rtsim/src/ai/mod.rs`
- Uma rotina é uma ação feita de peças: `a.then(b)`, `a.repeat()`, `a.stop_if(condição)`, `a.interrupt_with(...)`, `now(...)` (decide na hora de começar), `just(...)` (faz uma vez), `finish()`, `seq(lista)`.
- `choose`: a cada quadro propõe ações com prioridade **casual**, **important** ou **urgent**. A ação em curso só é interrompida por uma **mais urgente**. Ou seja, o morador se compromete com o que começou.
- Exemplo do próprio código: em perigo → urgente lutar; com fome → importante comer; senão → casual ficar à toa.
- Cada ação tem um "rótulo" (`debug`) para mostrar o que a pessoa está fazendo.

**V3. A rotina do morador** [lido] `fn villager`, `rule/npc_ai/mod.rs`
- Propostas a cada decisão (a mais prioritária vence; entre iguais, a primeira):
  1. **Mudar de casa** (importante): se a vila tem mais de **1,5 morador por casa**, de vez em quando vai para a vila mais próxima menos cheia, avisando em voz alta.
  2. **Escuro** (importante, menos guardas): avisa, vai a uma casa sorteada, fica "socializando" lá até clarear, avisa que amanheceu.
  3. **Chuva** (importante, menos guardas): igual, até parar de chover.
  4. **Diversão** (casual, menos guardas e cozinheiros): à noitinha, em dia de folga (**1 a cada 6 dias**) ou por acaso (**5 %**). Sorteia arena (senta, torce 30 %, dança 15 %, por 100–300 s) ou taverna.
  5. **Trabalho por profissão** (casual, **80 %** de chance de propor): herbalista vai à floresta e colhe 10–30 s; fazendeiro vai à roça 30–120 s; caçador avisa e caça 30–60 s; guarda patrulha entre praças (e às vezes solta um pensamento em voz alta); comerciante anuncia, às vezes para alguém a menos de 8 m (30 %), por 60 s; cozinheiro vai ao balcão da taverna.
  6. **Nada a fazer** (casual): vai a uma praça e socializa **30–90 s**.
- Velocidades por intenção: 0,4 patrulha, 0,5 normal, 0,65 voltando para casa, 0,75 caçador saindo.

**V4. Socializar** [lido] `fn socialize`
- Só quem está perto do jogador, e não se a pessoa é **introvertida**.
- De tempos em tempos (um relógio com intervalo sorteado): **15 %** dança por 6 s; senão, conversa fiada com alguém a menos de **8 m** e depois fica parado 4 s.

**V5. Quem decide o quê** [lido] `fn humanoid`, `fn think`
- Ordem: montado/pilotando → **emprego atual** (contratado pelo jogador, escoltado numa missão) como importante → profissão (aventureiro, pirata, morador com casa, sem-teto à toa) como casual.
- Por cima de tudo, `interrupt_with(react_to_events)`: caixa de entrada (recados, relatos), inimigo a menos de **24 m**, prazos de missão.

**V6. Sentimentos entre pessoas** [lido] `rtsim/src/data/sentiment.rs`
- Cada morador guarda, para cada pessoa ou facção, um número de **-1 a +1**. Até **128** lembranças por morador, **1024** por facção; ao passar, esquece as mais fracas.
- Faixas com nome e efeito descrito no código:
  - +0,1 positivo (informa mais, negocia melhor); +0,3 aliado (ajuda, cumprimenta); +0,6 amigo (pode virar companheiro); +0,8 herói (protege a qualquer custo).
  - -0,1 negativo; -0,3 rival (recusa negócio, evita, insulta, sem violência); -0,6 inimigo (confronta, pode atacar); -0,8 vilão (caça e junta outros).
- **Volta ao neutro com o tempo,** mais devagar quanto mais forte: positivo ~26 min, aliado ~3,4 h, amigo ~21 h, herói ~47 h.
- Cada mudança tem um **teto**: por exemplo, apanhar soma -0,1 mas sozinho nunca passa de "inimigo".

**V7. O que muda os sentimentos** [lido] `simulate_npcs.rs`, `rule/npc_ai/mod.rs`
- Levou dano de alguém: **-0,1** (teto inimigo). Foi curado por alguém: **+0,05** (teto positivo).
- **Foi socorrido** quando estava caído: diz "obrigado" e **+0,3** (teto amigo).
- Viu uma morte: se o morto era inimigo dele, gosta do matador **+0,25**; senão, **-0,75** (teto vilão). Fala uma frase conforme o caso.
- Soube de roubo **na própria vila**: **-0,2** contra o ladrão (teto inimigo). O fazendeiro tem frase própria se roubaram planta.
- A conversa muda de tom: aliado é tratado de um jeito, rival de outro (`dialogue.rs`).

**V8. Notícias** [lido] `rtsim/src/rule/report.rs`
- Morte e roubo viram um **relato** com hora. Vai para a caixa de entrada de quem estava a menos de **32 m** (morte) ou **24 m** (roubo).
- Cada morador lembra quais relatos já conhece e só reage se o relato é recente.

**V9. Personalidade** [lido] `common/src/rtsim.rs`
- Cinco números de 0 a 255: abertura, responsabilidade, extroversão, amabilidade, nervosismo. Sorteados com tendência ao meio (soma de três sorteios).
- Traços derivados por faixas: introvertido, aventureiro (aberto e calmo), fofoqueiro, preocupado, solitário etc.
- Versões "boa" e "má" do sorteio: o mau tem amabilidade e responsabilidade baixas.

**V10. Geração da vila** [visto] `world/src/site/mod.rs`, `generate_city`
- Começa com uma praça. Repete muitas vezes: sorteia um tipo de lote com pesos (casa 64, roça 25, doca 15, taverna 15, torre de guarda 5, oficina 5, celeiro 5), com mínimos e limites, e tenta encaixar **à beira de uma estrada**. Quando não cabe, abre outra praça com estradas.
- Os lotes guardam o que a rotina precisa: casas, praças, balcão da taverna, lugares da arena.

### Achados — inteligência de perto (server/agent)

**V11. Ordem das decisões** [lido] `server/src/sys/agent/behavior_tree/mod.rs`
- Raiz, em ordem; o primeiro que "resolve" encerra: planando → queda perigosa → pegando fogo → **foi atacado** → ouviu sons ou dano → conversa e troca → tem alvo? (árvore do alvo) senão (árvore à toa).
- Árvore do alvo: atualiza última posição vista → solta alvo morto → percepção → procura onde viu por último se não está alerta → luta se hostil e atento → **socorre aliado caído** → animal de estimação → pega objetos → à toa.
- Árvore à toa: ações do rtsim (a rotina V3) e eventos com hora.

**V12. Percepção** [lido] `common/src/comp/agent.rs`, `behavior_tree/mod.rs`
- Um número de 0 a 1 com estados: desatento < 0,1 ≤ baixo < 0,3 ≤ médio < 0,6 ≤ alto < 1 = alerta.
- Vendo o alvo: **+1,75 por segundo**. Sentindo bem perto sem ver: +0,25. Senão: **-0,05 por segundo**. Levou golpe: **+1** na hora.
- Voltou a desatento: solta o alvo.
- Temperamento (`Psyche`): distância de ver, de ouvir, de atacar, quanto vagueia, e **vida abaixo da qual foge**. Humano: foge com **40 %** da vida; anão e orc com 30 %; javali 10 %; porco 50 %.

**V13. Fugir, gritar, socorrer** [lido] `behavior_tree/mod.rs` (`do_combat`), `action_nodes.rs`
- Abaixo da vida de fuga: grita (morador diz "socorro, estou sendo atacado" e solta um **grito que se ouve a 13 m**), foge por **3 s** e depois desiste do alvo. Se o atacante está a menos de 20 m, foge dele; senão, para um ponto sorteado.
- **Caído** (rastejando): tenta levantar, foge 5 vezes mais tempo, e **fica parado se alguém está ajudando**.
- Quem ouve um som ameaçador (grito, ou som forte) a menos de 35 m: **guardas e inimigos vão até lá**; os outros moradores **fogem** do som.
- **Socorro:** se o alvo é um aliado caído, ninguém mais está socorrendo e ele está perto, anda até ele e faz a ação "ajudar a levantar". Moradores socorrem moradores e o jogador.
- Defender: escolhe como alvo **quem está atacando** alguém que ele defende — da mesma espécie e amigável, ou, se é guarda, qualquer morador. Ataca na hora, sem aviso.
- Alvo morto: o morador diz uma frase de alívio.
- Troca de alvo a cada 10 s se aparecer alguém mais perigoso; quem bateu por último ganha prioridade.

**V14. Desistir de perseguir** [lido] `server/agent/src/util.rs`
- Compara duas notas. Continuar: (agressividade × 100) / (distância² × vida do alvo). Deixar escapar: (distância de casa² / vida própria) × tempo desde que apanhou × 0,005.
- Longe de casa, ferido e há tempo sem apanhar → desiste. Alvo perto e fraco → continua.

### Achados — animação por fórmulas (voxygen)

**V15. Cada pose é uma conta** [lido] `voxygen/anim/src/character/run.rs`
- Cada osso (cabeça, peito, cinto, calção, mãos, pés...) recebe posição e giro de senos e cossenos.
- O tamanho do balanço cresce com a raiz da velocidade (`speednorm = velocidade^0,5 × 0,3`).
- **Inclinar na curva:** compara a direção de agora com a do quadro anterior (até 0,2 rad); a diferença inclina cabeça, peito, cinto e calção em pesos diferentes.
- **Impacto:** a velocidade vertical (até -8) dobra o peito para frente ao pousar.
- Andar de lado e de costas têm contas próprias (o lado sai do produto da direção com a velocidade). De costas, o passo é mais rápido (2,6 em vez de 1,6).
- **Olhadela ao acaso:** a cabeça muda de direção a cada ~18 s, para um valor "sorteado" pela hora arredondada (seno de número grande). Barato e sem estado.
- Dois "ruídos" (senos de frequência 11 e 19) dão um tremor leve na mochila.

**V16. O passo acompanha a distância, não o tempo** [lido] `voxygen/src/scene/figure/mod.rs`
- A fase do passo soma, a cada quadro, `velocidade^0,65 × 2,95` (humanos). Explicação no código: a perna é um pêndulo; correndo mais, a passada **aumenta mais do que a frequência**.
- Parado: a fase volta a zero.
- A velocidade usada é uma média suavizada (`0,1^dt`).

**V17. Trocar de pose é perseguir** [lido] `voxygen/src/scene/figure/mod.rs`
- Cada estado calcula a pose-alvo; o esqueleto anda até ela uma fração `15 × dt` por quadro. Não há transições desenhadas: qualquer troca fica suave.

**V18. Economia de animação pela distância** [lido] `voxygen/src/scene/figure/mod.rs`
- Até ~100 m, atualiza todo quadro. Mais longe, pula quadros: cada vez mais conforme a distância (raiz quarta da distância²).

### Para o Vila

Comparação com o que já temos: rotinas em `scripts/rotinas/` (passear, ajudar, chamar_ajuda, tentar_erguer, levar, seguir, recado...), relógio e céu (`scripts/mundo/ceu.gd`), `Atencao`/`Olhar`, `Tombo` e `Vida`. Não há sentimentos, personalidade, profissões nem rotina por hora.

| Achado | Tarefa | Proposta |
|---|---|---|
| V6, V7 | ideia central do jogo (cooperar) | **Sentimento de cada morador por cada pessoa,** de -1 a +1, com faixas e teto por motivo, voltando ao neutro com o tempo. Os motivos e valores numa tabela (`dados/`). É o que liga "ajudar" a "ser ajudado depois" |
| V13, V7 | 87 (NPC que luta), 84 | **Socorrer quem caiu** e ganhar amizade por isso; caído fica parado enquanto é ajudado. Já temos `Tombo` e `tentar_erguer`: falta o "ajudar a levantar" e o ganho de amizade |
| V13 | 87, 86 | **Gritar por socorro:** morador fraco grita; guardas e quem é valente vão até o grito; os outros fogem. Fugir com 40 % da vida (número por pessoa, em `npcs.json`) |
| V13 | 87 | Defender quem está apanhando: alvo = quem está batendo num amigo. Junto com A12 do protótipo (o como lutar), dá a tarefa 87 inteira |
| V12 | 87, 101 | Percepção como número de 0 a 1 com subida e descida por segundo. Casa com A11 do protótipo; escolher um dos dois modelos |
| V14 | 87 | Desistir de perseguir com a conta de duas notas, quando houver inimigos |
| V2, V5 | rotinas | Prioridade casual / importante / urgente, e **só interrompe o que é mais urgente.** Ver se `Rotina` e `Cabeca` já fazem isso; se não, é a peça que falta para as rotinas crescerem |
| V3 | rotinas, vila definitiva | Rotina do dia por profissão e hora: noite e chuva → para casa; folga → diversão; senão trabalho; sem nada → praça. A lista e os tempos numa tabela por profissão |
| V4, V9 | rotinas, `fala.gd` | Socializar perto: conversa fiada com alguém a menos de 8 m, às vezes outra coisa. Personalidade simples por pessoa (introvertido não puxa conversa) |
| V8 | futuro | Notícias para quem estava perto, se houver roubo ou morte |
| V1, V18 | escala (100 pessoas) | Quem está longe decide 1 a cada 10 quadros, começo espalhado; animação de quem está longe atualiza menos. Vale testar com `medir` |
| V15 | 88, 101 | Inclinar o corpo na curva e no pouso, por cima do Mixamo. Olhadela ao acaso sem estado. Pequenos e baratos |
| V16 | 88 | Ritmo do passo pela distância andada (`velocidade^0,65`), para o pé não escorregar quando a velocidade muda |
| V17 | movimentos | Já misturamos com a Godot; guardar a ideia para poses feitas por código (mãos, punho) |
| V10 | vila definitiva | Gerar ou arrumar a vila por lotes com pesos à beira da estrada, partindo da praça. Só quando o dono pedir a vila definitiva |

**Não trazer:** a animação toda por fórmulas (o dono escolheu Mixamo e as peças), as táticas por arma de `attack.rs`, o multijogador e as facções grandes (por enquanto).

**Decisão do dono:** sim, os moradores vão lembrar do que o jogador fez. Fica para depois do movimento (tarefa 103).

---

## 3. godot-3d-mannequin (Open 3D Mannequin, da GDQuest)

### Ficha

- **Caminho:** `REPO/godot-3d-mannequin-master/godot-3d-mannequin-master/godot/` (há também uma versão em C#, `godot-csharp/`).
- **O que é:** boneco e controle de personagem em terceira pessoa, de material de curso. **Godot 3.2** (código antigo para a nossa 4.8). GDScript, 21 scripts, 747 linhas.
- **Modelo:** `assets/3d/mannequiny/mannequiny-0.3.0.glb`, com 5 animações: `idle`, `walk`, `run`, `air_jump`, `air_land`.
- **Veredito:** pouco para o Vila. Faz o básico que já temos, de um jeito mais simples. Leitura completa: [lido].

### Achados

**M1. Máquina de estados em nós** `src/Main/StateMachine/StateMachine.gd`, `State.gd`
- Cada estado é um nó com `enter(msg)`, `exit()`, `physics_process`, `unhandled_input`. Troca por caminho: `transition_to("Move/Air", {velocity = ...})`.
- Estados filhos chamam o pai (`_parent.physics_process`): `Move` faz o movimento comum; `Idle`, `Run`, `Air` só decidem a troca.

**M2. Movimento** `src/Player/States/Move.gd`
- Direção relativa à câmera; gira o corpo para a direção com `interpolate_with` (fator 10 × delta). Velocidade 10 (máx. 12), gravidade -80, pulo 25.

**M3. Animação** `src/Player/Mannequiny.gd`
- Uma `AnimationTree` com máquina de estados (`travel("idle" | "move_ground" | "jump" | "land")`); andar e correr misturados pela velocidade (`blend_position`).

**M4. Extras** `src/Player/States/Extensions/Zip.gd`, `Hang.gd`; `src/Debug/DebugPanel.gd`
- Gancho: voa até o ponto mirado sem gravidade; ao bater, se o botão está apertado, fica pendurado.
- Painel de depuração (TAB) que mostra propriedades de objetos enquanto o jogo roda.

**M5. Como o boneco foi animado** (README)
- Sem esqueleto de controles fixo: o animador cria um controle temporário no Blender para cada animação (addon Rig on the Fly, ideia da palestra "Animating Quill", GDC 2018), anima e "assa". Não muda nada para nós, que usamos Mixamo.

### Para o Vila

| Achado | Tarefa | Proposta |
|---|---|---|
| M4 (painel) | depuração | O nosso 6 já mostra desenhos. Um painel de números (velocidade, estado, rotina, sentimento) seria um complemento barato, se o dono quiser |
| M1 | — | Nada a trazer: nossas peças (`Pernas`, `Luta`, `Manobra`) já separam os estados |

**Não trazer:** o resto. É mais simples que o que já temos, e é Godot 3.

---

## 4. godot_voxel (Voxel Tools, de Zylann)

### Ficha

- **Caminho:** `REPO/godot_voxel-master/`
- **O que é:** extensão em C++ para Godot 4 que faz **terreno de voxel**: editável no jogo, infinito por pedaços, em cubos (tipo Minecraft) ou liso. Versão 1.7.1 em desenvolvimento.
- **Duas formas de usar** (`doc/source/getting_the_module.md`): **módulo**, que exige uma Godot compilada à parte, ou **GDExtension**, que funciona com a Godot oficial **4.4.1 ou mais nova**. A segunda é mais recente e menos testada. Não verifiquei se já existe versão para a 4.8.
- **O que foi lido:** a documentação em `doc/source/` (escrita para pessoas, boa) e um trecho do código da sombra nos cantos. O C++ não foi lido inteiro.
- **Veredito:** é a ferramenta certa **se** o Vila tiver um dia terreno que se cava, constrói ou destrói. Hoje o nosso chão é um modelo gerado por `gerar_modelos.mjs` (plano, com cubos iguais unidos em retângulos) e não precisa disso. Algumas ideias servem já.

### Mapa dos arquivos

| Arquivo | Assunto |
|---|---|
| `doc/source/overview.md` | Conceitos: gerador, armazenamento, malha, terreno, visor |
| `doc/source/blocky_terrain.md` | Terreno de cubos: biblioteca de modelos, transparência, rotações, nomes e números, colisão simples |
| `doc/source/performance.md` | Linhas de execução, colisão lenta, como editar rápido |
| `doc/source/navigation.md` | Caminhos para NPCs em terreno de voxel |
| `doc/source/instancing.md` | Espalhar grama, pedras e árvores |
| `doc/source/streams.md`, `multiplayer.md`, `smooth_terrain.md`, `generators.md` | Salvar, rede, terreno liso, geradores (não lidos a fundo) |
| `meshers/blocky/voxel_mesher_blocky.cpp` | Malha de cubos e sombra nos cantos |
| `project/` | Projeto de teste |

### Achados

**G1. As peças** [lido] `overview.md`
- **Gerador** (de onde vêm os voxels: plano, ruído, grafo, script), **armazenamento** (grade com canais: tipo, distância à superfície, cor), **disco** (salva só os pedaços mudados), **malha** (transforma voxels em polígonos), **terreno** (carrega e descarrega pedaços de 16×16×16 em volta de um **visor**, normalmente a câmera).
- Um canal todo igual (o céu, por exemplo) não ocupa memória: guarda só o valor.

**G2. Terreno de cubos** [lido] `blocky_terrain.md`
- Uma **biblioteca de modelos**: cada número é um tipo (0 = ar), até 65.536. Cada modelo pode ser cubo com texturas por face ou uma malha qualquer de 1×1×1 (origem no canto de baixo; só as faces nas bordas do cubo são escondidas quando encostam em outro).
- Esconde as faces encostadas, mas **não junta** faces iguais em retângulos (nós juntamos no chão).
- Recomenda um atlas de texturas e poucos materiais, para desenhar com poucas chamadas.
- "Tick" ao acaso: escolhe voxels ao acaso de tempos em tempos, para coisas como planta crescendo.

**G3. Nome manda, número é de cada mundo** [lido] `blocky_terrain.md`, "Model names and numerical IDs"
- No modo de tipos, o que identifica um bloco é o **nome com estados**, como `botao[direcao=cima,apertado=sim]`. O número é gerado e vale só dentro de um mundo salvo, com uma tabela nome↔número guardada junto.
- Motivo: numerar à mão dá erro e quebra quando se acrescentam tipos.

**G4. Sombra nos cantos assada na cor** [lido] `meshers/blocky/voxel_mesher_blocky.cpp`, perto da linha 330
- Para cada vértice, olha os cantos e quinas vizinhos ocupados; escurece a cor do vértice conforme quantos há e a distância ao canto. Força ajustável (`occlusion_darkness`, dividida por 3).
- Resultado: quinas internas mais escuras, sem custo de luz em tempo real.

**G5. Colisão** [lido] `performance.md`, `blocky_terrain.md`
- Colisão por malha de cada pedaço é **3 a 5 vezes mais cara de criar** que a própria malha, e só pode ser criada no fio principal da Godot: o módulo espalha a criação por vários quadros.
- Alternativa: `VoxelBoxMover`, colisão de caixa tipo Minecraft, muito rápida, sem atravessar paredes.
- Objetos rápidos podem atravessar malhas finas: limitar velocidade ou usar raios.

**G6. Caminhos para NPCs** [lido] `navigation.md`
- Não há solução pronta para terreno que muda. Opções: busca na grade (`VoxelAStarGrid3D`, só para personagem de 1×2 voxels), pontos espalhados ligados com `AStar3D`, ou malha de navegação da Godot (refazer em tempo real trava; ramo experimental parado).

**G7. Espalhar natureza** [lido] `instancing.md`
- `VoxelInstancer`: muitas cópias da mesma malha (grama, pedra) em cima da superfície, com colisão opcional. Para cenas inteiras é lento, e **não serve para casas e vilas**.
- Dica: grama some aos poucos pela distância, com um sombreador, e o chão tem cor parecida.

**G8. GDScript é lento para laços em voxels** [lido] `performance.md`
- Laços 3D em GDScript não escalam. Usar GDScript só para ligar as peças e deixar o trabalho pesado no C++. Percorrer na ordem z, x, y (a ordem da memória).

### Para o Vila

| Achado | Tarefa | Proposta |
|---|---|---|
| G4 | visual do chão e do cenário | Escurecer as quinas internas na cor dos vértices, em `gerar_modelos.mjs`. Barato e dá volume ao estilo voxel. Só com aprovação do dono, porque muda o visual |
| G3 | tabelas | Nossa regra ("número é fixo e nunca reaproveitado") já evita o problema. Se um dia houver blocos com estados, identificar pelo nome, como aqui |
| G5, G6 | futuro: terreno editável | Se o terreno mudar no jogo, a colisão e os caminhos dos NPCs são a parte difícil. Hoje a `Passagem` e a navegação da Godot servem |
| G7 | cenário | Para muitas plantas iguais, cópias da mesma malha (MultiMesh da Godot). Não precisa do módulo |
| G1, G2 | futuro: terreno editável | Se o dono quiser cavar ou construir, este módulo é o caminho, em vez de fazer do zero. Antes, conferir se a versão GDExtension já roda na Godot 4.8 |

**Não trazer agora:** o módulo em si. Ele exige um terreno de voxel que o Vila ainda não tem e poderia prender a versão da Godot.

**Dúvida para o dono, quando for a hora:** o mapa vai ter chão que se cava, constrói ou destrói? Se sim, este é o repositório a reler.

---

## 5. ALS-Community (Advanced Locomotion System V4, versão da comunidade)

### Ficha

- **Caminho:** `REPO/ALS-Community-main/`
- **O que é:** o sistema de movimentação mais copiado da Unreal, reescrito em C++ para a Unreal 5. Andar, correr, disparar, agachar, girar no lugar, pés presos ao chão, subir em beirada, boneco de pano e levantar.
- **O que dá para ler:** o C++ em `Source/ALSV4_CPP/` (cerca de 4.700 linhas). As animações, curvas e tabelas ficam em `Content/` (arquivos `.uasset` binários): os **tempos e curvas exatos não dá para ler**, só a lógica e os números do código.
- **Veredito:** a referência certa para a **tarefa 88** (o que falta na movimentação básica). Quase tudo que a 88 pede tem um mecanismo descrito aqui. Precisa de animações próprias (giro de 90° e 180°, começar e parar), que o Mixamo tem.

### Mapa dos arquivos (pasta `Source/ALSV4_CPP/`)

| Arquivo | Assunto |
|---|---|
| `Private/Character/Animation/ALSCharacterAnimInstance.cpp` | O cérebro da animação: mistura por direção, passada, girar no lugar, pés, inclinação, pouso |
| `Private/Character/ALSBaseCharacter.cpp` | Andar/correr/disparar, como o corpo gira, pouso, boneco de pano |
| `Private/Components/ALSMantleComponent.cpp` | Subir em beirada |
| `Private/Library/ALSMathLibrary.cpp` | Direção com folga (frente, lado, trás) |
| `Public/Library/ALSAnimationStructLibrary.h` | Números padrão da animação |
| `Public/Library/ALSCharacterEnumLibrary.h` | Estados: modo de girar, passo, postura, "camada" dos braços |
| `Private/Character/Animation/Notify/ALSAnimNotifyFootstep.cpp` | Passos com som e marca conforme o chão |

As unidades da Unreal são **centímetros**: 150 = 1,5 m/s.

### Achados

**L1. Estados separados, cada um com um assunto** [lido] `ALSCharacterEnumLibrary.h`, `ALSBaseCharacter.cpp`
- Onde está: no chão, no ar, subindo, boneco de pano. Ação: nenhuma, rolando, levantando, subindo.
- Passo: andando, correndo, disparando. Há o passo **desejado** (o que o jogador pede), o **permitido** (agachado ou mirando não dispara) e o **real** (pela velocidade; só vira "correndo" acima da velocidade de andar + 0,1 m/s). Ou seja, a animação segue a velocidade de verdade, não o botão.
- Modo de girar: **para onde anda**, **para onde olha** (anda de lado e de costas sem virar o corpo) ou **mirando**.
- Camada dos braços ("overlay"): padrão, **masculino**, **feminino**, **ferido**, **mãos amarradas**, armas, tocha, binóculo, **caixa**, **barril**. Troca só a parte de cima, por cima da mesma caminhada.

**L2. Mistura por direção** [lido] `CalculateVelocityBlend`, `UpdateMovementValues`
- A velocidade, vista do corpo, vira quatro pesos: frente, trás, esquerda, direita, que somam 1 (diagonal = 0,5 + 0,5). Cada peso persegue o alvo com velocidade **12**.
- A direção usada para escolher animação tem **folga**: frente entre -70° e 70°, lado até 110°, senão trás, com **5°** a mais para continuar no que já está. Evita trocar de um lado para o outro na fronteira.
- Andando de lado e na diagonal, o corpo ganha um pequeno desvio de giro por curva (`YawOffset`), para parecer mais natural.

**L3. A velocidade da animação acompanha a do corpo** [lido] `CalculateStandingPlayRate`, `CalculateStrideBlend`
- Velocidades em que as animações foram feitas: andar **1,5 m/s**, correr **3,5**, disparar **6**, agachado **1,5**.
- Ritmo = velocidade real ÷ velocidade da animação, dividido pelo tamanho da passada e pela escala do boneco. Limite: 0 a 3.
- **Passada:** abaixo da velocidade da animação, a passada encurta (por curva) antes de o ritmo cair. Assim o pé não escorrega e não fica em câmera lenta.

**L4. Inclinar ao acelerar e frear** [lido] `CalculateRelativeAccelerationAmount`
- A aceleração, vista do corpo, de -1 (freio máximo) a +1 (aceleração máxima), vira inclinação para frente/trás e para os lados. Persegue com velocidade **4**.
- No ar, inclina pela velocidade (÷ 3,5 m/s), e uma curva inverte a inclinação quando passa de subir para cair.

**L5. Girar o corpo** [lido] `UpdateGroundedRotation`, `SmoothCharacterRotation`, `CalculateGroundedRotationRate`
- Dois passos: um alvo gira a velocidade constante (800°/s andando para onde vai, 500°/s olhando, 1000°/s mirando); o corpo persegue o alvo com uma taxa que **depende da velocidade** (por curva) e aumenta até 3× se a câmera gira rápido.
- Só gira andando se está se movendo, ou acima de **1,5 m/s**.
- No ar: gira devagar (5) para a direção que tinha no pulo (se estava a mais de 1 m/s).

**L6. Girar no lugar** [lido] `TurnInPlaceCheck`, `TurnInPlace`, `RotateInPlaceCheck`
- Parado, se a direção do olhar passa de **45°** e a câmera gira devagar (< 50°/s), conta um tempo: **0 s a 0,75 s**, maior quanto menor o ângulo. Passou, gira.
- Abaixo de **130°**, animação de giro de 90°; acima, de 180°. Esquerda ou direita conforme o lado.
- O giro do corpo vem de uma **curva gravada na animação** ("quanto girar neste quadro"), escalada pelo ângulo pedido ÷ ângulo animado. Assim um giro de 60° usa a animação de 90° encolhida e o pé não escorrega.
- Mirando: passou de ±50°, gira no lugar mais rápido conforme a câmera (ritmo 1,15 a 3).

**L7. Pés presos e no chão** [lido] `UpdateFootIK`, `SetFootLocking`, `SetFootOffsets`, `SetPelvisIKOffset`
- **Pé preso:** uma curva na animação diz quando o pé está apoiado. Enquanto está, guarda a posição e compensa o movimento e o giro do corpo, para o pé não deslizar. Só solta aos poucos; nunca "entra" aos poucos.
- **Pé no chão:** raio de **50 cm acima a 45 cm abaixo** de cada pé; põe o pé na altura e inclinação do chão.
- **Quadril:** desce até o pé mais baixo, mais rápido descendo (15) que subindo (10). No ar, tudo volta a zero.
- **Ajeitar o pé parado:** se um pé ficou a mais de **8 cm** de onde deveria, toca meia animação de passo só nele (começo 0,8, ritmo 1,5).

**L8. Começar, parar, pivotar, pular, pousar** [lido] `OnPivot`, `OnJumped`, `CalculateLandPrediction`, `EventOnLanded`
- Pivô (virar no meio da corrida) só abaixo de **2 m/s**.
- Pulo: ritmo da animação de **1,2 a 1,5** conforme a velocidade (0 a 6 m/s).
- **Prever o pouso:** caindo a mais de 2 m/s, lança uma cápsula na direção da queda (de 0,5 m a 20 m de alcance conforme a velocidade). O tempo até bater no chão prepara as pernas antes de pousar.
- Pouso: caindo a mais de **7 m/s** e com direção apertada → **rola** (breakfall). A mais de **10 m/s** (se ligado) → boneco de pano. Senão, freia mais forte por 0,5 s (pouco se ainda anda, muito se parou).

**L9. Boneco de pano e levantar** [lido] `RagdollStart`, `RagdollEnd`, `UpdateRagdollValues`
- No boneco de pano, os membros se debatem mais quanto mais rápido cai (0 a 10 m/s → 0 a 1).
- Ao acabar, **fotografa a pose** do boneco e mistura dela para a animação de levantar, escolhida por estar **de barriga para cima ou para baixo**. Se ainda está no ar, continua caindo com a velocidade que tinha.

**L10. Subir em beirada** [lido] `ALSMantleComponent.cpp`
- Procura: cápsula para frente na faixa de altura das beiradas; do ponto achado, esfera para baixo para achar o topo; confere se cabe em pé lá. Não sobe em coisa que se move a mais de 10 cm/s.
- Tipo: no ar = **agarrar caindo**; no chão, beirada acima de **1,25 m** = **subida alta**, senão **subida baixa**. Cada tipo tem animação e curva próprias.
- O ponto de começo e o ritmo da animação saem da altura (entre a altura mínima e máxima do tipo), para usar uma animação só para alturas diferentes.
- Durante a subida, uma curva de três valores mistura separadamente o **horizontal**, o **vertical** e a chegada ao alvo. O alvo é guardado relativo ao objeto, e acompanha se ele se mexer.

**L11. Passos** [visto] `ALSAnimNotifyFootstep.cpp`
- Marcas na animação disparam o passo; raio para baixo descobre o tipo de chão; som e marca saem de uma tabela por tipo de chão.

### Para o Vila

Comparação com o que já temos: inclinação na curva (`inclinacao_na_curva`, 9°, em `humano.gd`), `Pernas` (pular e trepar), `Manobra` (pista), `Tombo` (cair e levantar), mistura de braços e pernas por movimento (`animar_pecas.mjs`: `bracos`, `pernas`), caminho do corpo tirado da animação (`leva`/`levam`).

| Achado | Tarefa | Proposta |
|---|---|---|
| L2, L5 | 88 (andar de lado e de costas) | Modo "olhando para": o corpo fica virado para um ponto e as pernas misturam frente/trás/lados com quatro pesos e folga de 5°. É o que a 88 pede fora da guarda |
| L6 | 88 (virar no lugar) | Parado e olhando a mais de 45° por um tempo: giro de 90° ou 180° do Mixamo, escalado pelo ângulo. O `Olhar` já dá a direção; a cabeça vai antes, o corpo depois |
| L3 | 88, movimentos | Ritmo da animação = velocidade real ÷ velocidade gravada, com passada mais curta abaixo dela. Vale gravar a velocidade de cada movimento em `movimentos.json` |
| L4 | 88 (começar e parar) | Inclinar pela aceleração e pelo freio, além da curva que já temos |
| L8 | 88, `Pernas`, `Tombo` | Prever o pouso. Rolar ao cair de alto andando; cair de muito alto vira `Tombo`. As duas velocidades numa tabela |
| L7 | 88, escadas e degraus | Pé no chão por raio e quadril até o pé mais baixo, para escada, degrau e chão torto. Pé preso no giro no lugar. A Godot tem peças para isso (SkeletonModifier3D, como o nosso `Maos`) |
| L1 | 88, caixa | Camadas da parte de cima por estado: caixa, ferido, mãos amarradas. Combina com nosso `bracos`. "Masculino/feminino" como jeito de andar por pessoa, se o dono quiser |
| L9 | `Tombo` | Levantar de barriga para cima ou para baixo, misturando da pose em que caiu |
| L10 | pista, parkour | Medir a beirada (frente, depois de cima para baixo), escolher baixa/alta/agarrar caindo por altura, e ajustar começo e ritmo da animação pela altura. Comparar com o que `Manobra` faz hoje na pista |
| L11 | futuro: som | Passos por tipo de chão numa tabela, quando houver som |

**Não trazer:** o projeto em si (é Unreal), a parte de rede e a câmera.

**Ordem sugerida, se o dono aprovar a 88:** L3 (ritmo) → L2/L5 (lado e costas) → L6 (virar no lugar) → L4 (inclinar) → L8 (pouso). Cada um precisa de filmagem, porque é visual.
