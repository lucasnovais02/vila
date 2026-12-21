# Estrutura

Como o projeto é montado, para criar coisas novas sem mexer no que já funciona.

Nesta ordem: peças, pastas, tabelas, receitas, modelos, testes e medidas.

**Técnico:** Godot 4.8 versão padrão, GDScript com tipos, Forward+, física Jolt. A cena que abre com F5 é `cenas/principal.tscn`.

## A ideia

O código trata de **corpos** e **ações**. O visual é uma camada por cima, e os dados ficam em tabelas.

| Peça | Faz | Não sabe |
|---|---|---|
| Humano | O corpo: anda, corre, pula e faz gestos | Quem manda nele, nem como ele aparece |
| Carregador | As mãos: segura um objeto ou a mão de alguém | O que será feito com ele |
| Maos | Encostam a palma na superfície do que a pessoa segura, de qualquer tamanho e forma, ou fazem uma pose, como a defesa | O que é o objeto |
| Olhar | Vira a cabeça, o pescoço e um pouco do peito para um ponto, por cima do movimento | Para onde olhar |
| Punho | Fecha as mãos em punho na luta, por cima do movimento | Por que a pessoa luta |
| Atencao | Escolhe para onde a pessoa olha: o oponente, quem fala, para onde vai virar, e o que está em volta | Como a cabeça vira |
| Luta | Guarda, golpes e defesa, para jogador e NPC | O que acontece com quem apanha |
| Manobra | Passa por cerca, muro e escada, rola, esquiva e abaixa. Mede o obstáculo e escolhe o movimento pela altura | Que obstáculo é |
| Impacto | As lascas que voam quando um golpe acerta | Quem bateu |
| Desenhos | Os desenhos de conferência da tecla 6: olhar, alcance dos golpes, caminho de pulos e subidas, mãos e caminho dos NPCs | O que cada um quer dizer no jogo |
| Tombo | Balançar, cair, ir ao chão e levantar | Se foi um golpe ou uma queda |
| Vida | Conta o que falta para morrer, e aparece quando a pessoa se fere | Quem feriu |
| Vestuario | O que a pessoa usa no corpo. Hoje, só o chapéu | Quem mandou pôr ou tirar |
| Interator | Acha o que está ao alcance e escolhe o melhor alvo | O que acontece ao usar |
| Ocupacao | Prende o Humano a um Posto, e cuida de entrar e sair | Se é um banco ou uma alça |
| Fala | Mostra o que a pessoa diz | Por que ela disse |
| ControleJogador | Passa o teclado para um Humano | Como o Humano se mexe |
| Cabeca | Decide e obedece, quando o teclado não manda na pessoa | Como se chega a um lugar |
| Pernas | Leva a pessoa até um lugar, sem ficar presa | Por que está indo |
| Rotina | O que a pessoa está fazendo, por conta própria ou a pedido | Como cada passo é cumprido |
| AnimadorHumano | Escolhe e mistura as animações, os gestos e as poses. Também mostra um movimento a pedido do Modo Editor | O nome das animações no modelo |
| Aparencia | Mostra o modelo e diz qual animação serve para cada ação | Regras do jogo |
| Formas | Mede a malha que aparece: tamanho, e onde um raio toca | Para que vão usar a medida |
| Interagivel | Diz o que acontece quando alguém usa ou pega algo, e quais opções aparecem na roda | Se é jogador ou NPC |
| Posto | Prende uma pessoa a um lugar de um objeto: um assento, uma alça | O que o objeto faz com ela |
| CargaPesada | Junta a força de quem segura as alças, sobe e leva o grupo | Quem são as pessoas, nem por que ajudam |
| Roda | Mostra opções e faz a escolhida | O que as opções são |
| Pedidos | Monta a lista do que se pode pedir a uma pessoa | Quem vai entregar a ordem |
| Lugar | Um ponto do mapa com nome, e as vagas dentro dele | O que fazem com ele |
| FichaDaPessoa | Mostra tudo o que está acoplado a uma pessoa, e lista os movimentos por classe. Coluna nova nas tabelas aparece sozinha | Como mudar |
| ListaDoEditor | Mostra pessoas e objetos em grupos que abrem e fecham, e avisa o que foi escolhido | O que o Modo Editor faz com a escolha |
| Montagem | Junta peças de modelos diferentes em uma pessoa | De quem são as peças, nem por quê |
| Pessoas | Monta uma pessoa a partir das tabelas | Onde ela está no mapa |
| Mundo | Monta e salva o mapa | O que cada objeto faz |
| Caminhos | Calcula por onde dá para andar, sozinho ou em grupo | Quem vai andar |
| Passagem | Liga os dois lados de um obstáculo, para o NPC saber que dá para passar | Como se passa |
| Relogio | Conta a hora e o dia | O que muda com a hora |
| Progresso | Guarda e devolve o que mudou no jogo | O que cada peça guarda |

