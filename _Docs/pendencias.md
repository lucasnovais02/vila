# Pendências

O que falta fazer e o que falta o dono conferir.

## Como funciona

1. As etapas estão em ordem de dependência: cada uma decide a seguinte. Dentro dela, a ordem é a sugerida.
2. O dono escolhe uma tarefa pelo número. O Claude Code faz, testa e passa para **Conferir no PC**.
3. O dono joga o roteiro e diz os números que falharam. Os outros contam como aprovados e saem da lista.

O número é fixo e nunca é reaproveitado. A próxima tarefa nova é a **167**. O porquê de cada tarefa está no `pesquisa.md`.

**O objetivo de agora, decidido pelo dono:** um bom padrão de corpo, feminino e masculino, no estilo da Cargo Girl. As características vêm depois dele.

## Fila: o Claude Code faz sem o dono por perto

Montada em 22/12/2026, a pedido do dono, com foco na estrutura. **O dono liberou em 22/12/2026:** um bloco por vez, e seguir direto para o próximo, porque ele não pode testar agora. O que só ele confere fica em "Conferir no PC". O que cada bloco fez está em `relatorio.md`. Prontos: 117, 118, 119, A, 140, a 84, a 98, a 112, a 113, a 155, a 159, a 160, a 163, a 164, a 165 e B, menos a 116, que ainda falta. **Ordem do que falta:** a da tabela "Duas sessões", abaixo. Dentro do bloco, a ordem das linhas. Linha sem "pronta quando" tem o detalhe na linha do mesmo número, mais abaixo.

### Trabalho sem o dono por perto (aprovado em 22/12/2026)

O dono pode ficar bastante tempo fora e não quer o projeto parado.

- **Um bloco por vez.** Antes de cada um, cópia de `dados/` e `scripts/` em `_Copias/bloco_X/`, para poder voltar atrás. A pasta `_Copias/` precisa ter o `.gdignore`: sem ele, a Godot acha as classes repetidas e o jogo não inicia (aconteceu em 22/12/2026; os testes não viram, porque rodam sem ela). O `conferir_organizacao.mjs` confere.
- **Só passa ao próximo** com a suíte inteira passando e `aprovar comparar` sem mudança.
- **Travou?** Depois da terceira tentativa, desfazer aquela tarefa, anotar o que se sabe e ir para a próxima que não dependa dela.
- **Dúvida que é do dono:** não decidir por ele. Anotar em "Perguntas para o dono" e seguir com outra tarefa.
- **Não mexer** no que ele aprovou: corpo e rosto das pessoas de hoje, praça, norte. Mudança de movimento, só na próxima pessoa numerada.
- **Nada de** baixar, gastar crédito, pagar, publicar ou usar Git.
- **No fim de cada bloco,** um relato curto em `_Docs/relatorio.md`: o que mudou, até três fotos, como testar, e as perguntas.

### Duas sessões (desde 22/12/2026)

Divisão feita pelo Claude Code, a pedido do dono. O critério é quais arquivos cada tarefa muda, e não só o tempo: duas sessões na mesma peça dão conflito na hora de juntar.

| Quem | Tarefas, na ordem | Mexe em |
|---|---|---|
| **Auxiliar** (`vila_branch01`) | 162, 156, 63 | Só documento |
| | 146, 137, 147 | `scripts/interface/` e, na 147, `progresso.gd` |
| | 121, 131, 132, 145 | `scripts/mundo/`, `gerar_modelos.mjs`, `principal.tscn`, `shaders/`. As mais demoradas |
| | 134, 143, 136 | `scripts/rotinas/`, `pedidos.gd` e `cabeca.gd` |
| **Principal** (`vila`) | 116, 166, 133, 157, 158, resto do E, F, 115 | `scripts/pessoas/`, modelos, movimentos e testes de corpo |
| **Uma de cada vez,** com a outra parada e as branches juntas | 144, 141, 135, I | Tocam em quase tudo |

