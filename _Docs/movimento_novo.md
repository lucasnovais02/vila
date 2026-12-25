# Movimento novo: do arquivo ao jogo sem retrabalho

Pedido do dono em 22/12/2026: guardar por que os movimentos saíram errados, por que não foi visto antes, e o que fazer para o próximo entrar certo de primeira. Ler antes de pôr, trocar ou consertar qualquer movimento. Os passos de converter o arquivo estão no `estrutura.md`, "Movimento novo, passo a passo". Aqui está o que decide se ele fica natural.

**A regra que resume tudo:** o movimento gravado quase sempre está bom. O que o estraga é a ligação dele com o jogo: por onde se entra, por onde se sai, onde se apoia e quem anda com o corpo. Medir essas quatro coisas **antes** de escolher números para a tabela.

## As camadas

Decisão do dono em 23/12/2026. **A tabela pai, com todos os nomes, as reservas e as passagens, é o `dados/movimentos.json`** (colunas em `estrutura.md`); mudar nela muda todos, então `aprovar comparar` vem depois. As camadas são conjuntos do `animacoes.json`. Os corpos de hoje usam `pai_base`, `pai_mundo`, `pai_maos` e `pai_acoes` (ver `estrutura.md`); os da tabela abaixo, sem `pai_`, são os dos corpos antigos, e cada um só traz o de baixo:

| Camada | Conjunto | O que tem | Depende de |
|---|---|---|---|
| 1 | `base` | Parado, começar, andar, correr, parar, virar, de lado e de costas | Nada |
| 2 | `mundo` | Pular, cair, levantar, agachar, subir, rolar | 1 |
| 3 | `maos` | Pegar, carregar, segurar com uma ou duas mãos, empurrar | 1 |
| 4 | `acoes` | Luta, arremesso, trabalho | 2 e 3 |

- **Uma camada só avança com a de baixo aprovada pelo dono.** A capina (193) falhou por isso: é da 4, e as duas mãos na ferramenta, da 3, não existiam. Hoje existem, na npc51 (203).
- **Exceção já cumprida,** aprovada pelo dono em 23/12/2026 por não poder testar: 202 a 206 e 213 avançaram antes de ele aprovar a camada 1. Ele julga tudo junto, na npc54.
- **A segunda exceção,** dele, em 24/12/2026: a npc55 (225, 226), a npc56 (227, 232 a 235), a npc57 (236 a 238) e a 228 a 230 não esperam a npc54. O resto espera.
- **O que o conjunto de um corpo troca** (parado, andar e correr do `homem` e da `mulher`) continua na linha dele. Os conjuntos `homem_*` antigos ficam como estão, porque são de pessoas aprovadas.
- **O que a herança não faz:** melhorar a base não muda uma gravação de corpo inteiro, como a capina. Melhora a entrada e a saída dela.
- **A passagem de um movimento a outro** é tabela: `dados/arranques.json`, para começar a andar ou a correr, e parar; e as linhas `passagem` do `movimentos.json`, para virar no lugar, sentar, levantar e agachar. Só a curva e a meia-volta andando continuam no código (`Passo`, `Pisada`).
- **As duas pontas da passagem têm de combinar** com os movimentos que ela liga: altura do quadril e para onde ele está virado. O `Standing To Crouched` acaba a 60° do `Crouch Idle`; o par dele é o `Crouching Idle`, do mesmo ator.
- **Quem levanta de um banco** está, no movimento, 0,34 m à frente do ponto da pessoa. O corpo que colide avança no mesmo tempo da mistura; senão as pernas voltam para dentro do banco.
- **Todo passo que repete começa no mesmo pé:** o começo do `andar` emenda com o começo do `correr`, e o raio-x (`movimento`) diz. Senão, trocar de um para o outro troca de pé.
- **Cortou uma volta do meio de uma gravação que anda?** Pôr `"do_lugar":[0,0],"ao_lugar":[0,0]`. Sem isso o corpo aparece metros à frente da pessoa, e o `estudio` não mostra.

**Procurar um conjunto gravado antes de inventar no código.** Um conjunto é da mesma pessoa e já traz as passagens; o código só ajusta. Duas tentativas sem dar certo: voltar às referências.

**Medir a velocidade da gravação antes de escolher.** O jogo anda a 1,5 m/s e corre a 3,4, e as pernas aceleram no máximo 1,3 vez.

## Na ordem