## Pastas

| Pasta | Conteúdo |
|---|---|
| `cenas/aparencias/` | Uma pasta por coleção, e nela um arquivo por aparência |
| `cenas/interface/` | Menus, textos e o tema com as cores |
| `cenas/objetos/` | Um objeto do mapa por arquivo |
| `cenas/pessoas/` | O corpo padrão |
| `dados/` | As tabelas e o mapa |
| `scripts/apoio/` | Ferramentas usadas por várias peças: tabelas, medidas e lugares |
| `scripts/interacao/` | O que se usa e o que se carrega |
| `scripts/interface/` | Câmera, menu, Modo Editor e textos |
| `scripts/mundo/` | Mapa, caminhos, hora, céu e progresso |
| `scripts/pessoas/` | Corpo, cabeça, aparência e teclado |
| `scripts/rotinas/` | Uma atividade por arquivo: `ajudar`, `avisar`, `esperar`, `levar`, `passear`, `chamar_ajuda`, `ir_pela_mao`, `levar_pesada`, `recado`, `seguir`, `tentar_erguer`. `falar_com` é a base de quem procura alguém para dizer algo |
| `shaders/` | O efeito visual do chão |
| `testes/` | Confere tudo de uma vez |
| `vila_modelos/` | Os modelos e os scripts que os geram |
| `_Docs/` | Os documentos |
| `_Arquivo/` | Assets baixados e backup do dono, fora do Git |

A Godot ignora `testes/`, `_Docs/` e `_Arquivo/`, por causa do arquivo `.gdignore` em cada uma.

## Tabelas

**`dados/moldes.json`** diz como a pessoa é. `feminino` e `masculino` são os **corpos padrão**, montados por peças. `rapaz`, `moca` e `velho` são os de cubos.
**`dados/npcs.json`** diz quem ela é: npc01, npc02 e assim por diante. Cada um aponta para um molde, e o que estiver na linha dele vale por cima.
**`dados/partes.json`** tem uma linha por tipo de peça: as malhas que ela traz do seu modelo, as pastas onde estão os modelos, se é obrigatória e se só entra em careca.

**`dados/movimentos.json`** é a classificação dos movimentos: a classe, se o jogo já usa (`no_jogo`), e o nome que aparece na ficha. A ordem é a da ficha. Todo movimento gravado em um corpo precisa estar aqui, e o teste `32` confere.

**`dados/golpes.json`** tem uma linha por golpe: `ritmo`; a `parada`, que é o hitstop, em segundos; em que parte do movimento ele `acerta_em`, de 0 a 1; a `distancia` de quem golpeia até o alvo e o `alcance`, em metros; o `dano`; quanto `empurra`, em m/s; a `reacao` de quem apanha, ou `derruba`; e em `depois`, o golpe seguinte da sequência. Golpe novo é uma linha aqui e o movimento de mesmo nome em `animacoes.json`. Só precisa de botão se não entrar na sequência. A vida cheia é `TOTAL`, em `vida.gd`.

**`dados/manobras.json`** tem o `ritmo` de cada manobra. Nas que atravessam algo, `encosta` é quanto a pessoa anda, no movimento gravado, até tocar o obstáculo, e `passa` é quanto vai além dele.

**`dados/olhar.json`** diz quanto cada osso vira (peito, pescoço e cabeça), os limites em graus, as duas molas da cabeça (calma e rápida: força e freio), o balanço de quem fala, e as distâncias e os tempos do sensor de proximidade e das olhadelas.