- **A auxiliar faz uma tarefa e para.** O dono pede à principal para conferir, junta as branches, e as duas partem do mesmo ponto. Quanto mais tempo separadas, pior o conflito.
- **Quem espera quem:** 157 espera a 156; 115, a 162; 134, a 133 (a régua) e a 131; 132, a 55 (as duas tratam de quem está fora da tela); 148, a 63 (ensinar a cooperar).
- **158, em duas partes:** a principal faz o arremesso do jogador; a ordem de jogar, para o morador, mexe em `pedidos.gd` e em rotina, e só entra com as branches juntas.
- **Teclas novas:** a 137 muda como as teclas são guardadas. Juntar as branches antes da 158, que cria uma.
- **Só a principal** muda `pendencias.md`, `relatorio.md` e `regras_do_jogo.md`, e só ela cria pessoa numerada. A auxiliar conta o que fez na conversa, e o dono repassa.
- **Números da auxiliar,** para não repetir: testes do 70 em diante. Tarefa nova, quem numera é a principal.
- **`dados/mundo.json`:** a auxiliar não muda. Na 121, se o formato precisar mudar, ela para e pergunta ao dono.
- **Antes de testar:** cada pasta usa a sua cópia. `medir` só com a outra parada: as duas dividem o mesmo processador.

### B. Ferramentas de conferência

Vêm cedo porque aceleram todo o resto.

| Ordem | Nº | Tarefa | Pronta quando |
|---|---|---|---|
| 9 | 116 | Cena escrita na hora; colisões desenhadas nas fotos; a tecla 9 guarda também as teclas; vigia maior. Ordem em `ferramentas_da_ia.md` | |

### C. Defeitos que se veem

| Ordem | Nº | Tarefa | Pronta quando |
|---|---|---|---|
| 17 | 166 | O pé que escorrega andando logo depois de pular | |


### J. Combate e arremesso (pedido do dono em 22/12/2026)

A 155, resposta rápida, está pronta.

| Ordem | Nº | Tarefa | Pronta quando |
|---|---|---|---|
| 1 | 156 | **Pesquisa funda de combate,** na internet: resposta e cancelamento, mira, distância, reação de quem apanha, peso do golpe, desequilíbrio, defesa e esquiva, e como a câmera de cima muda isso. Ler antes o `pesquisa2.md`, achados A1 a A16 | O `pesquisa.md` tem o que copiar, com links, e a ordem do que fazer |
| 2 | 157 | **Aplicar no combate de hoje** o que a 156 mandar, um item por vez, medindo nos bonecos da 125. O que mudar a regra do jogo (tontura, golpe pelas costas) espera o dono, como na 86 | Cada item tem o antes e o depois em tira de quadros |
| 3 | 158 | **Arremessar objetos,** também para machucar. Segurar para mirar, com a curva desenhada no chão; soltar joga. Força igual para todos: o pesado vai perto, o leve vai longe. O dano vem do peso e da velocidade na hora da batida. Quem está na frente reage; quem defende para o objeto; parede, chão e caixa rebatem. O movimento `OverhandThrow` já está baixado. O morador também sabe jogar, a pedido | Graveto, caneca, espada e caixa pequena voam, batem e param; a curva mostrada erra menos de 30 cm; objeto parado ou rolando devagar não machuca; nada atravessa parede |

### D. O mapa que cresce

| Ordem | Nº | Tarefa | Pronta quando |
|---|---|---|---|
| 17 | 121 | **Mapa em quadrados:** o chão, os enfeites, as paredes e o limite vêm de uma lista de quadrados, em tabela. Hoje o tamanho está em `gerar_modelos.mjs`, `medidas.gd` e `principal.tscn` | Acrescentar um quadrado é uma linha na tabela e rodar o script, e um NPC anda de um para o outro |
| 18 | 131 | **Caminhos por quadrado:** mudar um objeto refaz só o quadrado dele. Hoje refaz o mapa inteiro | Com 4 quadrados, mudar um objeto custa o mesmo que com 1 |
| 19 | 132 | **Só fica montado o que está perto.** O resto do mundo continua existindo nos dados. Só vale com o mapa bem maior: medir antes | Com 9 quadrados, o jogo abre e roda como com 1 |

### E. Muita gente