1. **Raio-x:** `node testes/rodar.mjs movimento npcNN NOME`. Leva dois segundos. Todo AVISO se resolve ou se explica.
2. **Tabela com os números medidos**, nunca com os de olho:

| O raio-x diz | Vai para |
|---|---|
| "Hand.L parado de 0.32 a 0.58, em z 1.28" | `encosta` = 1.28, e `maos` = o trecho, com um pouco de folga, em `manobras.json` |
| "o fim emenda com correr em 0.36 (0.7)" | `sai`: a fase do passo em que ela sai. Procurar um fim com número baixo: até 0,7 é bom, acima de 1,1 é longe e pede outro corte (`ate`) |
| "a velocidade cai" | Movimento de quem vem correndo: uma velocidade só, a que a pessoa trazia. Ver `_no_embalo`, em `manobra.gd` |
| "golpe direto: Fingers.R chega a 1.26 m, em 0.28. Distância certa: 1.40" | `com`, `acerta_em` e `distancia`, em `golpes.json`. Muito diferente do que está na tabela: `mais_perto`, só para quem tem `golpe_no_alvo` |
| "o quadril sai 0.76 m do lugar" | Golpe: `com` em `golpes.json`, e a Investida cuida. Manobra: `"leva": true` no `animacoes.json` |

3. **Decidir quando ele solta o jogador:** a partir de que instante andar, defender ou esquivar interrompe. `solta`, em `manobras.json` (parte do movimento) ou em `golpes.json` (segundos depois do acerto). Sem isso, sobra fila de ações.
4. **Filmar chegando e saindo,** e não só o movimento: cena em `estudio.json`, com `longe` e `pula_a` ou `rola_a`, ao lado da pessoa anterior: `estudio npc39 npc40 vivo cerca_correndo`.
5. **Medir a velocidade quadro a quadro,** com o jogo rodando, como no teste `49`. Foto não mostra tranco.
6. **A prova da base, `node testes/rodar.mjs 97 npcNN`,** e então `vigiar npcNN`, `percurso npcNN` e a suíte.
7. **Movimento que muda o jeito de uma pessoa** vai na próxima pessoa numerada, para o dono comparar.

## Que tipo de movimento é?

Cada tipo já tem quem cuide dele. Achar a linha antes de escrever código: quase sempre é só tabela.

| Tipo | O que preencher | Quem cuida sozinho | Conferir com |
|---|---|---|---|
| **Passo:** andar, correr, novo jeito de andar | `"tipo": "passo"` na linha dele, em `movimentos.json`. A velocidade em que o pé não desliza é medida na conversão | `Pisada` nas trocas | Teste `51`, com a troca nova na lista |
| **Postura parada:** guarda, agachado, outro parado | `"tipo": "em_pe"`, em `movimentos.json` | `Pisada` | Teste `51` |
| **Golpe com a mão ou o pé** | Linha em `golpes.json`: `acerta_em`, `com` e `distancia` saem do raio-x; `mira` e `solta` | `Investida`, em quem tem `golpe_no_alvo` | Teste `53`, com o golpe na lista; cena `..._no_rival`; `percurso npcNN` |
| **Golpe com arma** | Linha em `golpes.json` e `golpes` do objeto. Sem `com`: a arma **ainda não mira** | `Empunhadura` segura | `34` e `45` |
| **Arremesso** | Linha em `movimentos`, no `arremesso.json`: `mira_em` e `solta_em` saem do raio-x, que diz quando a mão está mais atrás e quando vai mais rápida. `sai_de` sai do teste `74`, "saiu a ... do previsto" | `Arremesso` para o corpo na mira e solta. A rapidez se corrige sozinha para cair onde a curva mostrava | Teste `74` |
| **Atravessar algo:** cerca, muro, escada | Muro e escada: `escalada.json`. O resto: linha em `manobras.json`, e `"leva": true` no `animacoes.json` | `Manobra` e `Maos` | Testes `36`, `37`, `49`, `82`; `percurso` |
| **Rolar, esquivar** | O mesmo, com `solta` e `sai` | `Manobra` | Testes `48` e `49` |
| **Pulo** | Linha em `pulos.json`; as fases saem do raio-x | `Pulo` e `Pisada` | Teste `98`; cenas `pulo_andando` e `pulo_correndo` |
| **Pegar e pôr** | Linha em `movimentos`, no `pegar.json`: os `pontos` saem da gravação | `Pega`, `Manobra` e `Maos` | Testes `69` e `99`; cenas `pega_caixa`, `pega_espada` e `pega_enxada` |
| **Gesto só do braço** | Os ossos que mexem, em `gestos` do modelo | `AnimadorHumano.gesticular` | `filmar` |
| **Usar ferramenta, segurar objeto** | `poses_das_maos.json`, e `encaixar npcNN` em corpo novo | `Empunhadura`, `Dedos`, `Maos` | Teste `45`; cena `mao_...` |
| **Duas pessoas juntas** | Um ponto comum aos dois, como o `Aperto` | `Maos.apoiar` | Teste `52` como modelo |
| **Tipo que não está aqui** | Responder às quatro perguntas da regra acima, e só então criar uma peça | | Um teste que falhe sem a peça |

