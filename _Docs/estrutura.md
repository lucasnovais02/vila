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
| Vestuario | O que a pessoa usa no corpo. Hoje, só o chapéu | Quem mandou pôr ou tirar |
| Interator | Acha o que está ao alcance e escolhe o melhor alvo | O que acontece ao usar |
| Ocupacao | Prende o Humano a um Posto, e cuida de entrar e sair | Se é um banco ou uma alça |
| Fala | Mostra o que a pessoa diz | Por que ela disse |
| ControleJogador | Passa o teclado para um Humano | Como o Humano se mexe |
| Cabeca | Decide e obedece, quando o teclado não manda na pessoa | Como se chega a um lugar |
| Pernas | Leva a pessoa até um lugar, sem ficar presa | Por que está indo |
| Rotina | O que a pessoa está fazendo, por conta própria ou a pedido | Como cada passo é cumprido |
| AnimadorHumano | Escolhe e mistura as animações, os gestos e as poses | O nome das animações no modelo |
| Aparencia | Mostra o modelo e diz qual animação serve para cada ação | Regras do jogo |
| Interagivel | Diz o que acontece quando alguém usa ou pega algo, e quais opções aparecem na roda | Se é jogador ou NPC |
| Posto | Prende uma pessoa a um lugar de um objeto: um assento, uma alça | O que o objeto faz com ela |
| CargaPesada | Junta a força de quem segura as alças, sobe e leva o grupo | Quem são as pessoas, nem por que ajudam |
| Roda | Mostra opções e faz a escolhida | O que as opções são |
| Pedidos | Monta a lista do que se pode pedir a uma pessoa | Quem vai entregar a ordem |
| Lugar | Um ponto do mapa com nome, e as vagas dentro dele | O que fazem com ele |
| ListaDoEditor | Mostra pessoas e objetos em grupos que abrem e fecham, e avisa o que foi escolhido | O que o Modo Editor faz com a escolha |
| Montagem | Junta a cabeça de um modelo com o corpo de outro | De quem são as peças, nem por quê |
| Pessoas | Monta uma pessoa a partir das tabelas | Onde ela está no mapa |
| Mundo | Monta e salva o mapa | O que cada objeto faz |
| Caminhos | Calcula por onde dá para andar, sozinho ou em grupo | Quem vai andar |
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
**`dados/grupos_de_objetos.json`** diz o grupo de cada objeto na lista do Modo Editor, pelo começo do nome.
**`dados/mundo.json`** diz onde cada coisa começa. Quem arruma é o dono, pelo Modo Editor.

| Coluna | Para que serve |
|---|---|
| `molde` | Qual molde o NPC usa. Só em `npcs.json` |
| `aparencia` | Nome de um arquivo da coleção |
| `colecao` | Só se esta pessoa for exceção |
| `pecas` | De que modelo vem cada peça: `{"cabeca":"guild_tailor","corpo":"cargo_pants_girl"}`. Vale no lugar de `aparencia` e `colecao` |
| `cores` | Só o que muda: `{"cabelo":"#a5672e","camisa":"#dcd2bd"}`. Os nomes dos tecidos são os do modelo do corpo, em `modelos.json` |
| `medidas` | O formato do corpo: `{"peso":0.5,"altura":1.04}`. Zero é como o modelo veio, e a altura normal é 1. Pode estar no molde, e vale para quem tem `pecas` |
| `nome` | Como os outros a chamam. Sem nome próprio, usa o do molde com o número |
| `falas` | O que responde, uma frase por vez |
| `rotina` | Nome de um arquivo de `scripts/rotinas/`, ou vazio para ficar parado |
| `velocidade_...` | `andando`, `carregando` e `correndo`, em metros por segundo |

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

**Por que encaixa.** Cada modelo é preparado uma vez só, para a mesma tomada: pescoço cortado na mesma medida e na mesma altura, com o osso da cabeça no centro do corte, e ossos na mesma direção. Ninguém é ajustado em par.

- **Movimentos** são do corpo, acertados para o tamanho dele.
- **A cor da pele** do corpo muda na hora, para a do rosto, em `pessoa.gdshader`. A imagem marca onde há pele.
- **Cabelo e tecidos** mudam de cor do mesmo jeito. Da imagem fica só a luz e a sombra.
- **Memória:** a mesma cabeça em dez pessoas é carregada uma vez.
- **Imagem:** é gravada com 1024 pontos de lado, em `encaixe.json`. Os originais têm 2048, e no zoom mais perto não se vê diferença. Lê PNG e JPEG.
- O modelo precisa ter esqueleto do tipo `vault` e o pescoço à mostra. Gola colada no queixo, como na `gothic_nun` e na `forest_elf`, ainda não dá para cortar. Sem esqueleto, usar antes o `dar_esqueleto.mjs`.

### As tabelas dos modelos

**Nada que muda de um modelo para outro fica no código.** Está em `vila_modelos/tabelas/`, com alturas na escala do modelo original, que tem 1 de altura, e o resto em metros.

| Arquivo | O que diz |
|---|---|
| `corpos.json` | Uma linha por tipo de corpo, `feminino` e `masculino`: altura do pescoço, altura do quadril, postura e os limites de cada medida |
| `medidas.json` | O que cada medida faz no corpo |
| `encaixe.json` | A tomada do pescoço, uma só para todos, e o tamanho das imagens |
| `modelos.json` | Uma linha por modelo que vira peças |
| `inteiros.json` | Uma linha por personagem trazido inteiro, sem peças |
| `chapeus.json` | Os chapéus tirados de um modelo: a cor do cabelo que fica embaixo, e quanto a cabeça encolheu |
| `animacoes.json` | Onde estão os pacotes, e de onde vem cada ação: pacote, nome da animação e se repete |
| `posturas.json` | Quanto cada osso gira a mais, em radianos: eixo e giro |
| `contatos.json` | Onde o quadril e as mãos encontram os objetos, em metros |
| `cenario.json` | Uma linha por peça de cenário: arquivo, colisão e aumento |
| `voxel.json` | As pessoas de cubos, e as cores e medidas do chão |