| Ordem | Nº | Tarefa | Pronta quando |
|---|---|---|---|
| 20 | 133 | **Medir hoje:** `medir` com 20, 50 e 100 pessoas do corpo atual, paradas, andando e com objeto na mão. Serve de régua para as de baixo | Números no `pesquisa.md` |
| 21 | 55 | Parar a animação de quem está fora da tela | |
| 22 | 62 | Quem está parado não calcula a inclinação | |
| 23 | 134 | **Cada pessoa pensa em um quadro diferente,** e só refaz o caminho se o alvo andou bastante | O pior quadro com 100 pessoas melhora, e as rotinas dão o mesmo resultado |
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
| 31 | 136 | **Ordem com vários passos:** "pegue a enxada, vá até Z e capine" | O morador cumpre três passos, diz em qual parou se não der, e continua depois de reabrir o jogo |
| antes da 115 | 162 | **Pesquisar as expressões nos jogos,** pedido do dono: que rosto o personagem faz em cada situação (luta, dor, susto, esforço, alegria, tristeza, dúvida, conversa, cansaço), o que muda na sobrancelha, no olho e na boca, quanto tempo dura e como volta. Procurar jogos de rosto simples, que se lê de longe, como o nosso | Uma tabela no `mao_e_rosto.md`: situação, rosto, tempo, exemplo com link |
| 32 | 115 | Expressões do rosto, na próxima pessoa numerada | |
| 33 | 137 | **Tela de opções:** janela e tela cheia, tamanho da interface e trocar teclas. O volume entra com o som | As escolhas continuam depois de fechar o jogo |

### H. Base reaproveitável e segurança (aprovado pelo dono em 22/12/2026, menos a 142)

| Ordem | Nº | Tarefa | Pronta quando |
|---|---|---|---|
| 35 | 141 | **Salvar em qualquer momento:** fechar na escada, no golpe, com ferramenta na mão, no meio de uma ordem e com a caixa grande erguida, e reabrir | Um teste salva e reabre em cada situação, e ninguém fica preso nem perde objeto |
| 37 | 143 | **Ninguém fica preso:** um vigia geral das ordens. Quem não avança por um tempo tenta outro caminho e, se não der, desiste e diz o motivo. Em dezembro de 2026, o recado ficava rodeando a pessoa para sempre | Cada rotina, posta em uma situação impossível, termina com aviso |
| 38 | 144 | **Todos os textos em uma tabela:** falas, avisos e botões, hoje espalhados no código | Mudar uma fala não mexe em código, e o teste 23 acusa texto que falta |
| 39 | 145 | **Quem está atrás de árvore ou rocha aparece.** A mesma receita da 32, que depois serve às casas | A silhueta aparece atrás de qualquer objeto alto |
| 40 | 146 | **Editor: selecionar vários** e mover, girar, duplicar e apagar juntos | Mover um grupo de cinco com um Ctrl + Z só |
| 41 | 147 | **Tela inicial, com três jogos salvos separados** | Dois jogos salvos não se misturam |

### I. Cooperação: o coração do jogo (aprovadas em 22/12/2026: 148, 149, 150 e 154. As outras esperam o dono estar por perto)

O estudo no `pesquisa.md`, "Cooperar sem irritar", diz que o preferido é combinar antes e fazer junto. Hoje o jogo só tem ordens.