**A ordem dos ajustes no corpo importa.** Cada um parte do que o anterior deixou: `Olhar`; `Dedos`, `Empunhadura` e `Investida`; `Pisada`; `Maos`; e `Desvio`, por último. Quem decide é `_por_no_esqueleto`, em `aparencia.gd`. Peça que move o quadril vem antes da `Pisada`. Fora desse momento, ler um osso devolve o movimento puro, sem ajuste nenhum.

**Toda peça nova nasce com:** um jeito de desligar, para comparar; entrada e saída aos poucos; e um teste que falhe sem ela.

## Causas já encontradas

| O que se vê | Causa | Como se mede | Conserto |
|---|---|---|---|
| "Está estranho e não sei dizer por quê", em salto ou escalada | `encosta` errada: o jogo encolhia a corrida antes do obstáculo e disparava depois. Na cerca, a tabela dizia 2,05 m, e a mão apoia em 1,28 | Raio-x: AVISO de `encosta` | O número do raio-x |
| Tranco ao começar | `frear()` zera a velocidade ao começar a manobra | Velocidade a cada 0,07 s: 3,4 → 1,7 | Entrar no ritmo de quem vinha: `embalo` |
| Tranco ao acabar | `terminar()` volta para o parado, e ela arranca de novo do zero | 4,5 → 0,5 → 3,4 | `terminar_andando`, com a velocidade e a fase do passo |
| Corpo que anda aos soquinhos | O caminho gravado tem quadros repetidos | Oito partes do raio-x muito desiguais | Velocidade única, e a mão presa no lugar |
| Travada a cada volta do andar (npc_z06) | O primeiro quadro do laço vem repetido no arquivo. Comum em movimento do Mixamo convertido por outros | Quanto os ossos giram entre 0 e 0,03 s, contra a média do movimento: perto de zero acusa. E a velocidade do corpo, quadro a quadro | Cortar o quadro repetido ao converter |
| Escalada que parece um boneco puxado para cima | O corpo flutua: começa pendurado, sem o pé ter empurrado; acaba de cócoras e levanta de um salto; e o tempo é o mesmo em qualquer altura | Tempo sem mão nem pé parado (0,5 s); velocidade do quadril para cima (5 m/s) | `Escalada`: anda até lá, apoia, empurra; emenda com `ClimbUp_1m` para levantar; teste `82` |
| Mão ou corpo que dá um pulo na escada | O apoio seguinte começava antes de o anterior acabar; ou a mão ficava presa mais longe do que o braço alcança, e o corpo ia junto | Altura da mão e do quadril, quadro a quadro | Meio vão para cada apoio, em `_janela`; encurtar a janela no `escalada.json` |
| Mão que escorrega no apoio | O gravado também escorrega (16 cm na cerca) | Raio-x: "escorrega" | Prender no ponto em que pousou: `maos` |
| Comando que demora | O jogo espera soltar o botão, ou o movimento acabar | Teste `48`: do toque à reação | Agir ao apertar; `solta`; pedido guardado com prazo |
| Golpe que atravessa parede ou pessoa | O quadril vai à frente, e o corpo que colide fica | Raio-x: "o quadril sai"; teste `53` | `investida.gd`, com `golpe_no_alvo`: não precisa converter o movimento de novo. Nos outros, `desvio.gd` recua na parede |
| Golpe que acerta o ar, ou o ombro em vez do rosto | O movimento não sabe onde o alvo está; ou o `acerta_em` marca o braço já voltando (o `direto` dizia 0,36, e o punho chega ao máximo em 0,28) | Raio-x: "chega a", "no acerto", "distância certa", e AVISO se o braço já voltou | `com` e `mira` em `golpes.json`; o punho vai à altura em que já vem, e puxa só 15 cm |
| Pé que pula ao acabar um golpe | Duas peças em sequência, e a segunda leu o corpo antes da correção da primeira | Teste `53`, e `vigiar` com interrupções | Quem corrige guarda quanto deslocou, e quem vem depois desconta |
| Joelho que dobra para trás em golpe perto de parede | O desvio empurrava o joelho para fora da parede, sem limite de lado | `vigiar`: "dobra o joelho para trás"; `cena` com e sem o muro; teste `50` | `JOELHO_NA_FRENTE`, em `desvio.gd`: o cotovelo pode ir para trás, o joelho não. Em troca, a canela pode entrar na parede por instantes |
| Corpo puxado para trás de uma vez, no fim de um golpe | O movimento acaba um quadro antes, a Godot passa a dizer que ele está no segundo zero, e quem anda por ele volta tudo | `percurso npc41`: "maior rapidez" (era 8,6 m/s). **O teste `53` não reproduz** | `AnimadorHumano.instante()`, nunca `current_animation_position` direto |
| Mão que atravessa ou não toca o objeto | Um número só para mãos de tamanhos diferentes | `estudio ... vivo mao_graveto`, em milímetros | `rodar.mjs encaixar npcNN` |
| Pé que arrasta ao trocar de passo, ao parar e ao virar parado | A mistura: em 0,2 s as pernas atravessam de uma pose à outra com o pé no chão, a até 5 m/s. **Não é** a fase do passo: acertar "o mesmo pé" por corpo foi medido e piorou | Teste `51`: centímetros que o pé apoiado desliza, com e sem a peça | `pisada.gd` prende o pé. Ação nova de quem está de pé precisa do `tipo` certo (`em_pe` ou `passo`), em `movimentos.json` |
| Braço que vira uma bola no ombro, ou parece cortado | O movimento cruza o peito além do que um ombro de gente vai, e a clavícula não ia para a frente | Teste `40`, linha "ombro"; `fazer_pecas.mjs` lista "o braço cruzava" | `braco_cruza`, em `modelos.json`. Não era a pele: conter o braço todo não resolvia |
| Joelho que dobra para trás quando se move o pé | Perna quase reta: a direção do joelho tirada do quadril até ele aponta para qualquer lado | Teste `51`, e `filmar` | `Braco.para_o_joelho`, sempre que uma conta mover um pé |
| Duas pessoas que se tocam e não se encontram | Cada uma faz o seu movimento, e cada corpo se atualiza em um momento do quadro | Teste `52`: distância entre as palmas, com os dois já atualizados no mesmo quadro | Um ponto comum, calculado uma vez por quadro: `aperto.gd`. Serve de molde para golpe que acerta, abraço e ajuda para levantar |
| Braço que cai de uma vez ao soltar | Quem dava o ponto foi apagado na hora | Teste `52`: salto da mão | Guardar quem dá o ponto até o braço voltar |
| Pé que patina depois de alguns segundos andando ou correndo | O clipe tem vários segundos e muda de rapidez no caminho: a `Treadmill Running` acelera de 2,5 a 4,8 m/s, e o jogo usa uma rapidez só | Teste `51`, "a partir de 75% do movimento". Clipe de passo com mais de 1,5 s é suspeito | `de` e `ate` em `animacoes.json`: um ciclo só, no trecho cuja rapidez é a do jogo, começando no mesmo pé do `andar`. O `traduzir` fecha a emenda |
| Pé que escorrega de raspão em parede ou pedra | O corpo olha para onde quer ir, e desliza para outro lado | Teste `50`, "de raspão"; `vigiar` | `Passo._desvio_do_passo`: o corpo que se vê vira para onde vai de verdade, até `VIRA_NA_PAREDE` |
| Mão ou braço que salta | Um ajuste liga ou desliga de uma vez | `vigiar`: "pula de um lugar a outro" | Todo ajuste entra e sai aos poucos |
| Conserto que não faz efeito em quem está parado | Parado, golpeando, conta como descanso, e o passo da física é pulado | Imprimir o estado durante o defeito | Não pôr verificação depois do descanso, em `humano.gd` |
| Objeto comprido que cai antes ou depois da curva | A ponta bate no chão antes do meio, porque ele chega em pé ou de lado. O lado comprido **não** é sempre o +Y da cena: no graveto é outro | Teste `74`, "erro da curva" (era 24 a 51 cm; ficou em até 5) | `Arremesso._giro`: gira no plano da ponta, e chega deitado. O lado comprido vem da forma que colide |
| Ombros caídos e braços colados | O ator tem os ombros em outra altura, e o ângulo é copiado | Teste `54` | `nivela_ombro` e, para os braços, `bracos_de` |
| Mão que salta ao largar algo | Duas poses quase opostas se misturam, e o meio passa longe | `82`: rapidez da mão | O ponto acompanha a mão ao largar (`escalada.gd`, "larga") |
| Pula em vez de subir | O raio que mede o espaço bateu em uma pessoa | `82`, com alguém em cima | Raio que ignora gente |
| Mão ou corpo que dispara por um ou dois quadros | A gravação de fora já tem o tranco: a da Explosive leva a mão a 41 m/s no direto, e o corpo 65 cm em dois quadros no rolar | Rapidez da mão e do corpo, quadro a quadro: teste `56` | `macio` para a pose e `alisa` para o caminho, no `animacoes.json` |
| Corpo que anda aos pulos em movimento curto | `amostras` menor que o número de quadros arredonda o caminho | Teste `56`, "caminho sem tranco" | Um ponto por quadro |
| Mão que entra no peito | A gravação é de um corpo mais fino | Distância da mão à linha do quadril ao pescoço; de perto | `fora_do_peito` |
| Punho meio aberto no golpe | A gravação não fecha os dedos | Só de perto: `mao npcNN punho` e `estudio ... maos` | `fecha_a_mao` |
| Altura que muda entre parado e andando, na mesma postura | As duas gravações são de posturas diferentes: cócoras paradas, meio abaixada andando | Altura da cabeça em todas as poses da postura, contra o corpo que colide: teste `57` | Gravação parada do mesmo tipo da que anda, e `abaixa` para igualar |
| Mão que salta ao emendar um golpe no outro | O ajuste do punho no alvo sumia de uma vez | `vigiar`; teste `56` | `Investida._largar_o_membro`: sai aos poucos |
| Medida que falha só às vezes | O osso foi lido fora do `skeleton_updated`, sem os ajustes | Ler dentro do sinal, e comparar | Teste mede dentro dele, como o `97` |
| De pernas abertas no meio de uma passagem | A gravação liga duas poses que não são as nossas | Quadros do `estudio` | `entre`, no `animacoes.json` |

