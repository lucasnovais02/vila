# Pendências

O que falta fazer e o que falta o dono conferir. O que já foi feito está no `relatorio.md`.

## Como funciona

1. A ordem é a de "A base primeiro". O resto espera em "Guardadas", por assunto.
2. O dono escolhe uma tarefa pelo número. O Claude Code faz, testa e passa para "Conferir no PC".
3. O dono joga o roteiro e diz os números que falharam. Os outros contam como aprovados e saem da lista.

O número é fixo e nunca é reaproveitado. A próxima tarefa nova é a **241**. O porquê de cada tarefa está no `pesquisa.md`.

## A base primeiro: a ordem de agora

**Decisões do dono em 23/12/2026:** a base antes de salvar, ferramentas e cooperação; e não avançar para objetos enquanto os passos simples não estiverem bons.

**Agora: o dono jogar a npc57, a mais nova,** com a interação com objetos refeita (236 a 238, prontas, ver o `relatorio.md`). Ele jogou a npc56: "está muito bom". Ela é a npc55 com o rolar, o pescoço, a coxa, o agachar e a mão consertados (227, 232 a 235, prontas, ver o `relatorio.md`). A npc55 é a npc54 com a luta do npc_z08 (225) e, só para ver, cavar, empurrar e guardar no bolso (225, 226): prontas, ver o `relatorio.md`. A npc54 junta tudo o que foi feito da npc39 à npc53 e refaz o que ele não aprovou na npc53 (215 a 222). Ele andou com ela em 24/12/2026: a travada sumiu. O passo 4 em diante espera a aprovação dela.

**Os visitantes (223, 224): o dono jogou com os oito.** O que achou está no `relatorio.md`. **Aprovado por ele em 24/12/2026, sem esperar a npc54:**

| Nº | Tarefa | Pronta quando |
|---|---|---|
| 228 | **Olhos vivos,** como os do npc_z05: íris que se move, pálpebra a meio caminho e passagem macia entre as caras. Completa a 115. `mao_e_rosto.md` | Em `estudio`, de perto, ao lado do npc_z05 |
| 229 | **Sem prioridade (dono, 24/12/2026).** **A boca: qual o jeito mais eficiente de melhorar a nossa.** Pedido do dono: investigar a da npc_z07, tirar fotos bem de perto e perguntar "está bom?". Ele acha que talvez não precise de osso. Comparar pintura movida (npc_z05), desenho por cima (o nosso) e osso (npc_z07) | Uma folha de fotos de perto, lado a lado, e uma recomendação |
| 230 | **O "tropeço" no andar da npc54** (e das seguintes, que usam o mesmo andar). O dono, em 24/12/2026: "é uma espécie de tropeço das pernas, não é exatamente um bug, temos que lidar com cuidado com isto". Não é quadro repetido (medido). Procurar o passo em que uma perna avança ou pousa diferente da outra, quadro a quadro. **Só investigar:** o andar está aprovado, e conserto é em pessoa nova, com o de hoje ao lado | Uma causa medida |
| 231 | **Saltos que sobraram na luta da npc55,** achados pelo `vigiar`: um ou dois quadros, de 18 a 23 m/s, no chute, no direto, ao sair correndo no meio do chute e no pulo andando de lado. **Achado do Claude, e não pedido do dono:** só se ele sentir algo ao jogar | `vigiar npc55` sem salto, e o teste `56` passa |
| 239 | **"Dente" no ombro ao chutar** (relato `2026-12-24_12-37-47`, npc56; a npc55 e a npc57 têm o mesmo chute). **Reproduzido e com a causa medida:** a gravação da Explosive sobe a clavícula até 51° com o braço quase na horizontal, e a pele do alto do ombro vai junto (`ombro_ligado`). No chute da npc54 são 13°, e com os braços erguidos, ao comemorar, 41°. O direto e o gancho passam de 46°. **Proposta, esperando o dono:** na conversão, limitar a subida da clavícula conforme a altura do braço, sem mudar para onde o braço aponta. Em pessoa nova | `estudio npc54 npc56 ombros chute:0.45` sem a ponta; os socos ainda acertam (`53`, `56`) |
| 240 | **Braço dentro da parede ao subir na beirada,** achado pelo `vigiar` por igual na npc56 e na npc57 (`teste_quedas`: mão e antebraço esquerdos, até 29 quadros). **Achado do Claude, e não pedido do dono** | `vigiar npc57` sem `em_objeto` em `subir_na_beirada`, e o `82` passa |

**Não procurar mais personagens agora:** falta aproveitar estes. Procurar de novo só com um alvo, como combate com arma. O que ele responder decide se o plano abaixo continua como está. Depois, se ele quiser: a moça anime do Prashanna135, que precisa de um jeito de abrir `.vrm`.

### Quando a base está completa

