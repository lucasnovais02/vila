# Relatório da fila

**É histórico:** cada trecho vale na data dele. O que vale hoje está no `estrutura.md`, no `regras_do_jogo.md` e no `pendencias.md`. Um trecho por bloco pronto, do mais novo ao mais antigo. A cópia de antes de cada bloco fica em `_Copias/bloco_X/`, e a do mapa, em `_Copias/`, com o nome da pessoa que entrou.

## Perguntas para o dono

1. **257, a terceira faixa:** quem está longe e fora de vista vira só um registro. Pede começar a peça do salvar e um mapa maior (132). Pode?
2. **268, a npc69:** é este o homem padrão? Se sim, a mulher segue a mesma receita. A npc67 e a npc68 saem do mapa?

**Respondida em 25/12/2026:** a forma da npc67, não; a da npc68, em dúvida.

**Respondidas em 24/12/2026:** consertar o ombro, a coxa e o andar em pessoas novas, sim; o campo de objetos, sim, do simples ao avançado; quantas pessoas ao mesmo tempo, o máximo possível, e pesquisar.

**Respondidas em 23/12/2026.** Para ele, tudo isto é avançado, e agora é hora da estrutura. Nada a fazer por enquanto:

- **170, "Arremesse... Em mim":** as três coisas podem existir: machucar, cair aos pés e ser apanhado no ar. Ainda é muito cedo para fazer.
- **143, voltar para contar por que desistiu:** a resposta veio incompleta ("Normalmente, a lógica..."). Fica como está. Perguntar de novo só quando o assunto voltar.
- **158, ajuda da mira:** é ferramenta de desenvolvimento, e para isso ajuda. Fica.
- **147, guardar em cada jogo salvo com quem se joga:** sem necessidade agora, atrapalharia o desenvolvimento da estrutura.
- **157, as três regras do combate:** não são regras do jogo ainda. Os movimentos existem para calibrar. Antes de decidir, pesquisar na internet como os jogos fazem e qual é o melhor padrão de mercado.

## 268, a npc69, o corpo novo (25/12/2026)

- Desenho no ChatGPT, modelo no Tripo, e a receita "Do desenho ao NPC". Corpo `homem_p27`, com tudo do `homem_p25`, menos a `coxa_solta`, de 0,25.
- Pele: 3458 triângulos ruins na soma dos movimentos, contra 4368 da npc65. Juntas além do limite: 11 movimentos, contra 14. A axila com o braço para cima ficou mais lisa.
- A pintura do Tripo enchia a imagem e a mão não cabia: coluna nova `margem`, em `preparados.json`.
- Atrás da npc65 ela ficava escondida e tampava a porta: foi para a frente da fila. Mapa de antes: `_Copias/mundo_antes_da_npc69.json`. Id 260. Fotos: `_Copias/proporcoes/npc69/`.
- Testes ampliados: `40`, `65`, `69` e `82`. `aprovar comparar`: 41 das 42 iguais; a foto do rosto da npc56 mudou 0,06% (limite 0,05), sem nada dela ter mudado aqui.

## 257, 266 e arrumação (25/12/2026)

Pedido do dono, que não podia jogar: fazer até o fim, com ajudante se preciso.

- **Muita gente (257):** passo leve, uns 15% a menos por quadro com 100 pessoas. Falta a medida com janela: o computador estava em uso.
- **npc68 (266):** a npc66 com braço e perna mais compridos. Braço 26,3% da altura, como o da Zelda. O `balancar` das ferramentas passava 4 cm pela coxa mais alta: `afasta_a_mao`.
- **Arrumação (ajudante):** `pega.gd` de 795 para 372 linhas, em três peças, com o mesmo resultado; e o recado que desistia cedo demais.
- **Trava nova:** teste rodado direto na pasta do jogo apagaria o progresso do dono. O `base.gd` agora se recusa. Nada foi perdido.
- Mapa de antes: `_Copias/mundo_antes_da_npc68.json`. Id 259.

## 265, a npc67, o homem esguio (25/12/2026)

- O corpo da npc65 com outra proporção, por script (`proporcao.mjs`), sem desenho novo. Rosto, mãos, pele e movimentos são os mesmos. Números em `pesquisa.md`, "Proporções".
- Pele: 3446 triângulos ruins na soma dos movimentos, contra 4368 da npc65.
- Consertado no caminho: o músculo do ombro esticava com o braço e murchava com ele erguido; sentado, o pé entrava no chão e a mão, na coxa. A mão na coxa nenhum teste viu: apareceu na foto. E a enxada, ao começar a correr, entrava 2,4 cm na coxa, que ficou mais alta: a pose `atravessada` subiu 4 cm só neste corpo (`poses_das_maos.json`).
- Testes ampliados: `40`, `65`, `69` e `82`. Mapa de antes: `_Copias/mundo_antes_da_npc67.json`. Id 258.
- **Respondido pelo dono em 25/12/2026:** arco e colher ficam entre a base e o avançado; capinar não é prioridade.

## As cinco sobras da 259, da 262 e da 263 (24/12/2026)

- **Curva na mesa:** a causa é o braço curto. A `Pega` desce pelos joelhos (`abaixa`). Peito no pior quadro, mesa de 0,75: npc65 de 52° para uns 38°, npc66 de 57° para uns 42°.
- **Recuo com o comprido:** de 0,94 a 1,20 m para 0,75, com a ponta erguida antes e sem entrar na mesa. Só 0,45 fazia a ponta atravessar o tampo.
- **Caixa solta andando:** cai ao lado.
- **Ombro no arremesso e pescoço:** `clavicula_solta` e `pescoco_vira`, nos dois `.glb`. O pescoço também passava no chão (91° no `soco_curto`), não só no ar.
- Testes ampliados: `65`, `68` e `69`. Cópia de antes: `_Copias/bloco_263b/`.
- **O dono não quer caça automática de defeitos** agora: consertar conforme aparecem.

## 264, npc_z09 e npc_z10, e as proporções (24/12/2026)

- O dono jogou depois da 263: há defeitos nas pessoas atuais que ele preferiu não relatar, para não patinar. Pediu procurar pronto na internet antes de fazer, e liberou baixar o que é grátis sem pedir.
- Baixados três pacotes do Kevin Iglesias. 70 movimentos por sexo, ids 256 e 257, depois da Zelda. Mapa de antes: `_Copias/mundo_antes_do_npc_z09.json`.
- Proporções medidas contra o Link e a Zelda: `pesquisa.md`, "Proporções".

## 263 e 261, pegar e soltar (24/12/2026)

- **O robótico, medido:** o corpo parava de uma a três vezes por ação, e ia ao objeto a 1,2 m/s mesmo vindo correndo. Caneca na mesa: livre para andar em 0,63 s, eram 2,10; caixa no chão, 1,18, eram 2,03. Imagens: `_Copias/bloco_263/`.
- **261:** quem rodeava a vaga sem pisar no ponto agora dá por chegado.