**`dados/poses_das_maos.json`** tem as poses das mãos sem objeto, como a defesa. Para a mão esquerda, vista pela pessoa: onde fica o meio da mão, para onde a palma olha, para onde apontam os dedos e para onde vai o cotovelo. A direita é o espelho. A peça Maos faz a pose por cima de qualquer movimento. Em `punho`, os graus da dobra do dedo, da ponta e do polegar.
**`dados/grupos_de_objetos.json`** diz o grupo de cada objeto na lista do Modo Editor, pelo começo do nome.
**`dados/mundo.json`** diz onde cada coisa começa. Quem arruma é o dono, pelo Modo Editor.

| Coluna | Para que serve |
|---|---|
| `molde` | Qual molde o NPC usa. Só em `npcs.json` |
| `aparencia` | Nome de um arquivo da coleção |
| `pecas` | De que modelo vem cada peça: `{"cabeca":"guild_tailor","corpo":"cargo_pants_girl"}`. Vale no lugar de `aparencia` |
| `cores` | Só o que muda: `{"cabelo":"#a5672e","camisa":"#dcd2bd"}`. Os nomes dos tecidos são os do modelo do corpo, em `modelos.json` |
| `medidas` | O formato do corpo: `{"peso":0.5,"altura":1.04}`. Zero é como o modelo veio, e a altura normal é 1. Pode estar no molde, e vale para quem tem `pecas` |
| `nome` | Como os outros a chamam. Sem nome próprio, usa o do molde com o número |
| `falas` | O que responde, uma frase por vez |
| `rotina` | Nome de um arquivo de `scripts/rotinas/`, ou vazio para ficar parado |
| `velocidade_...` | `andando`, `carregando` e `correndo`, em metros por segundo |
| `anda_de_lado` | `true`: anda de lado e de costas olhando para um ponto (`humano.encarar`), fora da guarda. Hoje a npc28 e a npc29 |
| `ritmo_maximo` | Quantas vezes as pernas podem acelerar sobre a velocidade gravada do passo, em guarda e andando de lado. Mais rápido que isso, a pessoa anda mais devagar. Zero é sem limite. Hoje só a npc29, com 1,3 |

Qualquer propriedade de `humano.gd` pode virar coluna, sem mudar código.

Linhas de `npcs.json` nunca são apagadas, e todo item do mapa tem um `id`. Os números nunca são reaproveitados, porque o progresso salvo depende deles.

## Receitas

### Trocar como uma pessoa é

Mudar o `molde` dela em `npcs.json`. Ela continua sendo a mesma pessoa.

### Criar uma pessoa

No Modo Editor, escolher um molde em PESSOA NOVA. Ou acrescentar uma linha em `npcs.json`: ela aparece na lista, em FORA DO MAPA.

### Montar uma pessoa por peças

Uma linha em `npcs.json` com o molde `feminino` ou `masculino`. Só isso já dá uma pessoa completa. Em `pecas`, `cores` e `medidas`, dizer só o que muda: `"pecas":{"cabeca":"guild_tailor"}` troca a cabeça e mantém o corpo padrão. Mudar o padrão na linha do molde muda todos os que não dizem nada. Nenhum arquivo novo. Os nomes são os dos arquivos em `vila_modelos/pessoas/`.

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
- **Tirado de um modelo com cabelo,** como o `coque_baixo` e o `curto`: a coluna `modelo`, que precisa ter `olhos` marcados. `atras` aumenta a metade de trás. Dos modelos do Vault ainda vêm pedaços de roupa e de orelha junto.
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
| `preparados.json` | Uma linha por versão nossa de um modelo: o original, o destino e o que muda |
| `chapeus.json` | Os chapéus tirados de um modelo: a cor do cabelo que fica embaixo, e quanto a cabeça encolheu |
| `animacoes.json` | Onde estão os pacotes, e de onde vem cada ação: pacote, nome da animação e se repete |
| `detalhes.json` | Os traços pintados no corpo: de que lado, por onde passam, raio, força e tom. Os lugares se medem com `medir corpo nome`, que faz fotos com régua |
| `olhar.json` | Para onde a cabeça aponta em cada movimento, e quanto do balanço dela fica. 0 é firme, 1 é como veio na animação |
| `posturas.json` | Quanto cada osso gira a mais, em radianos: eixo e giro |
| `contatos.json` | Onde o quadril encontra o banco, e a pose de partida dos braços com a caixa pequena e a grande, em metros. O acerto fino das mãos é da peça Maos, no jogo |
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
| `so_cabeca` | O modelo não tem corpo |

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