1. **Toda ação tem começo, meio e fim gravados:** nenhum `falta` que o jogo use em `movimentos.json`, e nenhum objeto que voa sozinho até a mão.
2. **Tudo combina com tudo:** cada pegada em cada estado do corpo, sem mão solta, objeto dentro do corpo nem tranco. Quem diz é a 212.
3. **Homem e mulher** têm o mesmo.
4. **Pessoa, objeto ou movimento novo é só uma linha de tabela.**
5. **100 pessoas** a mais de 50 quadros por segundo, com `medir`.
6. **O dono jogou e aprovou** cada camada.

### O plano de ação

| Passo | Nº | O que é | Pessoa | O dono |
|---|---|---|---|---|
| **1 a 3** | 212, 204, 205, 213, 215 a 222 | Prova da base, pular, carregar, pegar e pôr, e os consertos: **prontos** | npc54 | **Jogar e aprovar** |
| **4** | 214, 193 | **Empurrar e puxar,** e **trabalhar** (cavar, capinar, varrer, serrar) com a ferramenta na mão | npc56 | Aprovar |
| **5** | 211 | **A tabela pai das pessoas** | Todas | Sim: muda moradores antigos |
| **6** | 188, 199 | **Mulher com tudo,** expressões incluídas, com as gravações dela | Próxima | Aprovar |
| **7** | 198 | **Fechar a base:** peso com 100 pessoas, a prova da base inteira, `novo_jogo` | | Dizer que está completa |
| Depois | 141, 135 | Salvar em qualquer momento, e ferramenta que age no mundo | | **Permissão para começar** |
| Depois | 150, 149, 154 | Cooperação: entregar na mão, ações em dupla, portão de dois | | **Permissão para começar** |

- **Por que a 211 vem antes das mulheres:** senão cada habilidade seria repetida à mão em cada uma.
- **Nada para baixar.** O que falta já está em `_Arquivo/`, medido em `pesquisa.md`, "O que completa a base".
- **Só se o dono notar falta:** 208 e 209. **Sobras pequenas,** entre um passo e outro: 200 e 201.

### As tarefas do plano

| Nº | Tarefa | Pronta quando |
|---|---|---|
| 214 | **Empurrar e puxar completo,** camada 3, na próxima pessoa. Hoje é um movimento só (`segurar`). O corpo da npc55 e o da npc56 já têm `comecar_a_empurrar`, `empurrar` e `parar_de_empurrar`, só para ver: falta ligar ao jogo, com as mãos na alça. Há `Push_Loop` (Quaternius) e `A_Vend_Push_Cart` (Kalungis). Começar, andar, parar e puxar de costas, com as mãos presas na alça. É a base da carga em grupo | As mãos não saem da alça, o pé não patina na velocidade da carga, teste `46` igual |
| 193 | **Movimentos de trabalho,** com a ferramenta na mão. As gravações são da Kalungis (pasta `06`, ver `assets.md`), lidas pelo `kalungis.mjs`. O conjunto `homem_trabalha` já traz `capinar`, natural no estúdio, só no `homem_p13` (npc46, fora do mapa): falta somá-lo ao conjunto da próxima pessoa. O `cavar` já está no `homem_p20` (npc55), só para ver: falta a pá. No jogo, a capina ainda é por poses. **Tentado em 23/12/2026 e desfeito:** só ligar o movimento ao uso não serve. Na gravação a esquerda vai à frente, com o polegar para longe da lâmina, e a direita na ponta do cabo, a 40 cm. Espelhado, a enxada fica de ponta-cabeça; sem espelhar, a lâmina bate na altura da cintura, virada para cima. **Falta:** na `Empunhadura`, a ferramenta seguir a linha entre as duas mãos, com a lâmina para baixo, a direita escorregar para a ponta do cabo, e a esquerda ir para a frente dela; o bom trecho é de 3,5 a 9,75 s, com dois golpes. Só então trocar as três poses do uso, em `objetos_de_mao.json`, para quem tem o movimento. Resolve o defeito que a prova da base anota: a ponta da enxada passa pelo peito ao capinar. Depois: varrer, serrar, foice, bigorna | A pessoa capina com a enxada nas duas mãos, começa e para sem salto, e o `97` não anota mais a enxada |
| 211 | **A tabela pai das pessoas.** Pesquisa e proposta com pacotes, de 24/12/2026: `pesquisa.md`, "Tabelas pai em geral". Esperando o dono. `anda_de_lado`, `ritmo_maximo`, `no_embalo`, `golpe_no_alvo`, `firma_o_pe`, `mira_andando`, `expressoes` e `pega_firme` se repetem em cada npc nova. Passam ao molde (`moldes.json`), e a linha só diz a diferença. Só as que o dono aprovou. **Perguntar a ele junto:** a regra do 1,3 (`ritmo_maximo`) vale para os moradores antigos também? Quem fica no jeito antigo diz isso na linha dele | Pessoa nova com uma linha de aparência já faz tudo; `aprovar comparar` só muda quem o dono disser |
| 188 | **Mulheres com o que a npc54 tem,** e a luta da npc55, se ele aprovar. Linha própria em `maos.json` (mão mais fina) e `encaixar`; as colunas do corpo marcadas "usar em todo corpo novo", no `estrutura.md`; `assenta` no conjunto de movimentos delas; bloqueio `com_a_cabeca` medido no corpo delas; gravações `Female1` do ACCAD. As expressões já funcionam na `careca_mulher`, menos a marca da 199 | Os testes `54`, `84` e `97` passam também com o corpo novo da mulher |
| 199 | **Relevo da sobrancelha e da boca na `careca_mulher`.** A malha tem as duas em relevo, e com expressão a marca antiga aparece de perto. Alisar a malha ali, em um modelo novo | De perto, em `estudio npc34=susto rosto`, não se vê a marca |
| 198 | **Aliviar a mão nova com muita gente.** 100 pessoas andando: `homem_p12`, 13 ms por quadro; `homem_p13`, 15,5; `homem_p15`, 18. Ideia: tirar dos movimentos as trilhas dos dedos que não se mexem. Só se fizer falta: 100 pessoas ainda passam de 50 quadros por segundo | `medir corpos homem_p12 homem_p15` mostra menos de 1 ms de diferença |
| 200 | **Silhueta nos bonecos inteiros** (rapaz, moça e velho): só as pessoas de peças têm. Mexe em `pessoas.gd` | Os antigos aparecem atrás da casa |
| 201 | **Rolar contra o poço:** mão e antebraço ainda passam 11 de 60 quadros dentro (eram 17) | Teste `90` com limite 3 também para rolar |
| 208 | **O que ainda falta na tabela pai,** marcado com `falta` em `movimentos.json` (o teste `92` lista): diagonais gravadas e andar cansado. As diagonais: hoje o corpo gira até 45° e cobre; só se o dono notar. O cansado precisa antes de uma regra do jogo que diga quando alguém se cansa. | Nenhum `falta` que o jogo use |
| 209 | **Meia-volta andando e correndo, gravada.** O ACCAD tem `B15_WalkTurnAround` e `C16_RunTurnAround`. Hoje é por código (`firma_o_pe`). Só se o dono estranhar a de hoje | O dono prefere à da pessoa mais nova |