## 259, a npc65 e a npc66 (24/12/2026)

- O limite do ombro, posto para tirar o calo da guarda, valia também nos socos. Nos cinco socos ele agora só vale no começo e no fim. Subida do ombro no soco curto: 18° na npc64, 59° na npc65; 17° na npc63, 33° na npc66. Guarda igual à de antes.
- Fotos: `_Copias/bloco_259/`. Mapa de antes: `_Copias/mundo_antes_da_npc65.json`. Ids 254 e 255.

## 262 e 260, o pescoço e os manequins (24/12/2026)

- **262:** consertado no código, vale para todos. Suíte: 96 de 97 testes; a falha do `79` é antiga (261). `aprovar comparar`: 1 de 42 fotos mudou, 0,06%. Antes e depois: `_Copias/bloco_262/`.
- **260:** `manequim_link` e `manequim_zelda` no mapa, ids 252 e 253, depois da npc64. Cópia do mapa de antes: `_Copias/mundo_antes_dos_manequins.json`.

## O mapa arrumado, e o teste do KayKit (24/12/2026)

- **Saíram do mapa, a pedido dele:** npc05, 06, 09, 34, 51 a 54, 56 e 57. Ficaram 17, em uma fila só, começando em x -20,4, onde ele marcou; os visitantes e a pedra (id 10) foram para o norte. O chapéu da npc06 ficou no chão, ao lado do graveto. Cópia de antes: `_Copias/mundo_antes_da_fila_nova.json`.
- **258:** os itens do KayKit destoam na mão; ele prefere não gastar tempo com a aparência agora.

## 254, o campo dos objetos (24/12/2026)

Ideia do dono, ampliada por ele: do simples ao avançado, com lugar exato e objeto que crava.

- **Seis estações,** ids 212 a 251 do mapa, sobre um piso novo: Pegar e pôr, Lugar certo, A dois, Jogar, Cravar, Levar.
- **Colocar em um lugar exato:** segurar E. O `plano_para` da `Pega` separa "dá?" de "faz", e por isso o fantasma nunca promete o que ela não cumpre. Erro medido: 0,0 cm, no chão, em três alturas e em cima de outra caixa. Escolher custa até 3 ms para o que se segura em uma mão (12 giros), só enquanto se escolhe.
- **Cravar:** espada, flecha e machadinha entram 11,5, 9,7 e 5,6 cm, no máximo 7 graus tortas, sem virar no quadro em que cravam. **O que decidiu:** olhar o passo seguinte antes da física, porque depois da batida o objeto já rebateu; e acertar o giro para chegar de ponta.
- **No caminho:** a espada de ponta no chão caía a 39 cm da marca, contra 30 de limite. Por isso, quem dá voltas só vai de ponta quando a mira está em madeira.
- **Testes novos:** `66` e `67`. O `percurso` ganhou pegar, pôr e jogar. **Cópias de antes:** `_Copias/bloco_254/`.
- **Mais dois consertos:** largar o objeto com a mão ainda a caminho não impedia que ela o levasse, sem dono (teste `99`); e a frase nova não cabia no menu de Controles.
- **Mão na flecha e na machadinha:** sem medida, os dedos ficavam abertos. Medidas para `homem_p10` e `mulher_p6`, de onde os corpos de hoje copiam.
- **Testes acertados, sem defeito no jogo:** `63` (sorteio curto demais), `71` (janela pequena), `76` (parede que a física ainda não via, e um motivo que faltava na lista).
- **Conferido:** a suíte inteira (97 testes, 12312 conferências); as seis estações no `percurso`, com a npc63 e a npc64, quadros abertos; mãos no estúdio. **Não conferido:** duas pessoas levando a caixa grande até "Carga". Há caminho largo até lá, medido a partir da praça.
- **Pesquisa em paralelo,** pedida por ele no meio do bloco: três ajudantes, no `pesquisa.md`.

## npc63 e npc64: ombro, coxa e andar (24/12/2026)

- **249, o calo no ombro.** A causa anotada antes (a clavícula girar 54° para a frente) era medida no eixo errado: contada do peito, são 14°. **A causa:** ela subia até 15° na guarda, com o braço a 50°; a junta ia 4 cm para cima, a pele do pescoço ficava, e o alto do ombro virava um degrau reto. Uma pessoa ergue 5 a 8° ali. Apertar o `clavicula_sobe` resolveu, e com os braços erguidos nada muda.
- **250, o degrau da coxa.** A 14 cm da junta, a pele de dentro ainda ficava até 9 cm fora do lugar da coxa, e a 20 cm, 4. O quarto número da `coxa_solta` adianta essa passagem. A pele do corpo todo soma 2348 pontos ruins em 107 movimentos, contra 2343.
- **251, o "tropeço".** O ator dobra muito o joelho que apoia, em todas as gravações dele (36 a 41°), e andava 3° torto: cada pé apoiado deslizava 3,5 cm para o lado. Agora, 28 a 29°, e 1 cm. O quadril ainda desce 5 cm a cada passo.
- **Para refazer a foto de um relato:** `estudio ... angulo=GIRO,ALTURA`. Foi com ela que as duas causas apareceram.
- **Teste novo:** `65`, que reprova os corpos de antes. **Cópias de antes:** `_Copias/bloco_249/` e `mundo_antes_npc63.json`.
- **Dois saltos antigos, de todos os corpos, achados pelo vigia e consertados:** acenar enquanto se abaixa para pegar algo cortava o gesto no quadro do toque, e a mão saltava a 47 m/s (agora não dá para acenar nessa hora: 3,6; teste `99`); e, parando de correr de mão dada com alguém longe, o corpo, puxado pela mão, voltava de uma vez (13 cm em um quadro; agora 3,6; `puxa`, no `Aperto`; teste `52`).
- **Conferido:** a suíte inteira (95 testes, 12038 conferências); `97`, `percurso` e `filmar` nas duas, com os quadros abertos; das 42 fotos aprovadas, só o ruído da npc56. `vigiar`, 1 minuto: sobram o pé a 26 m/s logo depois de pular, 3 quadros, que não se repetiu em 210 pulos medidos em cinco corpos, e mãos e pés em arbusto, árvore e teto baixo.

## npc61 e npc62: olhos vivos e as sobras do vigia (24/12/2026)

O dono aprovou a npc57, a npc59 e a npc60, e mandou fazer isto sem parar.

