# Pendências

O que falta fazer e o que falta o dono conferir. O que já foi feito está no `relatorio.md`.

## Como funciona

1. A ordem é a de "A base primeiro". O resto espera em "Guardadas", por assunto.
2. O dono escolhe uma tarefa pelo número. O Claude Code faz, testa e passa para "Conferir no PC".
3. O dono joga o roteiro e diz os números que falharam. Os outros contam como aprovados e saem da lista.

O número é fixo e nunca é reaproveitado. A próxima tarefa nova é a **269**. O porquê de cada tarefa está no `pesquisa.md`.

## A base primeiro: a ordem de agora

**Decisões do dono em 23/12/2026:** a base antes de salvar, ferramentas e cooperação; e não avançar para objetos enquanto os passos simples não estiverem bons.

**Agora, por decisão do dono em 24/12/2026:** primeiro os consertos do ombro, da coxa e do andar (249, 250 e 251, prontos na npc63 e na npc64); depois o campo de objetos (254, pronto, falta ele jogar); depois as vilas com muita gente (198): três faixas aprovadas em 25/12/2026, e o que falta está na 257. Sem parar entre eles. A npc57, a npc59 e a npc60 estão aprovadas ("muito bom, e muito polido"); a npc61 à npc64 ele ainda não jogou. A npc60 é quem ele controla ao começar.

**Os visitantes (223, 224): o dono jogou com os oito.** O que achou está no `relatorio.md`. **Aprovado por ele em 24/12/2026, sem esperar a npc54:**

