# Estrutura

Como o projeto é montado, para criar coisas novas sem mexer no que já funciona.

Nesta ordem: peças, pastas, tabelas, receitas, modelos, testes e medidas.

**Técnico:** Godot 4.8 versão padrão, GDScript com tipos, Forward+, física Jolt. O F5 abre direto o jogo, `cenas/principal.tscn`, na última vaga usada. A `cenas/interface/tela_inicial.tscn` só se abre pelo menu do Esc.

## A ideia

O código trata de **corpos** e **ações**. O visual é uma camada por cima, e os dados ficam em tabelas.

| Peça | Faz | Não sabe |
|---|---|---|
| Humano | O corpo: anda, corre, pula e faz gestos | Quem manda nele, nem como ele aparece |
| Carregador | As mãos: segura um objeto ou a mão de alguém. `item` é o que tem; `esta_carregando` é só com os dois braços ocupados; `na_mao` é o que vai em uma mão. `acertar` põe dedos e braços conforme o momento | O que será feito com ele |
| Maos | Encostam a palma na superfície do que a pessoa segura, de qualquer tamanho e forma, ou fazem uma pose, como a defesa. Na pista, apoiam a mão onde a Manobra diz, puxam o corpo se o braço é curto e tiram o pé de dentro da parede | O que é o objeto |
| Olhar | Vira a cabeça, o pescoço e um pouco do peito para um ponto, por cima do movimento | Para onde olhar |
| Braco | As contas de dobrar um braço para a mão chegar a um ponto. Não guarda nada | Quem pediu |
| Dedos | Fecha cada mão em uma pegada, por cima do movimento: punho, cabo, caneca | O que a pessoa segura |
| DedosNoChao | Enquanto pega ou põe, estica o dedo que passaria do chão ou da mesa. É o último a mexer no esqueleto | De onde vem a altura: quem diz é a Pega |
| Empunhadura | O braço de quem tem um objeto em uma mão: a pose dele, que gira com o peito, e a esquerda no segundo cabo. Se a esquerda não alcança, a direita chega a ferramenta para perto | Os dedos, e quando usar |
| ObjetoDeMao | Um Carregavel de uma mão só, que não atrapalha andar, correr nem pular. Diz onde se segura | Quem o segura |
| Pegadas | Junta pegada, classe e objeto em uma linha só, e acha a medida da mão de cada corpo | Quem segura |
| Uso | Usa o que está na mão: um movimento do corpo todo, ou poses do braço | O que cada objeto faz |
| Arremesso | Mirar, jogar ou desistir do que está nas mãos, e a conta da curva. Uma mão: um movimento do corpo. Dois braços: eles empurram o objeto. Quem tem `mira_andando` anda enquanto mira | O que acontece depois que ele sai |
| Voo | O que um Carregavel ganha ao ser jogado e perde ao parar: rebate, machuca pelo peso e pela rapidez, e não atravessa parede. O afiado crava no que é de madeira: olha o caminho do próximo passo, antes de a física rebater | Quem jogou, e de que jeito |
| Materiais | De que é feito cada objeto do mapa, pelo tipo (`dados/materiais.json`) | O que se faz com isso |
| Curva | Desenha a mira do arremesso | Como a conta é feita |
| Fantasma | Mostra o objeto, transparente, onde a pessoa vai pôr: verde se dá, vermelho se não | Por que não dá |
| Atencao | Escolhe para onde a pessoa olha: o oponente, quem fala, para onde vai virar, e o que está em volta. Quem derruba e quem cai se olham (`lembrar`) até 2,5 s depois de ele ficar em pé | Como a cabeça vira |
| Estatura | Em pé, agachado ou encolhido, e se o corpo cabe em um lugar | Por que mudou |
| Passo | Velocidade, giro, inclinação na curva, a freada de quem `firma_o_pe`, degrau de até 0,2 m e altura da queda | Para onde a pessoa quer ir |
| Rosto | Escolhe a expressão: a primeira situação verdadeira da lista. Só em quem tem `expressoes` | Como se desenha: é da Expressao e do `pessoa.gdshader` |
| Pausa | Para a animação e os ajustes do esqueleto de quem está fora da tela, e volta na pose certa. Com mais de 60 pessoas à vista, elas revezam a animação: cada uma avança o dobro, quadro sim, quadro não (`MUITAS`, `POUCAS`). Nos dois casos ela libera o **passo leve** (`passos_leves`): quem anda reto, com o caminho já visto livre, segue na mesma velocidade sem refazer as contas (`Passo.andar_leve`), e qualquer mudança traz o passo inteiro de volta. Teste `80`, e `medir leves` para o peso | O que a pessoa faz: quem diz se a pose importa é `Humano.pose_importa` |
| ProgressoDaPessoa | O que se salva de uma pessoa | Quando salvar |
| Aperto | De mão dada, diz o ponto em que as duas mãos se encontram, uma vez por quadro. Correndo, os dois braços ficam quase esticados. Quem leva os braços são as Maos | Por que estão de mão dada |
| Investida | No golpe com o corpo todo, mantém o quadril em cima do corpo que colide e leva o punho à pele do alvo. Quem anda o caminho é a Luta | Que golpe é, nem quem apanha |
| Pisada | Prende no chão o pé apoiado enquanto um movimento de pé vira outro, e na virada parada. Longe demais, dá um passinho. Também põe o peso para trás em quem freia (`pesar`) | Que movimento é |
| Desvio | Tira tronco, braços e pernas de dentro das paredes, por último | O que é a parede |
| Luta | Guarda, golpes, defesa e em quem o golpe vai, para jogador e NPC | O que acontece com quem apanha |
| Anel | Os cubinhos no chão em volta de quem o golpe do jogador vai acertar, só em guarda | Como o alvo é escolhido |
| Escalada | Monta os passos de subir em muro e em escada, para o corpo que sabe `subir_muro` (do `homem_p11` em diante, `mulher_p4` e `mulher_p5`): por onde entra, o ritmo de cada parte, onde mãos e pés se apoiam e quando ela sai andando. A Manobra faz os passos. Os outros corpos continuam no jeito antigo | Que obstáculo é |
| ApoioDosPes | Na escalada, prende a ponta do pé onde pisou, e a perna dobra. Também emenda uma pose na outra no tempo que se pedir | Por que o pé está ali |
| Manobra | Passa por cerca, muro e escada, rola, esquiva e abaixa. Mede o obstáculo e escolhe o movimento pela altura | Que obstáculo é |
| Impacto | As lascas que voam quando um golpe acerta | Quem bateu |
| Gravador | Guarda os últimos 6 segundos de quem está perto: lugar, movimento, a pose final de cada osso e os comandos apertados. Só ao rodar pela Godot | O que é defeito |
| Relato | A tecla 9: a pergunta, a foto e o arquivo em `_Docs/relatos/` | Como refazer a cena |
| Desenhos | Os desenhos de conferência da tecla 6: olhar, alcance dos golpes, caminho de pulos e subidas, mãos e caminho dos NPCs | O que cada um quer dizer no jogo |
| Tombo | Balançar, cair, ir ao chão e levantar | Se foi um golpe ou uma queda |
| Vida | Conta o que falta para morrer, e aparece quando a pessoa se fere | Quem feriu |
| Vestuario | O que a pessoa usa no corpo. Hoje, só o chapéu | Quem mandou pôr ou tirar |
| Interator | Acha o que está ao alcance e escolhe o melhor alvo | O que acontece ao usar |
| Ocupacao | Prende o Humano a um Posto, e cuida de entrar e sair | Se é um banco ou uma alça |
| Fala | Mostra o que a pessoa diz | Por que ela disse |
| ControleJogador | Passa o teclado para um Humano | Como o Humano se mexe |
| Cabeca | Decide e obedece, quando o teclado não manda na pessoa | Como se chega a um lugar |
| Paciencia | Decide se a pessoa avança no que a rotina quer, ou se é hora de tentar de outro jeito ou desistir | O que fazer em cada caso: é da Rotina |
| Pernas | Leva a pessoa até um lugar, sem ficar presa | Por que está indo |
| Rotina | O que a pessoa está fazendo, por conta própria ou a pedido | Como cada passo é cumprido |
| AnimadorHumano | Escolhe e mistura as animações, os gestos e as poses. `mirar` põe o tronco e os braços de um movimento por cima das pernas que andam. Também mostra um movimento a pedido do Modo Editor | O nome das animações no modelo |
| Movimentos | Lê a tabela pai e responde: reserva, tipo, passagem entre dois movimentos | Qual gravação cada corpo usa |
| Virada | Parte do Passo: virar no lugar pelo movimento gravado, com o corpo girando junto com os pés. Só acima de 50°, e só para o modelo que sabe. Andar a interrompe na hora. Com uma caixa nos braços, só para quem tem a `Pega` | Para onde virar |
| Pulo | Parte do Passo: escolhe o movimento do pulo pelo passo e pelo pé que está no chão, diz em que fase o passo continua, e guarda as duas tolerâncias (`dados/pulos.json`). Quem não sabe os gravados usa o `pular` de sempre | Quais teclas |
| Pega | Parte do Carregador: pegar e pôr com o corpo, em qualquer altura (`dados/pegar.json`). Conta as fases e leva o corpo. O que fazer vem de um plano, dos `planos` (PlanoDaPega), e `por_conforme(plano)` faz. As fases estão no alto de `pega.gd`, e se sobrepõem: o corpo desliza enquanto desce, e o braço guarda enquanto sobe. `Carregador.por_ou_soltar` põe com cuidado; `Carregador.soltar`, o toque em E, só abre as mãos (`Carregavel.ser_solto`). Quem conta os passos é a `Manobra`. Só para o corpo que sabe `erguer_com_as_duas`; os outros, como antes | Qual é o objeto |
| PlanoDaPega | Parte da Pega: escolhe, sem mexer em nada, o movimento pela altura, de onde chegar, como a mão envolve o cabo e onde pôr. `pega.planos.plano_para(ponto, giro)` diz se dá em um ponto escolhido | Em que fase ela está |
| MaoDaPega | Parte da Pega: a cada quadro, onde ficam a mão direita, ou a caixa entre as duas, e o que ela gira na mão | Quando cada fase começa: lê da Pega |
| Arranque | Parte do AnimadorHumano: começar a andar ou a correr, e parar, pelo movimento gravado, com o pé que está mais perto. Enquanto dura, o `Passo` anda na rapidez dele. Só para o modelo que sabe os movimentos | Quais teclas |
| Aparencia | Mostra o modelo e diz qual animação serve para cada ação | Regras do jogo |
| Formas | Mede a malha que aparece: tamanho, e onde um raio toca | Para que vão usar a medida |
| Interagivel | Diz o que acontece quando alguém usa ou pega algo, e quais opções aparecem na roda | Se é jogador ou NPC |
| Posto | Prende uma pessoa a um lugar de um objeto: um assento, uma alça | O que o objeto faz com ela |
| CargaPesada | Junta a força de quem segura as alças, sobe e leva o grupo. Com dois, vira para um ir atrás do outro, e acha o rumo para dar a volta em algo | Quem são as pessoas, nem por que ajudam |
| Contagem | Temporária: "1 de 2" em cima da carga enquanto falta gente. Para tirar, apagar `contagem.gd` e o nó `Contagem` da `caixa_grande.tscn` | Por que falta |
| Roda | Mostra opções e faz a escolhida | O que as opções são |
| Pedidos | Monta a lista do que se pode pedir a uma pessoa | Quem vai entregar a ordem |
| Alvos | Quem pode apanhar é quem está no grupo `Luta.ALVOS` e responde `aceita_golpe`, `apanhar` (de alguém), `ser_atingido` (de um objeto) e `mira`: as pessoas e o Boneco | Quem bateu |
| Blocos | Um obstáculo feito de uma lista de caixas, na própria cena | Para que serve |
| Boneco | Apanha, balança e volta ao normal sozinho | Quem bateu |
| Marca | Um quadro no mapa que mede o que se pôs nele: centímetros do meio e graus até o lado mais perto. `largura` e `fundura` na linha dela em `mundo.json` | Quem pôs |
| Placa | Um nome no mapa para onde o menu de pausa leva | O que há ao lado dela |
| Lugar | Um ponto do mapa com nome, e as vagas dentro dele | O que fazem com ele |
| FichaDaPessoa | Mostra tudo o que está acoplado a uma pessoa, e lista os movimentos por classe. Coluna nova nas tabelas aparece sozinha | Como mudar |
| ListaDoEditor | Mostra pessoas e objetos em grupos que abrem e fecham, e avisa o que foi escolhido | O que o Modo Editor faz com a escolha |
| Montagem | Junta peças de modelos diferentes em uma pessoa | De quem são as peças, nem por quê |
| Pessoas | Monta uma pessoa a partir das tabelas | Onde ela está no mapa |
| Mundo | Monta e salva o mapa | O que cada objeto faz |
| ModoEditor | O editor de mapa do F1. A `MiraDoEditor` diz para onde o mouse aponta, e o `PessoasDoEditor` faz o que é de pessoa: andar, trocar peça, mostrar movimento | Como o mapa é gravado |
| Observador | As teclas de achar defeito (F2, F3, F4, 5, 6 e 8), só ao rodar pela Godot | O que é defeito |
| MenuPausa | O menu do Esc, com a lista de controles (`CONTROLES`) | O que cada tecla faz |
| CameraIsometrica | Segue quem se joga, gira e aproxima | Quem é ele |
| Rotulo | Texto no mundo, do mesmo tamanho em qualquer zoom | O que está escrito |
| Quadrados | A lista de quadrados do mapa: onde cada um fica, e o que está dentro do mapa | O que há em cada um |
| Cenario | Monta o chão, o piso de segurança e as paredes de cada quadrado | Quem anda nele |
| Enfeites | Monta o capim, e refaz só o bloco em que um tapete mudou | Por que o tapete mudou |
| Caminhos | Calcula por onde dá para andar, sozinho ou em grupo, um quadrado por vez | Quem vai andar |
| Passagem | Liga os dois lados de um obstáculo, para o NPC saber que dá para passar | Como se passa |
| Opcoes | Guarda a tela, o tamanho da interface e as teclas trocadas em `user://opcoes.json`, fora do progresso | Como se escolhe |
| TelaDeOpcoes | A página Opções, uma cena só para o menu de pausa e a tela inicial | Onde fica guardado |
| TelaInicial | Mostra as três vagas, entra em uma, apaga e abre as Opções | Como o progresso é guardado |
| Confirmacao | O botão que pergunta e só vale no segundo clique | O que o botão faz |
| Teclas | O nome da tecla de cada comando, e a troca dela | Quem pediu a troca |
| Textos | Devolve a frase de uma chave de `textos.json`, e preenche os botões de uma cena | Quem fala ou mostra |
| Relogio | Conta a hora e o dia | O que muda com a hora |
| Progresso | Guarda e devolve o que mudou no jogo, em uma de três vagas | O que cada peça guarda |

## Pastas

| Pasta | Conteúdo |
|---|---|
| `cenas/aparencias/` | Uma pasta por coleção, e nela um arquivo por aparência |
| `cenas/interface/` | Menus, textos e o tema com as cores |
| `cenas/objetos/` | Um objeto do mapa por arquivo |
| `visitantes/` | Personagens prontos de outros autores, para comparar com os nossos. Ver "Visitantes" |
| `cenas/pessoas/` | O corpo padrão |
| `dados/` | As tabelas e o mapa |
| `scripts/apoio/` | Ferramentas usadas por várias peças: tabelas, medidas e lugares |
| `scripts/interacao/` | O que se usa e o que se carrega |
| `scripts/interface/` | Câmera, menu, Modo Editor e textos |
| `scripts/mundo/` | Mapa, caminhos, hora, céu e progresso |
| `scripts/pessoas/` | Corpo, cabeça, aparência e teclado |
| `scripts/rotinas/` | Uma atividade por arquivo. `rotina.gd` é a base de todas, `falar_com` é a de quem procura alguém para dizer algo, e `varios_passos` guarda uma lista delas |
| `novo_jogo/` | O que faz um jogo novo com esta base. Ver "Começar outro jogo com esta base" |
| `shaders/` | O que a placa de vídeo pinta: chão, pessoas, silhueta e régua do estúdio |
| `testes/` | Confere tudo de uma vez |
| `vila_modelos/` | Os modelos e os scripts que os geram |
| `_Docs/` | Os documentos |
| `_Arquivo/` | Assets baixados e backup do dono, fora do Git |
| `_Copias/` | Cópias de antes de cada bloco e as dos ajudantes, fora do Git |