## Parar, virar e mudar de movimento com peso

Descoberto na 184, e aprovado pelo dono em 23/12/2026 ("bem melhor que antes", não perfeito). O corpo deslizava porque o jogo mudava a velocidade na hora, e o movimento gravado não sabia disso. **Não foi preciso movimento novo.** São quatro ajustes por cima do que já existe, e servem a outros movimentos:

1. **A velocidade segue o corpo.** Ela vira junto com ele, em vez de ir direto para a tecla: o pé não anda de lado (`Passo._com_o_pe_firme`).
2. **O freio vem antes da saída.** Curva fechada perde até 40% da velocidade. Acima de 100°, freia quase tudo e só então sai.
3. **O pé apoiado fica preso no chão** até o próximo passo, e a perna se dobra para isso (`Pisada`).
4. **O peso vai contra o movimento.** O quadril desce e recua, o tronco deita para trás, e volta aos poucos (`Pisada.pesar`). É o que faz a parada ser vista.

Tecla nova interrompe tudo no mesmo instante: o peso não pode atrasar o controle.

**Onde tentar a seguir** (ideia, não aprovada): pouso de pulo, saída da cambalhota, começo da corrida, fim do golpe forte e parada com objeto nas mãos. Para chegar ao perfeito, provavelmente só um movimento gravado de parada e de meia-volta.