- **O padrão:** a npc59 é o `homem_padrao`, a npc60, o `mulher_padrao`, e o jogo começa com a npc60. `_Docs/aprovadas/` tem 42 fotos de 6 pessoas. Antes eram 14 fotos de 2, a npc34 e a npc39: "14 aprovadas", nos trechos antigos, são fotos, e não pessoas.
- **228, olhos vivos:** a íris se move e encolhe por conta do desenho, sem osso. `estrutura.md`, "Olhos vivos". No caminho: nas cabeças antigas do homem, o fundo do olho é cor de pele; só a nova tem o branco.
- **231, saltos na luta:** trocar de movimento no meio de outra troca partia da pose errada. Agora parte da que se vê. O vigia também contava como salto o que é rápido por natureza; mede agora só o que vem de repente. Na npc60 achava cinco (um de 51 m/s); na npc61, nenhum.
- **240, mão no muro:** de até 21 quadros e 9 cm dentro, para 1 quadro. Sobra a canela (252).
- **248, escada:** a mão vai direto da vara ao degrau. O pico de 13 m/s ao largar ficou abaixo de 5; sobra o balanço do braço, 9,9.
- **247, caixa grande:** as mãos fecham na alça de corda, que já existia no desenho. No chão, erguida e andando, a menos de 5 cm dela.
- **230, o "tropeço" do andar do homem, só investigado.** Não é quadro repetido nem perna atrasada: as duas fazem quase o mesmo, meio ciclo depois. **Medido:** ao apoiar, o joelho dobra 37 a 40° e o quadril desce 5 cm, a cada passo (na npc60, 26°; na npc41, com o andar antigo, 27°); e o pé esquerdo pousa a 12 cm do meio do quadril, e o direito, a 7. As duas coisas vêm da gravação (ACCAD, `Male2_B3_Walk`). **Suposição:** é o joelho que cede que o dono sente como tropeço. Fica a 251.
- **Relatos dele de 24/12/2026, 17h, só investigados:** o ombro (249), a coxa (250) e o pescoço. **Pescoço da npc60 melhor que o da npc59?** O osso é igual: mesmo comprimento, e em guarda a mesma inclinação (32°). O que muda é a forma em volta: o dela é mais fino, e os ombros, mais estreitos. A impressão é da silhueta, não do movimento.
- **Defeito antigo, achado no caminho e consertado para todos:** andando agachada, pular e pedir outro pulo no ar deixava o corpo congelado por 22 quadros. O movimento ainda acabando não voltava ao começo (`AnimadorHumano.pular`; teste `98`).
- **Conferido:** a suíte inteira (94 testes, 11422 conferências); `97` nas duas; `percurso` e `filmar` nas duas; das 42 fotos aprovadas, só uma acusou, por ruído (0,06% na borda do cabelo da npc56). `vigiar`, 2 minutos: a npc61 só tem o alarme falso do joelho no chute; a npc62, a 253, dois escorregões de 1 quadro e a mão a 18 m/s no chute, que é do golpe. Testes novos: `63` e `64`. Cópias de antes: `_Copias/bloco_padrao/`, `mundo_antes_npc61` e `mundo_antes_jogador_npc60`.

## 241, 198, npc59 e npc60: a rota da base, do 1 ao 4 (24/12/2026)

O dono mandou fazer do passo 1 ao 5 sem parar, inclusive a npc59 e a npc60 antes de aprovar a npc57.

- **241, o pai dos movimentos:** cada movimento mora uma vez só em uma de quatro camadas (`pai_*`), e as armas em um conjunto solto. Os corpos da npc56 e da npc57 saem idênticos.
- **198, muita gente:** com mais de 60 à vista, a animação reveza entre as pessoas, e uma pergunta que se repetia passou a guardar a resposta. **Falta medir com o computador livre:** havia um jogo aberto.
- **npc59,** cabelo verde, corpo `homem_p23`, id 206. **214:** levando a caixa grande, três passos novos, para trás e para os lados, com os braços de carregar. **239:** a clavícula sobe no máximo 12° com o braço caído e 45° com ele erguido; no chute chegava a 51°. **246:** poses novas da enxada, sem o cabo no peito. A lâmina não toca o chão: com as pernas retas o braço já está todo esticado (193).
- **npc60,** cabelo vermelho, corpo `mulher_p6`, id 207. É a npc34 com tudo o que o homem tem. Andar, começar e parar são do ACCAD, gravados por mulher; a corrida gravada por ela, a 5,2 m/s, é rápida demais para o jogo, e ficou a do homem. A mão é 13% menor. A pele tem 2343 pontos ruins, contra 4384 do homem.
- **199:** a sobrancelha é uma peça solta sobre a pele, e foi assentada nela; a boca faz parte da pele, e foi alisada até os cantos.
- **Defeitos que apareceram no caminho:** o `encaixar` não via os dedos soltos da mão nova, e media só a palma; corpo novo sem linha em `encaixes.json` perdia o ajuste da mão sem aviso (agora o `92` acusa); a mão dela dava um salto de 17 m/s ao descer a escada, e o instante de largar a vara mudou para todos (0,54 para 0,56; ver a 248).
- **Dois testes estavam errados, e não o jogo:** o `80` contava no meio do quadro, e o `20` media a caixa antes de a pessoa acabar de pegá-la.
- **Conferido nas duas:** `97` (117 de 117), `percurso` em todas as estações, `vigiar` (a npc59 tem os mesmos oito achados da npc57, e a npc60 dois, dos mesmos tipos: 231, 240 e o alarme falso do joelho no chute), `novo_jogo`, fotos ao lado da pessoa anterior, 14 fotos aprovadas (da npc34 e da npc39) sem mudança, e a suíte inteira. Teste novo: `62`. Cópias de antes: `_Copias/bloco_241/`, `bloco_198/`, `bloco_npc59/`, e o mapa em `mundo_antes_npc59` e `mundo_antes_npc60`.

## 211: o pai das pessoas e os pacotes (24/12/2026)

- **Pedido do dono:** trabalhar mais as tabelas pai, pesquisando antes. Pesquisa: `pesquisa.md`, "Tabelas pai em geral".
- **Feito:** `pacotes.json`, o molde `homem_padrao` (corpo da npc56 e quatro pacotes), a linha `pessoa`, só pai, e a ficha com o pacote de cada valor.
- **npc58,** cabelo cor de mel, fora do mapa: uma linha curta, com o corpo da npc57 e o pacote `mao_no_chao`, que ainda não foram aprovados e por isso não estão no `homem_padrao`.
- **Conferido:** os valores das 57 pessoas e dos 6 moldes são os mesmos de antes, um por um. A npc58 é igual à npc57 (teste `61`). Cópia de antes: `_Copias/bloco_211/`.

## 236 a 238: a npc57, a interação com objetos (24/12/2026)