A Godot ignora `testes/`, `novo_jogo/`, `vila_modelos/ferramentas/`, `vila_modelos/gravacoes/`, `_Docs/`, `_Arquivo/` e `_Copias/`, por causa do arquivo `.gdignore` em cada uma.

## Tabelas

**`dados/textos.json`** tem tudo o que o jogador lê: falas, pedidos, avisos, botões, controles e o Modo Editor. A chave é `assunto.nome`; `%s` e `%d` são preenchidos pelo código, e a quantidade e a ordem deles não mudam. Texto novo: uma linha aqui e `Textos.de("assunto.nome", [valores])`; em cena, a chave vai no próprio texto do botão ou na `acao` e no `aviso` do Interagivel. O teste `23` acusa chave que falta, que sobra ou frase solta no código. Nomes de pessoas, objetos, lugares e movimentos ficam nas tabelas deles.

**Herdar de outra linha.** Em qualquer tabela de `dados/` e nas de `vila_modelos/tabelas/`, `{"como": "outra_linha", ...}` vale o mesmo que a outra linha, e só muda o que estiver escrito. Troca a coluna inteira, e a outra pode herdar também. É assim que um corpo novo leva a mão, as pegadas e as poses do anterior: `"homem_p12": {"como": "homem_p10"}`. Quem lê é o `Tabela.ler`, no jogo, e o `tabelas.mjs`, nos modelos. Teste `84`.

**`dados/moldes.json`** diz como a pessoa é. **`homem_padrao` (a npc59) e `mulher_padrao` (a npc60) são os pais das pessoas novas:** o corpo, a cabeça, o cabelo e os pacotes que o dono já aprovou. `pessoa` tem o que é de todos (fala, rotina, velocidades); com `so_pai`, só existe para os outros dizerem `"como":"pessoa"`, e quem lê a tabela não o vê. No máximo dois níveis. `homem` é o do corpo da npc39, usado nos testes. `feminino` (a `cargo_pants_girl`) e `masculino` (o `fazendeiro`) são os primeiros feitos de peças: as pessoas da npc04 à npc57 usam um deles e trocam as `pecas`. `rapaz`, `moca` e `velho` são os de cubos.

**`dados/pacotes.json`** diz o que a pessoa sabe fazer, em grupos com nome: `alca`, `anda`, `emenda`, `luta`, `mao_no_chao`, `rosto`, `segura`. A coluna `pacotes`, no molde ou na pessoa, é a lista deles, e as duas listas se somam. **A ordem é uma só: a pessoa ganha do pacote, e o pacote ganha do molde.** Uma coluna é de um pacote só. `pede` são os movimentos que o corpo precisa saber. **Aprovado pelo dono, sobe:** o pacote ou o corpo entra na linha do `homem_padrao` e na do `mulher_padrao`. Esperando aprovação, só na npc61 e na npc62: `alca` e `emenda`. Quem não pode mudar junto diz o valor na própria linha, mesmo igual ao do pai. A ficha do Modo Editor mostra, entre parênteses, o pacote de cada valor (`Pessoas.origem_de`). Teste `61`.
**`dados/npcs.json`** diz quem ela é: npc01, npc02 e assim por diante. Cada um aponta para um molde, e o que estiver na linha dele vale por cima.
**`dados/partes.json`** tem uma linha por tipo de peça: as malhas que ela traz do seu modelo, as pastas onde estão os modelos, se é obrigatória e se só entra em careca.

**`dados/movimentos.json`** é a tabela pai: todo movimento que uma pessoa pode ter, uma linha por nome, na ordem da ficha. Quem lê é o `Movimentos`. O corpo só diz de onde vem cada um (`animacoes.json`), e nunca inventa um nome. Testes: `92` (a tabela), `32` (todo movimento gravado está nela) e `93` (as passagens).

| Coluna | O que diz |
|---|---|
| `classe`, `mostra`, `so_para_ver` | O grupo e o nome na ficha, e se o jogo ainda não o usa |
| `camada` | `base`, `mundo`, `maos` ou `acoes`: ver `movimento_novo.md` |
| `reserva` | O que usar quando o corpo não o tem. Toda reserva acaba em `parado` |
| `tipo` | `passo` (troca de um para outro no mesmo pé), `em_pe` (espera no lugar) ou `passagem` (curto, entre dois outros) |
| `de`, `acaba_em` | Só na passagem: de qual sai e em qual acaba. Sem `de`, sai de qualquer um, como o pouso |
| `vira` | Só na passagem: graus que ela vira a pessoa, com a esquerda positiva. Quem usa é a `Virada` |
| `varia` | Só na passagem: quem está parado a faz de vez em quando |
| `ritmo` | Quantas vezes mais rápido. Só na passagem |
| `rumo` | Para que lado o passo anda, em graus |
| `entra` | Segundos de mistura, se não for a comum |
| `repete` | Repete, mesmo que o modelo não diga |
| `falta` | Ainda não há gravação. O teste acusa quando passar a haver |

**Passagem nova** é uma linha aqui com `de` e `acaba_em`, e a gravação no conjunto do corpo: o `AnimadorHumano` e a `Ocupacao` a tocam sozinhos.

**`do_corpo`,** em `golpes.json`, `manobras.json`, `combate.json` e `arranques.json`: o que a linha muda em um corpo, porque outra gravação tem outros tempos. **Vale para os corpos que vêm dele pelo `como`,** e o mais novo pode dizer outra coisa: `Aparencia.no_corpo`, com a `linhagem` que o `animar_pecas.mjs` grava no modelo. Teste `57`.

**Lutar com arma** (npc57 em diante, teste `59`): `trocas`, na pegada (`pegadas.json`), diz que ação toma o lugar de outra com aquilo na mão: `guarda` vira `armado`, e assim os passos e a defesa. `Aparencia.trocada` só troca se o corpo sabe a nova; `Luta.armada()` diz se vale. A guarda e os golpes levam o braço sozinhos, sem pose; só a defesa tem uma, `defendendo` (`arma_bloqueando`). `emenda_em`, em `golpes.json`, é de que ponto do movimento, de 0 a 1, o golpe começa quando sai de dentro do anterior.

**`dados/golpes.json`** tem uma linha por golpe: `ritmo`; a `parada`, que é o hitstop, em segundos; em que parte do movimento ele `acerta_em`, de 0 a 1; a `distancia` de quem golpeia até o alvo e o `alcance`, em metros; o `dano`; quanto `empurra`, em m/s; a `reacao` de quem apanha, ou `derruba`; em quantos segundos depois do acerto se `solta` para andar, defender ou esquivar (sem ela, 0,08); e em `depois`, o golpe seguinte da sequência. Só para quem tem `golpe_no_alvo`: `com`, o osso que encosta (`Fingers.L`, `Toe.L`); `mira`, a parte preferida (`cabeca` ou `peito`); e `mais_perto`, quanto encurtar a `distancia`. A distância certa é o alcance do punho no acerto mais 0,15 m. Golpe novo é uma linha aqui e o movimento de mesmo nome, ou o da coluna `movimento`, em `animacoes.json`. Só precisa de botão se não entrar na sequência. A vida cheia é `TOTAL`, em `vida.gd`. `forte` é o golpe que não tem volta, não emenda e abre a guarda. `balanco` é o de quem apanha: o `ritmo` da reação e em quantos segundos ela `solta` para defender ou esquivar. `janela` troca, só naquele golpe, a de `combate.json`. `do_corpo` troca colunas para um corpo, quando a gravação do golpe dele é outra. Vale também em `manobras.json` e, no `combate.json`, em `reacoes` e em cada queda de `tombo`. Quem junta é `Aparencia.no_corpo(linha)`. Em `tombo`, `empurra` joga quem cai para longe de quem bateu, em m/s.

**Defender:** corpo com o movimento `defender` (npc55 em diante) usa uma postura do corpo todo, com `defesa_atingida` e `defesa_aberta`. Os outros continuam com a pose dos braços. Teste `56`. `velocidade_em_guarda`, em `npcs.json`, é quanto ela anda em guarda, em m/s: a da gravação, para o pé não patinar.

**`dados/combate.json`** tem as regras e os tempos que não são de um golpe só. Três se ligam e desligam (`true` ou `false`): `defesa_corta_o_soco`, defender ou esquivar interrompe o golpe comum antes do acerto; `forte_abre_a_guarda`; e `esquiva_para_os_lados`. O resto, em segundos: `janela`, **quanto antes de dar para sair do movimento um clique já conta** (antes disso é ignorado: não há fila); `erro`, o que um golpe no ar demora a mais para soltar; `segurar_para_o_forte`; `balanco`, para o golpe que não tem o seu, como o de objeto jogado; `guarda_aberta`, o balanço de quem defendia um golpe forte. Em `mira`, o `cone`, em graus para cada lado do rumo pedido, e a `folga`, em graus somados ao ângulo antes de multiplicar pela distância: ganha o menor. Em `tombo`, os movimentos de cair e levantar, até que parte da queda se usa (`ate`), quando levantar `solta`, e a `folga` sem poder apanhar. Em `anel`, a forma e a cor dele. O teste `77` confere tudo isto.

**`dados/escalada.json`** é da `Escalada`. Instantes são partes do movimento, de 0 a 1. `muros`: a primeira linha com `ate` maior ou igual à altura vale, com um ou dois passos. Em cada passo: `de` e `ate`, o trecho usado; `ritmos`, [instante, rapidez]; `maos` e `pes`, [de, até, onde], com `onde` = `chao`, `parede`, `beirada` ou `alto`; `entra`, como sai de onde está; `emenda`, em segundos; `solta` e `para`, quando acaba para quem quer seguir e para quem não quer; `sai`, a fase do passo. `corpo` é [instante, metros além da face]; sem ele, o caminho é o gravado, preso ao alto do muro, e `comeca_a` é a altura mínima do corpo no começo: o que muda com o muro é por onde se entra, sem esticar. `escada`: `degraus` se repete, e `topo` acaba nela; `comecos` são os pontos da volta em que se pode começar, para os degraus casarem pelo alto. **Com alguém em cima,** a `Manobra` procura lugar ao lado (`DE_LADO`), anda até ele sem tirar os olhos do obstáculo e sobe; sem lugar, diz `sem_lugar_em_cima` (`textos.json`) e não pula. Teste `82`.

**`dados/arranques.json`** tem os movimentos de começar a andar ou a correr, e parar. `passo`: `andar` ou `correr`. `quando`: `comecar` ou `parar`. `desde`: em que parte do movimento começa, de 0 a 1. `ritmo`: quantas vezes mais rápido. `fase_no_fim`: em que ponto desse passo o pé está quando ele acaba, tirado do raio-x (`movimento`). O movimento precisa de `"leva": true` no `animacoes.json`.

**`dados/silhueta.json`** é de quem está atrás de algo: se está `ligada`, a `cor`, a `forca`, de 0 a 1, e a `folga`, em metros: o que está a menos que isso à frente da pessoa não a esconde, como a grama e o chão no pé. Como funciona: `pessoa.gdshader` marca no estêncil onde se vê alguém, e o segundo passo, `silhueta.gdshader`, pinta só onde não há marca e há algo na frente. Por isso braço atrás do tronco e pessoa atrás de pessoa não viram silhueta. O que se leva nos braços, na mão ou na cabeça ganha a marca (`marca.gdshader`) enquanto está lá; quem liga é a `Montagem`. Os bonecos inteiros, sem peças, não têm silhueta. Teste `88`, e na tela `node testes/rodar.mjs fotos 30`, que também mede. O móvel em que alguém está sentado leva a mesma marca (`Montagem.marcar`, chamada pela Ocupacao).

**`dados/expressoes.json`:** `cabecas` diz onde cada cabeça tem a sobrancelha e a boca pintadas, em metades da altura do olho, a partir do meio dele (`pontas`: x e y de dentro, x e y de fora). `formas` diz quanto cada expressão muda a partir dali: `dentro`, `meio` e `fora` sobem partes da sobrancelha, `junta` aproxima as duas; `fecha` e `sobe` são as pálpebras; `largura`, `curva`, `abre`, `dentes` e `desce`, a boca. `escolha` tem a ordem das situações e os tempos. Cabeça nova: uma linha em `cabecas`. Situação nova: uma linha na lista e uma em `rosto.gd`. Ver uma forma: `estudio npc49=dor rosto parado`

**Olhos vivos** (npc61 e npc62, teste `63`). A cabeça com a coluna `iris`, em `modelos.json`, sai do `fazer_pecas.mjs` com cada ponto da íris marcado (`iris.mjs`: para que lado e quanto anda), e o `pessoa.gdshader` a move e a encolhe, sem osso. `iris.ate` corta a pálpebra que o desenho traz embaixo da íris, e `iris.branco` é a cor do fundo do olho. Em `expressoes.json`, a cabeça leva `"iris": true`, e a tabela `olhos` diz quanto a íris anda por grau que falta à cabeça, os limites, a rapidez e os pulinhos. Quem decide é o `Rosto`: os olhos vão primeiro, a cabeça chega depois, e eles voltam ao meio. Cabeça sem a coluna fica como era.

**`dados/manobras.json`** tem o `ritmo` de cada manobra. Nas que atravessam algo, `encosta` é quanto a pessoa anda, no movimento gravado, até tocar o obstáculo, e `passa` é quanto vai além dele. `maos`: em que parte do movimento, de 0 a 1, cada mão fica apoiada na beirada; ela fica onde pousou, a 7 cm da borda. Movimento novo de passar por cima precisa de `maos`, nem que vazio. `movimento` é o nome do movimento, se a linha tiver outro. `sai` diz em que fase do andar e do correr a pessoa continua, `ate` onde o movimento é cortado, `entra_ate` quanto do começo se pode pular, e `solta`, a partir de que parte ela já pode sair andando: só para quem é `no_embalo`. Em `subir_escada`, `comeca` é a altura do corpo no primeiro degrau. Nas esquivas, em segundos: até quando ela é `imune`, e a partir de quando `defende_em`, ou golpeia. `estica` multiplica o caminho gravado. Sem `imune`, ninguém acerta quem está na manobra. `pousa`: como a mão se apoia (só `homem_p22`): `para_fora`, em graus, `cotovelo`, para onde ele aponta (fora, cima, frente), `larga`, a quantos metros do corpo depois da beirada ela sai do lugar, e `pulso`, até quantos graus ele dobra, apoiado e já solto. Teste `58`. `desvia`: durante ela, braços e pernas saem de dentro dos objetos

**`dados/olhar.json`** diz quanto cada osso vira (peito, pescoço e cabeça), os limites em graus, `graus_no_pescoco` (o que a cabeça passa disso sobre o pescoço, o pescoço gira junto, também nos golpes: a pele da emenda só tem 5 cm para torcer), as duas molas da cabeça (calma e rápida: força e freio), o balanço de quem fala, e as distâncias e os tempos do sensor de proximidade e das olhadelas. `do_peito` vale para quem olha para o rival do tombo: conta a partir do peito e de para onde o rosto já aponta, e por isso serve a quem está deitado; `segundos` é a passagem de um jeito para o outro.

**`dados/poses_das_maos.json`** tem as poses das mãos sem objeto, como a defesa. Para a mão esquerda, vista pela pessoa: onde fica o meio da mão, para onde a palma olha, para onde apontam os dedos e para onde vai o cotovelo. A direita é o espelho. A peça Maos faz a pose por cima de qualquer movimento. Com `direita` no lugar de `esquerda`, a pose é só do braço direito, com o que está na mão: é da Empunhadura, e pode ter `tronco`, em graus para a frente. Uma linha com o nome de um corpo, como `homem_p10`, troca as poses só dele. `pulso` é até quantos graus a mão sai da linha do antebraço. Uma pose de arma pode ter também a `esquerda`. Com `com_a_cabeca`, os pontos giram junto com a cabeça: é o bloqueio do `homem_p12`, em que os punhos ficam na têmpora e não tapam os olhos.

