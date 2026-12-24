# Assets guardados em `_Arquivo/`

Uma linha por pasta numerada. Os formatos incluem os arquivos encontrados no pacote e nas subpastas dele.

## Biblioteca de animações

| Pacote | O que tem | Formatos | Autor | Link |
|---|---|---|---|---|
| `00 - Vanilla` | Modelos e animações feitos para a Vila | `.glb` | nosso | |
| `00 - Mixamo` | Movimentos baixados um a um, e o boneco X Bot | `.fbx` | Adobe | https://www.mixamo.com |
| `01 - Mixamo - Overdrive Zero - Camera Lenta` | Os mesmos movimentos, com metade da velocidade. Pasta criada pelo dono, para estudo | `.fbx` | Adobe | https://www.mixamo.com |
| `02 - Universal Animation Library[Standard]` | Animações humanoides da Universal Animation Library | `.fbx`, `.glb`, `.png` | Quaternius | https://quaternius.com/animviewer.html |
| `03 - Universal Animation Library 2[Standard]` | Segunda biblioteca de animações humanoides da Universal Animation Library | `.blend`, `.fbx`, `.glb`, `.png` | Quaternius | https://quaternius.com/animviewer.html |
| `06 - Fab - Fantasy Professions and Locomotion (Kalungis)` | 116 movimentos gravados com pessoas: cozinha, ferraria, madeira, roça, animais, pesca, cura, costura, andar, virar e parado. Baixado do Fab em 23/12/2026: o `.zip` como veio, e ele aberto em `glb/`. O nome do arquivo diz o que é: `A_Farm_Hoe`, capinar. `_Start`, `_Loop` e `_End` são começo, repetição e fim. Esqueleto UE5 Mannequin | `.glb` | Kalungis_Arcana | https://www.fab.com/listings/aab373d1-6b57-46a8-930c-6d5db72d044e |
| `07 - ACCAD Open Motion Project (Ohio State)` | Movimentos gravados com pessoas, com partida, parada e viradas de 45 a 180 graus, andando e correndo: `Homem 2/` (149) e `Mulher 1/` (81). Baixado em 23/12/2026: os dois `.zip` como vieram, e eles abertos. O `LEIA-ME.txt` explica os nomes. Quem lê é o `accad.mjs` | `.bvh` | ACCAD, Ohio State University | https://accad.osu.edu/research/motion-lab/system-data |

### O que é cada movimento do Mixamo

Os nomes de lá são genéricos. O que vale é esta tabela, com o que foi visto em cada um. O nome é o do site. Quando dois têm o mesmo nome, ganha um complemento, como `Talking - pergunta`. O que é para estudo em câmera lenta fica na pasta `01`. Movimento novo entra aqui antes de ser usado. A classe de cada um, e se o jogo já usa, está em `dados/movimentos.json`.