- **npc57,** cabelo ruivo, corpo `homem_p22`, id 205 no mapa, à direita da npc56. A npc56 não mudou.
- **236, mão no banco e na cerca:** o pulso ia a uns 150° e 134°; agora fica abaixo de 100° com a mão apoiada. A causa maior era o cotovelo, que caía abaixo da mão. Ele agora fica acima e atrás, os dedos vão 25° para fora, e a mão larga quando o corpo passa dela, subindo. Girar os dedos junto com o braço foi tentado e saiu pior: a mão rodopiava.
- **237, luta com arma:** guarda, defesa e golpes do catprisbrey (npc_z03 e z04). Cada golpe sai da guarda e volta a ela, e os três emendam sem voltar. A defesa dele é de escudo: ficaram as pernas, e a arma sobe atravessada. Andando, em todos os rumos, as pernas são as do nosso andar: as de lá são lentas ou rápidas demais, e as de lado abaixavam a cabeça 20 cm.
- **238, pegar e pôr:** a ponta dos dedos entrava até 5 cm no chão, na espada (os 7 cm anotados antes contavam de um chão errado). O balde ficava 6 cm dentro da perna, parado.
- **Conferido:** testes `58`, `59` e `60`, novos; o `60` reprova a npc56. `percurso`, `97` e a suíte passam, 14 aprovadas sem mudança nas fotos, e a pele dos movimentos antigos é a mesma da npc56. O `vigiar` acha sete coisas, iguais na npc56 (231 e 240).
- **Relatos lidos:** os cubos vermelhos do chute são as lascas de acerto, `impacto.gd`, desde 21/12/2026. O "dente" do ombro virou a 239.
- Cópias de antes: `_Copias/bloco_npc57/` e `mundo_antes_npc57`, em `_Copias/`.

## 227 e 232 a 235: a npc56, os consertos da npc55 (24/12/2026)

- **npc56,** cabelo azul, corpo `homem_p21`, id 204 no mapa, à esquerda da npc55. A npc55 não mudou.
- **232, rolar:** o `Stand To Roll` da npc53 voltou, com os tempos dela, correndo e na esquiva em guarda. Quadro a quadro, igual.
- **233, pescoço:** `pescoco_deita`. Na guarda, de 36° para 20°; na defesa, de 49° para 35°. A cabeça olha para o mesmo lado, e o corpo do golpe não mudou.
- **234, dente na coxa:** a causa era a `coxa_solta`, provada tirando-a. Com 0,55 da força, o dente some, e a coxa continua cheia no chute.
- **235, agachar:** parada, a `Crouch Idle`, com um joelho à frente; andando, os mesmos passos, mais baixos. O alto da cabeça fica em 1,20 m em todos, contra 1,0 m e 1,42 m antes. Os braços balançam com o passo.
- **227, mão:** `mao_e_rosto.md`.
- **Muda para todas, sem efeito nas antigas:** o `do_corpo` das tabelas passa de um corpo para os que vêm dele.
- **Conferido:** teste `57` (novo, que reprova a npc55 em tudo isto), `vigiar` sem achado na npc56, `percurso` e `97` passam, 14 aprovadas sem mudança nas fotos, e a pele com 14% menos pontos ruins (`40`: de 4935 para 4244). Cópias de antes: `_Copias/bloco_npc56/` e `mundo_antes_npc56`, em `_Copias/`.

## 225 e 226: a luta do npc_z08 no nosso corpo, e cavar e empurrar (24/12/2026)

- **npc55,** cabelo prateado, corpo `homem_p20`, id 203 no mapa, ao lado da npc54, atrás da caixa. No resto, é igual à npc54.
- **225:** guarda e passos da guarda, cinco socos, chute, defesa do corpo todo (sente o golpe, e se abre com o forte), apanhar, cair, levantar, rolar e esquivar vêm da Explosive. Guardar no bolso só toca pela ficha (F1).
- **226:** cavar, começar a empurrar, empurrar e parar, do arquivo do npc_z06, sem o quadro repetido. Também só pela ficha: falta a pá, e as mãos na alça (193, 214).
- **A gravação da Explosive tem trancos,** e é provavelmente o "acelerado para disfarçar" que o dono sentiu: no direto a mão andava a 41 m/s em um quadro, e no rolar o corpo andava 65 cm em dois. Foram alisados.
- **Dois defeitos só apareceram de perto,** com os testes passando: o punho meio aberto, e a mão direita dentro do peito no fim do soco curto.
- **Muda também a npc54 e as que têm `golpe_no_alvo`:** ao emendar um golpe no outro, a mão não dá mais um pulinho (de até 14 m/s para 5). **Fica:** sair correndo no meio do chute ainda dá um salto de 1 ou 2 quadros, a uns 20 m/s.
- **Escolhas minhas:** quem cai é jogado para longe de quem bateu; em guarda ela anda a 1,9 m/s, a velocidade da gravação; o soco forte é o gancho para cima.
- **Alarme falso conhecido do vigia:** "joelho para trás" no chute. É um chute de lado, e a perna está certa.
- **Testes:** `56` (novo), `53`, `40` e `32` com o corpo novo. A prova de que o `97` acusa falhava às vezes, por calcular o estrago com os ossos sem os ajustes: consertada. Cópias de antes: `_Copias/bloco_npc55/` e `mundo_antes_npc55`, em `_Copias/`.

## O que o dono achou dos visitantes novos (24/12/2026)

| Quem | Bom | Ruim |
|---|---|---|
| **z07, moça do Manneko** | A boca abre de verdade e o cabelo mexe, parada. Aponta com o dedo (E) | Os movimentos em geral são horríveis, e a mão nas outras animações |
| **z05, Scarlet** | Andar e corrida fluidos, sem deformar. Corpo bem feito, rabo que se move sozinho. **Os olhos: pisca, e as 6 caras (G). "Precisamos aprender como fizeram isto"** | Andar e corrida têm algo que não é natural. Combate truncado. Mão feia, que deforma. A boca |
| **z06, kirbycope** | **As melhores mãos até agora, e o cavar (F) muito bom.** Um dos melhores materiais de pesquisa | Uma travada no andar, que estraga tudo |
| **z08, Explosive** | **A melhor referência de combate até agora.** Casa com a câmera isométrica. Bloqueio, mãos e dedos bons. Pegar do chão e pôr no bolso (E) "ficou muito legal" | Algumas animações pouco fluidas, aceleradas para disfarçar |

**Investigado pelo Claude no mesmo dia:**

- **A travada do z06:** o corpo para de verdade, de 1,2 a 0 m/s, a cada volta do andar (1,2 s). No arquivo do autor o primeiro quadro está repetido, em 97 dos 117 movimentos em laço. O autor consertou à mão uns 30, e o andar não está entre eles. O arquivo congela por 0,03 s, e a aceleração limitada do `visitante.gd` estica para uns 0,1 s. A npc54 não tem o defeito: medida nos 22 laços dela.
- **O estranho no andar da Scarlet:** é tudo calculado. O corpo avança em velocidade quase igual (1,39 a 1,45 m/s), e uma pessoa gravada acelera e freia a cada passo (z06: 1,2 a 1,9). Andando, o pé apoiado escorrega a uns 0,28 m/s, contra 0,05 no z06. Os dois lados e todos os passos são iguais. Que seja isso o que o dono sentiu é a leitura do Claude.
- **O combate dela** são de 5 a 7 poses por golpe, com o código preenchendo o meio, e os dedos fecham por uma conta só.
- **Os olhos dela** e **a boca da moça:** `mao_e_rosto.md`, "O que se aprendeu com os visitantes".

