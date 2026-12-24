# Relatório da fila

**É histórico:** cada trecho vale na data dele. O que vale hoje está no `estrutura.md`, no `regras_do_jogo.md` e no `pendencias.md`. Um trecho por bloco pronto, do mais novo ao mais antigo. A cópia de antes de cada bloco fica em `_Copias/bloco_X/`, e a do mapa, em `_Copias/`, com o nome da pessoa que entrou.

## Perguntas para o dono

Nenhuma em aberto que segure o trabalho.

**Respondidas em 23/12/2026.** Para ele, tudo isto é avançado, e agora é hora da estrutura. Nada a fazer por enquanto:

- **170, "Arremesse... Em mim":** as três coisas podem existir: machucar, cair aos pés e ser apanhado no ar. Ainda é muito cedo para fazer.
- **143, voltar para contar por que desistiu:** a resposta veio incompleta ("Normalmente, a lógica..."). Fica como está. Perguntar de novo só quando o assunto voltar.
- **158, ajuda da mira:** é ferramenta de desenvolvimento, e para isso ajuda. Fica.
- **147, guardar em cada jogo salvo com quem se joga:** sem necessidade agora, atrapalharia o desenvolvimento da estrutura.
- **157, as três regras do combate:** não são regras do jogo ainda. Os movimentos existem para calibrar. Antes de decidir, pesquisar na internet como os jogos fazem e qual é o melhor padrão de mercado.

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