Copiar `caixa_grande.tscn`. Em `pessoas_necessarias` vai quantas são precisas, e cada lado que dá para segurar é um nó `Alca`. Quem dá a direção é o jogador, se estiver segurando, ou o NPC com a ordem de levar. O grupo usa os caminhos largos, que deixam folga para a carga e as pessoas.

### Criar um obstáculo

Um `StaticBody3D` com forma de colisão. O jogador já passa: a `Manobra` mede o que está na frente.

| Altura | O que acontece com Espaço |
|---|---|
| Até 0,55 m | Pulo comum |
| Até 1,15 m, e fino | Salta por cima, com a mão apoiada |
| Até 1,65 m | Sobe com um impulso |
| Até 2,3 m | Pula, se pendura e sobe |
| Mais alto | Nada: precisa de escada |

Para os NPCs também passarem, um nó com `passagem.gd`, com um ponto de cada lado. Escada: dois nós com `escada.gd`, no pé e no alto, que apontam para o mesmo `Pe`. Copiar de `pista_cerca.tscn` e `pista_plataforma.tscn`.

### Pôr uma opção na roda

A roda abre ao segurar F ou G, e quem traz as opções é o alvo. Em um script que estende `Interagivel`, acrescentar em `opcoes` um `Opcao.new("Nome", o_que_faz)`. O terceiro valor é o motivo de não dar agora, e deixa a opção apagada. Com `Opcao.com_roda`, a escolha abre outra roda. Até 8 por roda, sempre na mesma ordem. Com uma opção só, a ação sai na hora.

### Pose que fica

Como o braço de quem está de mão dada: um gesto parado, que vai por cima do que o corpo faz até ser solto. Em `gerar_modelos.mjs` é um gesto como os outros, feito com `lados`, que cria a pose de cada braço: `_direita` e `_esquerda`. No jogo, `animador.manter(nome)` e `animador.soltar_pose()`. O modelo que não tiver a pose só fica sem ela.

### Levar alguém pela mão

Toda pessoa tem um nó `Mao`, no botão E, com o texto "Puxar". As mãos são do `Carregador`: `dar_a_mao`, `soltar_mao` e `de_mao_dada`. Segurando uma mão, `tipo_nas_maos` diz `mao`, e assim tudo o que pede mãos livres já recusa sem código novo. Quem é levado faz a rotina `ir_pela_mao`, que solta sozinha se algo der errado.

Os jeitos de levar são uma tabela, `JEITOS`, em `ir_pela_mao.gd`: onde a pessoa vai e a pose de cada braço. Hoje há `puxar`, o padrão, e `mao_dada`, guardado para quando as pessoas tiverem características. O campo `jeito` do nó `Mao` escolhe.

### Criar um gesto

Em `gerar_modelos.mjs`, acrescentar em `GESTOS` e rodar o script. Para aparecer na roda, uma linha em `GESTOS` no `controle_jogador.gd`.

### Mandar um NPC fazer algo

`cabeca.ir_ate(lugar)` ou `cabeca.usar(alvo)`. Uma ordem por vez. O sinal `terminou` diz se fez, se não achou caminho, se foi recusado ou interrompido.

Isso é um passo. Uma atividade inteira é uma rotina: `cabeca.obedecer(rotina)` troca o que ela está fazendo, e `cabeca.liberar()` devolve a rotina de sempre.

### Criar um pedido

Toda ordem é montada com as mesmas peças: quem, o quê e onde.

1. Um arquivo em `scripts/rotinas/` que estende `Rotina`. Em `decidir` vai o próximo passo, e em `pedido` e `resposta` o que se fala.
2. Uma linha em `pedidos.gd`, para aparecer na roda.

Uma rotina pode estender outra ou juntar outras: `chamar_ajuda` é um recado seguido da própria parte do serviço.

Com isso o pedido também funciona como recado, levado de um NPC a outro, sem mais nada. `guardar` e `restaurar` fazem a ordem continuar depois de fechar o jogo.