| Nº | Tarefa | Pronta quando |
|---|---|---|
| 252 | **Canela na beirada:** ao subir, a da mulher entra até 4,5 cm por uns 7 quadros. **Achado do Claude: só se o dono notar** | `82` com a canela medida |
| 253 | **Subir a parede em um canto:** a perna do lado entra na parede vizinha (`teste_corredor_estreito`, npc62, 21 quadros). A pista só conhece a parede que ela sobe. **Achado do Claude: só se o dono notar** | `vigiar` sem `em_objeto` nesse canto |
| 255 | **Entre a base e o avançado (dono, 25/12/2026). Arco:** puxar, mirar e soltar a flecha, com movimento gravado. A flecha já crava; hoje vai com a mão. Pede um movimento novo (`movimento_novo.md`) | A flecha sai do arco e crava onde a mira diz |
| 256 | **Proposta, esperando o dono. O morador põe no lugar exato e joga na madeira a pedido:** as peças já servem a ele (`plano_para`, `apontar` com o ponto); falta a ordem na roda | "Ponha ali" e "Crave ali" cumpridos por um morador |
| 257 | **Muita gente. O dono aprovou as três faixas em 25/12/2026.** **Feito:** o passo leve, na multidão à vista e fora da tela: uns 15% a menos por quadro com 100 pessoas, sem ninguém na parede. **Falta medir** com janela e o computador livre: `node testes/rodar.mjs medir corpos npc60` em cópia. **Falta a faixa 3** (longe e fora de vista, sem corpo): pede a pessoa como registro, que é a mesma peça do salvar, e mapa maior (132); os dois esperam o dono | 100 pessoas abaixo de 16,6 ms |
| 258 | **Itens prontos, guardada por decisão do dono em 24/12/2026:** agora valem os testes, e não a aparência dos objetos. O teste com o KayKit está no `pesquisa.md` | Quando ele voltar ao assunto |
| 259 | **O ombro de volta aos socos, feito em 24/12/2026** na npc65 e na npc66 (`clavicula_solta`, em `modelos.json`). Chute e armas ficaram presos: no chute solto o ombro faz um dente; nas armas não se vê diferença. O arremesso também o tem de volta | O dono joga e aprova |
| 260 | **Manequins do Link e da Zelda, no mapa desde 24/12/2026,** a pedido do dono e com os arquivos dele, para comparar proporções. **Ele viu em 24/12/2026:** as proporções são diferentes, e a cabeça parece menor. Pediu mais estudo. Medido: `pesquisa.md`, "Proporções". Segue na 265 | Feito |
| 264 | **npc_z09 e npc_z10, no mapa desde 24/12/2026** (Kevin Iglesias, homem e mulher). **Falta o dono jogar** e dizer quais movimentos quer. **Prioridade dada por ele em 25/12/2026:** arco e colher ficam entre a base e o avançado; capinar é avançado e não é prioridade. Candidatos: arco (255), pescar, capinar com as duas mãos (193), martelar, minerar, colher | O dono escolheu, movimento por movimento |
| 265 | **Corpo com proporção nova, feito em 25/12/2026** na npc67 (`homem_p26`, coluna `proporcao`), aprovado pelo dono antes de começar. Feito do corpo da npc65, sem desenho novo. Se a forma não agradar, o plano B é desenho no ChatGPT, onde o dono está logado, e Tripo. A mulher ganhou o mesmo na npc68 (266) | O dono compara com a npc65 e diz se é este o homem padrão |
| 266 | **A mulher com a proporção nova, feita em 25/12/2026** na npc68 (`mulher_p9`) | O dono compara com a npc66 |
| 267 | **Recado ao lado do poço.** O desvio de pessoas da Godot não conhece o poço e empurra quem leva o recado contra ele: 1 falha em 160 sorteios. Ideia testada só em sonda, 0 em 120: na 3ª tentativa, `Pernas._tentar_sair` segue reto para o próximo ponto do caminho por `TEMPO_DE_DESVIO`, sem o desvio. **Achado do Claude: só se o dono notar.** Todos usam as `Pernas` | Teste do poço que falha antes e passa depois, e a suíte |
| 268 | **O homem magro, desenhado magro (25/12/2026).** O dono reprovou a forma da npc67: cintura afinada demais (10,8% da altura; a npc65 tem 13,5 e o Link, vestido, 14) e braço comprido. Na npc68, dúvida: braço comprido, quadril 18% e coxa 25% mais largos que os da Zelda. **Decisões do dono:** desenho no ChatGPT, rosto de 27 anos sugerido, corpo aprovado, gerar no Tripo. **Feito:** desenho em `_Docs/material_corpos/homem_v4/`, modelo em `_Arquivo/Arquivo Novo-vindo de fora/homem_base_tripo_v4.glb` (versão B de 4, 120 créditos; sobram 2.535). É a **npc69** (`homem_p27`), com a cabeça, o cabelo e os movimentos da npc65, no mapa com o sim do dono. **Sabido:** a cueca, mais comprida, ainda faz uma pequena dobra na frente da coxa ao agachar; o pé que apoia escorrega por instantes no `soco_curto` e no `chute` (`vigiar`). **Falta:** o dono jogar. Depois, com o sim dele: o rosto novo, a mulher com a mesma receita, e tirar ou não a npc67 e a npc68 do mapa | O dono aprova a npc69 ao lado da npc65 |
| 261 | **"Joga em Z e pega de volta" falhava às vezes, consertado em 24/12/2026.** Perto da vaga, a `Paciencia` dava por chegado e as `Pernas` não: a pessoa rodeava sem fim. Etapa nova `chegando`, em `paciencia.json` (teste `79`) | Só reabrir se o `79` voltar a falhar. **Irmã rara, consertada em 25/12/2026:** o recado desistia na primeira vez que algo prendia a pessoa por uns 8 s; agora só desiste na hora se não há caminho no mapa (`falar_com.gd`, teste `76`) |
| 262 | **Pescoço no fim do chute, feito em 24/12/2026** (relato do dono). O giro do golpe e o do olhar se somavam: cabeça a 115° do peito. Agora para em 80°, e o que passa de `graus_no_pescoco` vai para o pescoço (`olhar.gd`, teste `38`). O limite agora também vale na gravação (`pescoco_vira`, npc65 e npc66): o `soco_curto` sem alvo ia de 91° para 30° | O dono olha o fim do chute em câmera lenta |
| 263 | **Pegar e pôr mais vivo, e soltar com um toque, feito em 24/12/2026** (relato do dono). As fases da `Pega` se sobrepõem; números em `pegar.json`; testes `68` e `69`. **Consertado depois, no mesmo dia:** com a caneca na mesa o tronco curva uns 38° (eram 52°); com o comprido ela ergue a ponta e recua 0,75 m (eram 0,94 a 1,20); a caixa solta andando sai para o lado. A `pega.gd` foi dividida em 25/12/2026: `plano_da_pega.gd` e `mao_da_pega.gd` | O dono joga e aprova |
| 229 | **Sem prioridade (dono, 24/12/2026).** **A boca: qual o jeito mais eficiente de melhorar a nossa.** Pedido do dono: investigar a da npc_z07, tirar fotos bem de perto e perguntar "está bom?". Ele acha que talvez não precise de osso. Comparar pintura movida (npc_z05), desenho por cima (o nosso) e osso (npc_z07) | Uma folha de fotos de perto, lado a lado, e uma recomendação |
| 243 | **Depois da base. Vida parada:** conversar em pé e sentado, e braços cruzados. Junta a 74 e parte da 161; comparar com os do Mixamo antes de escolher. Abrir, colher, plantar, regar e comer esperam ter objeto que os use (135). `pesquisa.md`, "Aumentar os movimentos" | Conversando, a pessoa se mexe, e o dono escolheu vendo |
| 244 | **Proposta, junto da 193. Tabela de ações:** tirar o jeito de usar da classe do item e pôr em uma linha por ação, com começo, volta e fim. Não muda o mundo: isso é a 135. `pesquisa.md`, "Pessoa e objeto" | Os usos de hoje iguais, antes e depois, e uma ação nova sem código |
| 245 | **Proposta, esperando o dono. Trabalho em bancada:** moer, amassar, cortar e mexer panela, da Kalungis, com um móvel só. Depois da base, com a 135: faltam o móvel e os objetos | As mãos na altura do tampo, sem entrar nele, e entrar e sair sem tranco |