**`dados/encaixes.json`** é gerado por `rodar.mjs encaixar npcNN`: para cada corpo e objeto de mão, os graus de cada junta e onde o cabo fica (`palma` e `meio`, em metros a partir do pulso). `aberta` é a mão espalmada em uma face, como a da caixa. Corpo novo ou objeto novo: rodar de novo. Sem linha, valem os números de `pegadas.json`. Três linhas são escolhidas à mão, e o `encaixar` não mexe nelas: `punho`, com a `face`, dos nós até a frente do punho, em metros; `outra_mao`; e `pulso`, até quantos graus ele dobra em cada pegada. **Corpo novo precisa de linha aqui e no `poses_das_maos.json` se o pai dele tem** (basta um `como`): sem ela, a mão perde o ajuste sem aviso. Teste `92`. `encaixar so=lampiao npcNN` mede só um objeto e não toca nas outras linhas.

**`dados/paciencia.json`** tem uma linha por etapa de uma ordem: os `segundos` sem avançar (um número, ou dois para sortear entre eles), quantas `vezes` isso pode acontecer antes de desistir (sem ela, uma) e o `avanco`, em metros, que conta como chegar mais perto. `dando_a_volta` é o passo para o lado, com `metros`.

**`dados/pegar.json`** diz como a `Pega` alcança: as folgas e os tempos, e uma linha por movimento, com quantas `maos`, o instante `em_pe`, os segundos de `desce` e `sobe` (de raso a fundo) e os `pontos`, medidos na gravação: [instante, altura da mão, quanto ela está à frente, até onde as pernas ocupam a frente]. Movimento novo de pegar é só uma linha. `sobe_ate`: em que parte da subida ela fica livre, se quer andar e se não quer; `guarda_de` e `guarda`: quando o braço vai para o jeito de levar, e em quantos segundos; `abaixa`, na linha do movimento: com uma mão, quantos metros o corpo desce pelos joelhos em vez de só curvar o tronco; `curto`: mais comprido que isto, em metros, ela recua um passo da mesa, do comprimento dele mais `alem_da_ponta`, entre os dois números de `recua`; antes de recuar ergue a ponta `ponta_ergue` graus, em `ponta_ergue_em` segundos, e só a baixa em `guarda_ao_recuar` do passo; `solto_para_o_lado`: [de que rapidez de quem anda em diante, a que rapidez sai], para o que ocupa os dois braços não barrar o caminho; `solto_para_fora`: a que rapidez, em m/s, o que se solta sai de perto do corpo. Testes `68` (soltar), `69` (tempos e paradas) e `99` (contato).

**`dados/pegadas.json`** tem as pegadas comuns da mão: graus de `dedos`, `pontas` e `polegar`. Nas de segurar, a `meia_grossura` do cabo, em metros, e quanto ele `inclina` para os dedos, em graus. A mão nova tem ainda `unhas` e `ponta_do_polegar`; sem elas, acompanham a junta de trás. O polegar aceita três números: a dobra, o giro sobre si e o que o deita de lado. As de segurar dizem também: `braco`, a pose do braço, e as de quando está `correndo`, `em_guarda` ou `pulando` ou `encolhido` (agachado ou sentado); `firme`, o que muda para quem `pega_firme`; `pende`, o que fica em pé sozinho, como balde e lampião; `so_as_pontas`, a pinça; `trocas` e `defendendo`, para lutar com aquilo; e `exemplo`, o objeto cuja medida em `encaixes.json` serve ao que ainda não foi medido.

**`dados/pulos.json`** tem as `tolerancia`s, em segundos, e uma linha por pulo gravado: de que `passo` sai, a `fase` dele em que o pé larga o chão, em que parte do movimento `pousa`, e a fase de cada passo em que `sai`. Teste `98`.

**A pegada tem três andares:** a pegada (`pegadas.json`), a classe do item (`classes_de_item.json`) e o objeto (`objetos_de_mao.json`). Cada um só diz o que muda do anterior. Quem junta é a peça Pegadas. Um espadão é `{"classe":"espada","pegada":"cabo_de_duas"}`.

**`dados/classes_de_item.json`** tem uma linha por classe: a `pegada`; `usar`, com um `movimento` ou uma lista de `poses` (pose, segundos até chegar, segundos parado), `vezes` e `parada`; os `golpes` (`primeiro` e `forte`), se servir para lutar; e `crava`, se for afiado, com o `fundo`, em metros, que entra na madeira.

**`dados/objetos_de_mao.json`** tem uma linha por objeto de uma mão, com o nome do `tipo` da cena: o `nome`, a `classe`, e qualquer coluna da classe ou da pegada que nele seja diferente, como a `meia_grossura` da alça do balde.

**`dados/arremesso.json`** tem os números de jogar: a `forca`, em joules, dividida entre o objeto e o `peso_do_braco`; os `movimentos`, na ordem de preferência: vale o primeiro que o corpo sabe, com `mira_em` e `solta_em` (0 a 1), `ritmo`, `larga` (segundos depois de soltar até poder andar), `sai_de` (onde o meio do objeto está ao sair, em metros, visto pela pessoa) e os `graus`; `andando`, com a `velocidade` de quem anda mirando, em m/s; os `bracos`, para o que ocupa os dois; o `alvo`: em até quantos graus da mira alguém é mirado reto no peito; as `voltas` de cada tipo no ar; `cravar`: a `rapidez_minima`, até quantos `graus` torto ainda crava, e em quantos segundos ele se `endireita` ao sair da mão; o `voo`; e a `batida`: abaixo da `rapidez_minima` não machuca, `joules_por_dano`, e as `reacoes`, da mais forte à mais fraca. Quem a lê é a cena `humano.tscn`, no nó `Arremesso`: assim o jogo novo a leva junto sozinho. Objeto novo não precisa de linha.

**`dados/materiais.json`** tem uma linha por material, com os `tipos` de objeto feitos dele, pelo nome ou pelo começo do nome, e se o afiado `crava`. Quem não está em nenhuma não prende nada.

**Receita, objeto que crava:** `crava` na linha da classe e, na cena, um `Marker3D` em `corte`, na ponta ou no fio: +Z para onde entra, +Y para o lado que fica em cima. Com `voltas`, só vai de ponta se a mira está em algo que prende; sem elas, como a flecha, sempre. Cravado, ele segue o objeto em que está (`onde_crava` diz qual parte, como a do Boneco), cai se esse some, e o progresso guarda. Teste `66`.

**Receita, objeto de mão novo:** copiar `cenas/objetos/graveto.tscn`, trocar o modelo e a forma, pôr o `Cabo` onde se segura (+Y para a ponta, +Z para o lado que bate) e, se for de duas mãos, o `SegundoCabo`. Depois, uma linha em `objetos_de_mao.json`, com a `classe`, e o nome em `grupos_de_objetos.json`. Medir com `encaixar so=OBJETO npcNN`. O teste 45 confere todos os da tabela sozinho. Para ver: uma cena no `vivo` do `estudio.json`, com `na_mao`.
**`dados/jogo.json`** tem o `nome` que a tela inicial mostra. Trocar só aqui. **Não trocar `config/name`, do `project.godot`:** ele dá nome à pasta `user://`, e o progresso e as opções do dono ficariam na pasta antiga.
**`dados/grupos_de_objetos.json`** diz o grupo de cada objeto na lista do Modo Editor, pelo começo do nome.
**`dados/quadrados.json`** é o tamanho do mapa: o `lado` e uma linha por quadrado. O script dos modelos e o jogo leem daqui. Ver "Acrescentar um quadrado ao mapa".
**`dados/mundo.json`** diz onde cada coisa começa. Quem arruma é o dono, pelo Modo Editor. Ao acrescentar no fim, não precisa mexer no `proximo_id`: o jogo usa o maior número que existe.

| Coluna | Para que serve |
|---|---|
| `molde` | Qual molde o NPC usa. Só em `npcs.json` |
| `pacotes` | Os pacotes a mais desta pessoa. Os do molde continuam |
| `aparencia` | Nome de um arquivo da coleção |
| `pecas` | De que modelo vem cada peça: `{"cabeca":"guild_tailor","corpo":"cargo_pants_girl"}`. Vale no lugar de `aparencia` |
| `cores` | Só o que muda: `{"cabelo":"#a5672e","camisa":"#dcd2bd"}`. Os nomes dos tecidos são os do modelo do corpo, em `modelos.json` |
| `medidas` | O formato do corpo: `{"peso":0.5,"altura":1.04}`. Zero é como o modelo veio, e a altura normal é 1. Pode estar no molde, e vale para quem tem `pecas` |
| `nome` | Como os outros a chamam. Sem nome próprio, usa o do molde com o número |
| `falas` | O que responde, uma frase por vez |
| `rotina` | Nome de um arquivo de `scripts/rotinas/`, ou vazio para ficar parado |
| `velocidade_...` | `andando`, `carregando`, `correndo`, `agachado`, `em_guarda` e `na_escada`, em metros por segundo. Sem a coluna, vale a de `humano.gd` |
| `anda_de_lado` | `true`: anda de lado e de costas olhando para um ponto (`humano.encarar`), fora da guarda. Da npc28 em diante |
| `no_embalo` | `true`: pula a cerca sem perder a velocidade e sai da cambalhota andando. Da npc40 em diante |
| `golpe_no_alvo` | `true`: o corpo que colide vai junto no golpe, e o punho encosta em quem apanha. Da npc41 em diante |
| `firma_o_pe` | `true`: correndo, a velocidade vira junto com o corpo e a curva fechada perde até 40% dela. Mais de 100° freia, planta o pé e sai. Soltar a tecla freia com o tronco para trás. Não vale carregando, em guarda nem de mão dada. Os números estão no alto de `passo.gd` e de `pisada.gd` |
| `mira_andando` | `true`, junto com `anda_de_lado`: mirando com T, as teclas andam nas oito direções e só o mouse mira. NPC continua mirando parado |
| `expressoes` | `true`: o rosto muda com o que acontece com a pessoa. A cabeça precisa estar em `expressoes.json` |
| `emenda_trocas` | `true`: trocar de movimento no meio de outra troca parte da pose que se vê (`Aparencia.emendar_a_troca`), sem o salto. Liga também a mão por fora da face do muro (`Maos.tira_a_mao`) e a descida da escada direto da vara ao degrau (`desce_ao_degrau`, em `escalada.json`). Pacote `emenda`. Testes `53` e `82` |
| `pega_na_alca` | `true`: leva a carga pesada com as mãos fechadas na alça de corda, e não com as palmas na face. Pacote `alca`. Teste `64` |
| `pega_firme` | `true`: segura como diz a coluna `firme` da pegada (a enxada sempre com as duas mãos, a espada longe das pernas), e leva o balde pela alça. Da npc51 em diante |
| `dedos_no_chao` | `true`: ao pegar e pôr, a mão chega deitada ao cabo, e cada dedo para no chão ou na mesa até ela subir. Da npc57 em diante. Teste `60` |
| `ritmo_maximo` | Quantas vezes as pernas podem acelerar sobre a velocidade gravada do passo, em guarda e andando de lado. Mais rápido que isso, a pessoa anda mais devagar. Zero é sem limite. Da npc29 em diante, 1,3 |

Qualquer propriedade de `humano.gd` pode virar coluna, sem mudar código.

Linhas de `npcs.json` nunca são apagadas, e todo item do mapa tem um `id`. Os números nunca são reaproveitados, porque o progresso salvo depende deles.

## Receitas

### Trocar como uma pessoa é

Mudar o `molde` dela em `npcs.json`. Ela continua sendo a mesma pessoa.

### Criar uma pessoa

No Modo Editor, escolher um molde em PESSOA NOVA. Ou acrescentar uma linha em `npcs.json`: ela aparece na lista, em FORA DO MAPA.

### Montar uma pessoa por peças

Uma linha em `npcs.json` com o molde `homem_padrao` (homem) ou `mulher_padrao` (mulher). Só isso já dá uma pessoa completa. Em `pecas`, `cores` e `medidas`, dizer só o que muda: `"pecas":{"cabeca":"guild_tailor"}` troca a cabeça e mantém o corpo padrão. Mudar o padrão na linha do molde muda todos os que não dizem nada. Nenhum arquivo novo. Os nomes são os dos arquivos em `vila_modelos/pessoas/`.

**Modelo novo para misturar:**

1. Uma linha em `vila_modelos/tabelas/modelos.json`.
2. `node vila_modelos/ferramentas/fazer_pecas.mjs nome`

Pronto: a cabeça e o corpo dele servem em todos os outros.

**Por que encaixa.** Cada modelo é preparado uma vez só, para a mesma tomada: pescoço cortado na mesma medida e na mesma altura, com o osso da cabeça no centro do corte, e ossos na mesma direção. Ninguém é ajustado em par. O contorno do pescoço é medido em cada direção e levado à mesma elipse, porque nenhum é redondo, e a cabeça e o corpo se encontram sem degrau.

- **Movimentos** são do corpo, acertados para o tamanho dele.
- **A cor da pele** do corpo muda na hora, para a do rosto, em `pessoa.gdshader`. A imagem marca onde há pele.
- **Cabelo e tecidos** mudam de cor do mesmo jeito. Da imagem fica só a luz e a sombra.
- **Memória:** a mesma cabeça em dez pessoas é carregada uma vez.
- **Imagem:** é gravada com 1024 pontos de lado, em `encaixe.json`. Os originais têm 2048, e no zoom mais perto não se vê diferença. Lê PNG e JPEG.
- O modelo precisa ter esqueleto do tipo `vault` e o pescoço à mostra. Gola colada no queixo, como na `gothic_nun` e na `forest_elf`, ainda não dá para cortar. Sem esqueleto, ou para mudar o modelo antes, ver "Do desenho ao NPC".

**Roupa de vestir.** É uma peça a mais: `"pecas":{"calca":"calca_larga"}`. Uma só serve nos dois corpos, em gordo e magro, e muda de cor. Fica em `vila_modelos/roupas/`, em uma pasta por parte.

- **Como se faz:** uma linha em `vila_modelos/tabelas/roupas.json`, com o modelo vestido de onde ela sai, o corpo padrão e as alturas em que começa e acaba. Depois, `fazer_pecas.mjs nome`. O `cortar_roupa.mjs` separa o pano pela cor, leva à pose do corpo e o afasta da pele.
- **Nada atravessa:** o corpo é dividido em 30 fatias, gravadas na malha. A roupa diz quais cobre, e o `pessoa.gdshader` esconde essa pele. A fatia da beirada continua à mostra, senão se veria um buraco no cós. O que a conta não acerta, como a ponta do pé, vai em `cobre_tambem`.
- **Pés:** são uma peça do corpo, com `"pele": true`, como a `pes_rodin`. O corpo sem roupa é cortado em linha reta no tornozelo, e o pé termina ali. Uma peça que outra cobre por inteiro some: com calça e sapato, não há pés.
- **O modelo de origem importa:** o pano precisa ter cor bem diferente da pele e não ter cabelo encostado. A blusa da Cargo Girl saiu rasgada por isso.
- **Tipo de peça novo:** uma linha em `dados/partes.json`.

**Cabelo.** Também é uma peça a mais, e só aparece em cabeça careca: `"pecas":{"cabeca":"careca_mulher","cabelo":"coque"}`. Muda de cor com `"cabelo"`, em `cores`.

- **Como se faz:** uma linha em `vila_modelos/tabelas/cabelos.json`, e `fazer_pecas.mjs nome`. Vai para `vila_modelos/cabelos/`. Quem corta é o `cortar_cabelo.mjs`.
- **Gerado sozinho, sem cabeça,** é o melhor jeito, como o `coque`. As colunas são `arquivo`, `cabeca` (a careca em que foi provado), `tamanho` (largura, altura e fundura), `lugar` (a base dele, em metros) e `facetas`. Para começar, copiar a linha do `coque`.
- **`veste`: `true`** (`vestir`, no `cortar_cabelo.mjs`): afasta o cabelo só onde o crânio de alguma careca apareceria, e assenta a beirada da nuca na pele. É o que faz um cabelo servir nas duas cabeças sem aumentar tudo. Hoje no `curto_franja`, o padrão do homem.
- **Tirado de um modelo com cabelo,** como o `coque_baixo` e o `curto`: a coluna `modelo`, que precisa ter `olhos` marcados. `atras` aumenta a metade de trás. Só serve se o corte sair limpo: no `homem_p2`, a beirada do cabelo passava no meio dos triângulos, e nenhum remendo resolveu. Dos modelos do Vault ainda vêm pedaços de roupa e de orelha junto.
- **A ferramenta diz quanto do crânio ficou para fora.** O certo é 0%. Se não for, aumentar o `tamanho` de pouco em pouco.
- **Conferir** também por foto, de frente, de lado e de costas.