### Quando vários querem a mesma coisa

É o problema do semáforo. Quatro regras evitam que duas pessoas disputem o mesmo recurso ou fiquem presas nele:

- **Reservar antes de ir.** Caixa, vaga de tapete, assento e alça têm `reservar` e `liberar`. Quem chega depois escolhe outro.
- **O recurso sabe quem é o dono**, e não a pessoa. Assim nunca há dois donos.
- **Sempre liberar ao sair**, em `ao_sair` da rotina, inclusive quando a ordem é interrompida.
- **Não esperar para sempre.** Quem depende de outro tem paciência limitada, e **sorteada**: se fosse igual, duas pessoas presas uma na outra desistiriam juntas e travariam de novo. Ver `ajudar.gd`.

O jogador não reserva: ele chega e usa, e o NPC se adapta.

### Criar um lugar

No Modo Editor, colocar um `lugar` ou duplicar um que existe. Ele recebe a próxima letra e uma cor, e já aparece nas rodas. Para trocar o nome ou a cor, mudar `nome` e `cor` na linha dele em `mundo.json`. Cada um tem 9 vagas, para caixas ou pessoas.

Para não ficar preso, o NPC recalcula o caminho, vai pelos lados e pula o que é baixo. Quem está parado sai da frente de quem esbarra nele. Só ao seguir alguém, e só fora da tela, ele reaparece perto.

### Criar uma rotina

Um arquivo em `scripts/rotinas/` que estende `Rotina` e dá a próxima ordem em `decidir`. O nome dele vai na coluna `rotina`.

### Guardar algo no progresso

Escrever no script do objeto as funções `guardar` e `restaurar`. O resto é automático. Se ele depende de outro item, como quem segura uma caixa, refazer a ligação em `religar`, que é chamada depois que tudo voltou ao lugar.

### Reagir à hora

Escutar o sinal `hora_cheia` do `Relogio`, ou ler `hora`. As cores do céu são uma tabela em `ceu.gd`. À noite, uma luz fraca ilumina só as pessoas.

### Mudar quem é o jogador

No Modo Editor, selecionar a pessoa e apertar J. No código, é `definir_jogador`, no `Mundo`. O teclado desliga a Cabeca de quem ele controla.

### Criar um comando de teclado

1. Cadastrar a tecla em Projeto > Configurações do Projeto > Mapa de Entrada.
2. Usar em `controle_jogador.gd`.
3. Acrescentar uma linha em `CONTROLES`, no `menu_pausa.gd`. O nome da tecla aparece sozinho.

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

**De onde vêm os movimentos.** O `animacoes.json` tem conjuntos: `mixamo`, o padrão, `quaternius`, `mulher` e `acoes`. O `acoes` tem o que serve a qualquer corpo: agachar, queda, combate e parkour. Um conjunto o traz inteiro com `"com": "acoes"`. **Para o homem:** criar o conjunto `homem` com essa linha e só o que for diferente, como andar e correr. O `mixamo` já tem essa linha. A coluna `movimentos`, em `corpos.json`, escolhe, e o que um conjunto não diz vem do Quaternius. Para só experimentar: `animar_pecas.mjs nome quaternius`. **Antes de escolher um movimento,** `medir limites mixamo` mostra quais passam do que um corpo humano consegue.

**Só um pedaço, ou mais contido.** Uma entrada do `animacoes.json` pode ter um quarto item: `de` e `ate`, em segundos, `bracos` e `pernas`, de 0 a 1, para quanto do movimento fica, `virar`, para o que veio de costas, e `no_chao`, para o corpo não subir, porque no pulo quem levanta a pessoa é o jogo.

**Movimento novo, passo a passo:**

1. Baixar em FBX, 30 quadros, sem pele, e pôr em `_Arquivo/Biblioteca de animacoes/00 - Mixamo`, na pasta do assunto.
2. `medir limites mixamo`. Com asterisco, conter com `bracos` ou escolher outro.
3. Uma linha em `animacoes.json`: no `acoes`, se serve a todos.
4. Uma linha em `dados/movimentos.json`, na classe certa, com `no_jogo` falso enquanto nada usa.
5. `fazer_pecas.mjs` nos corpos daquele conjunto, e `medir limites nome`.
6. Ver na ficha do Modo Editor, ou `node testes/rodar.mjs filmar npc26 rapido morrer`.
7. Descrever em `assets.md`.