| Nº | Ideia | O que permite |
|---|---|---|
| 148 | **O morador propõe e pede ajuda:** oferta ou pergunta, com sim ou não. Recusou, aceita sem insistir | Sair do "só dou ordens" |
| 149 | **Ações em dupla por tabela:** quem começa, quem acompanha, onde cada um fica. Serve para pezinho no muro, erguer e entregar | Ação nova em dupla sem código novo |
| 150 | **Entregar um objeto na mão de outra pessoa,** e pedir o que ela tem | Dividir ferramentas |
| 151 | **Baú e estoque:** guardar, tirar e contar. O morador sabe onde buscar | Obras e plantio com material |
| 152 | **Obra em etapas:** cada etapa pede material e pessoas. Começar com uma cerca ou uma ponte | O primeiro objetivo de verdade do jogo |
| 153 | **Plantar:** terra capinada, semente, água e tempo. Depende da 135 | O primeiro ciclo de trabalho |
| 154 | **Portão que precisa de dois:** um segura a alavanca, o outro passa. É a tarefa 12, depois da 126 | Um obstáculo que ninguém passa sozinho |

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
| 32 | **Ver quem está atrás de uma casa.** É pequena: a receita está no `pesquisa.md` | A silhueta da pessoa aparece atrás de qualquer casa |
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
| 63 | **O que ainda está raso:** som e voz, interface, e como outros jogos ensinam o jogador a cooperar | Aberta. Nenhuma trava as etapas. A de ensinar a cooperar vem antes de o NPC propor ajuda |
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
| 2º | 115 | **Expressões do rosto:** luta, dor, conversa. Plano em `mao_e_rosto.md`, parte 2. O dono aprovou fazer em 22/12/2026, em uma pessoa nova | Na próxima pessoa numerada, a expressão neutra é igual ao rosto aprovado, e as outras se leem no F4 |
| | 116 | **Mais ferramentas para a IA,** na ordem de `ferramentas_da_ia.md` | A primeira (cena escrita na hora) serve à 114 |
| | 166 | **Pé que escorrega andando logo depois de pular,** achado pelo vigia em todos: 0,7 a 1,5 m/s, por até 78 quadros (`vigiar npc40 npc41 semente=1`). Suspeita, não medida: ela anda de raspão em uma parede, e as pernas vão para a frente enquanto o corpo vai de lado | O vigia não acusa, ou se confirma que é a parede |

**Bem mais para a frente**, por decisão do dono: rotina por hora, com dormir, trabalhar e passear (13), e as características físicas das pessoas.

## Conferir no PC

Feitas e testadas pelo Claude Code. Falta o dono jogar. **Só o primeiro grupo ajuda a etapa de agora.** Os outros podem esperar. Todos estão parados na fila: para alguém andar, F1 e a caixinha "Anda".

**0. O mais novo: área de testes, mundo, mãos e grupo**

- [ ] **122 a 127, a área de testes no leste:** Esc, "Ir para...", e escolher a estação. As placas se leem? Bater nos três bonecos (Q e clique). Pedir a alguém para levar a caixa grande para Largo, e depois para Estreito: neste, ele avisa que não há caminho. Falta alguma estação?
- [ ] **119 e 117, o ombro:** com a npc34 e a npc39, pegar a espada, Q e clicar duas vezes. No segundo golpe, o ombro direito fica inteiro? E a npc34 em guarda, de costas (F4): o dente no alto do ombro sumiu?
- [ ] **159, a cerca:** a **npc40**, ruiva, ao lado da npc39. Com as duas, correr até a cerca e apertar Espaço, e depois rolar (C correndo). A npc40 mantém a corrida. Ficou natural? Se sim, vale para todos
- [ ] **112 e 164:** encostar em casa ou muro e socar: braço, perna e corpo param na parede. E as mãos na caixa e no balde
- [ ] **98 e 165, golpe no alvo:** a **npc41**, loira, ao lado da npc40. Com as duas, Q e a sequência, o soco forte e o chute, em alguém e nos bonecos. Na npc41 o punho encosta, e ela termina o soco forte onde o corpo chegou, sem escorregar de volta. Ficou melhor? Se sim, vale para todos
- [ ] **84, mão dada:** E em um morador, andar, correr e virar. As mãos se encontram e os dedos fecham? Ele vem 13 cm mais perto que antes: ficou bom?
- [ ] **113, pé no chão, em todos:** parar de andar e de correr, virar parado, mudar de lado em guarda, com F4 de perto. O pé fica onde pisou e dá um passinho, sem arrastar? O passinho agrada?
- [ ] **155, resposta rápida:** Q e clicar: o soco começa ao apertar, e segurar o troca pelo forte. Logo depois do acerto, andar, defender ou esquivar: obedece na hora? Clicar rápido ainda emenda os quatro? Ainda parece ter fila?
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