## Trabalho sem o dono por perto

Regras aprovadas por ele em 22/12/2026.

- **Um bloco por vez.** Antes de cada um, cópia de `dados/` e `scripts/` em `_Copias/bloco_X/`, para poder voltar atrás. A pasta `_Copias/` precisa ter o `.gdignore`: sem ele, a Godot acha as classes repetidas e o jogo não inicia (aconteceu em 22/12/2026; os testes não viram, porque rodam sem ela). O `conferir_organizacao.mjs` confere.
- **Só passa ao próximo** com a suíte inteira passando e `aprovar comparar` sem mudança.
- **Travou?** Depois da terceira tentativa, desfazer aquela tarefa, anotar o que se sabe e ir para a próxima que não dependa dela.
- **Dúvida que é do dono:** não decidir por ele. Anotar em "Perguntas para o dono" e seguir com outra tarefa.
- **Não mexer** no que ele aprovou: corpo e rosto das pessoas de hoje, praça, norte. Mudança de movimento, só na próxima pessoa numerada.
- **Nada de** baixar, gastar crédito, pagar, publicar ou usar Git. Exceção, do dono, em 23/12/2026: na mão (173), a principal pode gerar no Tripo se precisar. Os ajudantes, não.
- **No fim de cada bloco,** um relato curto em `_Docs/relatorio.md`: o que mudou, até três fotos, como testar, e as perguntas.
- **Ajudantes:** as regras estão no `CLAUDE.md`, "Quem faz o quê". O critério para dividir é quais arquivos cada tarefa muda.
- **Tecla nova** entra no Mapa de Entrada, em `CONTROLES` (`menu_pausa.gd`) e em `TROCAVEIS` (`tela_de_opcoes.gd`).
- **`medir`** só com os ajudantes parados: todos dividem o mesmo processador.

## Guardadas, por assunto

Não começam sem o dono pedir. A ordem dentro de cada tabela é só a do número.

### Movimento e corpo