**Não procurar mais personagens agora:** falta aproveitar estes. Procurar de novo só com um alvo, como combate com arma. O que ele responder decide se o plano abaixo continua como está. Depois, se ele quiser: a moça anime do Prashanna135, que precisa de um jeito de abrir `.vrm`.

### Quando a base está completa

1. **Toda ação tem começo, meio e fim gravados:** nenhum `falta` que o jogo use em `movimentos.json`, e nenhum objeto que voa sozinho até a mão.
2. **Tudo combina com tudo:** cada pegada em cada estado do corpo, sem mão solta, objeto dentro do corpo nem tranco. Quem diz é a 212.
3. **Homem e mulher** têm o mesmo.
4. **Pessoa, objeto ou movimento novo é só uma linha de tabela.**
5. **100 pessoas** a mais de 50 quadros por segundo, com `medir`. **Hoje cumpre com 80 (uns 72), e não com 100 (37 a 50)** (198).
6. **O dono jogou e aprovou** cada camada. Em 24/12/2026 aprovou a npc57, a npc59 e a npc60, e disse que só falta o critério 5. Se a base está completa, quem diz é ele.

### O plano de ação

**Rota de 24/12/2026, medida no código e acertada com o dono. Em 24/12/2026 ele mandou fazer do 1 ao 5 sem parar.** **Feitos: 1, 3 e 4,** e o 2 no código. **Faltam: o dono dizer quantas pessoas o jogo precisa (198), e o 5.** Decisões dele: foco na base; varrer é coisa avançada; algo que se empurra no chão deve existir, mas depois da base; o "dente" no ombro (239) entra na npc59. **Régua [Claude]: na base entra o que já existe no jogo e precisa ficar bom. Coisa nova vem depois.** Os passos 1 a 3 do plano antigo (212, 204, 205, 213, 215 a 222) e a 211 estão prontos.

| Passo | Nº | O que é | Pessoa | Depende de | Pronto quando |
|---|---|---|---|---|---|
| **1, feito** | 241 | **O pai dos movimentos** | Nenhuma | Nada | Os 104 movimentos da npc57 e os 96 da npc56 iguais, antes e depois, com os quadros comparados um a um |
| **2, medido** | 198 | **Aliviar o corpo de hoje.** Já não cumpre o critério 5 | Corpo novo, só se a medida pedir | Nada | 100 pessoas abaixo de 20 ms por quadro |
| **3, feito** | 214, 239, 246 | **Só consertos:** a caixa grande de costas e de lado, o "dente" no ombro ao chutar, e a enxada que passa pelo peito | npc59 | 1 | Aprovado em 24/12/2026 |
| **4, feito** | 242, 188, 199 | **Mulher com tudo** | npc60 | 1, 2 e 3 | Os testes `54`, `84` e `97` passam com ela |
| **5** | | **Fechar a base:** a prova inteira, `medir`, `novo_jogo` | | Todos | O dono diz que está completa |
| Depois | 243, 193, 244, 135, 245, 141 | Conversar com gesto, capinar com a gravação e varrer, tabela de ações, ferramenta que age no mundo, algo que se empurra no chão, trabalho em bancada, salvar em qualquer momento | | | **Permissão para começar** |
| Depois | 150, 149, 154 | Cooperação: entregar na mão, ações em dupla, portão de dois | | | **Permissão para começar** |

**Por que nesta ordem, medido em 24/12/2026:**