**Movimento que leva o corpo.** Com `"leva": true`, a conversão tira o caminho de dentro do movimento, que passa a ser feito no lugar, com o corpo onde ele fica em pé, mesmo que o trecho comece no meio da corrida, e grava esse caminho no corpo, em `levam`. No jogo, quem anda é a pessoa de verdade, e a `Manobra` estica ou encolhe o caminho para o obstáculo real. Por isso um mesmo movimento serve para muros de alturas diferentes. O teste `32` confere o caminho, e o `36`, os obstáculos.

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
| `detalhes` | O nome de um conjunto de `detalhes.json`. Pinta o que a malha não tem, com o `pintar_detalhes.mjs`: clavícula, umbigo, joelho, costura. Sem isso a pele é uma cor só, e a pessoa parece uma boneca |
| `sombra` | De 0 a 1, pinta a sombra que o corpo faz em si mesmo, com o `pintar_sombras.mjs` |
| `faixas` | Cobre uma altura do tronco com uma cor, para um defeito pequeno da pintura |
| `desenhos` | A pasta com a frente, as costas e os dois lados, que trocam a pintura. Só se a malha tem a mesma silhueta do desenho |
| `pele` | A cor que a pele deve ter, para combinar com a de outra peça. Copiar do fim da resposta do `fazer_pecas.mjs` do corpo |
| `base` e `topo` | Só para cabeça sozinha: em que altura da pessoa ela começa e acaba. Careca acaba em 0,989, e com cabelo, em 1. Olhos e queixo têm de cair em 0,908 e 0,842. Pede `so_cabeca` em `modelos.json`, e vai para `vila_modelos/cabecas/` |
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
| Punho fechado virava garra | O dedo dobrava numa junta só. Agora cada corpo ganha um osso no meio dos dedos, `Pontas`, criado no `pontas_dos_dedos.mjs`, e na luta a peça `Punho` fecha a mão | `fazer_pecas.mjs`, `punho.gd`, testes `31` e `34` |
| Soco forte com o braço caído | O movimento foi "segurado" misturando a pose em pé, e a mistura não é pose de ninguém. Foi trocado | `animacoes.json` |
| Linha entre a cabeça e o corpo | Os dois pescoços tinham formas diferentes, e um degrau de 1 mm | `contorno`, em `cortar_pecas.mjs`, teste `28` |
| Só os dedos tocam a caixa | A mão ia ao lugar certo, mas virada como no movimento original | `virarMao`, em `animar_pecas.mjs`, teste `20` |
| Pontinhos na sombra, de perto | Sombra com poucas amostras | `soft_shadow_filter_quality` em 4, no `project.godot` |
| Furo na nuca | Um triângulo grande ia inteiro para a cabeça | `cortar_pecas.mjs`, teste `28` |
| Regata estica com o braço | A cava seguia o braço. A coluna `sem_manga`, no tecido, a prende ao tronco | `cortar_pecas.mjs`, teste `28` |
| Linhas finas nas emendas da pintura | A imagem é comprimida pela Godot, e o fundo entre os recortes se mistura. Hoje a cor enche o fundo todo | `acabar_pintura.mjs` |
| Olho serrilhado | No corpo inteiro, o gerador faz pálpebra em relevo, e sobram lascas | Gerar a cabeça sozinha |
| Pescoço achado no lugar errado, em cabeça sozinha | A ponta aberta da malha parecia um pescoço fino | `abrir_pessoa.mjs` |
| Olho repetido na bochecha | O desenho de lado era centrado pelo corpo, e não pela cabeça | `pintar_com_desenho.mjs` |

- **Cabeça sozinha,** gerada do rosto ampliado, sai muito melhor que a do corpo inteiro. Foi assim com a `rosto_mulher` e a `careca_mulher`.
- **Se a mudança for grande, ou houver dúvida,** criar um modelo e um NPC novos a partir do anterior.

**Postura.** A coluna `postura`, em `corpos.json`, escolhe em `posturas.json` quanto cada osso gira a mais em todas as animações. `firme` abre os braços e endireita as costas.