## 224: mais quatro visitantes (23/12/2026)

- **O dono jogou com os quatro primeiros:** a opinião dele está no `regras_do_jogo.md`. O que mais importa: **nenhum deformou.** Aponta para o nosso corpo ou o nosso encaixe, e não para o mundo ou a câmera.
- **npc_z05** (Scarlet), **npc_z06** (kirbycope), **npc_z07** (Manneko) e **npc_z08** (Explosive), ids 199 a 202, atrás dos outros (z -15). Como funcionam: `estrutura.md`, "Visitantes".
- **Medido, andar e correr em m/s:** z05 1,4 e 4,7; z06 1,2 e 4,7; z07 0,9 e 3,9; z08 2,2 e 4,2.
- **Dois defeitos achados nas fotos, com o teste passando:** a Scarlet não andaria no jogo, porque ele recarrega as teclas depois que ela nasce; e a moça do Manneko deslizava parada. Os dois viraram conferência no teste `55`.
- **O pulo** de todos, menos o da Scarlet, usa o impulso do catprisbrey.
- Cópias de antes: `_Copias/bloco_visitantes_2/` e `mundo_antes_visitantes_2`, em `_Copias/`.

## 223: os visitantes (23/12/2026)

- **npc_z01 e npc_z02** (Quaternius) e **npc_z03 e npc_z04** (catprisbrey), ids 195 a 198, em fila própria (z -13). Como funcionam: `estrutura.md`, "Visitantes".
- **Medido:** andam a 0,97 a 1,14 m/s e correm a 5,1 a 5,4 m/s, a velocidade gravada pelo autor. Os nossos: 1,5 e 3,4.
- **Do jeito que vieram:** as sobrancelhas do Quaternius são brancas, porque o autor espera que se pinte, e ele não traz cabelo no corpo. O elmo do catprisbrey fica escondido, como na jogadora dele.
- **O golpe do catprisbrey é de espada,** e ele está de mão vazia.
- **Um achado:** com o mapa de ossos da Godot, corpo e animações do Quaternius casam sem nenhuma correção nossa.
- Cópias de antes: `_Copias/bloco_visitantes/` e `mundo_antes_visitantes`, em `_Copias/`.

## 215 a 222: o que o dono não aprovou na npc53, refeito na npc54 (23/12/2026)

- **npc54,** cabelo loiro-escuro, corpo `homem_p19`, id 194 no mapa (x 13,2).
- **215:** o ator do ACCAD tem ombros mais baixos, e o ângulo era copiado. Agora só a variação é copiada, sobre a altura do nosso parado. Braços do andar e da corrida de antes, no compasso das pernas novas.
- **216:** boca tensa e fechada; a pálpebra é uma folha própria na frente do olho. Muda o rosto de quem já usava `careca_homem_2` e `careca_mulher`.
- **217:** o polegar da mão esquerda estava espelhado ao contrário.
- **218 e 222:** a mesma causa em dois lugares: a pele seguia o osso errado. Na coxa, o quadril; no ombro, o peito e o pescoço.
- **219 e 221:** chute `G17` do ACCAD; pulo do Mixamo que já estava na biblioteca. Agachar e levantar são construídos: nenhuma gravação liga as nossas duas poses.
- **220:** o raio que mede o teto batia na cabeça de quem estava em cima, e a pessoa só pulava. "A perna cruza" era a coxa fina vista de lado: medidas, as pernas ficam a 15 cm ou mais.
- **Escolhas minhas:** andar de lado até 0,9 m para achar lugar; a frase quando não há; os braços de antes no andar e na corrida.
- **Fica como limite:** um canto pequeno no alto do ombro com os braços na vertical, pendurada na beirada.
- **Conferido:** 84 testes, 9051 conferências; aprovadas, 0 mudaram; percurso certo; prova da base certa, menos a enxada no peito ao capinar (193); vigia, sem salto, e 2 vezes um membro encostado em pedra ou muro (depois do chute e ao pular no canto). Testes novos: `54`, e `82` e `98` com mais corpos. Cópias: `_Copias/bloco_215/`, `bloco_216/`, `bloco_220/`, `bloco_222/`.

## 212, 204, 205 e 213: a prova da base, pular, pegar e pôr (23/12/2026)

- **212, a prova da base:** teste `97`. A pessoa mais nova da tabela segura cada objeto em 14 estados do corpo, e se mede em todos os quadros mão, corpo, chão, joelho, salto e pé. No fim, estraga cada medida de propósito para provar que ela acusa. Um defeito fica anotado: a ponta da enxada passa pelo peito ao capinar (193).
- **204, npc52,** cabelo verde, corpo `homem_p17`, id 190 no mapa (x 11,4): pula andando e correndo por movimento gravado, saindo do pé que está no chão, e continua no mesmo passo. Peça nova: `Pulo`. Com ferramenta de duas mãos, ergue-a para livrar o joelho.
- **205 e 213, npc53,** cabelo roxo, corpo `homem_p18`, id 191 (x 12,3), com uma caixa (192) e uma mesa (193) perto: o corpo desce até o objeto, toca e sobe, com uma mão ou com as duas, no chão, na mesa e no alto. Pôr é o mesmo gesto. Nada voa até a mão. Parada com a caixa, vira dando passos. Peça nova: `Pega`.
- **Medido na 213:** no toque, a palma a 0 cm do objeto, em 7 objetos e 3 alturas; do chão, uns 2 s, e da mesa, até 3 s.
- **Consertado antes de entregar:** o primeiro objeto da vida de uma pessoa sumia no toque; a enxada entrava na coxa ao subir; o objeto comprido passava pela mesa.
- **Vale para todos, e não só para a npc52:** pular até 0,12 s depois de sair da beirada, e apertar até 0,12 s antes de pousar.
- **Escolhas minhas:** a rapidez de pegar; o passo para trás ao tirar da mesa; soltar com E procura primeiro a superfície mais alta; sem lugar, solta como antes.
- **Fica como era:** acima de 1,6 m o objeto ainda voa até a mão. Pegar e pôr sem parar de andar ficou de fora.
- **Suíte:** 83 testes, 8600 conferências. Aprovadas: 0 mudaram. Percurso e jogo novo certos. Vigia: mão ou canela dentro de objeto por até 20 quadros (ao subir na beirada e no corredor estreito), e um salto do pé, em 1 quadro, ao correr logo depois de um chute, na npc53. Testes novos: `97`, `98` e `99`. Cópias: `_Copias/bloco_212/`, `bloco_204/`, `bloco_205/`.

## 202, 203, 206 e 210: a pegada, na npc51 (23/12/2026)