| Nº | Tarefa | Pronta quando |
|---|---|---|
| 15 | **Escolher o movimento padrão de cada ação.** É do dono, comparando na fila. Para ter mais opções, baixar do Mixamo os da lista do `pesquisa.md` | O dono escolheu cada ação |
| 54 | **Enxugar os movimentos:** guardar só os quadros que fazem falta | Cada corpo guarda menos da metade dos quadros, e os testes 20, 21 e 22 passam |
| 56 | **Jeitos de se mexer:** uma tabela diz, ação por ação, de onde vem o movimento, e cada pessoa tem o seu | Duas pessoas com o mesmo corpo andam diferente, e a ficha troca o jeito |
| 57 | **Naturalidade barata:** falta o ponto de partida diferente de cada pessoa, e a inclinação ao arrancar e frear nos corpos antigos. Olhar em volta, olhar para quem fala e inclinar na curva já existem | Duas pessoas paradas não respiram juntas |
| 74 | **Usar os movimentos de conversar do Mixamo,** já baixados e descritos em `assets.md`. Sentar, virar e agachar já entraram por outras gravações | Conversando, a pessoa se mexe, e o dono escolheu vendo |
| 75 | **Pesquisa funda de braços, ombros e pescoço:** como outros jogos pequenos resolvem as dobras. Pedido do dono | O `pesquisa.md` diz o que copiar, com os links |
| 101 | **O resto do olhar do Overgrowth:** correndo, alternar entre o caminho e o alvo, e o corpo se ajeitar para não perder o equilíbrio depois de virar a cabeça. A mola, o balanço ao falar e o sensor de proximidade já estão feitos | Correndo, a pessoa olha o caminho e o alvo, alternando |
| 105 | **Corpo que aceita qualquer movimento.** Plano em `pesquisa.md`, com esse título. Feito: o teste `40` mede a pele, e as colunas de `modelos.json` corrigem ombro, axila, clavícula e coxa. **Falta:** comparar a nossa adaptação de movimentos com a da Godot; trocar a cópia dos pesos do doador pelo preenchimento (Epic), se o `40` ainda apontar o doador; e, se o chão deixar de ser plano, pés no chão com `TwoBoneIK3D` | Os números do `40` caem a cada corpo novo |
| 106 | **Um catálogo único de movimentos,** de todas as fontes: Mixamo (`00` e `01`), Quaternius (`02` e `03`), Kalungis (`06`), ACCAD (`07`) e a pasta `08`, em `_Arquivo/Biblioteca de animacoes/`, mais a Explosive, em `visitantes/explosive/`. Juntar os parecidos por ação (andar, parar, socar...) para o dono escolher o melhor de cada grupo, vendo lado a lado. Pedido do dono: às vezes o Mixamo faz melhor, às vezes outro. Depois da 105, para comparar já no corpo certo | Cada ação da vila tem uma lista de candidatos, e o dono escolheu |
| 161 | **Provar movimentos novos,** da lista do `pesquisa.md`, "Movimentos para experimentar". Primeiro os que já estão baixados | Uma tira de cada um na pessoa mais nova, e o dono risca os que não quer |
| 175 | **Subir muro correndo sem perder o embalo.** Falta um movimento de quem vem correndo. Procurar no Mixamo "Running Jump To Hang" ou "Run To Climb" (nomes de memória). Baixar é com o dono. Só se ele sentir falta, depois de jogar a npc54 | Correndo, sobe o muro baixo sem parar |
| 187 | **Sobras da 185 e da 186.** Meia-volta correndo de mão dada: por um instante os corpos se encostam (0,43 m) e o pulso de quem vai torce até uns 135°. Mirando com a caixa e andando na diagonal, o pé escorrega 0,54 m/s. Só se o dono notar | Na meia-volta, 0,6 m entre os dois e pulso até 90°; na diagonal, pé abaixo de 0,2 m/s |
| 189 | **Resto da axila na npc45:** borda serrilhada ao mirar o arremesso, e uma pontinha atrás do braço direito no bloqueio. Já tentado sem sucesso: separar mais o braço (deforma o peito) e alisar os pesos. Só se o dono notar | O estúdio mostra a borda lisa |
| 192 | **O Mixamo como fonte de movimentos.** O esqueleto automático dele funciona no nosso corpo (`para_o_mixamo.mjs`), mas o nosso encaixe é melhor (medido na 192, no `relatorio.md`): não vale baixar os movimentos já no nosso corpo. **Falta:** procurar lá subir muro correndo (175). Parada de corrida e meia-volta já há no ACCAD | O que servir está na biblioteca |

### Rosto, corpo padrão e roupas

**Antes das roupas, por decisão do dono (21/12/2026):** segurar ferramentas (feito) e expressões do rosto (feitas; o que falta está na 115 e na 188). Os corpos padrão são a npc34 e a npc39.