### As tabelas dos modelos

**Nada que muda de um modelo para outro fica no código.** Está em `vila_modelos/tabelas/`, com alturas na escala do modelo original, que tem 1 de altura, e o resto em metros.

| Arquivo | O que diz |
|---|---|
| `corpos.json` | Uma linha por tipo de corpo, `feminino` e `masculino`: altura do pescoço, altura do quadril, postura, conjunto de animações e os limites de cada medida |
| `medidas.json` | O que cada medida faz no corpo |
| `encaixe.json` | A tomada do pescoço, uma só para todos, e o tamanho das imagens |
| `modelos.json` | Uma linha por modelo que vira peças |
| `roupas.json` | Uma linha por roupa: de que modelo sai, para que corpo e de que altura a que altura |
| `acertos.json` | O que o `acertar_pele.mjs` conserta em um corpo que veio de gerador: `faixas`, a sobrancelha e a boca em relevo que aparecem embaixo das expressões (`x` e `y`, onde está; com `solta`, a tira é peça separada e desce até a pele que está embaixo; senão, `acima` e `abaixo`, a pele boa das duas beiras); `relevos` a achatar (`lugar` e `raio`, em partes da altura, valendo para os dois lados) e `sombras`, de 0 a 1, quanto fica da sombra pintada nos músculos. `clareia`, de 0 a 1: quanto se tira da sombra pintada onde um membro encosta no corpo (axila e coxa por dentro), que vira mancha marrom quando ele se afasta |
| `preparados.json` | Uma linha por versão nossa de um modelo: o original, o destino e o que muda |
| `chapeus.json` | Os chapéus tirados de um modelo: a cor do cabelo que fica embaixo, e quanto a cabeça encolheu |
| `animacoes.json` | Onde estão os pacotes, e de onde vem cada ação: pacote, nome da animação e se repete. `assenta` encosta no chão quem está sentado ou deitado, e alinha o joelho e o pé: as colunas estão no `assentar.mjs`. Quem o tem é o `levantar` do conjunto `homem_assenta`, que o `homem_base` e o `homem_trabalha` também trazem |
| `detalhes.json` | Os traços pintados no corpo: de que lado, por onde passam, raio, força e tom. Os lugares se medem com `medir corpo nome`, que faz fotos com régua |
| `olhar.json` | Para onde a cabeça aponta em cada movimento, e quanto do balanço dela fica. 0 é firme, 1 é como veio na animação |
| `posturas.json` | Quanto cada osso gira a mais, em radianos: eixo e giro |
| `contatos.json` | Onde o quadril encontra o banco, e a pose de partida dos braços com a caixa pequena e a grande, em metros. O acerto fino das mãos é da peça Maos, no jogo |
| `maos.json` | As mãos que se põem no lugar da do modelo: de que arquivo, o tamanho, a emenda, a pintura, quantos triângulos (`diminuir_mao.mjs`) e as poses `solta` e `fechada`. Com `leque`, cada dedo tem três ossos (`Indicador1.L`) além das fileiras `Fingers`, `Pontas` e `Unhas`, que ficam sem pele e servem de referência; ele diz quantos graus cada dedo dobra a mais e se abre com a mão solta. `cor_do_pulso`: a mão no tom do braço |
| `dedos.json` | A junta no meio dos dedos: onde ela fica, em partes do dedo, quanto a dobra é macia, e quanto a ponta dobra a mais que o dedo |
| `cabelos.json` | Uma linha por cabelo: de que modelo sai |
| `cenario.json` | Uma linha por peça de cenário: arquivo, colisão e aumento |
| `voxel.json` | As pessoas de cubos, e as cores e medidas do chão |

Ainda fica no código o que é desenho, e não dado: a forma do poço, do banco e das casinhas, os gestos, os nomes dos ossos e o passo a passo do `adaptar_homem.mjs`.

| Coluna de `modelos.json` | Para que serve |
|---|---|
| `arquivo` | Onde está o original, dentro da biblioteca de personagens |
| `corpo` | O tipo de corpo |
| `cabelos` | O que vai com a cabeça: `cor`, `desce_ate` que altura, e quanto a `sombra` muda a cor. O primeiro é o que pode ser tingido |
| `tecidos` | Até dois que mudam de cor: `nome`, `cor` original e, se precisar, `de` e `ate` que altura. `sem_manga`, de 0 a 1, prende a cava ao tronco |
| `pele` | Só se a medida automática errar, como em rosto maquiado |
| `tamanho_da_cabeca` | Só se a cabeça for grande ou pequena demais |
| `chapeu` | Se o chapéu faz parte do corpo, o nome do objeto que ele vira |
| `olhos` | Onde fica o olho e o tamanho dele, em partes da altura. Quem tem, pisca. O `pessoa.gdshader` fecha a pálpebra, sem custo para o processador |
| `facetas` | De 0 a 1, quanto cada triângulo tem a sua própria luz. Deixa uma malha lisa com os planos da Cargo Girl |
| `movimentos` | Só se este corpo usar outro conjunto de movimentos |
| `pele_no_chao` | `true`: no `animar_pecas.mjs`, em cada quadro de cada movimento, se a pele (um ponto a cada 3, preso ao osso que mais manda nele) fica abaixo do chão, o quadril sobe o que falta. Respeita `no_chao` e pula `fora_do_chao`. Usar em todo corpo novo: já tem quem vem da `mulher_p4` e do `homem_p2` |
| `ombro_acompanha` | `{desde, quanto}` em radianos. No `animar_pecas.mjs` (`acompanharOmbro`), em todos os movimentos e gestos: quando o braço passa de `desde` do "para baixo" do peito, a clavícula sobe `quanto` do resto, na direção do braço; o braço mantém a direção. Substitui o `subirOmbro` dos gestos (fixo: 0,7 e 0,3). Testado: `0.5, 0.33`. Usar em todo corpo novo: já tem quem vem da `mulher_p4` e do `homem_p2` |
| `nivela_ombro` | `true`: nas gravações do ACCAD, a clavícula guarda a variação do ator e fica na altura do nosso `parado`. A altura do ator vem do `em_pe`, em `accad.json`: a gravação e o trecho em que ele está em pé. Sem ela, ombros caídos. Teste `54`. Do `homem_p19` em diante. Usar em todo corpo com ACCAD |
| `ombro_ligado` | `[de, ate, quanto]`: metros para o lado, contados do meio do corpo, em que a pele do alto do ombro passa do tronco para a clavícula, e até quanto. Tira o dente com o braço erguido. `ligarOmbro`, no `fazer_pecas.mjs`. Testado: `[0.08, 0.2, 0.65]`; com 1, vira corcova; com 0,5, o dente fica. Subir mais a clavícula piora. Do `homem_p19` em diante |
| `coxa_solta` | `[de, ate, quanto, dentro]`, os dois primeiros em metros ao longo da coxa: onde a pele da frente e do lado de fora passa do quadril para a coxa. Sem ela, a coxa afina com a perna alta. Virilha e glúteo ficam de fora: esticavam. `soltarCoxa`, no `fazer_pecas.mjs`. `quanto`, de 0 a 1, é a força: inteira, com a perna aberta na guarda, a pele de fora subia mais que o pano da cueca e fazia um dente. Testado: `[-0.04, 0.09, 0.55]`, do `homem_p21` em diante. `dentro`, opcional, é a força na face de dentro, com faixa própria (`POR_DENTRO`): sem ela, no chute a pele saltava ali de uma vez e fazia um degrau junto da virilha. Só na `mulher_p7`, `0.8`; no homem a cueca cobre o lugar. Teste `65`. O `homem_p19` e o `homem_p20` usam a força inteira. Limitar por região, em vez de dosar, serrilha a barra da cueca |
| `palpebra` | `true`, na linha da cabeça: `palpebra.mjs` faz uma folha lisa na frente de cada olho, e o `pessoa.gdshader` a guarda quando aberta. Hoje: `careca_homem_2`, `careca_mulher`, `careca_mulher_2` e as que vêm delas |
| `iris` | `{ate, branco}`, na linha da cabeça, os dois opcionais: marca a íris para o jogo mover. Ver "Olhos vivos". Hoje: `careca_homem_3` e `careca_mulher_3` |
| `postura` | Troca a postura do tipo de corpo por outra de `posturas.json`. `solta`, na `homem_p5`: braços 5 graus para dentro e costas quase retas. A `firme`, dos outros homens, abre cada braço mais 11 graus e o antebraço mais 6, em todos os movimentos, e deixa cara de fisiculturista |
| `mao` | A linha de `tabelas/maos.json` de onde vem a mão. O `trocar_maos.mjs` corta a do corpo no pulso, solda a nova e a pinta com a pele do corpo; o `dobrar_maos.mjs` a abre e fecha nos movimentos, entre as poses `solta` e `fechada` da tabela. Com ela, `punho` não vale. Do `homem_p12` em diante, e no `homem_p10`. A mais nova é a `universal_viva`, do `homem_p21` em diante: com `dedos_da_gravacao`, cada dedo dobra como na gravação, se ela os tem e o movimento não pede `fecha_a_mao` (`dedos_gravados.mjs`). A da mulher é a `feminina`, a mesma com 0,87 do tamanho |
| `clavicula_sobe` | `[caído, erguido]`, em graus além do repouso: até onde a clavícula sobe com o braço caído e com ele todo erguido, em todos os movimentos. O braço continua apontando para o mesmo lugar. Do `homem_p23` e da `mulher_p6` em diante: `[12, 45]`, folgado na guarda, em que o alto do ombro virava um calo. O `homem_p24` usa `[0, 30]`, e a `mulher_p7`, `[-4, 30]`. Testes `62` e `65` |
| `clavicula_solta` | `{movimentos, pontas, ate}`: os movimentos em que o `clavicula_sobe` não segura o ombro. Ele só vale no começo e no fim, que encontram a guarda, e em `pontas` segundos dá lugar ao `ate`, outro `[caído, erguido]`, mais folgado; sem `ate`, a limite nenhum. Os cinco socos e o `arremessar` do `homem_p25` (sem `ate`) e da `mulher_p8` (`[15, 45]`: solto de todo, o ombro dela encosta no queixo e rasga a beirada do sutiã). O chute fica de fora: solto, o ombro faz um dente. Nos golpes de espada, soltar não mostra diferença. Teste `65` |
| `pescoco_vira` | `[do peito, do pescoço]`, em graus: até onde a cabeça vira, vista de cada um, em todo movimento do corpo. É o limite do `olhar.gd` posto já na gravação. Teste `65` |
| `proporcao` | Outra proporção no mesmo corpo, com o rosto, a pele, as mãos, a altura do pescoço e os movimentos dele (`proporcao.mjs`, chamado pelo `fazer_pecas.mjs`). `braco`: vezes do braço e do antebraço. `ombro_inteiro`: parte do braço, contada do ombro, que não estica (sem ela o músculo do ombro estica junto e murcha com o braço erguido). `quadril_sobe`: metros a mais de perna, tirados do tronco. `ombro`: metros para dentro e para cima. `medidas` e `engrossa`: como em `medidas.json`, fixos na peça. `alisa`: por osso, quantas vezes a pele vira a média dos vizinhos, para apagar músculo; a beirada do pano não anda. No `animar_pecas.mjs`, sentado, a perna dobra mais para o pé não entrar no chão, e a mão fica por cima da coxa (`MAO_NA_COXA`). `afasta_a_mao`: `{movimento: [fora, cima, frente]}`, em metros, para a mão direita sair do caminho no meio de um gesto (o `balancar` passava pela coxa mais alta). Hoje: `homem_p26` e `mulher_p9` |
| `gravacoes_de` | O corpo de quem este usa as gravações sem herdar a forma: as colunas `do_corpo` das tabelas do jogo valem também para ele. A `mulher_p6` usa as do `homem_p23` |
| `pescoco_deita` | Em graus além do repouso, contados do peito: até onde o pescoço se deita para a frente, em todos os movimentos. A cabeça continua virada para o mesmo lado. Sem ela, a guarda da Explosive dava pescoço de tartaruga. Testado: `9`. Do `homem_p21` em diante. `erguerPescoco`, no `animar_pecas.mjs` |
| `gola` | Quanto a ponta do corpo que entra na cabeça se aperta até o fim, de 0 a 1. Com a coluna, ela também gira com a cabeça, e não atravessa a pele. Testado: `0.15`. Do `homem_p12` em diante. Usar em todo corpo novo |
| `meio_do_ombro` | `[de, ate]`, em partes do braço: até onde o osso de meia dobra do ombro vale por inteiro, e onde acaba. Sem ela, a pele de trás da axila fica para trás com o braço erguido, em pontas. Testado: `[0.1, 0.35]`. Do `homem_p12` em diante. Usar em todo corpo novo |
| `punho` | `{dedo, ponta}`, em graus: até onde dobram a junta dos dedos e a da ponta, em todos os movimentos. Sem ele, a mão soma as três juntas do Mixamo em uma, gira 166 graus na guarda e o punho vira garra. Testado: `115, 125`. Só para corpo sem `mao`: a `mulher_p5` e os homens do `homem_p4` ao `homem_p9`, e o `homem_p11` |
| `braco_cruza` | `{ate, ombro}`. `ate`, em graus contados de "reto para a frente": até onde o osso do braço cruza o peito, em todos os movimentos de fora. `ombro`: que parte do que passa a clavícula faz. O antebraço continua apontando para o mesmo lado. `conterCruzado`, no `animar_pecas.mjs`, que lista os movimentos mudados. Sem ela, `espada_esquerda` cruzava 46 graus com o braço erguido, e a pele ficava a 5% da distância normal do osso. Testado: `22, 0.45`; com 15, mudava também dois movimentos bons. Na `mulher_p5` e do `homem_p8` em diante. Usar em todo corpo novo |
| `torcao_do_braco` | Em graus: até onde o osso do braço gira em torno dele mesmo, em todos os movimentos. O que passa vai para o antebraço, e a mão não muda. Sem ela, `segurar` (Quaternius) girava 150 graus com o braço esticado, e o ombro virava uma ombreira. Testado: `60`; com `80` ainda há ponta. Do `homem_p6` em diante. A `mulher_p5` tem o mesmo giro (136) e disfarça melhor: usar no próximo corpo dela |
| `sombra_do_queixo` | De 0 a 1. Cabeça e corpo são pintados separados: o pescoço do homem não tinha a sombra do queixo, com um corte reto e riscos na emenda. Com ela, o `sombrearPescoco` (`fazer_pecas.mjs`) faz o lugar do `igualarPescoco`: nivela só o tubo, sem tocar no queixo, e escurece com a mesma conta nas duas peças. **Cabeça e corpo precisam do mesmo número.** Pintar isso antes, no `preparar_modelo.mjs`, não adianta: o `igualarPescoco` apaga. Do `homem_p8` em diante e na `careca_homem_2`, com 0,24 |
| `pescoco` | `[meia largura, meia fundura]` do pescoço no corte, em metros. Sem ela vale a do `encaixe.json`, `0.036, 0.044`, que é de mulher: deixava o homem de pescoço fino e puxava o queixo 8 cm para trás. Com ela, só o tubo é levado à medida (`SO_O_TUBO`, no `cortar_pecas.mjs`). **Cabeça e corpo precisam da mesma:** a `careca_homem` serve do `homem_p3` ao `homem_p7` (sem `sombra_do_queixo`), e a `careca_homem_2`, do `homem_p8` em diante. O teste `28` confere o queixo e se cada NPC combina |
| `so_cabeca` | O modelo não tem corpo |
| `tapar` | Cor `[r,g,b]` do branco do olho. Só para cabeça em que o Tripo fez a íris como pedaço solto sobre um buraco, sem o branco (na régua dos olhos, o fundo cinza aparece dos lados da íris). O `cortar_pecas.mjs` (`tapar`) fecha só o buraco do olho, `FUNDO_DO_OLHO` atrás da beirada, para não passar na frente da íris. Precisa de `olhos` preenchido. Hoje: `careca_homem` e `careca_homem_2` |