## Por que a luta da npc55 é gostosa

Pergunta do dono em 24/12/2026. Comparação medida com a npc54, que tem os mesmos danos, paradas e empurrões. **A conclusão é do Claude:** as medidas são certas; que são elas a causa, é a explicação mais provável.

| | npc54 | npc55 |
|---|---|---|
| Diferença das pernas entre a guarda e o começo e o fim de cada soco | 0,2 a 0,7 | 0,0 nos dois lados |
| Do clique ao acerto, os quatro socos | 0,28, 0,27, 0,31, 0,34 s | 0,40, 0,30, 0,33, 0,30 s |
| Soco forte e chute, até o acerto | 0,76 e 0,71 s | 0,33 e 0,50 s |
| Quanto o quadril sai do lugar no soco forte e no chute | 0,76 e 0,71 m | menos de 0,25 e 0,30 m |
| Andar em guarda | 1,3 m/s | 1,9 m/s |

1. **Tudo sai da guarda e volta para ela.** São da mesma pessoa, gravados para se encaixar. Na npc54, cada golpe veio de um lugar, e o corpo se ajeitava entre um e outro.
2. **O golpe pesado responde.** Caiu para a metade do tempo.
3. **O corpo não viaja.** Ele fica onde o jogador o pôs.
4. **Não é soco mais rápido:** o primeiro ficou até mais lento.