Ainda fica no código o que é desenho, e não dado: a forma do poço, do banco e das casinhas, os gestos, os nomes dos ossos e o passo a passo do `adaptar_homem.mjs`.

| Coluna de `modelos.json` | Para que serve |
|---|---|
| `arquivo` | Onde está o original, dentro da biblioteca de personagens |
| `corpo` | O tipo de corpo |
| `cabelos` | O que vai com a cabeça: `cor`, `desce_ate` que altura, e quanto a `sombra` muda a cor. O primeiro é o que pode ser tingido |
| `tecidos` | Até dois que mudam de cor: `nome`, `cor` original e, se precisar, `de` e `ate` que altura |
| `pele` | Só se a medida automática errar, como em rosto maquiado |
| `tamanho_da_cabeca` | Só se a cabeça for grande ou pequena demais |
| `chapeu` | Se o chapéu faz parte do corpo, o nome do objeto que ele vira |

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
- **Só uma pessoa:** coluna `colecao` em `npcs.json` ou `moldes.json`.

Uma pasta só vira opção do V se tiver o visual de algum molde. `vault` não tem: guarda o visual de pessoas avulsas, do npc04 em diante.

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
- **Chapéu que faz parte do corpo:** a coluna `chapeu`, em `inteiros.json` ou `modelos.json`, com uma linha em `chapeus.json`, separa os dois e fecha a cabeça com cabelo. O `separar_chapeu.mjs` reconhece só chapéu de palha com fita escura.

### Criar algo pesado

Copiar `caixa_grande.tscn`. Em `pessoas_necessarias` vai quantas são precisas, e cada lado que dá para segurar é um nó `Alca`. Quem dá a direção é o jogador, se estiver segurando, ou o NPC com a ordem de levar. O grupo usa os caminhos largos, que deixam folga para a carga e as pessoas.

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

### Personagem de fora

`node vila_modelos/ferramentas/animar_de_fora.mjs nome` lê o modelo em `_Arquivo/`, sem mudá-lo, e grava em `vila_modelos/de_fora/` uma versão com 1,76 m, as animações do Quaternius e os nossos gestos e poses. Não precisa ser voxel. Precisa olhar para +Z e ter esqueleto. Se não tiver, ver "Modelo sem esqueleto".

1. Uma linha em `inteiros.json`, com o arquivo.
2. Só se os ossos tiverem outros nomes, uma tabela nova em `ESQUELETOS`. Hoje há `vault`.
3. Rodar, e criar a aparência em `cenas/aparencias/`, como em "Criar uma aparência". Não é preciso preencher `Modelo de fora`.
4. Uma linha em `npcs.json`, com `colecao` e `aparencia`.

Os gestos são copiados do `1-rapaz.glb`. Se um gesto mudar lá, rodar este script de novo. O que ele divide com o `vestir_esqueleto.mjs` está em `animacoes_prontas.mjs`, e os conjuntos, em `animacoes.json`.

**De onde vêm os movimentos.** O `animacoes.json` tem conjuntos: `mixamo`, o padrão, e `quaternius`. O campo `movimentos` da linha em `inteiros.json` escolhe, e o que um conjunto não diz vem do Quaternius. Para só experimentar: `animar_de_fora.mjs nome quaternius`. Movimento novo do Mixamo é baixado em FBX e posto em `_Arquivo/Biblioteca de animacoes/00 - Mixamo`, é descrito em `assets.md`, e depois vira uma entrada na tabela.

**Mãos e corpo nos objetos.** Ao converter, o `contatos.json` diz onde ficam o quadril no banco e as mãos na caixa pequena e na grande, quadro a quadro. O jogo não calcula nada. Vale para as medidas padrão: objeto de outro tamanho precisa de outra entrada, ou de um ajuste na hora, que ainda não existe. O teste `20` confere todos os modelos.

**Modelo sem esqueleto.** O `dar_esqueleto.mjs`, pela coluna `esqueleto_de`, copia o esqueleto de outro modelo com a mesma pose e o mesmo tamanho. Foi assim com a `guild_tailor`, a partir da `freckled_corset_girl`. Saia comprida pede o campo `saia`: cor do tecido, largura e alturas. Se não houver modelo parecido, usar o Mixamo e criar uma tabela nova em `ESQUELETOS`.

**Postura.** O campo `postura` da linha em `inteiros.json`, ou do tipo de corpo em `corpos.json`, escolhe em `posturas.json` quanto cada osso gira a mais em todas as animações. `firme` abre os braços e endireita as costas.

**Transformar um personagem em outro.** A coluna `homem`, em `inteiros.json`, muda uma cópia antes de animar, com o `adaptar_homem.mjs`, que fez o `fazendeiro` a partir da `straw_hat_farmer`: corpo, rosto, cabelo e cores. A cópia sem animações é guardada na pasta `03` da biblioteca de personagens, em `_Arquivo/`. As regiões e as cores dele são medidas daquele modelo. Para outro, as partes do corpo servem de ponto de partida, e as do rosto e do cabelo precisam ser medidas de novo.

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

- A estrada pavimentada e a praça são `ESTRADA` e `PRACA`, em `gerar_modelos.mjs`.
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