O código é um só para os dois tipos. Gordo, magro, alto ou baixo não são tipos: são números.

**Criar uma medida** é acrescentar uma linha em `medidas.json` e o limite dela em `corpos.json`, e rodar o `fazer_pecas.mjs`:

| Campo | O que faz |
|---|---|
| `engrossa` | Quanto cada osso engrossa para os lados e para a frente. 0.3 é 30% |
| `volumes` | Bolhas que crescem: `lugar` a partir do meio do corte do pescoço, `raio` e quanto `cresce`, em metros |
| `afasta_a_carga` | Quanto a caixa vai para a frente, para não entrar no corpo |

**A regra que não pode ser quebrada:** o quanto um ponto se desloca depende só do **lugar** dele, e nunca da peça a que pertence. É o que faz a camisa, o macacão e a pele crescerem juntos, sem um atravessar o outro. As roupas vão usar o mesmo `medidas.mjs`. O pescoço nunca muda, por causa do encaixe.

### Trocar o visual da vila inteira

Cada pasta de `cenas/aparencias/` é uma **coleção**: o mesmo elenco com outro visual. Hoje há `vanilla`, a nossa, e `prontas`, com as animações do Quaternius.

- **Pelo jogo:** no Modo Editor, V passa para a próxima.
- **Pelo arquivo:** mudar a palavra em `dados/visual.json`.

Só vale para quem usa a coluna `aparencia`, que são as pessoas de cubos. Quem é feito por peças fica igual em todas.

Coleção nova é uma pasta nova, com arquivos de mesmo nome. O que faltar usa o `vanilla`. Nada mais muda: lugar, ordens e o que a pessoa carrega continuam.

### Criar uma aparência

1. Copiar um arquivo de `cenas/aparencias/vanilla/` e trocar o modelo. A frente olha para +Z e os pés ficam no chão. Girar e mudar o tamanho do modelo ali é permitido.
2. Se ele não foi feito pelo nosso gerador, preencher `Modelo de fora` no nó principal:
   - `nomes`: qual animação serve para cada ação, como `andar` → `Walking_A`
   - `gestos`: os que o modelo sabe e as partes que cada um mexe, como `acenar` → `["ArmR"]`
   - `passo_...`: velocidade em que o pé não desliza
3. Usar o nome do arquivo na coluna `aparencia` de um molde.

### Usar animações prontas em um modelo nosso

`node vila_modelos/ferramentas/vestir_esqueleto.mjs 1-rapaz` cria `1-rapaz-esqueleto.glb`, usado na coleção `prontas`: as mesmas peças de cubos, presas a um esqueleto igual ao da Universal Animation Library, do Quaternius (CC0), com as nossas proporções. O conjunto `quaternius`, em `animacoes.json`, diz qual animação do pacote vira cada ação nossa. O modelo original não muda.

Ações possíveis: `andar`, `carregar_andar`, `carregar_parado`, `correr`, `parado`, `pousar`, `pular`, `segurar`, `sentado`. O que faltar é trocado pela mais parecida ou pulado, sem quebrar nada. Serve modelo de partes soltas ou com esqueleto.

### Criar um objeto

Salvar a cena em `cenas/objetos/`. Ele já aparece na lista do Modo Editor. Se tiver interação, a colisão fica na cena, não no modelo 3D, para o visual poder ser trocado. Cenário simples, como pedras, pode trazer a colisão no modelo.

### Dar uma interação ao objeto

Pôr um nó `Area3D` na camada `interagiveis`, com um script que estende `Interagivel`:

| Campo | Para que serve |
|---|---|
| `modo` | `PEGAR` é o botão E, `USAR` é o F |
| `acao` | O texto na tela, como "Abrir" |
| `exige` | O que precisa estar nas mãos, como `balde` |
| `aviso` | O que a pessoa diz quando falta o que é exigido |
| `distancia_de_uso` | De quão perto um NPC consegue usar |

O script escreve o que acontece em `interagir` e devolve se deu certo. Com isso, jogador e NPC já sabem usar. Para sentar, já existe `assento.gd`: um nó por lugar.

### Criar um posto

Serve para tudo que prende a pessoa enquanto ela usa: assento, alça e, no futuro, cama, bancada ou alavanca. Ao conferir se alguém está usando algo, perguntar **qual** posto, e não só se está em um: sentar e segurar são a mesma peça. Um script que estende `Posto` e diz a `animacao`, se `sai_andando` e para onde é a `saida`. Um nó por pessoa. Entrar, sair, salvar e o Modo Editor já vêm prontos.

### Criar um chapéu

Copiar `chapeu_aba_curta.tscn` e trocar o modelo. A origem dele fica no centro, na altura da aba, e a frente olha para +Z. Serve em qualquer pessoa, porque cada modelo tem um `ponto_cabeca`, com o lugar e o tamanho certos. Quem não tem usa um lugar padrão.

- **Quem começa usando:** na linha do chapéu em `mundo.json`, `usado_por` com o número da pessoa.
- **Cabelo escondido:** a parte do modelo chamada `sem_chapeu` some quando há um chapéu.
- **Chapéu que faz parte do corpo:** a coluna `chapeu`, em `modelos.json`, com uma linha em `chapeus.json`, separa os dois e fecha a cabeça com cabelo. O `separar_chapeu.mjs` reconhece só chapéu de palha com fita escura.

### Criar algo pesado

Copiar `caixa_grande.tscn`. Em `pessoas_necessarias` vai quantas são precisas, e cada lado que dá para segurar é um nó `Alca`. Quem dá a direção é o jogador, se estiver segurando, ou o NPC com a ordem de levar. O grupo usa os caminhos largos, que deixam folga para a carga e as pessoas. `onde_se_segura` diz onde a mão esquerda fecha, visto da `Alca` e com a carga no chão; a direita é o espelho. Sem ela, as palmas só encostam na face.

### Criar um obstáculo

Um `StaticBody3D` com forma de colisão. O jogador já passa: a `Manobra` mede o que está na frente.

| Altura | O que acontece com Espaço |
|---|---|
| Até 0,55 m | Pulo comum |
| Até 1,15 m, e fino | Salta por cima, com a mão apoiada |
| Até 1,65 m | Sobe com um impulso |
| Até 2,3 m | Pula, se pendura e sobe |
| Mais alto | Nada: precisa de escada |

**Obstáculo de caixas retas:** uma cena com `blocos.gd` e a lista `caixas` já aparece e barra. Copiar de `teste_degraus.tscn`.

Para os NPCs também passarem, um nó com `passagem.gd`, com um ponto de cada lado. Escada: dois nós com `escada.gd`, no pé e no alto, que apontam para o mesmo `Pe`. Copiar de `pista_cerca.tscn` e `pista_plataforma.tscn`.

**Degraus de escada:** de 0,22 em 0,22 m, contados do alto para baixo, com o alto valendo como degrau. É o passo do movimento gravado: com outro espaço, mãos e pés seguram o ar. A altura total é livre, porque o movimento é acertado pelo alto. `meia_largura`, no `escada.gd`, é do meio até a vara: acima do último degrau a mão vai para ela.

### Começar outro jogo com esta base

`node novo_jogo/criar.mjs "C:/pasta/nova" "Nome do jogo"`, e abrir a pasta na Godot. A pasta tem de estar vazia.

- `novo_jogo/base.json` diz o que vai junto. O que uma cena usa vai sozinho. Peça nova que sirva a qualquer jogo entra lá, se não estiver em `scripts/`.
- `novo_jogo/comeco/` é o que cada jogo tem de seu: mapa, quadrados, moldes, pessoas e chão. Substitui o do Vila. O `dados/jogo.json`, com o nome, é o `criar.mjs` que escreve.
- A cena principal é a mesma do Vila. O que muda vem das tabelas: em `quadrados.json`, o chão é a cena `chao.tscn`, sem capim.

### Criar uma estação de teste

1. O obstáculo, como acima, com nome começado em `teste_`, e a linha dele em `mundo.json`.
2. Uma `placa` ao lado, com o `nome` na linha dela. Ela entra sozinha no "Ir para..." do menu.
3. O que se faz nela, em `testes/percurso.json`, com o mesmo nome da placa. Sem isso, o `percurso` reclama. Para objetos: `pegar`, `por` (falha se ficar a mais de 3 cm do ponto) e `jogar`, com o que tem de acontecer: `crava`, `dentro` ou `rebate`.

**Os dois campos:** o dos movimentos, a leste da praça (`x` 8 a 44, `z` -14 a 6), e o dos objetos, ao sul dele (`x` 16 a 44, `z` 18 a 36): Pegar e pôr, Lugar certo, A dois, Jogar, Cravar e Levar.

### Pôr uma opção na roda

A roda abre ao segurar F ou G, e quem traz as opções é o alvo. Em um script que estende `Interagivel`, acrescentar em `opcoes` um `Opcao.new("Nome", o_que_faz)`. O terceiro valor é o motivo de não dar agora, e deixa a opção apagada. Com `Opcao.com_roda`, a escolha abre outra roda. Até 8 por roda, sempre na mesma ordem. Com uma opção só, a ação sai na hora.

### Pose que fica

Como o braço de quem está de mão dada: um gesto parado, que vai por cima do que o corpo faz até ser solto. Em `gerar_modelos.mjs` é um gesto como os outros, feito com `lados`, que cria a pose de cada braço: `_direita` e `_esquerda`. No jogo, `animador.manter(nome)` e `animador.soltar_pose()`. O modelo que não tiver a pose só fica sem ela.

### Levar alguém pela mão

Toda pessoa tem um nó `Mao`, no botão E, com o texto "Puxar". As mãos são do `Carregador`: `dar_a_mao`, `soltar_mao` e `de_mao_dada`. Segurando uma mão, `tipo_nas_maos` diz `mao`, e assim tudo o que pede mãos livres já recusa sem código novo. Quem é levado faz a rotina `ir_pela_mao`, que solta sozinha se algo der errado.

Os jeitos de levar estão em `dados/mao_dada.json`: onde a pessoa vai, andando, e a pose de cada braço. A linha `correndo` vale para todos: quem vai fica como na ponta de uma corda, a `graus` da frente de quem leva (180 é bem atrás), com os ombros a `esticado` do tamanho dos dois braços e os corpos a pelo menos `perto` metros; `gira_ate` é a rapidez, em m/s, com que dá a volta nas curvas, e `segundos`, a passagem de andar para correr. A linha `bracos` é do `Aperto`: de que distância até que distância os braços esticam, quanto (`dobra`), e até quantos graus a palma vira para fora, andando e correndo. Hoje há `puxar`, o padrão, e `mao_dada`, guardado para quando as pessoas tiverem características. O campo `jeito` do nó `Mao` escolhe.

### Criar um gesto

Em `gerar_modelos.mjs`, acrescentar em `GESTOS` e rodar o script. Para aparecer na roda, uma linha em `GESTOS` no `controle_jogador.gd`.

### Mandar um NPC fazer algo

`cabeca.ir_ate(lugar)` ou `cabeca.usar(alvo)`. Uma ordem por vez. O sinal `terminou` diz se fez, se não achou caminho, se foi recusado ou interrompido.

Isso é um passo. Uma atividade inteira é uma rotina: `cabeca.obedecer(rotina)` troca o que ela está fazendo, e `cabeca.liberar()` devolve a rotina de sempre.

### Criar um pedido

Toda ordem é montada com as mesmas peças: quem, o quê e onde.

1. Um arquivo em `scripts/rotinas/` que estende `Rotina`. Em `decidir` vai o próximo passo, e em `pedido` e `resposta` o que se fala.
2. Uma linha em `para_pessoa`, de `pedidos.gd`, para aparecer na roda. Para servir também de passo, outra em `_de_um_passo`.
3. Ao acabar, `cabeca.concluir("Pronto!")` se deu certo, ou `cabeca.desistir("motivo")` se não deu. `cabeca.liberar()` é para quem manda parar de fora. Trocar um pelo outro faz a ordem de vários passos seguir quando devia parar.

Uma rotina pode estender outra ou juntar outras: `chamar_ajuda` é um recado seguido da própria parte do serviço.

Com isso o pedido também funciona como recado, levado de um NPC a outro, sem mais nada. A opção sempre chama `entregar` com uma rotina: agir direto na pessoa faria a ordem valer antes de o recado chegar. A que acaba no mesmo instante (`largar_objeto`, `dispensar`) escreve `cumprir_ja`, e não toma o lugar do que a pessoa fazia. `guardar` e `restaurar` fazem a ordem continuar depois de fechar o jogo.

### Ordem com vários passos

`varios_passos.gd` guarda a lista de rotinas, e quem a cumpre é a Cabeca, em `_lista`. O passo de agora é a `_rotina` de sempre: por isso qualquer rotina serve de passo, sem saber disso.

- `concluir` vai ao próximo passo; `desistir` diz "Parei no passo 2 de 3." com o motivo e esquece o resto. Ordem nova, `liberar` e puxar pela mão também apagam a lista. `passar_para` não apaga: é um passo que virou outra rotina, como `chamar_ajuda`, que vira `levar_pesada`.
- Quem conta o fracasso de outro jeito, como `tentar_erguer`, que vai avisar quem pediu, usa `cabeca.explicar(motivo)` para dizer o passo.
- O `impedimento` do primeiro passo é visto ao aceitar, e o dos outros, na vez deles.
- Rotina sem fim (`esperar`, `seguir`) só pode ser o último passo. `ir_para` é o `esperar` com fim.
- No progresso vão os passos que faltam, com os dados de cada um, e quantos já foram feitos. É só mais um nome de rotina: o formato não mudou.
- Na roda, `Pedidos._de_um_passo` usa as mesmas opções dos pedidos e, no fim de cada uma, abre a roda do próximo passo. A ordem só é entregue em "É só isso", "Siga-me" ou "Espere aqui".

### O morador arremessa

`arremessar.gd` usa a peça `Arremesso`, com o `alvo`: um `Lugar`, um `Humano` ou um `Boneco`. Escolhe um ponto em volta do alvo de onde a força alcança e nada tapa, vai até lá, mira, e só joga se a curva chega e não passa perto de ninguém. Se não dá de um lado, tenta outro, e depois desiste com o motivo. Os números estão em `a_pedido`, de `dados/arremesso.json`, em metros: `de_perto` e `de_longe`, a distância de onde joga; `folga`, a que a curva passa das pessoas; `erro`, o quanto pode cair longe do meio do lugar; `rola`, o quanto mira antes dele, porque o objeto ainda rola; `alvo_andou`, a partir de quanto refaz o plano. `miras` é quantas decisões, de 0,1 s, fica mirando.

### Ninguém fica preso em uma ordem

Uma peça só decide, a `Paciencia` (`scripts/pessoas/paciencia.gd`), com os tempos em `dados/paciencia.json`. A Cabeca pergunta duas vezes por segundo. Avançar é medido pelo que a rotina quer, e não por estar se mexendo: rodear alguém é não avançar. O que falta andar é medido pelo caminho, e não em linha reta: quem contorna um muro avança.

O que cada rotina escreve, se o padrão não servir:

- `o_que_falta`: `[etapa, de que coisa, quanto falta]`, e às vezes os segundos no lugar dos da tabela. **Vazio quer dizer que não falta nada, e pode durar para sempre:** esperar em um lugar, seguir quem está perto, segurar a caixa com o jogador. O padrão é chegar aonde está indo.
- `tentar_de_outro_jeito`: chamada a cada vez que o tempo da etapa acaba, menos na última. O padrão é `cabeca.dar_a_volta`, uns passos para o lado. A caixa grande refaz a rota pelo outro lado.
- `sem_saida`: a última vez. O padrão é `desistir("Não consigo chegar.")`, que larga o que está nos braços, diz o motivo e volta à rotina de sempre.

Uma conta por etapa e alvo: ir e voltar entre duas etapas não começa do zero. `cabeca.avancou()` recomeça todas. As contas não vão para o progresso: ao reabrir, começam de novo. Enquanto os caminhos são calculados, o tempo não conta. As Pernas dizem `SEM_CAMINHO` também quando algo as prende por uns segundos: quem leva um recado só desiste aí se não há caminho no mapa até a pessoa (`falar_com.gd`). `passear` não reclama, só escolhe outro rumo, porque ninguém pediu. Rotina nova entra no teste `76`, em uma situação impossível e em uma que só demora.