- **202:** a pegada virou três andares: `pegadas.json` (como se segura), `classes_de_item.json` (espada, enxada, balde...) e `objetos_de_mao.json` (só o que muda). Peça nova: `Pegadas`. Nada mudou nos aprovados.
- **203, npc51,** corpo `homem_p16`, coluna `pega_firme`, id 185 no mapa (x 10,5): as duas mãos na enxada, a 0 mm do cabo, parada, andando, virando, correndo, freando, agachando, sentando e em movimento gravado; a ferramenta a 46 mm ou mais do corpo.
- **206:** lampião e flor novos, e o balde pela alça. Só quem `pega_firme` o leva assim; os outros, nos braços, como antes. O que tem alça fica em pé sozinho. Ids 186 a 189 no mapa.
- **210:** o móvel em que alguém está sentado conta como parte da pessoa. Sentada: 0 pontos azuis; atrás da casa, continua.
- **Escolhas minhas:** a enxada atravessada na frente do corpo; o lampião se ergue ao usar, e a flor se cheira; o lampião não ilumina.
- **Suíte:** 80 testes, 7740 conferências. Aprovadas: 0 mudaram. Percurso, vigia e jogo novo certos. Testes `94`, `95`, `96`, e o `88` ampliado. Cópias: `_Copias/bloco_202/`.

## 207: a tabela pai completa, na npc50 (23/12/2026)

- **Estrutura:** `dados/movimentos.json` virou a tabela pai (reservas, tipos, rumos, passagens, tempos, e o que falta). Antes, isso estava preso em `aparencia.gd` e `animador_humano.gd`. Nada mudou nos aprovados.
- **Buraco antigo, achado pelo teste `92`:** andar de lado e de costas não tinha reserva, e um corpo sem esses passos congelaria.
- **npc50,** corpo `homem_p16`, conjunto `homem_completo`, id 184 no mapa (x 9,6): virar 90 e 180 graus para os dois lados e duas variações de parado (Kalungis), sentar e levantar (Quaternius), agachar, levantar e agachado de lado e de costas (Mixamo). Peça nova: `Virada`.
- **Tempos:** virar leva até 1 s (antes, uns 0,3); sentar, 1 s, e levantar, 0,9 s (antes, 0,35). Andar interrompe a virada na hora.
- **Consertado antes de entregar:** ao levantar do banco o corpo dava uma volta inteira; e quem aparecia no mapa tocava o pouso.
- **Escolhas minhas:** os ritmos; virar com passos só acima de 50°; mexer-se a cada 9 a 22 s; o agachado mais baixo, porque é o que combina com a passagem.
- **Ficou de fora:** 208 e 209.
- **Suíte:** 77 testes, 7321 conferências. Aprovadas: 0 mudaram. Percurso certo. Vigia: só mão e canela dentro de objeto por 2 quadros, três vezes. Testes `92` e `93`. Fotos: `filme_npc50_passagens_*`. Cópia: `_Copias/bloco_207/`.

## 176, 177, 197, 144, 145 e 115: a rodada sem o dono (23/12/2026)

- **176, corpo dentro de objeto:** o `Desvio` ficava desligado em toda manobra. Agora a coluna `desvia` de `manobras.json` o mantém em abaixar, rolar e esquivar, e agachada o corpo recua também pelo joelho. Quadros de 60 com alguma parte dentro: agachar, 55 → 0; abaixar, 29 → 1; rolar, 35 → 0 na casinha e na pedra, 17 → 11 no poço (201). Teste `90`.
- **177, primeiro golpe ao lado:** não se repete mais. Medido em 3 corpos e 6 golpes: no máximo 3 cm. Fechada sem conserto.
- **197, tranco da mão ao aterrissar:** `pousar` tocava por baixo de `aterrissar`. Era antigo, também na npc44 e na npc46. Teste `89`.
- **144, textos:** 274 em `dados/textos.json`, feito por ajudante. O teste `23` acusa frase solta, chave que falta e chave que sobra.
- **145, silhueta:** feito por ajudante. `dados/silhueta.json`. Teste `88`, foto `30_silhueta`. Custo com 100 pessoas: até 1 ms por quadro. Bonecos inteiros ficaram fora (200).
- **115, expressões, na npc49:** corpo `homem_p15`, id 183 no mapa (x 8,7). Desenhadas pelo sombreador por cima da pintura, sem mexer na cabeça. A neutra não desenha nada: é o rosto aprovado. Teste `91`. Foto: `filme_npc49_expressoes`.
- **Escolhas minhas:** as formas e os tempos; acenar é sorriso e comemorar é alegria; cansaço com 3 de vida ou menos; a cor da silhueta.
- **Gravador da tecla 9:** dava erro se a pessoa olhada saísse do mapa. Consertado.
- **Suíte:** 75 testes, 6737 conferências. Aprovadas: 0 mudaram. Cópias: `_Copias/antes_dos_textos/` e `_Copias/bloco_115/`.

## 196: corrida completa, na npc48 (23/12/2026)

- **Corpo `homem_p15`,** id 182 no mapa (x 7,8).
- **Resposta igual à de antes:** sai em 0,20 s, perde metade da velocidade em 0,20 s, meia-volta em 0,55 s. Para em 0,72 m (era 0,61).
- **Pior que antes:** o pé apoiado, em linha reta, 0,28 → 0,37 m/s; virando 45°, 0,15 → 0,29. O teste aceita até 0,4.
- **Achado do vigia, já consertado e no teste:** soltar a tecla ao pousar de um pulo fazia a mão saltar 30 cm em um quadro. Agora, 13.
- **Suíte:** 71 testes, 6678 conferências. Aprovadas: 0 mudaram. Teste `87`, para andar e correr. Fotos: `filme_npc47_devagar_correr_lado` e `filme_npc48_devagar_correr_lado`.

## 195: andar completo, na npc47 (23/12/2026)

- **Corpo `homem_p14`,** id 181 no mapa (x 6,9).
- **Pé apoiado, em m/s:** virando 90°, 0,45 → 0,03; 135°, 0,61 → 0,05; 180°, 0,67 → 0,21. Começando e parando já era firme: 0,05 e 0,03 antes, 0,09 e 0,04 agora. O ganho ali é o movimento, não a medida.
- **Resposta:** sai em 0,15 s (era 0,10), perde metade da velocidade em 0,13 s (era 0,10), para em 0,33 m (era 0,11). No rumo novo, igual a antes.
- **Defeitos achados pelo teste, e consertados antes de entregar:** o corpo andava 6 cm acima do chão, e aparecia 3,5 m à frente da pessoa.
- **Vigia:** o mesmo tipo de achado da npc46, quase tudo no corredor estreito, agachada. Percurso inteiro feito.
- **Suíte:** 71 testes, 6485 conferências. Aprovadas: 0 mudaram. Teste `87`. Fotos: `filme_npc46_devagar_andar_lado` e `filme_npc47_devagar_andar_lado`.