| Arquivo, em `00 - Mixamo` | O que é de verdade | Uso no jogo |
|---|---|---|
| `Breathing Idle` | Parado, respirando | `parado` |
| `Pull Heavy Object` | Puxa algo pesado, andando de costas | |
| `Slow Run` | Corrida leve, 3,1 m/s. Os braços ficam mais longe do peito que na `Treadmill Running` | `correr`, no conjunto `mulher` |
| `Treadmill Running` | Corrida firme, sem sair do lugar, que acelera de 2,5 a 4,8 m/s. Usamos só um ciclo, de 4,467 a 5,117 s | `correr` |
| `Conversa/Talking - conversa` | Conversa comum, em pé | |
| `Conversa/Talking - pergunta` | Pergunta com uma mão | |
| `Homem - andar/Standard Walk` | Andar comum de homem, sem sair do lugar, 35 quadros. Baixado em 21/12/2026 com `In Place` ligado | `andar`, no conjunto `homem_anda` |
| `Mulher - andar/Female Tough Walk` | Andar firme, de vaqueira, um passo completo | |
| `Mulher - andar/Female Walk` | Andar feminino comum, sem sair do lugar, 36 quadros | `andar`, no conjunto `mulher` |
| `Mulher - correr/Fast Run` | Corrida muito rápida, de atleta | |
| `Mulher - correr/Jogging` | Trote com as mãos perto do peito | |
| `Mulher - correr/Run Forward` | Corrida feminina, com passada larga. O braço vai para trás mais do que um corpo consegue | |
| `Mulher - correr/Running - rapida` | Corrida rápida, dentro dos limites | |
| `Mulher - correr/Standard Run` | Corrida comum, com os cotovelos mais abertos | |
| `Parado/Happy Idle` | Parado, alegre | |
| `Parado/Idle - trocando o peso` | Parado, trocando o peso de perna | `parado`, no conjunto `mulher` |
| `Pular/Jump - correndo, mulher` | Salto em corrida. O braço vai para trás mais do que um corpo consegue | |
| `Pular/Jump - no lugar 1` | Salto alto no lugar, com os braços para cima | |
| `Pular/Jump - no lugar 2` | Salto no lugar, o mais baixo dos três | Um trecho dele é `pular` e `pousar`, no conjunto `mulher` |
| `Pular/Jump - no lugar 3` | Salto no lugar, com os braços bem erguidos | |
| `Sentar/Sitting Idle - maos nas coxas` | Sentado em cadeira, mãos nas coxas | `sentado`, no conjunto `mulher` |
| `Sentar/Stand To Sit` | De em pé a sentado | |
| `Trabalho/Dig And Plant Seeds` | De joelhos, cava e planta | |
| `Trabalho/Pick Fruit` | Colhe na altura dos olhos | |
| `Trabalho/Pull Plant` | Em pé, arranca uma planta | |
| `Trabalho/Wheelbarrow Walk` | Anda com o carrinho de mão cheio | |
| `Virar/Right Turn` | Vira para a direita, sem sair do lugar | |
| `Agachar/Crouch Idle` | Agachado, parado, mão no joelho | `agachado` |
| `Agachar/Crouching Idle` | Agachado mais baixo, braços nos joelhos. Este e os cinco seguintes foram baixados em 23/12/2026, sem pele, no boneco `homem_p12` | `agachado`, no conjunto `homem_completo` |
| `Agachar/Standing To Crouched` | De pé a agachado, 0,6 s. Acaba onde o `Crouching Idle` começa | `agachar` e, ao contrário, `desagachar` |
| `Agachar/Crouch To Stand` | De agachado a de pé, com um passo largo para trás | Nenhum: o passo parece teatral |
| `Agachar/Crouch Walk Back`, `Left` e `Right` | Agachado, de costas e de lado, braços abertos | `andar_agachado_tras`, `_esquerda` e `_direita`, com os braços contidos |
| `Agachar/Crouched Walking` | Anda agachado, braços esticados para a frente | `andar_agachado`, com os braços contidos |
| `Combate/Block` | Mãos juntas no peito, como quem reza. Não parece defesa | Saiu do jogo: a defesa é uma pose das mãos |
| `Combate/Boxing - direto` | Direto com a mão de trás, dando um passo | `direto` |
| `Combate/Boxing - gancho da frente` | Gancho com a mão da frente | `gancho` |
| `Combate/Boxing - gancho de baixo` | Soco de baixo para cima, com a mão de trás | `gancho_de_baixo` |
| `Combate/Cross Punch` | Soco forte, com o corpo inteiro. O braço recua mais do que um corpo consegue. Segurado, virava uma pose que ninguém faz | Saiu do jogo |
| `Combate/Hook - gancho longo na cabeca` | Dá um passo e acerta um gancho na cabeça | `soco_forte` |
| `Combate/Punching - cruzado` | Cruzado curto e rápido | |
| `Combate/Right Hook - de parado` | Gancho de direita, saindo de parado | |
| `Combate/Dodging Back` | Salto para trás, 2 m | `esquivar`, sem o fim parado |
| `Combate/Fighting Idle` | Guarda de boxe | `guarda` |
| `Combate/Kicking - chute de frente` | Chute de frente, com um pulinho | `chute` |
| `Combate/Punching - soco curto` | Soco curto e rápido | `soco_curto` |
| `Combate/Walking - avancar em guarda` | Anda para a frente em guarda | `guarda_frente` |
| `Combate/Walking - guarda para a direita` | Passo de lado, em guarda | `guarda_direita` |
| `Combate/Walking - guarda para a esquerda` | Passo de lado, em guarda | `guarda_esquerda` |
| `Combate/Walking Backwards - recuar em guarda` | Anda para trás em guarda | `guarda_tras` |
| `Andar de lado e de costas/Walking Backwards - andar de costas` | Mulher andando de costas, sem guarda, 1,2 m/s | `andar_tras` |
| `Andar de lado e de costas/Walk Strafe Left - passo para a esquerda` | Passo de lado, braços soltos. O quadril gira de 25° a 40° para o lado, como na guarda | `andar_esquerda` |
| `Andar de lado e de costas/Walk Strafe Right - passo para a direita` | O mesmo, para a direita | `andar_direita` |
| `Andar de lado e de costas/Left Strafe Walking` e `Right Strafe Walking` | **Não serve:** o quadril vira de 65° a 80°, e parece andar para a frente com a cabeça virada | |
| `Andar de lado e de costas/Left Strafe Walk` e `Right Strafe Walk` | **Não serve:** o quadril vira 90° | |
| `Parkour/Braced Hang To Crouch` | Com os pés na parede, sobe em um muro de 1,5 m | `subir_parede` |
| `Parkour/Climbing - subir em caixa` | **Incompleto:** só passa a perna por cima, e para | |
| `Parkour/Climbing - subir na beirada` | Pendurado, puxa o corpo e sobe 1,4 m | `subir_na_beirada` |
| `Parkour/Climbing Ladder` | Sobe escada de mão. Veio de costas | `subir_escada`, virado |
| `Parkour/Climbing To Top` | Sai da escada e fica em pé no alto | `topo_da_escada` |
| `Parkour/Jumping - uma mao apoiada` | Correndo, salta um obstáculo apoiando uma mão, 4,5 m | `pular_cerca`, com os braços contidos |
| `Parkour/Stand To Roll` | De em pé, mergulha e rola, 4 m | `rolar` |
| `Queda e dano/Falling Back Death` | Cai de costas e fica no chão | `morrer` |
| `Queda e dano/Falling Forward Death` | Cai de bruços e fica no chão | `cair_de_frente` |
| `Queda e dano/Falling Idle` | No ar, encolhido, sem parar | `cair` |
| `Queda e dano/Falling To Landing` | Chega ao chão e amortece | `aterrissar` |
| `Queda e dano/Getting Up - de costas` | Deitado de costas, senta e levanta em guarda | `levantar`, sem o começo parado |
| `Queda e dano/Getting Up - de costas, no homem_p12` | O mesmo, encaixado pelo Mixamo no nosso corpo | Nenhum: só para medir (192) |
| `Queda e dano/Getting Up - de brucos` | De bruços, levanta em guarda | `levantar_de_brucos` |
| `Queda e dano/Head Hit - da direita` | Golpe na cabeça, vindo da direita | `cabeca_direita` |
| `Queda e dano/Head Hit - da esquerda` | Golpe na cabeça, vindo da esquerda | `cabeca_esquerda` |
| `Queda e dano/Hit To Body` | Dobra o corpo com um golpe na barriga | `levar_golpe` |
| `Trabalho/Lifting Object` | Agacha, ergue algo pesado com as duas mãos e devolve | O começo é `abaixar` |
| `Trabalho/Picking Up` | Curva o corpo e pega algo do chão com uma mão | `erguer_com_uma` |
| `Trabalho/Picking Up Object` | Pega com uma mão algo em cima de uma mesa, e não do chão | `pegar_da_mesa` e, só o começo, `estender_a_mao` |
| `X Bot` | O boneco, em pose de T, sem movimento | Referência dos ossos |
| `Carregando Objeto Pessoa/Box Idle` | Parado com caixa larga, uma mão embaixo e outra na frente | |
| `Carregando Objeto Pessoa/Box Turn` | Vira para um lado, com a caixa larga | |
| `Carregando Objeto Pessoa/Box Turn 2` | Vira de costas, com a caixa larga | |
| `Carregando Objeto Pessoa/Carrying` | Parado, segurando algo na frente do corpo | `carregar_parado` |
| `Carregando Objeto Pessoa/Carrying Turn` | Vira de costas, segurando algo | |
| `Carregando Objeto Pessoa/Running` | **Corre segurando algo**, 3 m/s | |
| `Carregando Objeto Pessoa/Walk To Stop` | Anda segurando algo e para | |
| `Carregando Objeto Pessoa/Walking_with_box` | Anda segurando algo, 1 m/s | `carregar_andar` |