### Quando vários querem a mesma coisa

É o problema do semáforo. Quatro regras evitam que duas pessoas disputem o mesmo recurso ou fiquem presas nele:

- **Reservar antes de ir.** Caixa, vaga de tapete, assento e alça têm `reservar` e `liberar`. Quem chega depois escolhe outro.
- **O recurso sabe quem é o dono**, e não a pessoa. Assim nunca há dois donos.
- **Sempre liberar ao sair**, em `ao_sair` da rotina, inclusive quando a ordem é interrompida.
- **Não esperar para sempre.** Quem depende de outro tem paciência limitada, e **sorteada**: se fosse igual, duas pessoas presas uma na outra desistiriam juntas e travariam de novo. Ver `segurando`, em `dados/paciencia.json`.

O jogador não reserva: ele chega e usa, e o NPC se adapta.

### Criar um lugar

No Modo Editor, colocar um `lugar` ou duplicar um que existe. Ele recebe a próxima letra e uma cor, e já aparece nas rodas. Para trocar o nome ou a cor, mudar `nome` e `cor` na linha dele em `mundo.json`. Cada um tem 9 vagas, para caixas ou pessoas.

Para não ficar preso, o NPC recalcula o caminho, vai pelos lados e pula o que é baixo. Quem está parado sai da frente de quem esbarra nele. Só ao seguir alguém, e só fora da tela, ele reaparece perto.

### Criar uma rotina

Um arquivo em `scripts/rotinas/` que estende `Rotina` e dá a próxima ordem em `decidir`. O nome dele vai na coluna `rotina`.

### Guardar algo no progresso

Escrever no script do objeto as funções `guardar` e `restaurar`. O resto é automático. Se ele depende de outro item, como quem segura uma caixa, refazer a ligação em `religar`, que é chamada depois que tudo voltou ao lugar.

**As três vagas:** a 1 é `user://progresso.json`, o nome de quando só havia um jogo, e as outras são `user://progresso_2.json` e `user://progresso_3.json`. `Progresso.vaga` diz em qual se joga; a TelaInicial escolhe antes de abrir a cena. `progresso_ultima_vaga.txt` guarda a última aberta. Mapa e pessoas são os mesmos nas três, e por isso quem é o jogador também: a tela lê do `mundo.json`. A data mostrada é a do arquivo.

**Nada se perde (`progresso.gd`):** a cada gravação, as 3 anteriores ficam em `progresso.json.1` a `.3`, e o mesmo em cada vaga. Vaga apagada vira `progresso_apagado_<hora>.json`, com as cópias junto; nas outras, `progresso_2_apagado_...`. Arquivo ilegível ou de versão mais nova vira `progresso_nao_lido_<hora>.json`, também com as cópias junto e com aviso, e nada disso é sobrescrito. Item que não está mais no mapa tem o progresso guardado de volta (`_sobras`); item que mudou de lugar no mapa perde o progresso (vale o mapa).

**Mudar o formato do progresso:** somar 1 em `VERSAO`, escrever `static func _da_versao_N(dados)`, que leva da versão N para a N + 1, e guardar um progresso da versão N em `testes/dados/progresso_vN.json` (o teste 10 grava um em `user://progresso_para_testes_dados.json`, na pasta da cópia "Vila testes"), com uma conferência no teste 10 que o abre. Nunca apagar um passo nem um progresso antigo. Nome de tipo trocado: ainda não há tabela. Criar uma quando o primeiro nome mudar (ver `pesquisa.md`, "Progresso salvo que aguenta mudanças").

### Reagir à hora

Escutar o sinal `hora_cheia` do `Relogio`, ou ler `hora`. As cores do céu são uma tabela em `ceu.gd`. À noite, uma luz fraca ilumina só as pessoas.

### Visitantes

Personagens prontos de outros autores, com o corpo e as animações deles, pedidos pelo dono em 23/12/2026 para descobrir se o problema dos nossos está no corpo, no encaixe, no mundo ou em código demais. **Não usam nada de `Humano`, e nada conserta o movimento deles.** Não acrescentar correção: estragaria a comparação.

- **Tudo mora em `visitantes/`:** `visitante.gd` (o controle de todos, menos o da Scarlet), `visitante_snayneo.gd` (ver abaixo), `visitantes.json` (quem é quem, e ação → animação do autor), uma cena `npc_zNN.tscn` por visitante e uma pasta de arquivos por autor.
- **Animação e deslocamento:** a animação toca no ritmo dela, e a pessoa anda o que a raiz da animação anda. Só quem anda sem sair do lugar (npc_z07) tem a velocidade na tabela, medida no pé apoiado. Giro, aceleração e pulo são os números do controle do catprisbrey.
- **Esqueleto:** os `.import` ligam os ossos ao esqueleto humano padrão da Godot (`BoneMap`), como cada autor manda. Sem isso, o corpo do Quaternius deforma com as animações dele mesmo.
- **npc_z05, a Scarlet, usa o controle do próprio autor,** que calcula o corpo na hora em vez de tocar animações. O `visitante_snayneo.gd` só liga as nossas teclas e a nossa câmera às dele. Na pasta `snayneo` mudaram só os endereços e o limite do cenário (`FIELD_RADIUS`).
- **npc_z06:** os 208 movimentos do kirbycope foram juntados em `Mixamo.res`, só com as trilhas dos ossos. O controle dele, de 50 mil linhas, não veio.
- **npc_z09 e npc_z10, do Kevin Iglesias:** `vila_modelos/ferramentas/kevin_iglesias.gd` junta os três pacotes da pasta 09 em um corpo e uma biblioteca por sexo. Movimento em partes (`Begin`, `Loop`, `Stop`) vira um só. Os objetos do autor ficam presos aos ossos `B-handProp`, e uma trilha de cada movimento diz quais aparecem. Por isso `animacoes`, em `visitantes.json`, pode ser do visitante, e não só do autor. Teclas próprias: arremessar atira com o arco, usar capina, pegar colhe.
- **npc_z07:** a cena do autor foi regravada na Godot 4.8 (`girl.scn`), com a pele ligada ao esqueleto. **Lição:** em cena antiga, a ligação ficava subentendida, e na 4.8 o corpo desliza parado, sem erro nenhum.
- **Tabela:** `teclas` tocam uma vez, `modos` valem enquanto se segura (agachar, empurrar), e `vitrine` é o que o G passa um a um.
- **Ligação com a base:** `mundo.gd` também procura a cena em `visitantes/`, e o `observador.gd` os inclui na tecla 8. `mundo.jogador` continua sendo a pessoa do mapa.
- **Novo visitante:** arquivos na pasta do autor, com o `BoneMap` no `.import`; uma cena; uma linha em `visitantes.json`; uma linha no fim de `dados/mundo.json`.
- **Manequins** (`manequim_link`, `manequim_zelda`): parados em pose A, sem controle nem esqueleto, só para comparar proporções. O dono trouxe os arquivos do Maya; `node vila_modelos/ferramentas/manequins.mjs` os passa para `visitantes/manequins/`, com as peças de `tabelas/manequins.json`. Uso pessoal, como pede o autor (README do pacote). Para tirar: as linhas do mapa, essa pasta, as duas cenas, a ferramenta e a tabela.
- **Tirar todos:** apagar as linhas `npc_z` do mapa, a pasta `visitantes/`, o teste `55` e a parte `_visitantes` do `fotos.gd`.

### Mudar quem é o jogador

No Modo Editor, selecionar a pessoa e apertar 8. No código, é `definir_jogador`, no `Mundo`. O teclado desliga a Cabeca de quem ele controla.

### Criar um comando de teclado

1. Cadastrar a tecla em Projeto > Configurações do Projeto > Mapa de Entrada.
2. Usar em `controle_jogador.gd`.
3. Acrescentar uma linha em `CONTROLES`, no `menu_pausa.gd`. O nome da tecla aparece sozinho.
4. Acrescentar uma linha em `TROCAVEIS`, no `tela_de_opcoes.gd`, para o jogador poder trocar a tecla. Tecla de ferramenta vai em `RESERVADAS`. Nunca guardar o nome da tecla em uma variável: ler com `Teclas.nome` na hora de mostrar, porque ela pode mudar.

## Modelos

### Os nossos, gerados por código

`node vila_modelos/ferramentas/gerar_modelos.mjs`, na raiz do projeto, cria todos os `.glb`. Precisa só do Node. Para mudar ou criar um modelo, editar o script e rodar: o que for mudado direto no `.glb` se perde.

- Cada personagem é uma linha em `pessoas`, no `voxel.json`: cabelo, largura, altura, barriga, roupa e cores. O número do arquivo é a posição na lista, então novo entra no fim.
- A frente é +Z, o contrário do padrão da Godot. Por isso a esquerda da pessoa é +X.
- A origem do personagem fica no chão, entre os pés. A da caixa, no centro da base.
- A cor é por vértice, sem textura.
- A velocidade em que o pé não desliza e os gestos vão gravados no `.glb`, e o jogo lê sozinho.

### Pessoas por peças

| Passo | Script | Resultado |
|---|---|---|
| 1. Só para quem precisa | `preparar_modelo.mjs nome` | Uma versão nossa, na pasta `03` da biblioteca |
| 2. Sempre | `fazer_pecas.mjs nome` | O arquivo em `vila_modelos/pessoas/`, com as peças e os movimentos, a roupa em `vila_modelos/roupas/`, ou o cabelo em `vila_modelos/cabelos/` |

O passo 2 usa o `abrir_pessoa.mjs`, que descobre o que é cabelo, pele e tecido, e o `cortar_pecas.mjs`, que corta e encaixa. No fim, chama sozinho o `animar_pecas.mjs`, que põe as animações prontas, os nossos gestos e as poses. Os gestos são copiados do `1-rapaz.glb`: se um mudar lá, rodar o passo 2 de novo.

**De onde vêm os movimentos.** O `animacoes.json` tem conjuntos: `mixamo`, o padrão, `quaternius`, `mulher`, e as quatro camadas do que serve a qualquer corpo: `base`, `mundo`, `maos` e `acoes` (ver `movimento_novo.md`, "As camadas"). `com` traz outro conjunto inteiro, ou vários, em lista, e o conjunto só diz o que muda. `"com": "acoes"` traz as quatro. **Os do homem são uma corrente,** cada um com o anterior e algo a mais: `homem`, `homem_leve`, `homem_em_pe`, `homem_anda`, `homem_joga`, `homem_escala`, `homem_assenta`, `homem_base`, `homem_corre`, `homem_completo`, `homem_salta`, `homem_pega`, `homem_solto`, e `homem_luta` (`homem_p20`). **É só dos corpos antigos, e não cresce mais.** **Corpo novo do homem usa as camadas:** `pai_base`, `pai_mundo`, `pai_maos` e `pai_acoes`, onde cada movimento mora uma vez só, juntas em `homem_padrao` (`homem_p21`); `homem_com_armas` soma `pai_armas` (`homem_p22`); `homem_que_leva` soma a ele os três passos de carregar para trás e para os lados (`homem_p23`); `homem_firme` troca nele o andar, o começar e o parar pelos do joelho firme (`homem_p24` e `homem_p25`); e `mulher_padrao` é esse último com o andar, o começar e o parar gravados por mulher (`mulher_p6` a `mulher_p8`). A corrida dela é a do homem: a gravada por mulher é de 5,2 m/s, e o jogo corre a 3,4. O que o dono aprova vai para a camada; o que está em prova, para um conjunto solto, no fim da lista. O teste `92` confere. O `homem_trabalha` sai do `homem_assenta` e fica fora da corrente: a `capinar` dele não chega aos outros. As mulheres antigas usam `mulher` e `mulher_escala`. A coluna `movimentos`, em `modelos.json`, escolhe, e o que um conjunto não diz vem do Quaternius. Para só experimentar: `animar_pecas.mjs nome quaternius`. **Antes de escolher um movimento,** `medir limites mixamo` mostra quais passam do que um corpo humano consegue. `escalada` só tem as subidas, sem trazer nada (`"com": []`): `homem_escala` e `mulher_escala` a somam ao seu conjunto. **Conjunto sem `com` não é vazio:** traz o `quaternius`, e o que ele traz passa por cima do que veio antes na lista. Para um conjunto só com o que está escrito, `"com":[]`.

**Só um pedaço, ou mais contido.** Uma entrada do `animacoes.json` pode ter um quarto item: `de` e `ate`, em segundos, `bracos` e `pernas`, de 0 a 1, para quanto do movimento fica, `virar`, para o que veio de costas, e `no_chao`, para o corpo não subir, porque no pulo quem levanta a pessoa é o jogo. `desce`: em metros, para o que foi gravado com a pessoa já no alto (a escada). `vira_cotovelo`: para o movimento de fora que dobra o cotovelo para fora (a espada). `fora_do_chao`: o chão fica para trás (subir parede, beirada, escada); a regra `pele_no_chao` não vale nele. `abre_bracos`: em graus, cada braço se afasta do corpo e o antebraço continua caído; para quem tem costas largas. `vira`: guarda o giro da raiz (só Kalungis), para a `Virada`. `senta`: sentar e levantar, do pacote do `sentado`, acertados com ele no banco. `ao_contrario`: a gravação de trás para a frente. `em_pe`: `{pes, joelhos, tronco}`, para um parado gravado em corpo fino: metros que cada pé vai para fora, graus que dobra a perna de apoio, e inclinação média do tronco contada da pose do desenho. O balanço do movimento continua. O teste `44` confere os dois.

**Braços, dedos e passagens, no mesmo quarto item.** `bracos_de`: `[conjunto, movimento, de, ate]`, os braços vêm de outro movimento, no compasso das pernas deste. `fecha_a_mao`, de 0 a 1: o ACCAD não grava dedos. `gira`, em graus: o que veio de lado. `joelho_firme`, em graus: até onde dobra o joelho da perna que apoia; o quadril sobe o que falta, e os pés ficam no lugar (`firmarJoelho`). `entre`: `[pose, pose]`, com `dura`, `inclina` e `passo`: passagem construída (`ligarPoses`), para quando nenhuma gravação liga as duas. `abaixa`, em metros: o quadril desce, e os joelhos dobram o que falta, sem tirar os pés do lugar; com `assenta_os_pes`, os dois encostam no chão, só para quem está parado. `balanca`, em graus: os braços vão com a perna do outro lado, quando a gravação os deixou congelados. `fora_do_peito`, em metros: o mais perto que a mão chega da linha do quadril ao pescoço, para gravação de corpo mais fino que o nosso (a luta usa 0,17). `macio`, em quadros: mistura cada quadro com os vizinhos, para o golpe que a gravação faz em um quadro só. Um movimento com `null` tira o que veio do conjunto de baixo.

**Movimento novo, passo a passo** (converter o arquivo; para ligá-lo ao jogo, seguir o `movimento_novo.md`):

0. Para ver o movimento no nosso corpo, no próprio Mixamo: `node vila_modelos/ferramentas/para_o_mixamo.mjs homem_p12` faz `_Copias/para_o_mixamo/homem_p12.zip` (corpo e pintura, sem o nosso esqueleto), e o dono envia em "Upload Character". Em teste (tarefa 192).
   Pacote da Kalungis, do Fab: já vem em GLB, e quem lê é o `kalungis.mjs`. Ir direto ao passo 3, com `"kalungis"` no lugar de `"mixamo"`.
   Pacote do ACCAD: `.bvh`, e quem lê é o `accad.mjs`, com `"accad"` no lugar de `"mixamo"` e o nome `Homem 2/Male2_B3_Walk`. O `tabelas/accad.json` tem o giro entre cada osso de lá e o do Quaternius. No pescoço e na cabeça do homem, esse giro é menos certo (8 e 16 graus de variação). Gravação sem o osso `ToSpine`, como a C19, é completada pela coluna `falta` do `accad.json`; e a que não sai do lugar usa a frente do quadril, em vez da do caminho.
   Pacote da Explosive, do npc_z08: quem lê é o `explosive.mjs`, com `"explosive"` e o nome dentro de `visitantes/explosive/Unarmed_RM.glb` (`AttackL1`). Ele troca os nomes dos ossos, vira o corpo para a frente e passa de centímetros para metros.
   Conjunto com arma do catprisbrey, dos npc_z03 e z04: quem lê é o `catprisbrey.mjs`. O original é uma biblioteca da Godot (`.res`); o `tirar_da_biblioteca.gd` passa os movimentos pedidos para `vila_modelos/gravacoes/catprisbrey_armado.glb`, e o comando está no alto dele. Outro movimento de lá: rodar de novo com **todos** os nomes, porque o arquivo é refeito.
   Movimento que atravessa o chão e que o jogo não acompanha: `"leva": true`, ou o corpo salta na volta.