### Cenário de fora

`node vila_modelos/ferramentas/trazer_cenario.mjs` lê as peças em `_Arquivo/`, sem mudá-las, e faz o resto: centraliza, põe no chão, dá tamanho e colisão, grava em `vila_modelos/de_fora/cenario/` e cria a cena em `cenas/objetos/`. A peça já aparece na lista do Modo Editor.

Peça nova é uma linha em `cenario.json`: nome, arquivo, colisão e, se preciso, quanto aumentar. Com o nome no fim do comando, traz só aquela. Aceita `.glb` e `.obj`, e junta vários arquivos em uma peça.

| Colisão | Para que serve |
|---|---|
| `malha` | Segue a forma exata. Construções e o que tem passagem |
| `caixa` | Um bloco do tamanho da peça. Arbustos e troncos |
| `tronco` | Um bloco só no pé. Árvores e postes: dá para passar embaixo da copa |
| vazio | Dá para atravessar. Flores |

O começo do nome agrupa na lista, como `arvore_` e `flores_`. Os NPCs só sobem degrau de até 0,1 m.

### Low poly nosso

`node vila_modelos/ferramentas/gerar_lowpoly.mjs` cria construções e móveis no estilo do npc04 e do npc05: peças tortas e chanfradas, cores sóbrias e sombra pintada. Tudo se monta com `peca`: cor, centro, tamanho e giro, em metros. As cores ficam na tabela `CORES`.

### O chão e o tamanho

- A praça e as estradas pavimentadas são do `gerar_modelos.mjs`. Em `voxel.json`, `estradas` diz os rumos: `norte`, `sul`, `leste` ou `oeste`. Acrescentar um nome e rodar o script faz outra.
- Para mudar o tamanho do mapa: `MAPA` em `gerar_modelos.mjs` e, em `principal.tscn`, as paredes e o piso de `Limites`.
- Manter o jogo leve: cubos iguais do chão são unidos em retângulos, e o que se repete é montado por código.
- O GitHub aceita até 100 MB por arquivo. Se um chegar perto, propor outra forma ao dono.

## Testes

```
node testes/rodar.mjs          confere tudo
node testes/rodar.mjs 08       só o teste 08
node testes/rodar.mjs 0        uma parte. Com 0, 1 e 2 ao mesmo tempo, a suíte inteira leva um minuto e meio
node testes/rodar.mjs fotos    tira as fotos para o dono
node testes/rodar.mjs medir    mede o peso com 100 pessoas
node testes/rodar.mjs filmar npc26    joga com a pessoa e guarda cada movimento em uma tira de fotos
node testes/rodar.mjs filmar npc26 devagar bracos    em câmera lenta, com o triplo das fotos, e só as cenas com esse começo
```

Rodam em uma cópia, sem tocar no mapa nem no progresso do dono. Coisa nova ganha teste no arquivo do assunto, ou em um novo com o próximo número.

- **Defeito relatado vira teste antes de ser corrigido.** Assim há certeza da causa, e ele não volta.
- **Toda ordem nova entra no `15`**, que confere se ela funciona com a pessoa sentada ou de mãos ocupadas.
- **O `16` é a bagunça:** ordens ao acaso para várias pessoas, vigiando se algo trava ou fica impossível. É o que acha os defeitos de combinação.

## Medidas que todos respeitam

1 unidade da Godot é 1 metro.

**Norte** é `Medidas.NORTE`: reto para cima na tela, que no mapa é -X e -Z ao mesmo tempo. **Leste** é `Medidas.LESTE`. O mapa é um quadrado visto de ponta, então os seus quatro lados ficam a nordeste, sudeste, sudoeste e noroeste.

| O que | Medida |
|---|---|
| Cubo de personagem e do que ele carrega | 0,0275 m, 64 cubos em 1,76 m |
| Cubo do cenário | 0,055 m |
| Cubo do fundo distante | 0,11 m |
| Corpo de qualquer pessoa | 0,44 m de largura por 1,76 m de altura |
| Vão de porta | Pelo menos 1,0 m por 2,1 m |
| Altura de assento | 0,44 m |
| Pulo | 0,6 m |
| Obstáculo que não se sobe | Mais de 0,75 m |