## 194: a tabela pai dos movimentos (23/12/2026)

- Quatro camadas no `animacoes.json`. Nenhum corpo foi refeito, e os 12 conjuntos dão o mesmo resultado de antes. Cópia: `_Copias/bloco_194/`.
- O andar da Kalungis, que ia para a npc47, foi medido antes de usar e é lento demais. O substituto está na 195.

## 191 e 192: dedos soltos, na npc46, e o teste do Mixamo (23/12/2026)

- **Mão:** cada dedo com três ossos (24 a mais por pessoa). Dobra em repouso, do indicador ao mínimo: 43, 59, 73 e 82 graus; antes, igual nos quatro. O tom é o do pulso.
- **Igual a antes:** punho (dedos a 2,0 e 2,9 mm da palma), espada, enxada e caixa. O arquivo do corpo foi de 4,3 a 5,7 MB, e o peso com muita gente não foi medido.
- **Mixamo:** serve de fonte. O encaixe dele no nosso corpo mediu pior que o `assentar.mjs` (ver 192).
- **Teste `84`:** falhava às vezes porque a pessoa parada olha para um lado sorteado. O teste desliga essa olhadela.
- **Mapa:** a npc46 entrou no fim do `mundo.json`.
- **Foto:** `estudio_vivo_npc45_npc46_mao_aberta.png` (npc45 em cima, npc46 embaixo).

## 178, 181 e 182: a npc45, um homem com tudo (23/12/2026)

- **Corpo `homem_p12`,** id 179 no mapa (x 5,1). Junta 173, 174, 184 e 185. Fonte: `Tripo 12 - homem P12`, na biblioteca 03. Nenhum crédito gasto.
- **Bloqueio:** punhos na têmpora, girando com a cabeça. Pontos dos olhos tapados: 90 a 95 de 155 → 0.
- **Pele:** dente do pescoço 18 → 1 mm; pontas embaixo do braço 3,6 → até 2,3 cm; as manchas marrons eram sombra pintada pelo gerador, e foram clareadas.
- **Levantar:** o movimento do Mixamo já vinha com o joelho caído, e no nosso corpo o quadril e as mãos ficavam no ar. O `assentar.mjs` põe os dois no chão. Pé fora da linha do joelho: 33° → 14°.
- **Vigia:** 2 achados curtos, só de objeto (176). Nenhum pé escorregando, salto ou joelho para trás. Percurso inteiro feito.
- **Ainda não está bom:** a borda da axila ao mirar (189). O ombro em `subir_na_beirada` piorou de 0,39 para 0,36.
- **Tabelas:** uma linha pode herdar de outra com `"como"`.
- **Teste `16`, bagunça:** falhou uma vez em 12, com alguém a 1 m do chão. É a 171, sem causa provada. A tolerância de 3 s posta no teste foi engano, e já saiu.
- **Suíte:** 70 testes, 6099 conferências. Aprovadas: 0 mudaram. Teste `84`. Fotos: `84_*`.

## 183 e 186: os dois se olham, e correr de mão dada (23/12/2026)

- **Olhar no tombo:** quem derruba e quem cai se olham, até 2,5 s depois de ele ficar em pé. Eram quatro causas; uma, antiga, valia para todos: a cabeça virava para cima quando devia ir para baixo. Erro do rosto de quem levanta: 49° → 13°; de quem derrubou: 30° → 4°.
- **Mão dada correndo:** quem vai fica 0,9 a 1 m atrás (era 0,69), com o cotovelo a 150° (era uns 105°), e as mãos não se separam nas curvas (o vão chegava a 23 cm). Andando, igual a antes. Números em `dados/mao_dada.json`.
- **Ainda não está bom:** a meia-volta de mão dada (187). Derrubado pelas costas, não olha enquanto levanta: o pescoço não alcança. Em pé, vira o corpo.
- **Escolhas minhas:** em guarda, quem derruba continua virado para o caído; quem levanta de costas e está parado se vira sozinho, inclusive o jogador; quem mata olha o morto por até 2,5 s.
- **Suíte:** 69 testes, 5727 conferências. Aprovadas: 0 mudaram. Teste `86`. Fotos: `relato_tombo_npc44`, `relato_mao_npc44`.

## 184 e 185: virar, parar, e mirar andando (23/12/2026)

- **Colunas `firma_o_pe` e `mira_andando`,** só para a npc45. Os outros continuam iguais.
- **Pé apoiado, em m/s:** virando 90°, 1,16 → 0,14; 180°, 1,23 → 0,04; parando, 0,32 → 0,07. A curva fechada perde velocidade, a meia-volta freia antes de sair, e na parada o tronco vai 14° para trás.
- **Mirar andando:** T, e as teclas andam a 0,7 m/s para todo lado. **A mira é só do mouse** para quem anda mirando.
- **Limite:** a parada é por conta, sem movimento gravado. Se não bastar, procurar no Mixamo "Run To Stop" e "Running Turn 180" (nomes de memória). Baixar é com o dono.
- Teste `85`. Fotos: `corrida_parar`, `mira_andando`.

## 173: a mão nova, na npc43 (23/12/2026)

- **Corpo `homem_p10`:** a mão do `Universal Base Characters`, da biblioteca, soldada no pulso, com a cor da nossa pele. Nenhum crédito gasto. 900 triângulos e 2 ossos a mais por mão.
- **Punho:** dedos a 2 ou 3 mm da palma, polegar por cima. **Pulso** a no máximo 8° da linha do braço no soco e na defesa, e 20 a 23° com arma.
- **Bloqueio e guarda com arma** próprios deste corpo. A arma aponta para a frente, e a outra mão fica em punho.
- **Ainda não está bom:** de frente, no bloqueio, um punho cobre parte de um olho; a pegada no cabo parece frouxa de perto; o polegar fica longe da caixa.
- **Cotovelo na parede:** o teste `50` falhava às vezes. O cotovelo ficava uns 9 cm dentro da parede por 0,12 s, no limite. O `Desvio` agora o empurra até sair: zero quadros.
- **Suíte:** 67 testes, 5501 conferências. Aprovadas: 0 mudaram. Fotos: `173_*`, em `_Docs/fotos`.

## 172: o recado na hora certa (23/12/2026)

- "Largue", "Pode ir" e "Pare de me seguir" valem quando a pessoa ouve. Se no caminho a situação mudou, ela diz, e continua no que fazia. Pedidas direto pelo jogador, valem na hora, e agora ela responde "Está bem.".
- **Vaga do tapete ocupada:** quem já está em cima do tapete e não avança por 10 s fica onde está, em vez de dizer que não consegue chegar.
- **Suíte:** 66 testes. A 171 não apareceu em 61 repetições: em observação.

## 134, 55 e 62: muita gente mais leve (22/12/2026)