1. Baixar em FBX, 30 quadros, sem pele, e pôr em `_Arquivo/Biblioteca de animacoes/00 - Mixamo`, na pasta do assunto.
2. `medir limites mixamo`. Com asterisco, conter com `bracos` ou escolher outro.
3. Uma linha em `animacoes.json`: na camada certa, se serve a todos.
4. Uma linha em `dados/movimentos.json`, na classe certa, com `so_para_ver` enquanto nada usa.
5. `fazer_pecas.mjs` nos corpos daquele conjunto, e `medir limites nome`.
6. Ver na ficha do Modo Editor, ou `node testes/rodar.mjs filmar npc26 rapido morrer`.
7. Descrever em `assets.md`.

**Movimento que leva o corpo.** Com `"leva": true`, a conversão tira o caminho de dentro do movimento, que passa a ser feito no lugar, com o corpo onde ele fica em pé, mesmo que o trecho comece no meio da corrida, e grava esse caminho no corpo, em `levam`. No jogo, quem anda é a pessoa de verdade, e a `Manobra` estica ou encolhe o caminho para o obstáculo real. Por isso um mesmo movimento serve para muros de alturas diferentes. O teste `32` confere o caminho, e o `36`, os obstáculos. Opções: `amostras`, quantos pontos do caminho se guardam (20, se nada disser; movimento de 3 s pede uns 30 por segundo, senão a mão escorrega); `pisa`, para o movimento gravado no lugar, em que a altura sai do pé apoiado; `alisa`, em quadros, que espalha os trancos do caminho gravado (o rolar da Explosive andava 65 cm em dois quadros); e `espelha`, que troca esquerda por direita. **`amostras` menor que o número de quadros arredonda, e o corpo anda aos pulos:** em movimento curto e rápido, um ponto por quadro.

**Um movimento que emenda em outro** usa `do_lugar` e `ao_lugar`, em metros, para o lado e para a frente: onde o quadril está no começo e no fim. Assim `levantar` começa onde `morrer` deixou a pessoa.

**Mãos em qualquer objeto.** Quem acerta é `maos.gd`, na hora, por cima do movimento. Um raio acha a superfície da malha, a palma encosta nela, e o braço dobra até lá. Há dois jeitos: `LADOS`, como na caixa, e `FRENTE`, como quem empurra. Objeto novo de carregar não precisa de medida nenhuma: o `Carregavel` se afasta do peito conforme a fundura, desce conforme a altura, e vira de lado se for largo. Vale para todos os corpos com ossos. Os de cubos ficam com o movimento deles. O teste `33` confere com formas que o jogo nunca viu. O quadril no banco ainda vem do `contatos.json`, e o teste `20` confere.

**Um modelo pode ter os seus movimentos:** a coluna `movimentos`, em `modelos.json`, vale mais que a do tipo de corpo. Assim a `mulher_detalhada` usa o conjunto `mulher`, sem mudar ninguém mais.

### Do desenho ao NPC

A receita para um corpo sem esqueleto, vindo do Tripo, do Meshy ou do Rodin. Segui-la na ordem, conferindo cada passo. `medir` é `node vila_modelos/ferramentas/medir_modelo.mjs`.

| Passo | O que fazer | Como conferir |
|---|---|---|
| 0. Recortar o desenho | Se veio em uma folha só: `node vila_modelos/ferramentas/recortar_folha.mjs pasta`. A folha é a `0_folha.png` | Uma imagem quadrada por vista |
| 1. Guardar | O `.glb` em `_Arquivo/Arquivo Novo-vindo de fora/` | |
| 2. Medir as juntas | Uma linha em `preparados.json` com `arquivo` e `destino`, e `medir juntas nome`. Preencher `juntas`: o meio do braço ou da perna, na altura da junta. Corpo feito da mesma imagem: copiar a linha do anterior | Ombro em 0,767, cotovelo em 0,657, pulso em 0,543, quadril em 0,52, joelho em 0,30 e tornozelo em 0,065. O cotovelo e o joelho ficam onde o membro é mais fino e a malha tem mais anéis. O quadril fica 4 a 5 centésimos acima da virilha |
| 3. Escolher o doador | Em `esqueleto_de`, um corpo de forma parecida. Para mulher, a `mulher_rodin` | |
| 4. Acertar | As colunas da tabela abaixo, só se precisar | |
| 5. Preparar | `node vila_modelos/ferramentas/preparar_modelo.mjs nome`. Até um minuto | O arquivo aparece na pasta `03` da biblioteca |
| 6. Virar peças | Uma linha em `modelos.json`, copiada de um corpo parecido, e `fazer_pecas.mjs nome` | O fim da resposta mostra a cor da pele |
| 7. Piscar | `medir olhos nome` faz uma foto com régua. Preencher `olhos` e repetir o passo 6 | A moldura rosa cobre os dois olhos |
| 8. Medir a pele | `medir pele nome` | A soma da `mulher_p2` é 53, e a da `mulher_sombra`, perto de 80. Muito acima, com a mesma quantidade de triângulos, há defeito |
| 9. Medir o movimento | `medir limites nome` | Nenhum asterisco |
| 10. Pôr na vila | Uma linha em `npcs.json` e outra no fim de `mundo.json`, com cópia dele antes | |
| 11. Filmar | `node testes/rodar.mjs filmar npcNN`, e o nome nos testes `27`, `28`, `31` e `32` | Pescoço, axila, cotovelo, coxa e joelho, quadro a quadro |

| Coluna de `preparados.json` | Para que serve |
|---|---|
| `triangulos` | Deixa a malha mais leve. Quem diminui é a Godot, com o `reduzir.gd`. 10.000 fica liso, 6.000 mostra os planos |
| `acerto` | O nome de um conjunto de `acertos.json` |
| `detalhes` | O nome de um conjunto de `detalhes.json`. Pinta o que a malha não tem, com o `pintar_detalhes.mjs`: clavícula, umbigo, joelho, costura. Sem isso a pele é uma cor só, e a pessoa parece uma boneca |
| `sombra` | De 0 a 1, pinta a sombra que o corpo faz em si mesmo, com o `pintar_sombras.mjs` |
| `faixas` | Cobre uma altura do tronco com uma cor, para um defeito pequeno da pintura |
| `desenhos` | A pasta com a frente, as costas e os dois lados, que trocam a pintura. Só se a malha tem a mesma silhueta do desenho |
| `pele` | A cor que a pele deve ter, para combinar com a de outra peça. Copiar do fim da resposta do `fazer_pecas.mjs` do corpo |
| `margem` | De 0 a 1: a parte da imagem que fica vazia à direita e embaixo. Para quando o `fazer_pecas.mjs` diz que não há lugar para a pintura da mão. O `homem_p27` usa 0,2 |
| `base` e `topo` | Só para cabeça sozinha: em que altura da pessoa ela começa e acaba. Careca acaba em 0,989, e com cabelo, em 1. Olhos e queixo têm de cair em 0,908 e 0,842. Pede `so_cabeca` em `modelos.json`, e vai para `vila_modelos/cabecas/` |
| `ombro` | `{comeca, acaba, grossura}`. A pele por fora do braço, de `comeca` a `acaba` depois da junta do ombro (partes da altura, ao longo do braço), passa do tronco ao braço; até `grossura[0]` vezes a grossura do braço, e só a que envolve o osso, não o lado do peito. Sem ela, o doador deixa meio peso no tronco e o ombro afunda no golpe. Valores testados: `0, 0.03, [1.3, 1.8]`; `-0.01, 0.07` ficou pior. Hoje só a `mulher_p3` |
| `axila` | `{desde, largura: [na axila, em cima do ombro]}`, em partes da altura. **Substitui `ombro` em corpo novo.** `separarBraco`, no `dar_esqueleto.mjs`: mede o caminho andando pela pele, a partir do braço, e não em linha reta; assim as costas e o lado do peito, que ficam perto do braço mas longe pela axila, são do tronco. Testado: `0.02, [0.035, 0.08]`. Largura maior na axila vira aba; menor em cima, degrau. `alisa_em_cima`, opcional: quantas vezes a mais o peso é alisado só no alto do ombro, a até 10% da altura da junta. Tira o degrau sem mexer na axila. Testado na `mulher_p5`: `4` (pele 1174 → 1071, pior ombro 0,16 → 0,28); com `12`, o ombro volta a apertar. Hoje: `mulher_p5`, `homem_p4` e `homem_p8`, e os corpos feitos dos arquivos deles; o `alisa_em_cima`, só na `mulher_p5` |
| `saia` | Para saia comprida. Foi assim com a `guild_tailor` |
| `homem` | Muda corpo, rosto e cores da `straw_hat_farmer`, com o `adaptar_homem.mjs`. As regiões são medidas daquele modelo |

**O que já deu errado, e quem cuida hoje:**

| Defeito | Causa | Quem cuida |
|---|---|---|
| Coxa amassa ao dobrar | O joelho herdava parte do quadril do doador | `dar_esqueleto.mjs`, teste `27` |
| Ombro vira um gargalo, e a virilha forma um volume | A pele ficava no meio do caminho entre dois ossos. Cada junta grande ganhou um **osso de meia dobra**, que gira só metade | `meia_dobra.mjs`, teste `31` |
| Cotovelo dobra para um lado impossível | Os gestos vêm dos bonecos de cubos. O braço agora gira no próprio eixo, como gente | `animar_pecas.mjs`, teste `31` |
| Braço de borracha, coxa que dobra baixo | As juntas fora do lugar da malha | Passo 2 |
| Cotovelo vira mangueira | A dobra era larga demais | `dar_esqueleto.mjs` |
| Olha para o céu e balança a cabeça ao andar | A animação pronta vem assim. A cabeça agora compensa o corpo | `animar_pecas.mjs`, teste `29` |
| Punho torcido ao carregar | Todo o giro ficava na mão. Agora o antebraço faz metade | `animar_pecas.mjs` |
| Queixo atrasa quando a cabeça vira | Ele seguia em parte o pescoço | `cortar_pecas.mjs`, teste `28` |
| Pulo da cerca no lugar errado | O trecho do salto começava no meio da corrida, com o corpo 81 cm à frente da pessoa | `animar_pecas.mjs`, teste `37` |
| Mãos sempre abertas, e o soco parecia tapa | Os dedos do Mixamo não eram trazidos. Agora o osso dos dedos segue a primeira junta do dedo do meio, e o do polegar, a segunda do polegar | `animar_pecas.mjs` e `mixamo.mjs` |
| Punho fechado virava garra | O dedo dobrava numa junta só. Agora cada corpo ganha um osso no meio dos dedos, `Pontas`, criado no `pontas_dos_dedos.mjs`, e na luta a peça `Dedos` fecha a mão | `fazer_pecas.mjs`, `dedos.gd`, testes `31` e `34` |
| Soco forte com o braço caído | O movimento foi "segurado" misturando a pose em pé, e a mistura não é pose de ninguém. Foi trocado | `animacoes.json` |
| Linha entre a cabeça e o corpo | Os dois pescoços tinham formas diferentes, e um degrau de 1 mm | `contorno`, em `cortar_pecas.mjs`, teste `28` |
| Só os dedos tocam a caixa | A mão ia ao lugar certo, mas virada como no movimento original | A peça `Maos` e o `encaixes.json`, testes `20` e `21` |
| Pontinhos na sombra, de perto | Sombra com poucas amostras | `soft_shadow_filter_quality` em 4, no `project.godot` |
| Furo na nuca | Um triângulo grande ia inteiro para a cabeça | `cortar_pecas.mjs`, teste `28` |
| Dente no pescoço com a cabeça virada | A ponta do corpo que entra na cabeça só seguia o pescoço | `gola`, em `cortar_pecas.mjs`, teste `84` |
| Pontas soltas embaixo do braço erguido | Pontos do braço presos ao osso de meia dobra do ombro | `meio_do_ombro`, em `fazer_pecas.mjs`, teste `84` |
| Dente entre o pescoço e o braço erguido | A pele do alto do ombro seguia o peito, o pescoço e a cabeça | `ombro_ligado`, em `fazer_pecas.mjs`, teste `40` |
| Coxa fina com a perna alta | A raiz da coxa ficava no meio do caminho entre o quadril e a coxa | `coxa_solta`, em `fazer_pecas.mjs`, teste `40` |
| Mancha marrom na axila e na coxa | Sombra pintada na textura pelo gerador | `clareia`, em `acertar_pele.mjs`, teste `84` |
| Perna torta e quadril no ar ao levantar | O original do Mixamo já tem o joelho caído, e as medidas do nosso corpo são outras | `assenta`, em `assentar.mjs`, teste `84` |
| Regata estica com o braço | A cava seguia o braço. A coluna `sem_manga`, no tecido, a prende ao tronco | `cortar_pecas.mjs`, teste `28` |
| Linhas finas nas emendas da pintura | A imagem é comprimida pela Godot, e o fundo entre os recortes se mistura. Hoje a cor enche o fundo todo | `acabar_pintura.mjs` |
| Olho serrilhado | No corpo inteiro, o gerador faz pálpebra em relevo, e sobram lascas | Gerar a cabeça sozinha |
| Pescoço achado no lugar errado, em cabeça sozinha | A ponta aberta da malha parecia um pescoço fino | `abrir_pessoa.mjs` |
| Olho repetido na bochecha | O desenho de lado era centrado pelo corpo, e não pela cabeça | `pintar_com_desenho.mjs` |

- **Cabeça sozinha,** gerada do rosto ampliado, sai muito melhor que a do corpo inteiro. Foi assim com a `rosto_mulher` e a `careca_mulher`.
- **Se a mudança for grande, ou houver dúvida,** criar um modelo e um NPC novos a partir do anterior.

**Postura.** A coluna `postura`, em `corpos.json`, escolhe em `posturas.json` quanto cada osso gira a mais em todas as animações. `firme` abre os braços e endireita as costas. No `animar_pecas.mjs` (`traduzir`), os braços herdam a inclinação do `Chest` (senão o peito ia para trás e o braço ficava), e a abertura do `UpperArm` some quando o braço está levantado e para trás (`BRACO_LEVANTADO`, `BRACO_ATRAS`); para o lado ela fica, senão o cotovelo torce. O teste `31` confere o braço do `homem_p2`.

### Cenário de fora

`node vila_modelos/ferramentas/trazer_cenario.mjs` lê as peças em `_Arquivo/`, sem mudá-las, e faz o resto: centraliza, põe no chão, dá tamanho e colisão, grava em `vila_modelos/de_fora/cenario/` e cria a cena em `cenas/objetos/`. A peça já aparece na lista do Modo Editor.

Peça nova é uma linha em `cenario.json`: nome, arquivo, colisão e, se preciso, quanto aumentar. Com o nome no fim do comando, traz só aquela. Aceita `.glb` e `.obj`, e junta vários arquivos em uma peça.

| Colisão | Para que serve |
|---|---|
| `malha` | Segue a forma exata. Construções e o que tem passagem |
| `caixa` | Um bloco do tamanho da peça. Arbustos e troncos |
| `tronco` | Um bloco só no pé. Árvores e postes: dá para passar embaixo da copa |
| vazio | Dá para atravessar. Flores |

O começo do nome agrupa na lista, como `arvore_` e `flores_`. Andando, sobe-se degrau de até 0,2 m (`Passo.DEGRAU`).

### Low poly nosso

`node vila_modelos/ferramentas/gerar_lowpoly.mjs` cria construções e móveis no estilo do npc04 e do npc05: peças tortas e chanfradas, cores sóbrias e sombra pintada. Tudo se monta com `peca`: cor, centro, tamanho e giro, em metros. As cores ficam na tabela `CORES`.