| Nº | Tarefa | Pronta quando |
|---|---|---|
| 36 | Versões alternativas de cada modelo do Vault, na pasta `03`. Prontas: 07 e 10 | **Sem prioridade, por decisão do dono** |
| 47 | Cortar gola alta: a `gothic_nun` e a `forest_elf` | Só se as pessoas do Vault voltarem a importar |
| 59 | **Engrossar o corpo pelo osso,** com `set_bone_skin_scale`, da Godot 4.8. **Testado e funcionou,** parado e sentado, na mulher e no homem. Só a barriga redonda continua precisando de deformação. Falta o dono escolher pelas fotos | Fotos lado a lado com o jeito de hoje, e o dono escolhe |
| 61 | **Folha única de imagens** para as peças de pessoa | Dois modelos dividem a mesma folha, sem diferença na tela |
| 66 | **As primeiras roupas.** A `calca_larga` já serve nos dois corpos, em gordo e magro, e muda de cor. Faltam a camisa e separar o calçado da calça, feitos no Tripo. Os pedidos estão no `_Docs/material_corpos/pedido.md`. Depois, vestir e tirar pelo jogo | Camisa, calça e calçado trocados um a um, pelo jogo |
| 68 | **Aproveitar o Tripo Pro,** já assinado. A lista do que gerar está no `_Docs/material_corpos/pedido.md` | Os créditos do mês viraram peças usadas no jogo |
| 69 | **Provar o Hunyuan3D no PC do dono,** grátis, com as quatro vistas da mulher. Precisa baixar programas grandes: pedir antes | Uma foto ao lado da do Tripo, e o dono escolhe |
| 70 | O Vault como guarda-roupa: tirar roupas dos modelos dele e vestir no corpo padrão | **O dono mandou esperar.** Antes, o corpo padrão pronto |
| 115 | **O que falta nas expressões:** o olho arregalado do susto (precisa de íris separada) e o sinal acima da cabeça. As dez formas prontas estão em `dados/expressoes.json` | O dono gosta, de perto e na câmera normal |
| 130 | **Conferir todas as peças antes de desmontar a pessoa,** e trocar uma peça sem refazer a pessoa. Prepara as roupas | Peça que falta não muda nada na pessoa, e avisa |
| 179 | **Buscar material no nosso estilo, de verdade.** Pedida pelo dono em 23/12/2026, para quando o resto acabar e sobrar tempo; ele deixou a escolha do que buscar com o Claude. A busca de 22/12 foi pequena: nove palavras, só a primeira tela, só a galeria do Tripo. Molde: `_Docs/material_corpos/homem_v3/0_folha.png`. Ordem: 1) expressões (servem à 115); 2) rostos e cabeças variados; 3) cabelos; 4) corpos base e roupas. Onde: itch.io, Sketchfab, OpenGameArt, Quaternius, a Vault e o Tripo. Palavras: "anime low poly base mesh", "stylized hand painted base mesh", "anime head expressions blendshapes". Só olhar e anotar o link; baixar, só com o sim dele **Onde mais olhar** (23/12/2026): Fab (fab.com, o dono já entrou com a conta dele; sempre com "Only show free products"), em FBX ou glTF, para movimentos do UE5 Mannequin; modelos VRM, para rostos e cabelos de anime. **ActorCore não:** o dono viu os preços e descartou | Uma folha com os 10 melhores achados, o link de cada um e para que serve, e o dono escolhe |

### Combate

| Nº | Tarefa | Pronta quando |
|---|---|---|
| 86 | **As regras do combate.** Se a morte é de vez, quem são os inimigos, os aliados e os neutros, e como os moradores ajudam na luta. **O dono mandou esperar** o combate básico ficar bom | O dono respondeu, e está no `regras_do_jogo.md` |
| 87 | **NPC que luta:** revida, defende quem está com ele e ataca o inimigo. Modelo: a inteligência do Overgrowth, no `pesquisa.md`, e o `pesquisa2.md` (achados A12, V11 a V14). Precisa da 86 | Um morador e o jogador vencem juntos quem um sozinho não venceria |

### Cooperação

O estudo no `pesquisa.md`, "Cooperar sem irritar", diz que o preferido é combinar antes e fazer junto. Hoje o jogo só tem ordens. O dono aprovou a 148, a 149, a 150 e a 154 em 22/12/2026. As outras são ideias.

| Nº | Tarefa | Pronta quando |
|---|---|---|
| 12 | Abrir caminho em grupo: um obstáculo que só sai com mais de uma pessoa. A primeira parte, com a caixa grande, está feita | **O dono mandou esperar.** O teste que ele queria antes, com duas barreiras, já existe na área de testes do leste |
| 103 | **Os moradores lembram do que o jogador fez:** ajudou, bateu, roubou, e passam a tratá-lo de outro jeito. Modelo: o Veloren, no `pesquisa2.md` (achados V6, V7 e V13) | **O dono aprovou a ideia e mandou esperar:** o foco agora é o movimento |
| 148 | **O morador propõe e pede ajuda:** oferta ou pergunta, com sim ou não. Recusou, aceita sem insistir. **O dono, em 22/12/2026:** ainda é cedo. Não é o começo do jogo; pode virar um cenário de teste | Sair do "só dou ordens" |
| 149 | **Ações em dupla por tabela:** quem começa, quem acompanha, onde cada um fica. Serve para pezinho no muro, erguer e entregar | Ação nova em dupla sem código novo |
| 150 | **Entregar um objeto na mão de outra pessoa,** e pedir o que ela tem | Dividir ferramentas |
| 151 | **Baú e estoque:** guardar, tirar e contar. O morador sabe onde buscar | Obras e plantio com material |
| 152 | **Obra em etapas:** cada etapa pede material e pessoas. Começar com uma cerca ou uma ponte | O primeiro objetivo de verdade do jogo |
| 153 | **Plantar:** terra capinada, semente, água e tempo. Depende da 135 | O primeiro ciclo de trabalho |
| 154 | **Portão que precisa de dois:** um segura a alavanca, o outro passa. O portão precisa avisar os `Caminhos` ao abrir. É a tarefa 12 | Um obstáculo que ninguém passa sozinho |