- **198.** `medir corpos`, 100 andando, duas medidas de cada: `homem_p12` 15,7 e 17,2 ms; `homem_p15` 21,4 e 22,3; `homem_p20` 21,8 e 22,9; `homem_p22` 21,5 e 21,0; `mulher_p5` 15,9 e 17,2. O limite dos 50 quadros por segundo é 20 ms. O salto veio com a mão nova (24 ossos a mais), e a mulher herda o mesmo peso. **Medido só na animação de 100 pessoas:** `homem_p22` 3,0 ms; sem as trilhas dos dedos soltos, 2,2; com dois movimentos misturados, 6,0 contra 4,5. Os dedos explicam uma parte. **Hipótese para o resto, sem prova:** acima de 16,7 ms a Godot faz mais de um passo da física por quadro, de uns 11 ms cada, e o quadro dispara; aí tirar pouco devolve muito. De 2208 trilhas de dedo, 1252 ficam paradas o movimento inteiro, mas não na pose de repouso: tirar sem mais nada mudaria a mão.
- **244 junto da 193, e não antes.** Hoje seis classes de item têm uso, e duas são iguais: sozinha, a tabela seria sistema sem uso. As duas são depois da base.
- **245 depois da base.** Não há bancada, faca nem pilão no jogo, e trabalhar sem resultado (135) é só encenação.

**Medido com o computador livre em 24/12/2026, à noite:** cabem 80 pessoas, e não 100. Os números e o caminho estão na 198.

**O que muda a rota:** 198 sem ganho, o dono decide quantas pessoas o jogo precisa; o que ele reprovar na npc57 vale também para a npc59 e a npc60.

- **Nada para baixar.** O que falta já está em `_Arquivo/`, medido em `pesquisa.md`, "O que completa a base".
- **Só se o dono notar falta:** 208 e 209. **Sobras pequenas,** entre um passo e outro: 200 e 201.

### As tarefas do plano

| Nº | Tarefa | Pronta quando |
|---|---|---|
| 193 | **Sem prioridade (dono, 25/12/2026):** é uma ferramenta só. **Movimentos de trabalho,** com a ferramenta na mão. As gravações são da Kalungis (pasta `06`, ver `assets.md`), lidas pelo `kalungis.mjs`. O conjunto `homem_trabalha` já traz `capinar`, natural no estúdio, só no `homem_p13` (npc46, fora do mapa): falta somá-lo ao conjunto da próxima pessoa. O `cavar` já está no `homem_p20` (npc55), só para ver: falta a pá. No jogo, a capina ainda é por poses. **Tentado em 23/12/2026 e desfeito:** só ligar o movimento ao uso não serve. Na gravação a esquerda vai à frente, com o polegar para longe da lâmina, e a direita na ponta do cabo, a 40 cm. Espelhado, a enxada fica de ponta-cabeça; sem espelhar, a lâmina bate na altura da cintura, virada para cima. **Falta:** na `Empunhadura`, a ferramenta seguir a linha entre as duas mãos, com a lâmina para baixo, a direita escorregar para a ponta do cabo, e a esquerda ir para a frente dela; o bom trecho é de 3,5 a 9,75 s, com dois golpes. Só então trocar as três poses do uso, em `objetos_de_mao.json`, para quem tem o movimento. Resolve o defeito que a prova da base anota: a ponta da enxada passa pelo peito ao capinar. Depois: varrer, serrar, foice, bigorna **Medido em 24/12/2026,** no esqueleto da gravação: de 5,5 a 9,75 s, com a direita na ponta do cabo e a esquerda a 40 a 48 cm, uma enxada de 1,38 m (a nossa tem 1,40) na linha das duas mãos vai de 2,3 m de altura a 5 cm do chão. As mãos quase não correm pelo cabo. `A_Maid_Sweep` é mais fácil: de 4 a 9,75 s a ponta de um cabo de 1,35 m fica de 1 a 37 cm do chão. O que muda no código é a ferramenta seguir a linha das duas mãos | A pessoa capina com a enxada nas duas mãos, começa e para sem salto, e o `97` não anota mais a enxada |
| 198 | **Aliviar o corpo de hoje com muita gente. Medido em 24/12/2026, com o computador livre,** `medir corpos`, todos andando e à vista, duas medidas: npc60 com 40, 6,5 ms; com 60, 8,8; com 80, 13,9; **com 100, 27,5 e 23,9.** Com 100: npc59, 23,2 e 20,0; npc61, 22,7 e 24,4; npc62, 21,2 e 22,8. **O critério 5 cumpre com 80, e não com 100.** O corpo sozinho engana (`homem_p23` 19,3 e 18,3): sem os pacotes, é mais leve. **Onde vai, por relógio, sem desenhar, 16,6 ms:** o passo do `Humano` 10,3 (`move_and_slide` 3; acelerar, girar, degrau e `animador.mover` uns 0,7 cada), animação 4, `Atencao` 1,5, `Rosto` 1. Nenhuma peça sozinha resolve. **Suposição:** acima de 16,7 ms a física roda duas vezes em alguns quadros, e por isso o salto de 80 para 100. **Caminho, se o dono quiser 100:** quem está longe do jogador anda e pensa em passos alternados. `TIME_PHYSICS_PROCESS` não serve para isto: mostra o pior do segundo, e não a média **O dono respondeu em 24/12/2026: o máximo possível,** com vilas vivas e NPCs lutando ao longe contra "monstros" ou outros NPCs. Pesquisar antes de mexer | A pesquisa no `pesquisa.md`, uma proposta aprovada, e `medir corpos` com mais gente que hoje abaixo de 20 ms |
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