**Regra para o próximo conjunto:** um conjunto só, da mesma pessoa; começo e fim na mesma pose de base (raio-x perto de 0); golpe pesado até uns 0,5 s.

## Por que eu não tinha visto antes

1. **Olhei o movimento sozinho, e não a chegada e a saída.** As cenas do estúdio começavam com a pessoa parada a um metro da cerca. O defeito só existe correndo.
2. **Confiei em foto.** Cada pose da cerca estava certa. O erro era de tempo, e tempo não aparece em foto.
3. **O teste perguntava "passou?", e não "passou como?".** O `36` e o `37` conferem se ela chega ao outro lado, e ela chegava.
4. **O número da tabela foi escolhido até a foto ficar boa,** e a mão presa no lugar escondia o resto. Um ajuste por cima esconde a causa.
5. **"Não sei dizer por quê" foi lido como gosto.** Era defeito que se mede. Quando o dono sente e não sabe explicar, medir primeiro velocidade, apoio e atraso, nesta ordem.
6. **Aceitei a primeira suspeita sem medir.** No pé que arrasta, parecia óbvio que era pé trocado, e a tabela ficou pronta antes da medida que a desmentiu. Medir quadro a quadro primeiro: movimento, ritmo, velocidade do corpo e do pé.
7. **Todas as medidas passavam, e o joelho estava ao contrário.** Só o filme mostrou. Conta nova que mexe em osso: filmar sempre, comparar com ela desligada, e pôr no teste o que o filme mostrou.
8. **Ajustei distância de olho, três vezes, e piorou.** O punho não faltava, sobrava: ela estava perto demais. A conta com a medida que eu já tinha resolveu de primeira.
9. **O vigia mostrava, e ficou na lista:** 42 vezes um membro dentro de parede.
10. **A suíte inteira passava, e ainda havia dois defeitos** na npc41, em 22/12/2026: o `vigiar` achou o pé que pulava, e o `percurso`, o tranco. Os dois e a prova da base (`97`) são obrigatórios em movimento novo.

## O que ainda não está resolvido

- Carregando algo de raspão em uma parede, o pé ainda escorrega: virar o corpo levaria junto o que está nas mãos.
- Agachada e colada em parede, o joelho ainda entra nela.
- npc06, ao subir parede: joelho para trás por 4 quadros. Pessoa antiga; não investigado.
- **Lição da npc57:** o golpe com arma era de um autor, e a guarda, de outro. Antes de trazer um golpe, medir se ele começa e acaba na guarda do mesmo conjunto (teste `59`). E passo não precisa ser do conjunto: a guarda armada anda com as pernas do `andar`, porque as de lá andam a 0,78 m/s, e as de lado abaixam a cabeça 20 cm. Olhar todos os rumos, e não só o da frente.
- As armas não procuram o alvo: `espada_*` e `graveto` não têm `com`, em `golpes.json`.
- npc55 e npc56, que têm a mesma luta: sobram 5 saltos de um ou dois quadros, de 18 a 23 m/s, no chute, no direto, ao sair correndo no meio do chute e no pulo andando de lado (231).
- npc54: um micro defeito no andar, que o dono sentiu e ainda não tem causa (230).
- O gosto do dono: nenhuma medida diz se ficou bonito. Só ele jogando.

## Ferramenta nova precisa acusar o que já se sabe

E não acusar o que está certo: medir também o caso sem defeito. A régua do pé marcava 43 cm em uma corrida boa, porque contava o pé passando rente ao chão.

O raio-x, na primeira versão, **não** acusou o erro da cerca. Só passou a servir depois de afinado contra ele. Antes de confiar em uma medida, rodá-la em um defeito conhecido.