### O chão e o tamanho

- A praça e as estradas pavimentadas são do `gerar_modelos.mjs`. Em `voxel.json`, `estradas` diz os rumos: `norte`, `sul`, `leste` ou `oeste`. Acrescentar um nome e rodar o script faz outra.
- **Piso de teste:** `areas_de_teste`, em `voxel.json`, em metros. Cada linha é um retângulo sem capim nem trilha, com a régua de riscos. As estradas passam por cima dele.
- **O mapa é uma lista de quadrados iguais,** de 89,98 m (1636 cubos), em `dados/quadrados.json`. Hoje é um só, `vila`. O desenho do chão é contado do centro do mapa inteiro, e cada quadrado é um pedaço dele: trilhas e estradas continuam sozinhas no vizinho, sem emenda à vista. Cada um tem um `.glb` e um `.json`, com o capim, em `vila_modelos/cenario/quadrados/`.
- **Limite do mapa:** perguntar a `Quadrados.dentro(lugar)` e `Quadrados.prender(lugar)`. Nunca comparar com um número: o mapa pode ter forma de L ou de T. Vai-se até 0,99 m da beira, e a parede fica a 0,19 m dela, só onde não há vizinho.
- Manter o jogo leve: cubos iguais do chão são unidos em retângulos, e o que se repete é montado por código.
- O GitHub aceita até 100 MB por arquivo. Se um chegar perto, propor outra forma ao dono.

### Acrescentar um quadrado ao mapa

1. Uma linha em `dados/quadrados.json`, com `nome`, `x` e `z`. `x` 1 é o vizinho do leste, e `z` -1, o do norte. Tem de encostar em outro por um lado inteiro.
2. `node vila_modelos/ferramentas/gerar_modelos.mjs`. Os vizinhos mudam junto, porque perdem a beirada daquele lado. O resto sai igual.
3. Abrir a Godot, que importa os arquivos novos. Chão, capim, paredes, limite do editor e caminhos já valem.

Com a coluna `chao`, o quadrado usa uma cena feita à mão, e o script não gera nada para ele. É como o jogo novo começa. A malha chamada `chao` ou `praca` recebe o material do nó `Cenario`.

### Caminhos por quadrado

- `Caminhos.refazer()` acha sozinho o que mudou: compara cada filho das `origens` com o que leu da última vez, e só refaz os quadrados que a peça toca, onde estava e onde está. Nada mudou, nada é refeito. **Só percebe quem entrou, saiu ou mudou de lugar:** objeto fixo que troque de forma parado, como um portão, precisará avisar.
- Cada quadrado olha 0,3 m, mais o raio, para dentro dos vizinhos. Sem isso, os caminhos parariam antes da emenda. As beiras caem na grade de 0,1 m, contada do zero do mapa, para os dois lados terminarem na mesma linha.
- **O chão não pode cair bem na divisa entre duas alturas da conta** (`DESCIDA`): o arredondamento cria milhares de degraus falsos, e o cálculo leva 40% a mais.
- `calculando()` diz se falta algum. Nos testes, `await refazer_caminhos()`.
- **Medido em 22/12/2026:** mudar um objeto levava 0,6 a 0,7 s com o mapa de hoje e 3,4 s com um quatro vezes maior. Agora leva 0,6 a 0,8 s nos dois casos, em segundo plano, e o jogo para 2 ms, contra 13 antes.

## Testes

```
node testes/rodar.mjs tudo     confere tudo, vários ao mesmo tempo. É assim que se roda a suíte inteira: uns 3 minutos
node testes/rodar.mjs          o mesmo, um depois do outro, e bem mais demorado. **Sem nada no fim ele roda tudo:** não serve de ajuda
node testes/rodar.mjs 08       só o teste 08
node testes/rodar.mjs 0        uma parte: os de 01 a 09
node testes/rodar.mjs fotos    tira as fotos para o dono. Com números no fim, só essas
node testes/rodar.mjs medir    mede o peso com 100 pessoas
node testes/rodar.mjs medir regua    20, 50 e 100 do corpo atual, paradas, com objeto na mão, andando e andando fora da tela. Comparar com a tabela do pesquisa.md
node testes/rodar.mjs medir pecas    100 pessoas iguais com 2 peças, 5 peças e 5 juntadas em uma malha
node testes/rodar.mjs medir corpos homem_p12 homem_p15    100 pessoas de cada corpo, andando, duas vezes. Com npcNN, a pessoa completa; npcNN:80, outra quantidade
node testes/rodar.mjs medir leves    100 pessoas com e sem o passo leve, em blocos alternados: serve com o computador ocupado
node testes/rodar.mjs filmar npc49 rapido expressoes    cada expressão, de perto e na câmera normal
node testes/rodar.mjs estudio npc31 npc33    a ronda: 12 poses, 4 ângulos, uma pessoa por linha. A aprovada primeiro. 8 segundos
node testes/rodar.mjs estudio npc31 npc33 ombros comemorar:0.5 defeitos    uma zona, uma pose no instante 0.5, e a pele pintada. angulo=57,-25: quanto a pessoa gira e a câmera sobe, para refazer a foto de um relato
node testes/rodar.mjs filmar npc26    joga com a pessoa e guarda cada movimento em uma tira de fotos
node testes/rodar.mjs filmar npc26 devagar bracos    em câmera lenta, com o triplo das fotos, e só as cenas com esse começo
node testes/rodar.mjs 97 npc54    a prova da base: cada objeto em cada estado do corpo
node testes/rodar.mjs mao npc54 punho espada    a mão de perto, em 8 ângulos
node testes/rodar.mjs encaixar npc54    calcula como a mão do corpo fecha em cada cabo, e grava em dados/encaixes.json
node testes/rodar.mjs percurso npc39    passa por todas as estações da área de testes, filma e diz o que falhou. Com o nome de uma, só ela. 2 minutos
node testes/rodar.mjs novo_jogo    cria um jogo novo só com a base e joga nele. Rodar ao mudar a cena principal ou criar tabela
node testes/rodar.mjs relato    lista o que o dono marcou com a tecla 9. Com o nome, refaz a cena, de 4 lados
node testes/rodar.mjs vigiar npc34 npc39    joga sozinho com cada uma, ao acaso, e anota o que passa dos limites
node testes/rodar.mjs vigiar todas sementes=1,2 minutos=1    todas as pessoas, e o que piorou desde a base. Com guardar, troca a base
node testes/rodar.mjs cena ARQUIVO.json npc34    joga uma cena escrita em um arquivo curto, mede e fotografa. Com relato=NOME, repete as teclas de um relato
node testes/rodar.mjs aprovar npc34    guarda as fotos de quem o dono aprovou, em _Docs/aprovadas. A que mudou vai antes para _Docs/aprovadas/antigas, com a data
node testes/rodar.mjs aprovar comparar    o que mudou desde a aprovação
node testes/ajudante.mjs criar NOME    a cópia em que um ajudante trabalha. ver mostra o que ele mudou, e juntar traz
node testes/conferir_organizacao.mjs    documento, função e tabela que envelheceram. Não abre a Godot
```

Rodam em uma cópia, sem tocar no mapa nem no progresso do dono. Coisa nova ganha teste no arquivo do assunto, ou em um novo com o próximo número.

- **`tudo` (`testes/tudo.mjs`)** copia e importa uma vez. Cada vaga tem a sua cópia, os seus dados e o seu progresso (`Vila testes_PASTA_tudo_N`), e usa por atalho `.godot` e `vila_modelos` da primeira: teste nenhum pode escrever neles. Quem termina pega o próximo, e os demorados vão primeiro, pelos tempos da última vez, guardados em `%TEMP%`. Mostra só os que falharam, e o total de conferências: se ele cair sem motivo, algum teste deixou de conferir.
- **Vagas (`testes/vagas.mjs`):** no computador inteiro rodam no máximo 8 Godot de teste (metade das linhas do processador), somando todos os `rodar.mjs` de todas as pastas, com a importação. Os outros esperam, e a espera não conta no tempo do teste. A vaga se solta sozinha se o processo morrer. Tudo roda com prioridade abaixo do normal. O `medir` é a exceção: prioridade normal, segura as vagas livres e avisa se já havia teste rodando.
- **Cada Godot sem janela usa 3 linhas de trabalho** (`LINHAS_POR_GODOT`). Sem o limite, abre uma por linha do processador, e o teste `14` gastava 27 s de processador no lugar de 11, sem ganhar tempo. O `medir` e os que abrem janela não têm limite.
- **Teste demorado (mais de 25 s):** `const FATIAS := 3` no arquivo, a lista do laço principal dentro de `da_fatia(...)`, e o que não se divide só se `primeira_fatia()` (`base.gd`). No `tudo`, ele roda em três pedaços ao mesmo tempo; sozinho, roda inteiro. A soma das conferências tem de ficar igual. Quem tem: `grep "const FATIAS" testes/*.gd`.
- **Teste que gera ou importa modelo:** `const COPIA_PROPRIA := true`. No `tudo`, os outros dividem `vila_modelos` e `.godot`, e ele os estragaria no meio: assim ganha uma cópia inteira.
- **Resposta de um cálculo da Godot em segundo plano** (`..._async`) vai para uma função com nome, nunca para uma sem nome: se a peça sumir antes, dá erro ao acaso.
- **Erro ao acaso só aparece com o computador cheio:** rodar o mesmo teste dezenas de vezes, 12 ao mesmo tempo, cada um com a sua pasta em `APPDATA`.
- **Defeito relatado vira teste antes de ser corrigido.** Assim há certeza da causa, e ele não volta.
- **Toda ordem nova entra no `15`**, que confere se ela funciona com a pessoa sentada ou de mãos ocupadas.
- **O `40` mede a pele, e não só os ossos,** dos corpos da lista `CORPOS` em todos os movimentos. Mostra os piores em linhas `MEDIDA`: triângulos que dobram, esmagam ou esticam, pele que chega perto demais do osso, a do ombro à parte, contra o osso do braço, pele abaixo do chão e as juntas que mais erram. As mãos contam à parte. Triângulo menor que 1 cm² (`MENOR_QUE_SE_VE`) não conta: não aparece na câmera, e as dobras de pano e os dedos davam milhares de erros falsos. A medida do ombro com o braço para cima (comemorar, acenar) acusa um defeito real nos corpos antigos: ver `erros_e_licoes.md`. Os limites no começo do arquivo são os números de hoje: baixá-los a cada melhoria.
- **O estúdio (`testes/estudio.gd`) é como se olha um corpo.** Serve também a quem saiu do mapa. Câmera sem perspectiva, luz fixa e mundo à parte, com a régua de 10 cm de `cenas/objetos/estudio.tscn` (`shaders/grade.gdshader`), que também pode ser posta na vila pelo Modo Editor. As poses da ronda, as zonas, a `amplitude` e as cenas do `vivo` estão em `testes/estudio.json`: uma nova é uma linha.
  - Zonas: `corpo`, `cabeca`, `ombros`, `maos`, `quadril`, `pes`. `outros` troca os ângulos: o outro lado, três quartos do outro lado, do alto e de cima. `npc33+coque` prova um cabelo.
  - `defeitos` pinta a pele: vermelho estica (mais de 2,2 vezes a área), azul esmaga (menos de 0,4), amarelo vira do avesso.
  - **`amplitude`:** 10 poses com cada junta no limite, sem movimento nenhum (T, braços para cima, à frente, para trás, cruzados, cotovelo dobrado, agachar, chute, abertura, torção). Rodar em corpo novo antes de tudo: se falha aqui, o defeito é da pele; se passa aqui e falha no movimento, é do movimento. A lista vem do que rigadores usam ([pixune](https://pixune.com/blog/rigging-and-skinning-pipeline-for-characters/), [weightforge](https://github.com/chris-straka/weightforge)).
  - **`piores`:** mede todos os movimentos em 8 instantes e fotografa os 8 em que a última pessoa está pior que a primeira. Substitui escolher instante a olho.
  - **`vivo`,** com ou sem o nome da cena (a lista é o `vivo` do `testes/estudio.json`): a pessoa de verdade, com os comandos e os obstáculos. **É o único jeito de ver o que o jogo monta na hora:** defesa, punho, olhar e pista. Diz quantos centímetros da pele entram no obstáculo ou no chão; obstáculo que não é caixa não é medido.
  - Uso: rodar a ronda, ler a tabela `MEDIDA`, abrir só as poses em que a nova está pior que a aprovada, e nessas usar zona e `defeitos`. Parada, tudo tem de dar zero.
  - A tabela diz em que peça está o defeito, mas não vê tudo, e às vezes sobe quando o corpo melhora: ao consertar a axila, os defeitos saíram das costas e se juntaram nela, onde são naturais. Decidir pela foto e pela medida juntas. Olhar sempre `cabeca`, `maos` e `ombros` de corpo novo, **com o corpo aprovado na linha de cima**: a mão em garra parecia defeito da npc33 e era de todos.
- **O vigia (`testes/vigiar.gd`) acha o que ninguém procurou.** Os limites e os ossos medidos estão em `testes/vigia.json`. Não aprova nem reprova. Cada achado vira um relato em `_Docs/fotos/vigia/`, e a frase diz a última ação e os três últimos movimentos. Mede só a última pose de cada quadro: em uma troca de movimento, o esqueleto é atualizado duas vezes. A base de comparação é `testes/vigia_antes.json`.
- **A cena (`testes/cena.gd`) usa os limites do vigia** e deixa um relato em `_Docs/fotos/cenas/NOME/`. O replay de um relato só vale se o código e a pessoa não mudaram o caminho dela: ele diz a quantos metros terminou do lugar gravado.
- **Aprovar (`testes/aprovar.gd`) só depois de o dono dizer que ficou bom.** O nome do arquivo é o pedido, e por ele a foto é refeita. Tolerância em `mudou`, de `testes/estudio.json`.
- **Câmera ou pessoa que muda de lugar para uma foto** precisa de `PHYSICS_INTERPOLATION_MODE_OFF`. Senão, ainda está chegando na hora da foto.
- **O `influence` das peças de esqueleto da Godot não devolve o movimento em zero** se o osso está muito dobrado (50 graus de erro no cotovelo). O `Maos` mistura sozinho, com `peso`.
- **O `42` prova todo cabelo em toda cabeça careca:** o crânio não pode aparecer. Cabelo novo ou careca nova entram sozinhos.
- **O `41` mede o pescoço** de toda NPC de corpo, montada como o jogo monta (molde + peças), contra `altura_do_pescoco` de `corpos.json`. Quem dá essa altura é a escala final do `animar_pecas.mjs`, pelo osso `Head`; o cabelo não conta.
- **O `16` é a bagunça:** ordens ao acaso para várias pessoas, vigiando se algo trava ou fica impossível. É o que acha os defeitos de combinação.
- **O `80` é o de muita gente.** Sem janela, a `Pausa` fica desligada (`Pausa.ligada`), para os testes medirem a pose de quem a câmera não vê. Só o `80` a liga. Função nova da `Aparencia` que lê ou muda a pose a pedido de outra peça chama `usar_a_pose()` antes.
- **O que se faz de vez em quando** usa `humano.minha_vez(passos)`, para cada pessoa fazer em um passo diferente. O número de objeto da Godot não serve: em pessoas criadas em fila, todas caem no mesmo passo.

## Medidas que todos respeitam

1 unidade da Godot é 1 metro.

**Norte** é `Medidas.NORTE`: reto para cima na tela, que no mapa é -Z, a frente da Godot. **Leste** é `Medidas.LESTE`, +X. O mapa é um quadrado reto na tela, com um lado em cada rumo.

| O que | Medida |
|---|---|
| Cubo de personagem e do que ele carrega | 0,0275 m, 64 cubos em 1,76 m |
| Cubo do cenário | 0,055 m |
| Cubo do fundo distante | 0,11 m |
| Corpo de qualquer pessoa | 0,44 m de largura por 1,76 m de altura |
| Vão de porta | Pelo menos 1,0 m por 2,1 m |
| Altura de assento | 0,44 m |
| Pulo | 0,6 m |
| Obstáculo que não se sobe | Só pulando: mais de 0,6 m. Com as mãos (`Manobra`): mais de 2,3 m |