### Mapa e vila

| Nº | Tarefa | Pronta quando |
|---|---|---|
| 33 | **Entrar em casas.** Sugestão: mesmo lugar, escondendo telhado e parede da frente. As de hoje são maciças, e os NPCs não sobem andando degrau maior que 0,2 m. Precisa da escolha 34 | Jogador e NPC entram e saem. O dono decide se o interior é no mesmo lugar ou em outra cena |
| 34 | Escolher o estilo das construções e dos móveis. Ideia do dono, em aberto: chão e ambiente em voxel; pessoas, construções e móveis em low poly | O dono olhar as duas casinhas. A voxel tem 113 mil triângulos, e a low poly, 18 mil. Se a voxel ganhar, precisa emagrecer |
| 132 | **Só fica montado o que está perto.** O resto do mundo continua existindo nos dados. Só vale com o mapa bem maior: medir antes. `Cenario`, `Enfeites` e `Caminhos` montam tudo ao abrir: falta montar e desmontar por quadrado | Com 9 quadrados, o jogo abre e roda como com 1 |

- **A 132 ainda não é necessária,** por decisão do dono em 22/12/2026: a vila tem espaço de sobra para os testes da estrutura.

### Base do jogo

| Nº | Tarefa | Pronta quando |
|---|---|---|
| 135 | **Ferramenta que age no mundo.** Uma tabela diz o que cada objeto faz em cada coisa. Primeiros casos: a caneca enche no poço, a enxada muda a terra | Os dois casos funcionam para o jogador e para um morador, ficam no progresso, e um caso novo é só uma linha |
| 141 | **Salvar em qualquer momento:** fechar na escada, no golpe, com ferramenta na mão, no meio de uma ordem e com a caixa grande erguida, e reabrir | Um teste salva e reabre em cada situação, e ninguém fica preso nem perde objeto |
| 171 | **Pessoa fora do chão, muito de vez em quando.** Achado pela 168: teste `16`, semente 32, uma pessoa a 1,0 e a 1,7 m de altura, uma vez com a caixa grande. 1 em 40 repetições. Reproduzir antes de mexer. **Em observação desde 23/12/2026:** depois da 157, 174 e 134, 61 repetições com vigia de altura a cada passo, e nada. O teste `16` acusa quem passar de 0,9 m: só mexer se ele acusar de novo. **Acusou em 23/12/2026,** depois da 184: a 1,0 m, em (3.6, 2.7), rotina `ajudar`; não voltou em 11 repetições. | Causa explicada, e 100 repetições sem o defeito |

### Para depois

| Nº | Tarefa | Pronta quando |
|---|---|---|
| 19 | Voz: som curto ao falar, diferente para homem, mulher, idoso, criança e monstro | Vai junto com a 138. A pesquisa está no `pesquisa.md`, "Ensinar a cooperar, som e interface" |
| 138 | **Som** | Decisão do dono em 22/12/2026: só quando houver várias coisas prontas, para fazer de uma vez. Até lá, anotar aqui o que vai precisar de som: passos por tipo de chão, golpes, pegar e largar, água do poço, enxada, vozes |
| 139 | **Gerar o jogo como programa** | Precisa baixar os arquivos de exportação da Godot. Fica para quando o dono voltar |
| 142 | **Prova de resistência:** a vila rodando sozinha por horas, sem a memória crescer e sem ninguém preso | Decisão do dono em 22/12/2026: ainda é muito cedo |

**Bem mais para a frente,** por decisão do dono: rotina por hora, com dormir, trabalhar e passear (13), e as características físicas das pessoas.

## Conferir no PC

Feito e testado pelo Claude Code. Falta o dono jogar. **Só a primeira parte segura o próximo passo.** Quem está parado na fila anda com F1 e a caixinha "Anda". 8 troca de pessoa.

### 0. Velocidade de andar e correr

- [ ] Os nossos andam a 1,5 e correm a 3,4 m/s, e os visitantes correm a 3,9 a 5,3. Qual ficou melhor no nosso mapa?

### 1. A npc57, a mais nova

Cabelo ruivo, à direita da npc56. É a npc56 com a interação com objetos refeita.

- [ ] **Mão no banco e na cerca (236):** correr e pular o encosto do banco e a cerca, com F4. A mão pousa e sai de um jeito natural?
- [ ] **Lutar com o graveto e com a espada (237):** Q, clicar três vezes no ritmo, em alguém. A sequência agrada? O peso e a velocidade estão bons? E segurar o clique com a espada?
- [ ] **Andar em guarda e defender com a arma (237):** as pernas são as do andar comum. A espada atravessada na frente do corpo defende bem?
- [ ] **Pegar e pôr (238):** espada, graveto, flor e enxada, do chão. A mão ainda parece entrar nele? E o balde, ao andar?