## Biblioteca de cenários

| Pacote | O que tem | Formatos | Autor | Link |
|---|---|---|---|---|
| `04 - Voxel House Interior - Free Sample` | Modelos voxel para interiores de casas | `.obj`, `.png` | | |
| `05 - Voxel_Nature_Kit_150_Trees_Plants_Rocks_Terrain_Free_CC0_Core_Biomes_Seasons_Add_on` | Árvores, plantas, rochas e peças de terreno em voxel | `.fbx`, `.glb`, `.jpg`, `.obj`, `.png`, `.vox` | zaddy99999 | https://zaddyfi.itch.io/nature-kit |

## Biblioteca de modelos personagens

| Pacote | O que tem | Formatos | Autor | Link |
|---|---|---|---|---|
| `00 - vanilla` | Sem arquivos | | nosso | |
| `01 - canon` | Sem arquivos | | | |
| `02 - Vault Models Low Poly Style - Stylized 3D` | Modelos de personagens estilizados em baixo polígono | `.fbx`, `.glb` | | https://vault311.itch.io/ |
| `03 - Vault Models Low Poly Style - Versao alternativas` | Versões nossas dos modelos da pasta 02 | `.glb` | nosso, sobre o original | |

## Personagens

| Pacote | O que tem | Formatos | Autor | Link |
|---|---|---|---|---|
| `00 - Vanilla` | Modelos de personagens feitos para a Vila | `.glb` | nosso | |

## Arquivo Morto

Não usar. O motivo de cada um está em `_Arquivo/Arquivo Morto/LEIA-ME.txt`: os dois pacotes medievais (02 e 03) e o chibi (Personagens, 01).

## Programas

| Programa | Para que serve | Autor | Link |
|---|---|---|---|
| `MagicaVoxel-0.99.7.2-win64` | Criar e editar modelos voxel (`.vox`). Traz só 15 modelos de exemplo, que não servem para a vila | ephtracy | https://ephtracy.github.io |

## Referências

Não há pastas numeradas.