**Antes das roupas, por decisão do dono (21/12/2026):** segurar ferramentas (feito) e expressões do rosto (feitas; o que falta está na 115 e na 188). Os corpos padrão são a npc60 e a npc59.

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

### 0b. A npc65 e a npc66

Cabelo verde-azulado e rosa, à direita da npc64 e antes dos manequins.

- [ ] **Socos (259):** os cinco, ao lado da npc55. Têm a mesma força? O da npc66 agrada, um pouco mais contido?
- [ ] **Pescoço (262):** o fim do chute que derruba, em câmera lenta e de perto.
- [ ] **Pegar, pôr e soltar (263),** no campo dos objetos: ficou rápido e natural? Um toque em E solta, segurar E escolhe onde pôr. Soltar correndo, com caneca e com caixa. Tirar a caneca e a espada da mesa, com a npc65 e a npc66.

### 0c. A npc69, o corpo novo (268)

Cabelo verde-azulado, como a npc65, sozinha na frente da fila, ao lado do chapéu de palha. A forma da npc67 o dono já reprovou; a da npc68 está em dúvida.

- [ ] **A forma,** ao lado da npc65: é este o homem padrão? Magro demais, de menos, ou certo?
- [ ] **Em movimento:** andar, correr, socar, sentar e tirar a caneca da mesa. Ele se curva menos?

### 1. A npc63 e a npc64

A npc63, cabelo loiro-mel, e a npc64, cabelo vinho, são as duas últimas da fila, à direita. São elas com três consertos: comparar com a npc60 e a npc59.

- [ ] **Ombro (249), nas duas:** entrar em guarda e olhar de baixo e por trás, como nas suas fotos. O alto do ombro desce liso até o braço?
- [ ] **Coxa (250), npc63:** chutar em câmera lenta. A coxa entra na virilha sem degrau?
- [ ] **Andar (251), npc64 ao lado da npc62:** o "tropeço" sumiu? Qual dos dois andares fica?

### 1b. O campo de objetos (254)

Ao sul do campo dos movimentos. No menu, "Ir para...". Cada placa é uma estação.

- [ ] **Lugar certo:** pegar uma caixa, segurar E, apontar o quadro branco com o mouse, girar com a roda e soltar. O quadro mede o erro. Segurar E é o jeito bom? Empilhar a segunda caixa em cima.
- [ ] **Cravar:** jogar (T) a flecha, a machadinha e a espada na madeira, na pedra e no boneco, e arrancar com E. O voo e a hora de cravar parecem certos?
- [ ] **Jogar:** acertar os dois cestos com a caneca e com a caixa.
- [ ] **Pegar e pôr:** as três alturas.
- [ ] **Levar:** o ziguezague com a caixa, até o quadro no fim.
- [ ] **A dois:** com um morador, levar a caixa grande pelo portão até "Carga".

### 2. A npc61 e a npc62

A npc61, cabelo roxo, e a npc62, cabelo azul, estão ao norte, junto das casinhas. São a npc60 e a npc59 com os consertos: comparar com elas. Tudo daqui vale também na npc63 e na npc64.

- [ ] **Olhos (228), de perto, com F4:** andar em volta de alguém e parar. Os olhos vão antes da cabeça? Parada, ela dá pequenas olhadas: natural ou nervoso? Ao apanhar, a íris encolhe
- [ ] **Luta (231):** bater e sair andando ou correndo no meio do golpe. Ficou mais macio?
- [ ] **Muro (240) e escada (248):** subir no muro, a mão passa por fora da pedra. Descer a escada: a mão vai direto da vara ao degrau
- [ ] **Caixa grande (247):** com ajuda, erguer e andar. As mãos fecham na alça de corda. Ela agora leva os braços para baixo: agrada?

### 3. A npc31

- [ ] **Subir (220),** cabelo preto: na mesa e no muro. É a subida do homem

### 4. A vila e os moradores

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

### 5. Telas e Modo Editor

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