### 1b. A npc56

Cabelo azul, na segunda fila, à esquerda da npc55. É a npc55, com a mesma luta que ele aprovou, e cinco consertos.

- [ ] **Rolar (232):** correndo e C, ao lado da npc53: ficou igual? E a esquiva em guarda (Q, Shift com uma direção), que voltou a usar o mesmo rolar: agrada mais que a da npc55?
- [ ] **Agachar (235):** C, andar para todo lado e levantar. Ela agora fica com um joelho à frente, na mesma altura parada e andando. Agrada?
- [ ] **Pescoço (233) e coxa (234):** em guarda e dando socos, de lado, com F4.
- [ ] **Mão (227), de perto (F4):** parada e andando, ao lado da npc55 e do npc_z06.

Da npc55, que vale para as duas:

- [ ] **Apanhar e cair (225):** deixar outra pessoa bater nela. A defesa do corpo inteiro agrada? Cair para longe de quem bateu?
- [ ] **Só para ver (225, 226):** F1, clicar nela, e na ficha tocar cavar, começar a empurrar, empurrar, parar de empurrar e guardar no bolso.

### 2. A npc54, a que importa

Cabelo loiro-escuro, à direita da npc53. Ela tem tudo das anteriores: não é preciso jogar com as outras, só comparar quando houver dúvida.

- [ ] **Andar e correr (195, 196, 215):** começar, parar, virar para todo lado, meia-volta. Ombros, braços e mãos estão bons? Ela responde bem às teclas? Parar um pouco adiante incomoda?
- [ ] **Virar, sentar e agachar (207, 221):** pedir algo a ela pelas costas; sentar e levantar de um banco; agachar e levantar (C), e andar agachada; deixá-la parada uns 20 s. Algo demora demais?
- [ ] **Pular (204, 221):** parada, andando e correndo. O pé sai e pousa sem arrastar? Ela continua andando sem tranco?
- [ ] **Mão e punho (191, 217), de perto (F4):** parada, andando e em guarda (Q). Os dedos tiram a sensação estranha? O punho parece um punho?
- [ ] **Luta (98, 157, 178, 218, 219):** a sequência de socos, o soco forte e o chute, em alguém e nos bonecos. O punho encosta? O chute e a coxa estão bons? No bloqueio (botão direito), os dois olhos aparecem? Clicar no ritmo dá quatro socos, sem parecer fila? Shift com uma direção rola para lá?
- [ ] **Rosto (115, 216), de perto (F4):** falar com ela, acenar, comemorar, socar, apanhar, e com pouca vida. Alguma cara está exagerada ou fraca? Na câmera normal dá para ler?
- [ ] **Subir (174, 220):** mesa, muro baixo, médio e alto, e escada. Mandar alguém para cima da mesa e subir também: ela vai para o lado?
- [ ] **Ombro e pele (181, 222):** acenar, comemorar e virar a cabeça. O ombro está liso?
- [ ] **Cair e levantar (182, 183):** a perna está natural? Ela e quem a derrubou se olham?
- [ ] **Pegar e pôr (205, 213):** à direita da npc54, no gramado, há uma caixa e uma mesa. Pegar (E) a caixa, virar parada, andar e pôr no chão e na mesa. Do chão leva uns 2 s, e da mesa, até 3: demora demais? Soltar perto de uma mesa põe nela: é o que se espera?
- [ ] **Segurar (202, 203, 206):** ao lado da npc51 há enxada, lampião, flor e balde. Pegar cada um e andar, correr, virar, agachar e sentar. A enxada atravessada na frente do corpo agrada, ou melhor no ombro? O lampião ainda não ilumina, e a capina ainda é a antiga (193).
- [ ] **Arremessar (158, 185):** pegar o graveto, segurar T e soltar; E desiste. A força, a distância e a curva agradam?
- [ ] **Cerca (159):** correr até ela e apertar Espaço; rolar (C correndo). Mantém a corrida, sem tranco?
- [ ] **A npc31, de cabelo preto (220):** subir na mesa e no muro. É a subida do homem.

Respondido em 23/12/2026, com a npc45: correr, "não perfeito, mas bem melhor que antes"; mirar andando, a lentidão está "aceitável"; a mão, melhor, mas com algo estranho (daí a 191).

### 3. A vila e os moradores