- **100 andando com objeto na mão, sem janela:** 24% mais leve na tela, e 52% fora dela.
- **Quem está fora da tela** para de se animar e volta na pose certa. Continua andando e trabalhando igual. Quem luta, leva caixa ou está de mão dada nunca para.
- **Maior culpado escondido:** cada pessoa procurava no mapa de caminhos inteiro, a cada passo. Agora, só até ele ficar pronto.
- **Suíte:** 65 testes, 5315 conferências. Aprovadas: 0 mudaram. **Com janela** (23/12/2026, uma rodada): 100 andando foi de 23,6 para 17,7 ms, uns 56 quadros por segundo; fora da tela, 4,9 ms. O código de antes está em `_Copias/bloco_134`.

## 174: escalada e escada, na npc44 (22/12/2026)

- **Corpo `homem_p11`.** Chega andando, põe a mão, empurra com a perna e sai andando. Os outros corpos continuam como eram.
- **Mãos e pés parados** escorregam menos de 3 cm (eram 3 a 7). Sem nada apoiado: até 0,25 s (era até 0,52). No muro alto, o corpo sobe a no máximo 3,4 m/s (eram 5,1).
- **Tempo:** quase igual, menos o muro de 1,4 a 1,65 m, 0,4 s mais lento.
- **Achado ao juntar com a 157:** defender, golpear ou apanhar no meio da escalada daria erro. Consertado, e o teste `82` confere.
- **Ainda não está bom:** correndo, perde o embalo (175); no muro alto, um instante de cócoras; ao descer, vira de uma vez para a escada; na escada, o corpo ainda parece meio sentado, e a mão não fecha no degrau (espera a 173).
- **Suíte:** 64 testes, 5283 conferências. Aprovadas: 0 mudaram. Fotos: `escada_*` e `muro_*`, em `_Docs/fotos`.

## 157: combate no ritmo certo (22/12/2026)

- **Sem fila:** o pedido vale só nos últimos 0,15 s do golpe (eram 0,45 s em qualquer ponto). Chute e soco forte não emendam. Oito cliques seguidos deixam no máximo um soco depois do último.
- **Primeiro soco** acerta em 0,28 s (era 0,43). Errar custa 0,15 s a mais.
- **Quem apanha** fica preso 0,37 a 0,52 s (era cerca de 1 s) e consegue se defender. Do chão a andar: 3 s (eram 6), mais 0,5 s sem apanhar.
- **Mira:** o golpe vai em quem está para onde o jogador anda; sem apontar, em quem ele já encarava. O anel no chão mostra.
- **As três perguntas da 156** entraram como sim, no padrão de mercado, e cada uma se desliga em `dados/combate.json`: `defesa_corta_o_soco`, `forte_abre_a_guarda`, `esquiva_para_os_lados`.
- **Câmera:** de perto, o mouse gira com o bloqueio erguido.
- **Suíte depois de juntar:** 63 testes, 5057 conferências. Aprovadas: 0 mudaram.

## 170 e 136: o morador arremessa, e ordens com vários passos (22/12/2026)

- **170:** o morador vai até onde a força dele alcança, mira e joga. Se há alguém no meio, tenta de outro lado ou diz por quê. O objeto para a menos de 1 m do pedido.
- **136:** o jogador monta a lista com as mesmas rodas. Se um passo não dá, o morador para e diz qual e por quê. Reabrindo o jogo, continua do mesmo passo.
- Por dentro, `concluir()` é para o que deu certo e `desistir()` para o que falhou. Rotina nova que acaba bem precisa chamar `concluir`.
- Testes 78 e 79. Cópia de antes: `_Copias/bloco_rodada3/`. Defeitos antigos achados: a 172.

## 121, 131, 143, 168 e 169 (22/12/2026)

- **121 e 131, mapa em quadrados:** o tamanho do mapa saiu de três lugares e foi para `dados/quadrados.json`. Um quadrado novo é uma linha e rodar o script. O chão de hoje é idêntico, byte a byte. Mudar um objeto só refaz os caminhos do quadrado dele: com um mapa quatro vezes maior, de 3,4 s para uns 0,8 s. Teste 75.
- **143, ninguém fica preso:** uma peça só, a `Paciencia`, percebe quem não avança, tenta de outro jeito e desiste dizendo o motivo. Tempos em `dados/paciencia.json`. Sete situações que não acabavam nunca agora acabam. Teste 76.
- **169:** jogo ilegível vai para o lado com as 3 cópias dele.
- **168, suíte mais rápida:** `rodar.mjs tudo` roda tudo em uns 2 minutos; antes eram 4. No computador inteiro rodam no máximo 8 Godot de teste, com prioridade baixa. Em aberto: a 171.
- **Ao juntar:** o teste 50 contava o tempo em dobro quando o esqueleto se atualizava duas vezes no mesmo quadro, e falhava às vezes. Duas situações do 76 dependiam de onde a anterior tinha parado. Consertados os testes; o jogo estava certo.
- Cópia de antes: `_Copias/bloco_rodada2/`.

## 158 e 167: arremesso, e "1 de 2" na caixa grande (22/12/2026)

- **Segurar T mira, soltar joga.** Alcance: graveto 8,4 m, caneca 8,3, espada 6,0 e caixa pequena 2,6. A curva mostrada erra até 5 cm; o combinado era 30.
- **Na npc42,** movimento próprio, no corpo `homem_p9`. Mapa: ela entrou no fim do `mundo.json`.
- **"1 de 2":** temporário. Para tirar, apagar `contagem.gd` e o nó `Contagem` da `caixa_grande.tscn`.
- **Não entrou:** o morador jogar a pedido (170), som, e movimento do corpo para jogar a caixa, que hoje usa só os braços.
- Testes novos: 73 e 74.

## 147: tela inicial com três jogos (22/12/2026)

- Primeira tarefa feita por um ajudante. O progresso antigo é a vaga 1, no mesmo arquivo. As Opções viraram uma cena só, usada na tela inicial e no menu de pausa. Teste `72`, com 44 conferências.
- **Escolha do Claude Code:** o visual é um fundo liso, provisório. Cópia de antes da rodada: `_Copias/bloco_rodada1/`.

## 133: a régua de desempenho (22/12/2026)

- 50 pessoas andando cabem com folga (7,5 ms por quadro). 100 andando, não: 23,6 ms, uns 42 quadros por segundo. O peso é de quem anda, e não do desenho. Tabela no `pesquisa.md`, "A régua".

## As duas branches juntas (22/12/2026)

- Uma cópia com a `main` e a `branch01` misturadas, sem usar o Git: nenhum conflito, 55 testes e o `novo_jogo` passam. O dono juntou em 22/12/2026, e a suíte passou de novo no projeto de verdade.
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
- Suíte inteira passou. Aprovadas: as mesmas 3 da npc34, da 117.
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
- Mapa: a npc41 entrou no fim do `mundo.json`.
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