- [ ] **145 e 210, silhueta:** andar atrás da árvore, da rocha e da casa, de dia e de noite. A cor e a força agradam? Sentada no banco, não pode haver azul
- [ ] **176, 112 e 164, encostado em objeto:** agachar, pegar algo, socar e rolar junto da casinha, do poço e de uma pedra. O corpo recua sem parecer estranho?
- [ ] **113, pé no chão, em todos:** parar, virar parado, mudar de lado em guarda. O pé dá um passinho, sem arrastar?
- [ ] **84 e 186, mão dada:** E em um morador, andar, correr reto e fazer curvas. As mãos se encontram?
- [ ] **170 e 136, ordens:** dar a espada a um morador e pedir: F segurado, "Na mão...", "Arremesse...", Z. Depois, "Vários passos...": pegue a enxada, vá até Z, use, "É só isso". Fechar o jogo no meio e reabrir: ele continua do mesmo passo
- [ ] **172, recado:** pedir a alguém para mandar uma pessoa longe largar o que tem na mão. Ela só obedece quando ouve
- [ ] **143, caminho fechado:** mandar alguém levar, seguir ou dar recado sem haver caminho. O tempo até desistir (uns 40 s) parece natural?
- [ ] **122 a 127, a área de testes no leste:** Esc, "Ir para...", e escolher a estação. As placas se leem? Falta alguma? Pedir a caixa grande para Largo e depois para Estreito: neste, ele avisa que não há caminho
- [ ] **31 e 167, caixa grande:** segurando F: "Caixa grande...", "Ajude a erguer", e andar com ela. "Chame alguém e leve...". "Ajude a erguer" e não ir ajudar: em até 40 s ela larga. Sozinho aparece "1 de 2"
- [ ] **114, usar os objetos:** botão esquerdo com graveto, caneca, enxada e espada. Os botões são bons?
- [ ] **55, muita gente:** girar e afastar a câmera depressa. Ninguém pode aparecer congelado
- [ ] **163, degrau baixo:** na estação dos degraus, os dois primeiros se sobem andando, sem tranco?

### 4. Telas e Modo Editor

- [ ] **147 e 190:** F5 abre direto no jogo, na última vaga. A tela das três vagas fica em Esc, "Sair para a tela inicial"
- [ ] **144, textos:** o menu, os controles, as opções e o Modo Editor. Tudo escrito como antes?
- [ ] **121 e 131:** F1, mudar uma pedra de lugar, salvar (Ctrl + S), sair, e ver um morador dar a volta nela
- [ ] **45 e 85:** F1, botão direito na npc26: trocar o cabelo na ficha, e tocar os movimentos "só para ver"
- [ ] **51 e 52:** grupos que abrem e fecham; em PESSOA NOVA, clicar em `feminino` e em `masculino`
- [ ] **30:** colocar algumas das peças de natureza e dizer quais ficam

### 5. Só se sobrar vontade: o visual e as pessoas antigas

- [ ] **34:** as duas casinhas e as duas mesas ao norte, a oeste da estrada: low poly à esquerda, voxel à direita. Qual combina mais com as pessoas?
- [ ] **120:** as casas aparecem de frente. A luz e as sombras continuam boas?
- [ ] **8 e 14:** no Modo Editor, T várias vezes. A noite está escura demais? O dia de 24 minutos está bom?
- [ ] **37:** chegar perto de um chapéu no chão, E para pegar, R para pôr e tirar
- [ ] **73 e 77:** do npc04 ao npc26, todos piscam e olham para a frente ao andar. Ficou natural?
- [ ] **35, 38, 43 e 53:** do npc04 ao npc09 e o npc11, os de corpo pronto. Dá para ver a emenda no pescoço? A saia da npc08 convence?

**Sempre:** algo pareceu errado, apertar 9, escrever e Enter.

## Escolhas do Claude Code que o dono pode mudar

- O molde `masculino` ainda é o `fazendeiro`, que o dono não aprovou como homem padrão. O homem padrão aprovado é o molde `homem`
- Os limites de cada medida do corpo, como até onde alguém pode ser gordo ou alto
- Falar mostra uma frase curta, sem opções
- O jogo começa às 8 h, e um dia dura 24 minutos
- Sair não pergunta nada, porque o progresso é salvo. Só avisa se o mapa tiver mudança não salva
- A segunda roda fica aberta sem segurar nada. Clique ou F confirma, Esc ou botão direito cancela
- Depois de levar todas as caixas, a pessoa avisa e volta a passear
- O grupo com a caixa grande gira e desvia, e avisa antes se não há caminho
- Com "Ajude a erguer", os NPCs esperam alguém dar a direção. Com "Leve para...", um deles guia
- A pessoa tenta por uns 5 segundos antes de desistir
- No recado, quem o leva só entrega e vai embora
- Duplicar uma pessoa cria outra, com o próximo número
- Com quem se fala, a pessoa para o que fazia, se vira e responde

## Com o dono

- [ ] Os links no alto do `pesquisa.md`, que o Claude não conseguiu abrir. Sem pressa
- [ ] Em `_Docs/assets.md`, o link que falta: cenário 04 (28)
- [ ] Aulas de Godot: mudar a velocidade do rapaz, trocar o texto "Sentar" e criar uma pedra de outro tamanho
