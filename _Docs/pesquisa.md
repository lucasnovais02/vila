# Pesquisa de campo

Para nós e para as próximas sessões. Feita em dezembro de 2026. Pesquisar de novo só o que não estiver aqui. É longo: ler só a seção do assunto, pelo título.
**"Hoje", "nosso", "temos" e "falta" valem na data da seção,** e o jogo mudou muito desde então. Antes de usar uma frase dessas, conferir no código. O que falta fazer está só no `pendencias.md`.
O código de outros jogos, lido por dentro, está em `pesquisa2.md`.
Marcas: **[F]** é relato de fórum ou lista de terceiros. **[R]** é lido em resumo, não no original. Sem marca, foi lido na fonte.

## Como está organizado

Estrutura e otimização primeiro, depois tamanho e mapa, depois cada pendência. No fim, o que não foi encontrado.

## Para o dono ver com calma

O Claude não conseguiu abrir estes. O dono abre no navegador e conta o que achou.

1. [ ] **Palestra do Overgrowth,** movimento fluido com 13 poses: [vídeo](https://www.youtube.com/watch?v=LNidsMesxSE), ou na [GDC](https://gdcvault.com/play/1020049/Animation-Bootcamp-An-Indie-Approach). O dono jogou e gostou dos movimentos. É a que mais vale
2. [ ] [Destiny, personagens em peças](https://gdcvault.com/play/1020412/Building-Customizable-Characters-for-Bungie)
3. [ ] [World of Warcraft, peças do corpo](https://wowdev.wiki/Character_Customization)
4. [ ] [Encaixe do pescoço](https://forums.nexusmods.com/topic/8835348-good-bye-neck-seam-the-socket-method/), de mods de Fallout
5. [ ] [Tripo, peças juntas ou separadas](https://www.tripo3d.ai/blog/character-equipment-generate-together-separately)
6. [ ] [Mortal Rite, um esqueleto para corpos diferentes](https://mortalrite.com/retarget-this/): metas nas mãos e nos pés. O site não respondeu
7. [ ] [Cinco armadilhas de adaptar movimentos na Godot](https://medium.com/@nelfayran/godot-4-animation-retargeting-with-free-mocap-five-traps-that-look-like-bad-animation-42338c7d3a24): o site bloqueou a leitura automática

## O rumo desta pesquisa

**O estilo dos personagens já está decidido, e não se pesquisa outro.** É o da `cargo_pants_girl`, descrito em `personagens.md`: low poly estilizado, meio anime, umas 6 cabeças, pintado à mão. Aqui se procura **como outros fizeram**, para aplicar no nosso estilo. Modelo de outro autor só interessa pela técnica, ou como malha escondida.

## Estrutura e otimização: o foco

Lido no código dos projetos, na busca do GitHub.

### Montar pessoas em peças: nós e o kickdot

O [kickdot](https://github.com/graphnode/kickdot), para Godot 4.7, faz o mesmo que o nosso `montagem.gd`. Chegou sozinho ao mesmo desenho, o que confirma o nosso.

| Assunto | kickdot | Nós |
|---|---|---|
| Um esqueleto, e cada peça é uma malha presa a ele | Sim | Sim |
| Receita guardada em dados, pessoa montada na hora | Sim | Sim |
| Medida aplicada em todas as peças pelo nome | Sim | Sim |
| **Conferir todas as peças antes de desmontar a pessoa.** Faltou uma, fica como estava | Sim | Não. **Copiar** |
| Trocar uma peça sem refazer a pessoa inteira | Sim | Não. **Copiar** quando houver roupa |
| Prender a malha ao osso pelo **nome**, e não pelo número | Sim | Temos ossos na mesma ordem. Conferir quando entrar modelo de outro lugar |
| Cor | Uma imagem pequena, de 32 x 32, que é a paleta da pessoa, e **um material para todas as peças** | Cor por pessoa, e uma imagem por modelo |
| **Juntar as peças em uma malha só** | Sim, opcional ([código](https://github.com/graphnode/kickdot/blob/master/addons/kickdot/runtime/sk_mesh_combiner.gd)) | Não |

**O que juntar exige, e que decide o futuro:** todas as peças precisam usar **a mesma imagem**. As nossas têm uma imagem por modelo. Caminho: o nosso script pôr as peças em uma imagem única, dividida em quadros (*atlas*). Decidir **antes** de fazer muitas roupas. Quem fez um [juntador na Unity](https://github.com/joshcamas/fast-skinned-mesh-combiner) avisa que juntar deformações é a parte lenta. Com `set_bone_skin_scale` sobram poucas.

### Tabelas que crescem: o caso do Cataclysm DDA

Jogo aberto, com muitos anos e muita gente mexendo. Contei 4 arquivos de roupa: **323 roupas e 341 variações de cor e nome**, tudo em JSON.

| Regra deles | Nós |
|---|---|
| [`copy-from`](https://github.com/CleverRaven/Cataclysm-DDA/blob/master/doc/JSON/JSON_INHERITANCE.md): a linha copia outra e diz só o que muda | Temos: `molde` |
| **No máximo um ou dois níveis.** O manual avisa que corrente comprida fica difícil de controlar | Temos um nível. **Manter** |
| Mudar por conta, e não só trocar: *10% a mais*, *3 a menos*, *acrescentar à lista*, *tirar da lista* | Não temos. Só quando fizer falta |
| **Variação não é item novo.** A mesma calça em 5 cores é uma linha com 5 variações | Ainda não. **Copiar** nas roupas |
| Roupa diz o que cobre, **quanto por cento** e em que [camada](https://github.com/CleverRaven/Cataclysm-DDA/blob/master/doc/JSON/ITEM.md): pele, normal, cintura, por fora, pendurada | Ainda não. **Copiar** |
| Nunca apagar um nome do jogo: [tabela de trocas](https://github.com/CleverRaven/Cataclysm-DDA/blob/master/doc/JSON/OBSOLETION_AND_MIGRATION.md) diz "este agora é aquele", e o progresso salvo não quebra | Não temos. **Vai fazer falta** quando modelos do Arquivo Morto saírem |
| Um programa confere todas as tabelas antes de valer | Temos: teste 23 |

Mesmo assim, achei no arquivo deles um nome com espaço no meio e listas com itens repetidos. A conferência só pega o que se manda conferir.

**Como ficaria a nossa `roupas.json`** (proposta, nada feito):

`"calca_cargo": {"cobre":["pernas"], "camada":"normal", "malha":"cargo_pants_girl", "variacoes":{"cinza":{}, "verde":{"cor":"#4d6b3c"}}}`

### Muita gente: o que os manuais e projetos mandam fazer

| Regra | Fonte | Nós |
|---|---|---|
| Quem está parado não deve calcular nada | [manual da Godot](https://docs.godotengine.org/en/stable/tutorials/performance/cpu_optimization.html) | Em boa parte: parado, só de vez em quando. **Sobra uma conta de inclinação, feita em todo quadro por todo mundo** |
| Espalhar o trabalho: cada pessoa pensa em um quadro diferente | [manual de caminhos](https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_optimizing_performance.html), [crowd-manager](https://github.com/aleksandrovskoye/godot-rust-crowd-manager/blob/main/docs/PERFORMANCE.md) | Em parte: cada uma espera um tempo sorteado |
| Não refazer o caminho a todo instante, só se o alvo andou bastante | manual de caminhos | Conferir ao seguir alguém |
| Não perguntar nada ao motor de física a todo quadro | [manual](https://docs.godotengine.org/en/stable/tutorials/performance/using_servers.html) | Os nossos são só ao agir |
| Só refazer o que mudou, com uma marca de "mudou" | [Thrive](https://github.com/Revolutionary-Games/Thrive/blob/master/doc/architecture.md) | Conferir |
| Progresso salvo com número de versão **em cada peça**, e sem o que se calcula de novo | [Thrive](https://github.com/Revolutionary-Games/Thrive/blob/master/doc/saving_system.md) | Uma versão só, para tudo |
| Código com tipos é mais rápido | [manual](https://docs.godotengine.org/en/stable/tutorials/scripting/gdscript/static_typing.html) | Temos |
| Malha mais simples de longe pode dar defeito em gente com ossos. Testar uma a uma | [manual](https://docs.godotengine.org/en/stable/tutorials/3d/mesh_lod.html) | Ligada por padrão. Conferir |

Programas para dezenas de milhares de pessoas existem, mas perdem conversa, mãos e mistura de movimentos. Para 100, o nosso caminho está certo.

## Tamanho, imagens, progresso e mapa grande

**Medida** é dos nossos arquivos, em 19/12/2026. **Conta** é cálculo nosso a partir dela.

### Onde está o peso do nosso jogo

| Parte | Medida hoje | Se comprimido com Zstd |
|---|---|---|
| Imagens das 9 pessoas | 12,0 MB | 3,6 MB |
| Forma e movimento das 9 pessoas | 9,0 MB | 8,2 MB |
| Cenário feito por nós | 4,4 MB | 3,6 MB |
| O resto | 3,5 MB | 3,1 MB |
| **Total do nosso conteúdo** | **28,9 MB** | **18,5 MB** |
| O programa da Godot, vazio | [92,8 MB](https://popcar.bearblog.dev/how-to-minify-godots-build-size/) (4.4, Windows) | 30,6 MB em zip |

**O maior peso não é nosso: é o programa da Godot.** Ele encolhe de três jeitos, do mais fácil ao mais trabalhoso:

1. Entregar em zip. Nada a fazer.
2. [Só exportar o que o jogo usa](https://github.com/univeous/godot_export_pipeline), para Godot 4.7 ou mais nova. O autor relata um jogo que foi de 2 GB para 91 MB, e avisa que o normal é ganhar menos.
3. Montar um programa da Godot sem o que não usamos ([manual](https://docs.godotengine.org/en/stable/engine_details/development/compiling/optimizing_for_size.html)). Só a opção de tamanho leva os 92,8 para 53,6 MB. Deixar para o fim do projeto.

**O que vem por aí:** a compressão Zstd das imagens está [pronta e em análise](https://github.com/godotengine/godot/pull/125650) para a Godot 4.9. No teste do autor, tirou de 33% a 38% do jogo inteiro, sem demorar mais para abrir. Vamos ganhar sem fazer nada. **Não refazer isso por conta própria.**

### Uma imagem para todas as roupas

**Que tamanho a nossa câmera precisa?** Medi a superfície de cada modelo e o zoom mais perto:

| Tela | Pontos por metro que aparecem | Imagem que basta para um corpo | Para uma cabeça |
|---|---|---|---|
| 1080p | 309 | 508 x 508 | 264 x 264 |
| 1440p | 411 | 677 x 677 | 352 x 352 |
| 4K | 617 | 1016 x 1016 | 527 x 527 |

- **Medida:** as nossas imagens têm uns 480 pontos por metro. Está certo para 1440p. **Não há detalhe demais.**
- **Medida:** o desperdício é **espaço vazio**. O corpo usa uns 46% da imagem dele, e a cabeça, uns 15%. Quase metade não serve para nada, e cada cabeça trocada carrega a imagem inteira do modelo de onde veio.
- **Conta:** bem arrumadas, umas 30 peças de roupa cabem em **uma** imagem de 2048, para 1440p. Na memória ela ocupa [5,3 MB](https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_images.html). As 9 de hoje ocupam 12.

| Jeito | Como | Serve para nós? |
|---|---|---|
| **Montar a imagem de cada pessoa** na hora | World of Warcraft: pele e roupas pintadas em lugares fixos de uma imagem de 256 x 256 ([descrição de outro projeto](https://github.com/Coldensjo/Meld/issues/356)) | Não. Uma imagem por pessoa, com 100 pessoas diferentes |
| **Folha única** (*atlas*) | Cada peça tem o seu retângulo, com uma borda de folga de 2 a 8 pontos, para a cor do vizinho não vazar ([artigo](https://pulsegeek.com/articles/atlas-vs-array-textures-in-engines-choose-wisely/)) | Sim |
| **Pilha de folhas** ([`Texture2DArray`](https://docs.godotengine.org/en/stable/classes/class_texture2darray.html)) | Folhas do mesmo tamanho, uma sobre a outra, e um só material. Uma folha não vaza na outra | Sim, para crescer |

**Usar, as duas juntas** (proposta): o nosso script arruma as peças em folhas de 1024 ou 2048, e as folhas viram uma pilha. **Roupa nova entra em uma folha nova, e nada do que já existe é refeito.** O número da folha vai gravado na malha, e assim as peças podem ser juntadas. A pintura à mão não muda: só muda de lugar. Confirmar na Godot que o material aceita a pilha com as nossas cores. O manual diz que a [cor por pessoa](https://docs.godotengine.org/en/stable/tutorials/shaders/shader_reference/shading_language.html) não pode ser imagem, mas pode ser número, que é o que usamos.

**Uma régua de fora:** o [VRChat](https://creators.vrchat.com/avatars/avatar-performance-ranking-system/) publica o que considera leve para um personagem no PC. Para "excelente": **1 malha**, 4 materiais, 75 ossos, 32 mil triângulos. Para "bom": 2 malhas. Hoje as nossas pessoas têm 2 ou 3 malhas, 1 a 2 imagens, 26 ossos e uns 10 mil triângulos. Com 5 peças soltas, passaríamos para "médio". É mais um motivo para juntar. No [Roblox](https://create.roblox.com/docs/art/characters/specifications), o corpo inteiro tem no máximo 10.742 triângulos, perto do nosso.

### Progresso salvo que aguenta mudanças

**Feito na tarefa 60 (21/12/2026):** cópias, arquivo posto de lado, progresso de item que saiu do mapa guardado de volta e passos de versão. Como usar: `estrutura.md`, "Guardar algo no progresso". Falta só a tabela de nomes trocados, para quando o primeiro nome mudar.

| Regra | Quem faz |
|---|---|
| **Nunca jogar fora: converter.** Um passo pequeno de cada versão para a seguinte, sempre na ordem. Um progresso da versão 1 passa por todos | [deepholm](https://github.com/sterium-ai/deepholm), em Godot: 24 passos, 14 progressos antigos guardados como teste |
| **Tabela de nomes trocados.** "parede" agora é "parede_de_pedra". Aplicada uma vez só, e o progresso anota quais já foram aplicadas | [Factorio](https://lua-api.factorio.com/latest/auxiliary/migrations.html) |
| Saiu do jogo? Dizer na tabela: trocar por outro, ou sumir em silêncio. Cada tipo de coisa tem a sua regra | [Cataclysm](https://github.com/CleverRaven/Cataclysm-DDA/blob/master/doc/JSON/OBSOLETION_AND_MIGRATION.md) |
| Cada tipo de objeto tem a sua versão. Mudar a pessoa não mexe na caixa | [Thrive](https://github.com/Revolutionary-Games/Thrive/blob/master/doc/saving_system.md) |
| Progresso de uma versão mais nova: avisar e **não tocar no arquivo** | deepholm, Thrive |
| Gravar ao lado, conferir lendo de volta e só então trocar. Guardar 3 cópias anteriores | deepholm. Nós já gravamos ao lado, mas sem cópias |
| Não confiar em conta feita sobre números com vírgula: Windows e Linux escrevem diferente | problema conhecido do deepholm |

**Usar:** `dados/trocas.json` para nomes, passos de versão, e o que não for reconhecido vai para um canto do arquivo em vez de sumir. Guardar um progresso de cada versão em `testes/`. Vale fazer **antes** de apagar modelos.

### Mapa grande

| Tamanho | O que fazer |
|---|---|
| **90 m, hoje** | Nada. Deixar tudo carregado. O cenário inteiro tem 6 MB |
| **Uns 300 m** | Dividir em blocos e juntar plantas iguais de cada bloco em um `MultiMesh`. Um `MultiMesh` só aparece ou some inteiro, por isso um por bloco ([manual](https://docs.godotengine.org/en/stable/tutorials/performance/using_multimesh.html)). Caminhos também por bloco |
| **1 km ou mais** | Carregar só os blocos em volta da câmera, em segundo plano, poucos por quadro |

- **Exemplo em Godot 4.8:** o [open-world-drive](https://github.com/iauh23/open-world-drive) monta 2 blocos por quadro no máximo, cada um em uns 21 milésimos de segundo fora da linha principal, com um `MultiMesh` por planta e por bloco.
- **Unreal:** blocos de 128 m, carregados até 256 m. Cada bloco tem três estados: fora, carregado e parado, e ligado ([manual](https://dev.epicgames.com/documentation/en-us/unreal-engine/world-partition-in-unreal-engine)). **O do meio é a boa ideia:** a vila vizinha existe, mas não calcula.
- **Factorio:** quem não tem o que fazer é desligado, e só acorda quando algo muda. Uma peça foi de 1 para 0,025 milésimo de segundo ([texto deles](https://factorio.com/blog/post/fff-421)). Robôs pensam no máximo a cada 20 a 60 passos.
- **Minecraft:** um bloco do mundo guarda uma lista dos tipos que aparecem ali, e cada cubo é só o número na lista. Com até 16 tipos, meio byte por cubo ([formato](https://minecraft.wiki/w/Chunk_format)). Serve para o chão, quando ele puder ser mudado pelo jogador.
- **Esconder o que está atrás de paredes** (*occlusion culling*) ajuda em lugar fechado. Em câmera de cima e campo aberto, pouco (dedução nossa).

**Usar agora:** só uma regra. Todo objeto do mapa continua tendo um número fixo e um lugar, e nenhum código supõe que o mapa inteiro está carregado.

### O mais avançado em compressão, hoje

| Técnica | Situação | Nós |
|---|---|---|
| **Imagens por rede neural** | A da [Intel](https://itbrief.news/story/intel-releases-neural-texture-compression-sdk-for-game-devs), de abril de 2026, fica 9 a 17 vezes menor, com perda de 5% a 7%. Depende de placas novas. Assassin's Creed Mirage já usa, em parte | Não existe na Godot. Acompanhar |
| **[Basis Universal](https://github.com/BinomialLLC/basis_universal) 2.5** | No disco, uns 2,25 bits por ponto, contra 8 na memória | A Godot traz uma versão dele. Não confirmei se é a nova |
| **Zstd nas imagens** | Em análise para a Godot 4.9 | Esperar |
| **Malhas compactas** | Desde a Godot 4.2, ligado sozinho | Já temos |
| **Guardar a receita, e não o resultado** | [.kkrieger](https://en.wikipedia.org/wiki/.kkrieger), 2004: um jogo 3D em 96 KB. Demora para abrir e usa uns 300 MB de memória **[R]** | Já fazemos: pessoas são receitas, e o capim é um arquivo pequeno montado ao abrir |
| **Poucas coisas, bem escolhidas** | [Animal Well](https://www.gamedeveloper.com/programming/the-scratch-coding-and-discipline-at-the-heart-of-animal-well), 2024: 33 MB. Arte pequena, formatos próprios e 256 salas | A lição mais barata de todas |

**A conclusão:** para nós, o que mais economiza não é a compressão mais avançada. É **não guardar espaço vazio, não repetir e descrever em vez de copiar**.

## Técnicas atuais que a nossa Godot já tem

Conferidas na 4.8 instalada: as funções existem. Só a primeira foi testada.

| Novidade | Versão | Para que nos serve |
|---|---|---|
| [`set_bone_skin_scale`](https://docs.godotengine.org/en/stable/classes/class_skeleton3d.html) | 4.8 | **Engrossa o braço ou a perna por um número no osso, sem mexer no resto do corpo.** Toda roupa presa ao osso engrossa junto, sem guardar deformação em cada peça. Pode trocar boa parte do `medidas.mjs`: peso, quadril e força. Barriga e busto continuam como deformação, porque são bolhas, e não ossos |
| | | **Testado em 19/12/2026, em uma cópia.** Quase igual ao jeito de hoje, parado e sentado. A roupa acompanha. As deformações de hoje pesam mais que a própria malha: 1004 KB contra 566 KB na `cargo_pants_girl`, antes de comprimir |
| `BoneSpaceAdjuster3D` | 4.8 | Acerta o lugar dos ossos seguintes depois de engrossar |
| Estêncil, com o modo `X-Ray` | 4.5 | A silhueta de quem está atrás da casa |
| `TwoBoneIK3D`, `LookAtModifier3D`, `LimitAngularVelocityModifier3D` | 4.4 a 4.6 | Mão no objeto, olhar para alguém, sem tranco |
| Sombra `Shadows Only` em qualquer malha | antiga | O telhado some, e a sombra dele fica |
| [Animações mais leves](https://github.com/godotengine/godot/pull/116394) | 4.7 | Já ganhamos sem fazer nada: 6% a 14% mais quadros, no teste do autor |
| `Animation.compress()` | 4.0 | Guarda o movimento de 5 a 10 vezes menor, segundo os [autores](https://godotengine.org/article/animation-data-redesign-40/). Perde um pouco de precisão |
| Imagens carregadas aos poucos (*texture streaming*) | 4.8 | Só quando houver muitas imagens. Forward+ |
| Sombra de contato (*contact shadows*) | 4.8 | Pés mais presos ao chão. Forward+. Ver o peso antes |
| Shader pronto antes (*shader baker*) | 4.5 | Abrir o jogo final mais rápido |

**Não serve para nós:** animar pela placa de vídeo com `MultiMesh` ([exemplo](https://github.com/antzGames/Godot_Vertex_Animation_Textures_Plugin)). Aguenta milhares, mas não mistura animações e não citam deformações. É para multidão de fundo.

## Por pendência: o que já foi resolvido por outros

"Usar" é sugestão do Claude Code. O dono decide.

### Corpo padrão, roupa e cintura (49 e 45)

**Há duas escolas.** A segunda combina com os nossos modelos ocos, e é a sugestão do Claude Code.

| | Corpo inteiro, esconde o coberto | **Trocar partes** |
|---|---|---|
| Como | Corpo completo. Cada roupa diz que regiões cobre, e elas somem | O corpo é feito de partes de pele. Vestir a calça **tira** a perna de pele e põe a calça no lugar |
| Quem usa | [Hearthside Life](https://github.com/felixarvid2/Hearthside_life/pull/12): cada roupa traz quanto cobre de cada região, calculado sozinho (moletom: peito 0,93) | **Morrowind**, lido no código do [OpenMW](https://github.com/OpenMW/openmw/blob/master/apps/openmw/mwrender/npcanimation.cpp). **Veloren** também tem uma malha por parte |
| Precisa de | Corpo inteiro no nosso estilo, que não temos | Só a pele que aparece: braço, mão, canela, pescoço |
| Dificuldade | A roupa pode atravessar o corpo | As emendas. Ficam escondidas na borda da roupa |

**Como o Morrowind faz,** e cabe no nosso `dados/partes.json`:

- Cada parte do corpo tem um lugar e uma **prioridade**. A pele tem a menor. Só entra quem tem prioridade maior que a de quem está lá.
- Uma peça pode **reservar** lugares sem desenhar nada: a saia reserva as pernas, e o robe, quase tudo.
- Armadura vale um ponto a mais que roupa no mesmo lugar, então fica por cima.
- Falta a versão feminina de uma peça? Usa a masculina.

**As emendas. A regra que resolve,** de um [guia chinês](https://www.cnblogs.com/xiaoahui/p/11294723.html) de personagem em peças, confirmada em [outros](https://blog.csdn.net/chengmen2509/article/details/100783450) **[R]**:

> **Os pontos da borda obedecem a um osso só, com peso total, e ficam no mesmo lugar nas duas peças.**

Assim as duas bordas se mexem iguais, e o buraco não tem como abrir.

| Emenda | O osso que manda |
|---|---|
| Cabeça e tronco | Pescoço (é o que já fazemos) |
| Tronco e mão | Mão |
| Tronco e pernas | Quadril |
| Pernas e pé | Canela |

O corpo deles tem 5 partes: rosto, tronco, mãos, pernas e pés. O robe é uma peça só e tira tronco e pernas. Óculos e cabelo duro não se deformam, só ficam presos no osso da cabeça.

**Outras receitas:**

| Receita | Fonte |
|---|---|
| **Encaixe:** a pele entra um anel para dentro da roupa, e a roupa, um anel para dentro da pele, um pouco mais fino. Não aparece buraco ao dobrar. É o que já fazemos no pescoço | [Unreal](https://forums.unrealengine.com/t/seams-on-multi-part-skeletal-character/317205) **[F]** |
| **A luz igual dos dois lados:** copiar a direção da superfície (*normal*) só nos pontos da emenda | [guia do Baldur's Gate 3](https://bg3.wiki/wiki/Modding:Fixing_neck_seams) |
| A importação não pode recalcular essa direção, senão o risco volta | Unreal, mesmo tópico |
| Cada lugar do corpo tem versões prontas: luva 1 a 4, bota 1 a 5, manga, calça, robe. A roupa escolhe a versão | World of Warcraft ([wiki](https://wowdev.wiki/Character_Customization)) **[R]** |
| Cortar **depois** da dobra do cotovelo ou do joelho, nunca nela | [Cold Comfort](https://www.therookies.co/blog/modularity-and-zombie-transformation) |

No nosso estilo, de planos retos, a emenda cai em uma quina e some mais fácil (dedução nossa).

**Roupa que serve em qualquer corpo, hoje:**

- **Engrossar pelo osso** (Godot 4.8, acima). É o mais barato.
- **[BaReFit](https://arxiv.org/html/2612.11832), de dezembro de 2026:** mede a grossura do corpo em volta de cada osso, como um tubo, e aumenta a roupa na mesma proporção. A primeira etapa é só conta, e cabe no nosso script.
- **[Mutable](https://github.com/anticto/Mutable-Documentation/wiki/), da Unreal:** apaga de vez os triângulos que ninguém vê, ao montar a pessoa.
- **[Roblox](https://create.roblox.com/docs/art/accessories/layered-clothing):** cada roupa tem uma casca de dentro e uma de fora. A próxima veste a de fora. Só compensa com muitas camadas.

**Como Zelda monta os moradores** ([campos lidos do jogo](https://zeldamods.org/wiki/Bumii)). É quase a nossa tabela:

| Campo do Zelda | Nosso |
|---|---|
| Corpo: tipo (comum, viajante, soldado), modelo, **peso** em 3 níveis e **altura** em 2 | `pecas`, `medidas` |
| A roupa vem com o corpo, e não solta (dedução) | Igual ao que temos hoje |
| Cabelo: 132 tipos e 11 cores. Pele: 11 tons | `cabeca`, `cores` |
| Olho, sobrancelha, nariz, boca e barba trocáveis, com lugar e tamanho | Não temos |
| **Jeito de se mexer**, por sexo, idade e temperamento, como "idosa ativa" ou "menino travesso" | Tarefa 56 |
| Voz | Tarefa 19 |
| Personagem principal é modelado à parte | Combina com "alguns NPCs terão nome e missões" |

**Outros cuidados:**

- Se houver deformação, a roupa precisa das mesmas do corpo. No Hearthside ela não engordava, porque as deformações perderam o nome ao gravar. Conferir em teste.
- [Veloren](https://github.com/veloren/veloren): um modelo serve para os dois lados, espelhado. A peça do peito traz o pescoço, para a cabeça não parecer solta. O que não existe aparece como um modelo de aviso, e não quebra o jogo.
- [lowpoly-chmaker](https://github.com/fernandolv33/lowpoly-chmaker), Godot: roupa sorteada só usa paletas escolhidas à mão, e assim ninguém sai estranho.
- Muitas malhas por pessoa pesam no processador ([exemplo na Unity](https://jxnblk.com/blog/modular-characters-part-one/)). Medir com 4 ou 5 peças antes de seguir.

### Ver quem está atrás da casa (32)

A Godot 4.5 ou mais nova desenha a silhueta de quem está escondido, sem mexer nas casas ([receita](https://godotshaders.com/shader/stencil-based-silhouette/)). São dois passos no material da pessoa: marcar onde ela aparece, e pintar de cor lisa onde está atrás de algo. Funciona com material próprio, como o `pessoa.gdshader`. No material comum é só escolher `Stencil > X-Ray`.
**Usar:** a silhueta, e não casa transparente. Serve para qualquer cenário e não precisa de código por casa.

### Entrar em casas (33)

| Passo | Fonte |
|---|---|
| Uma área dentro da casa esconde o telhado ao entrar, deixando só a sombra (`Shadows Only`). Sem a sombra, o sol invade o quarto | [referência para Unity](https://github.com/stuart6854/gamedev-reference/pull/63) |
| Contar quem entrou e saiu, e não usar sim ou não. Evita piscar entre dois cômodos | a mesma |
| Vários andares: esconder pela altura da pessoa | a mesma |
| Parede da frente: abaixar, ou abrir um buraco pontilhado em volta da pessoa. Pontilhado mantém a sombra, e transparente não | a mesma, e o [manual da Godot](https://docs.godotengine.org/en/stable/tutorials/3d/standard_material_3d.html) |
| Só o buraco não basta dentro de casa grande: mostra pouco | [teste em Godot 4.7](https://indieforgames.com/godot-occlusion-cutout-shader/) |

**Usar:** mesmo lugar, telhado e parede da frente separados, e a área conta só o jogador. NPC lá dentro com o telhado fechado simplesmente não aparece, ou aparece em silhueta.

### O grupo com a caixa grande (31)

Achei um caso igual ao nosso: duas pessoas levando uma viga, no projeto [souls](https://github.com/genekogan/souls/pull/1009).

| O que fazem | Nós |
|---|---|
| Antes de chamar alguém, testam se há caminho. Se não há, dizem o motivo: alvo ocupado, sem espaço, sem rota | Só descobrimos no meio. **Copiar** |
| Um propõe, cada um aceita. Se alguém sai, todos são liberados ao mesmo tempo | Temos reserva e paciência |
| Só se oferece a quem está a menos de 10 m | Não temos limite |
| Parar é só depois de pôr no chão. Se o chão não está livre, anda até o primeiro lugar livre | Parcial |
| Testes a cada instante: ninguém a mais de 0,45 m da sua alça, e nada pula mais de 0,1 m de uma vez | **Copiar nos testes** |

- **Girar:** com dois, a carga fica no meio e aponta de um para o outro ([Unity](https://discussions.unity.com/t/carrying-a-network-object-with-two-players/1637480)) **[F]**. O mesmo tópico avisa: puxar cada um um pouco por vez não funciona, um só tem de mandar no grupo todo. Nós já fazemos assim.
- **Formação de carga:** quem carrega desliga o próprio caminho e fica preso a um ponto em volta da carga. Só a carga procura caminho ([Unity](https://discussions.unity.com/t/character-team-should-pick-up-and-carry-another-character/717161)) **[F]**. É como o nosso já funciona, e confirma a escolha.
- **Curva em lugar estreito:** em jogos, não achei. Na robótica é resolvido, com o nome *Hybrid A\**: o caminho guarda lugar **e direção**, em umas 16 direções, e testa o retângulo em cada uma ([exemplo na Unity](https://github.com/Habrador/Self-driving-vehicle/)). Para girar parada, a carga precisa de um círculo do tamanho da sua diagonal. Com caixa quadrada, basta reservar esse círculo, e o problema some.
- [Pikmin](https://www.pikminwiki.com/Carry) **[F]**: há um mínimo de carregadores, e cada um a mais acelera, até o dobro.
- A Godot trata quem anda como um ponto. Coisa grande pede um mapa de caminhos com o raio dela. Já temos: `RAIO_DE_UM_GRUPO`.

**Usar:** testar a rota antes, virar a caixa aos poucos na direção do caminho, e os dois testes.

### NPC e objetos

No [The Sims](https://qrg.northwestern.edu/papers/Files/Programming_Objects_in_The_Sims.pdf), documento de um dos autores:

- O objeto guarda as próprias ações: o que fazer, um teste se dá para fazer agora e o que ele oferece a quem tem necessidade. Objeto novo não mexe na pessoa.
- Quando dois interagem, nasce um terceiro objeto invisível, que conduz os dois.
- Toda ação prevê falha: se não chega ao lugar, sai.

**RimWorld e parecidos:** antes de agir, a pessoa reserva o objeto **e o lugar de destino** ([código](https://github.com/josh-m/RW-Decompile/blob/master/RimWorld/JobDriver_Hunt.cs)). O [deepholm](https://github.com/sterium-ai/deepholm), em Godot 4.7, guarda todas as reservas em uma tabela só, e um teste confere se alguma ficou presa. Interrompido, o trabalho fica suspenso e as reservas são soltas.

Nós já somos assim: `Interagivel`, `exige`, `Posto` e `Rotina`. **Guardar para a rotina por hora (13):** o objeto oferecer (descanso, conversa), e a pessoa escolher.

### Propor, combinar e fazer junto

Junta a fala com a ação em dupla. É o que falta ao jogo, segundo o estudo da próxima seção.

- **O NPC abre com pergunta, pedido ou oferta,** e não com afirmação. Assim o jogador sabe o que responder ([Game Studies](https://gamestudies.org/2502/articles/rennick_roberts_improving_optionality)).
- **Recusou?** O NPC aceita. Pode oferecer de novo **uma** vez, mudando algo. Repetir igual soa grosseiro **[R]**.
- No máximo três assuntos por vez, e o NPC também encerra a conversa ([Heaven's Vault](https://www.gamedeveloper.com/design/designing-investigate-conversations)).
- **Ação em dupla,** como a Unreal faz ([guia](https://vorixo.github.io/devtricks/contextual-anim/)): uma tabela com os papéis (quem começa, quem acompanha), o movimento de cada um, o ponto onde cada um fica e as condições. A pessoa desliza até o ponto antes de o movimento começar. Serve para erguer, puxar, dar pezinho e abraçar. Temos parte disso no `Posto`.

### Rotina por hora (13)

| Caso | O que aprender |
|---|---|
| [Oblivion e Skyrim](https://blog.paavo.me/radiant-ai/) | Cada pessoa tem uma lista de atividades com prioridade, hora e condição. Vale a primeira que servir. **Poucos modelos de atividade para muita gente.** A Bethesda foi reduzindo: cerca de 50% das atividades tinham horário no Oblivion, 25% no Skyrim e 6% no Starfield. O jogador não percebia tanta coisa, e o acaso estragava missões |
| [Stardew Valley](https://stardewvalleywiki.com/Modding:Schedule_data) **[R]** | O dia inteiro em uma linha: hora, lugar, direção, animação e fala |
| [Guia para Godot](https://github.com/grgy078033/godot-simulation-plugins/blob/main/guides/daily-npc-routines.md) | Cada atividade só diz quando **começa**, e dura até a próxima. Antes da primeira do dia, vale a última de ontem. Se o relógio pula, escolhe a atividade da hora nova, sem refazer o que passou |
| Fora da tela | Oblivion move quem está longe aos saltos, sem animar |

**Usar:** uma tabela de rotinas por tipo de morador, com `comeca`, `atividade`, `lugar`, `prioridade` e `condicao`. O pedido do jogador tem prioridade maior, e depois a pessoa volta à atividade da hora.

### Voz dos moradores (19)

| Caso | Como |
|---|---|
| [Celeste](https://threadreaderapp.com/thread/1416483583053602816.html) | Por emoção, 20 sílabas rápidas, 10 fortes e 10 de fim de frase. Sorteia sem repetir a anterior, e fecha sempre com uma de fim. A emoção é: agudo ou grave, parado ou variando, devagar ou rápido |
| [animalese-godot](https://github.com/curefate/animalese-godot), MIT | Pronto para Godot. 32 sons gravados, e cada voz é uma tabela: tom, variação, velocidade e filtro. Sobe no `?` e muda no `!` |
| [Blipsmith](https://nbello.itch.io/blipsmith) | Gerador no navegador, sem custo. 26 vozes, inclusive monstro |
| Zelda | Voz por sexo, idade e tom: normal, bom ou mau |

**Usar:** a coluna `voz` aponta para uma tabela com `tom`, `variacao` e `velocidade`. Idoso, devagar e firme. Criança, rápida e aguda. Monstro, variando muito. Os valores se acertam ouvindo.

### Casas: voxel ou low poly (34)

- Há precedente para a ideia do dono: em Hytale, o mundo é de blocos, e os personagens são mais detalhados, para o rosto ter expressão ([análise](https://allthings.how/hytale-texture-packs-and-art-style-explained/)) **[R]**.
- Um artista de voxel recomenda o mesmo: personagem em voxel perde a silhueta, então melhor low poly ([Game Developer](https://www.gamedeveloper.com/design/voxel-art-reducing-the-greebles)) **[R]**.
- Sobre **construções**, ninguém compara. O que une os dois é a mesma luz, as mesmas cores e o mesmo tamanho de detalhe (dedução nossa).

### Testes com foto (27)

- Sem janela, a Godot não desenha, e por isso não tira foto. Há quem use um desenho por programa, sem placa de vídeo ([Decentraland](https://github.com/decentraland/godot-explorer/pull/3230)).
- [godot-ai-test](https://github.com/shohu/godot-ai-test) compara a foto nova com uma aprovada e aceita uma diferença pequena.

**Usar:** poucas fotos aprovadas, como a fila dos moradores, comparadas sozinhas. O Claude só olha a que mudou, e gasta menos.

### Cooperar sem irritar

| Princípio | Fonte | Nós |
|---|---|---|
| **O teste:** tirar um dos dois no meio. Se só fica mais lento, não é cooperação | [gamedesign.gg](https://gamedesign.gg/articles/co-op-game-design/) | A caixa grande passa: sozinho não ergue |
| Cada um não basta sozinho, e cada um sabe algo que o outro não sabe | o mesmo | Ainda todos sabem o mesmo |
| Companheiro forte demais estraga: vira só assistir | o mesmo | O jogador não é mais forte. Vale ao contrário também: o NPC não pode resolver tudo |
| **Combinar antes e fazer juntos** foi o preferido de 11 em 24 pessoas. Dar ordens, de 10: eficiente, mas o companheiro parece ferramenta. Sozinho, 3. O NPC fazer tudo, **nenhum** | [estudo de 2026](https://arxiv.org/pdf/2609.13727), em realidade virtual | Hoje só há ordens. Falta o NPC propor e combinar |
| Ajuda que parece troca perde o valor. A que parece sincera, ganha | [Polaris](https://polarisgamedesign.com/2022/kind-games-designing-for-prosocial-multiplayer/) | Guardar para as características |
| Fartura acaba com a necessidade do outro | Polaris | Guardar para quando houver recursos |
| O laço vem do toque e de precisar do outro. A teimosia encanta e também irrita | ICO e [The Last Guardian](https://gamedeveloper.com/game-platforms/how-i-the-last-guardian-i-sacrifices-gameplay-to-build-companionship) **[R]** | O NPC pode recusar, mas diz o motivo |

São opiniões de especialistas, e não medidas, fora o estudo.

## Corpo padrão no nosso estilo

**O problema:** os nossos modelos são uma casca só. Embaixo da roupa não há corpo. O autor do Vault diz que os faz com IA e depois limpa ([página](https://vault311.itch.io)), e por isso saem assim.

**Se formos por trocar partes, talvez não precise de corpo inteiro:** só de pele nas partes que aparecem. Os caminhos abaixo servem para os dois casos. Nenhum foi testado.

| Caminho | Como | A favor | Contra |
|---|---|---|---|
| **A. Gerar o corpo no mesmo estilo** | O texto de `personagens.md`, pedindo homem e mulher de camiseta justa e short lisos. Depois, as roupas, no mesmo corpo | É o caminho que o dono já desenhou. Corpo, pele e pintura nascem iguais à referência | Duas gerações não saem com a mesma proporção. Acertar a medida fica com o `fazer_pecas.mjs`, que já faz isso com pescoço e altura |
| **B. Completar os nossos** | Juntar a pele que já aparece em vários modelos e fechar o resto | Nenhuma ferramenta nova | Remendo, e só temos um homem |
| **C. Corpo neutro por dentro** | Uma malha pronta, moldada nas medidas da npc04 e pintada com a nossa pele. A cabeça e as roupas são as nossas | Homem e mulher com a mesma malha, boa para dobrar | O que aparecer, como braço e perna, pode destoar |

**Sugestão do Claude Code:** começar pelo B, só com braços, mãos e canelas da npc04, e trocar partes como no Morrowind. É o teste menor, e não depende de gerar nada. O que faltar vem do A.

**O que o Tripo grátis dá,** por um [teste independente](https://marcandrews.com/meshy-vs-tripo-2026-same-brief-tested-side-by-side/) de dezembro de 2026: 200 créditos, e cada modelo com imagem custa uns 40. Dá uns 5 modelos e até 15 downloads. Não entrega esqueleto, mas o nosso `dar_esqueleto.mjs` resolve. Os modelos ficam públicos.

**O Vault usa a nossa receita.** A página da [Straw Hat Farmer](https://vault311.itch.io/low-poly-straw-hat-farmer) diz que ela foi gerada no Tripo a partir de uma imagem. Tem 9.616 triângulos e 26 ossos. Na [loja](https://vault311.itch.io/), o autor diz que limpa e otimiza depois. Não achei qual versão do Tripo ele usa.

**Outros autores de graça,** procurados em 19/12/2026. Ninguém com homem adulto no nosso estilo foi achado. O julgamento é só pelo texto das páginas, e as listas por etiqueta do itch.io não abriram.

| Autor | O que tem | Para nós |
|---|---|---|
| [Vault](https://vault311.itch.io/) | 41 modelos, quase todos grátis. Temos 11. Faltam, entre outros: Village Innkeeper, Village Tailor, Ranch Cowgirl, Cowgirl in Denim Overalls, Cow Farmer, Striped Tee Girl e Winter Checkpoint Guard | **O melhor.** Mesmo estilo. Vários vêm sem esqueleto, e o `dar_esqueleto.mjs` resolve. Servem como guarda-roupa. Nenhum é dito homem |
| [kkyqr](https://kkyqr.itch.io/scitizia-people) | 55 pessoas, com homens e fazendeiro, uns 1.400 triângulos | Rosto de pixel, outro estilo |
| [The Wild Dodo](https://damindudesilva1gmailcom.itch.io/low-poly-male-and-female-models-free-low-poly-3d-model) | Homem e mulher simples | Outro estilo, já visto antes |
| [Munchkin](https://munchkin-jonesy.itch.io/characters-basics-free) | Fazendeiro e aldeão | Bonequinho fofo, outro estilo |
| Sketchfab, vários | Homens low poly com esqueleto | Nenhum se diz anime. Falta olhar as fotos |

**Além do Tripo,** pesquisado em 19/12/2026. Quase tudo vem de blogs de comparação ou dos próprios vendedores, e os preços divergem. Conferir no site antes de pagar.

| Programa | Custo | Para nós |
|---|---|---|
| Tripo | Pro, US$ 20 no mês | O mais citado em malha limpa. É o único que já provamos. Várias vistas, só pagando |
| Meshy | Pro, uns US$ 20 no mês | O rival direto. Uma conta dá uns 40 modelos com pintura por mês, contra uns 120 no Tripo ([fonte](https://www.3daistudio.com/3d-generator-ai-comparison-alternatives-guide/ai-3d-generator-pricing-compared)) |
| Rodin | Uns US$ 30 no mês | Bom para poucas peças muito detalhadas, e não para uma vila |
| Hunyuan3D, no PC | Grátis | A versão 2.0 aceita frente, costas e lados, e só faz a forma ([fonte](https://www.earngenix.com/workflows/hunyuan3d-image-to-3d-comfyui)). A forma da 2.1 pede uns 10 GB de placa, e a pintura, 21 ([fonte](https://forgepc.co.uk/versus/trellis-2-vs-hunyuan3d-2-1)). O PC do dono tem 12 GB. A nossa pintura pelo desenho cobre o que falta. A malha sai pesada, e teria de ser reduzida. O modelo de várias vistas tem uns 4,9 GB, fora o programa, e a forma usa uns 6 GB de placa ([fonte](https://vi3w.in/guides/run-hunyuan-3d-locally)) |
| TRELLIS.2, no PC | Grátis | Pede 24 GB de placa. Não cabe |

**Já fizeram com modelo de IA.** Um [relato de junho de 2026](https://www.top3d.ai/zh/learn/customizable-3d-character-web-app) monta, em um dia, um personagem do Tripo com roupa trocável:

1. Listar as peças antes de gerar: cabeça, corpo, roupas, sapatos, chapéu.
2. Gerar o corpo **com** a cabeça, para a proporção sair certa. Sem ela, a IA inventa pescoço e ombros. Depois, gerar a cabeça sozinha, com mais detalhe.
3. Cortar a cabeça do corpo e ligar a nova no Blender.
4. Gerar cada roupa separada e ajustar ao corpo à mão, uns 30 minutos para todas.
5. O corpo dentro da roupa às vezes falta, e é completado.
6. **Mostrar a perna ou a calça, nunca as duas.** É a mesma escola do Morrowind.

Outro [relato, de outubro de 2026](https://note.com/seal309midorin/n/n2b6a6581576d?hl=en), usa um assistente de IA para montar as peças no Blender e também gera cabeça, cabelo e roupa separados.

**Separar em peças:** o Tripo anuncia gerar já em partes (*Generate in Parts*) e fechar o buraco de cada parte (*Part Completion*) **[R]**. Não achei quem tenha testado com roupa. Existe uma versão aberta para rodar no PC, o [Hunyuan3D-Part](https://github.com/Tencent-Hunyuan/Hunyuan3D-Part). Não achei que placa de vídeo ela pede.

**Proporção:** guias de anime dão de 5 a 6 cabeças para jovens e de 6 a 8 para adultos, e discordam entre si ([exemplo](https://dattebayo.me/en/blog/anime-proportions-how-to-get-them-right)) **[F]**. As nossas 6 ficam dentro.

**Um modelo só para a vila toda:** guias de arte definem um corpo principal que todos os moradores seguem, e só depois os personagens especiais ([exemplo](https://kiwitrek.github.io/ArtBible/)). É a ideia do dono: padrão primeiro.

### Malhas prontas, só para o caminho C

Só o corpo escondido. Nada delas define o visual. Nenhuma foi baixada nem vista.

| Malha | Dados | Atenção |
|---|---|---|
| [Blender Studio](https://commons.wikimedia.org/wiki/Category:Human_Base_Meshes_(Blender)) | Homem e mulher estilizados, CC0. Mesmo número de faces nos dois, então a malha talvez seja a mesma (dedução nossa) | Sem cor, e parece não ter esqueleto |
| [Quaternius](https://quaternius.itch.io/universal-base-characters) | Homem e mulher, CC0, com esqueleto, 13 mil triângulos | 65 ossos, e o nosso tem 26 |
| [Sophix](https://sophixcg.itch.io/female-basemesh-game-dev-ready) | Homem e mulher com 1.333 pontos | Sem esqueleto nem cor. Licença informal |
| [MakeHuman](https://static.makehumancommunity.org) | Corpo por controles, CC0 | Precisa do Blender. Parte do site foi desligada em outubro de 2026 |

Vistos e deixados de lado, por terem outro estilo ou não servirem: VRoid, KayKit, Kenney, SEVENSSTARS7, OnlyHooks, The Wild Dodo, Triadlex, 3DDisco, WickedMoy, UMA, 100 Avatars.

### O que decidir antes, porque é caro mudar depois

De quem fez personagens em peças ([Cold Comfort](https://www.therookies.co/blog/modularity-and-zombie-transformation), [80.lv](https://80.lv/articles/breakdown-how-to-sculpt-and-texture-a-character-with-customisable-features)):

1. **Escala e proporção.** Tudo é feito em cima disso.
2. **A malha de pescoço, peito e braços.** A roupa copia essa malha para dobrar junto. Mudar depois quebra todas as roupas.
3. **O tamanho do crânio,** igual em todos, para chapéu e cabelo servirem.
4. **Onde cortar:** o braço é cortado depois da parte que dobra, para a manga esconder a emenda.
5. **Só depois** as deformações, como peso. Elas dependem da malha e a congelam.

Do MakeHuman ([como as roupas funcionam](https://static.makehumancommunity.org/assets/creatingassets/makeclothes/introduction.html)), ideias para copiar sem usar o programa:

- Cada ponto da roupa fica preso a três pontos do corpo. O corpo engorda, e a roupa vai junto.
- Cada roupa tem a lista dos pontos do corpo que some embaixo dela.
- Cada roupa tem uma altura de camada: roupa de baixo, roupa, casaco.

## Projetos públicos parecidos

Nenhum junta o que o nosso junta. Quase todos são pequenos e de uma pessoa só. Serve a **ideia**: vários não dizem se o código pode ser copiado.

| Projeto | O que aprender |
|---|---|
| [godot-npc-village](https://github.com/kirbycope/godot-npc-village), Godot 4.8 | Um esqueleto só. Um teste confere se toda roupa tem todos os ossos. Gesto que falta é feito por código |
| [The Village That Remembers](https://github.com/ollie81/THE-VILLAGE-THAT-REMEMBERS), Godot 4.3 | Cabeça e corpo separados. Rotina atrás de uma função só, `choose_activity(villager, hour)`. Fora da tela, não anima **[R]** |
| [npc-world-godot](https://github.com/tibitzu/npc-world-godot), Godot 4 | Uma rotina por arquivo, como nós. **O telhado some quando a câmera entra, e a sombra dele fica.** O jogador assume um morador, e ao soltar ele volta ao que fazia |
| [deepholm](https://github.com/sterium-ai/deepholm), Godot 4.7 | Um teste barra número fixo no código. Cada tabela é conferida ao abrir o jogo |
| [gnome_village](https://github.com/speakk/gnome_village_godot), Godot | Colônia feita de componentes: cada dado é uma peça (estoque, porta, planta, consumível), e o objeto é a soma delas |
| [Vyavastha](https://github.com/utsaaham/vyavastha), Godot 4.6 | Vila 3D. Quase tudo em um arquivo de 30 mil letras: é o que evitamos |
| [Unnamed Project 2026](https://github.com/jmart985/Unnamed-Project-2026), Godot 4.7 | A profissão é separada da ação do momento: dormir não faz perder o emprego |
| [Npc-Village](https://github.com/LJAguil/Npc-Village), Godot | Jogo de ajudar vizinhos. Só o começo |
| [godot-simulation-plugins](https://github.com/grgy078033/godot-simulation-plugins), Godot 4.7 | Rotina pelo relógio: diz o lugar e a atividade da hora |
| [Village Chan](https://villagechan.itch.io/village-chan-dev-title/devlog/744653/dev-log-3-task-system-pixel-art) | O pedido vai para o morador que está livre **[R]** |
| [Stardew Valley](https://stardewvalleywiki.com/Modding:Schedule_data) | A agenda de cada morador é uma linha de texto: hora, lugar, direção, animação e fala. Serve de modelo para a tarefa 13 |

## Movimento natural

### Overgrowth, por dentro

O dono jogou e gostou da fluidez. O [código é público](https://github.com/WolfireGames/overgrowth) (arquivo `Data/Scripts/aschar.as`), e um [resumo](https://techarthub.com/first-do-no-harm-to-the-gameplay/) explica a palestra. São 13 poses e camadas por cima, nesta ordem:

1. **Primeiro o controle responde.** O corpo obedece na hora, e a animação vem depois. Nunca o contrário.
2. A pessoa vira para onde anda: até 10 radianos por segundo, ou meia volta em um terço de segundo.
3. **Inclina com a velocidade e com a aceleração.** Arranca, o corpo vai à frente. Freia, vai para trás.
4. **Uma roda invisível** gira conforme a distância andada e escolhe a pose. O pé nunca patina.
5. Só 4 poses por jeito de andar: perna esticada e perna passando, de cada lado. O resto é curva suave entre elas.
6. Andar e correr se misturam pela velocidade.
7. Na corrida, o corpo quica, com um instante no ar.
8. Agachar é uma pose somada às outras, com mola.

**A conta da inclinação,** lida no código: alvo = velocidade × 0,5 + aceleração suavizada (guarda 95% do valor a cada quadro). A inclinação segue o alvo guardando 90% a cada quadro no chão e 95% no ar. Parado, o alvo é zero, e ela volta sozinha.

**Vida parada:** pisca a cada 1 a 5 segundos, muda o olhar a cada 0,8 a 2, e respira mais rápido depois de correr.

| O que reconstruiu a técnica | Números |
|---|---|
| [Little Polygon](https://blog.littlepolygon.com/posts/loco1/), em duas partes | Acelera em 0,5 s e freia em 0,25 s. A inclinação se acalma em 0,25 s. O quadril balança para os lados na metade do ritmo em que sobe e desce. O pé mira 0,15 s à frente e sobe rápido no começo do passo |
| [Projeto na Unity](https://github.com/wellwhy/anim_proc_gen) | Poses de um lado, espelhadas para o outro |

**O que serve para nós:** os itens 2, 3 e 8 e a vida parada funcionam **por cima** dos movimentos que já temos. O 4 já temos. O 5 é um caminho para criar jeitos de andar próprios, com 4 poses cada, em vez de procurar prontos.

### As técnicas, uma a uma

**Pessoa pequena na tela:** o que se lê é quadril, inclinação do tronco, balanço dos braços e da cabeça. Dedos e rosto somem. Na dúvida, exagerar a pose e encurtar a passagem (dedução nossa, a partir das fontes abaixo).

| Técnica | Números | Nós |
|---|---|---|
| O passo segue a **distância andada**, e não o relógio. Pessoa menor dá passos mais rápidos ([Veloren](https://github.com/veloren/veloren/blob/master/voxygen/anim/src/character/run.rs)) | | Temos |
| Andar e correr na mesma fase do passo ([Habr](https://habr.com/ru/articles/304042/), [GDQuest](https://github.com/gdquest-demos/godot-4-3d-third-person-controller)) | | Temos |
| **Inclinar na curva**: cabeça, peito e quadril, cada um um pouco (Veloren) | No máximo 0,2 rad, uns 11 graus | Temos (`Passo`) |
| **Olhar em volta, parado**: a cabeça muda de direção de tempos em tempos, e o peito acompanha (Veloren) | A cada 10 s, até 0,15 rad de lado e 0,07 para cima. Sentado, a cada 15 s. O peito gira 60% da cabeça | Temos (`Atencao`, `Olhar`) |
| **Antes de agir, uma pose diferente da de parado**: quadril mais baixo, peso em uma perna ([entrevista](https://www.animotionx.com/en/post/interview-jonathan-colin-readability-silhouette-and-gameplay-animation-secrets)) | Uns 0,1 s | Falta |
| **Segurar a pose, passar rápido** entre uma e outra (mesma entrevista) | | Vale ao escolher os movimentos |
| Começar cada pessoa em um ponto diferente da animação ([fórum](https://forum.godotengine.org/t/randomize-speed-and-starting-frame-of-animated-sprites/22081)) **[F]** | | Falta (57) |
| Olhar para quem fala: `LookAtModifier3D` | Definir limite de ângulo. Longe da câmera nem se nota | Temos (`Atencao`, `Olhar`) |
| Mão no objeto, na hora: `TwoBoneIK3D` com `LimitAngularVelocityModifier3D` ([Godot](https://godotengine.org/article/inverse-kinematics-returns-to-godot-4-6/)) | | Para a tarefa 40 |
| Pé certo em rampa e degrau: medir o passo de cada animação e mirar a próxima pegada ([tese, 2009](https://runevision.com/thesis/rune_skovbo_johansen_thesis.pdf)) | O quadril desce até nenhuma perna esticar demais | Só se o terreno deixar de ser plano |

Misturar movimentos de autores diferentes quebra o estilo **[R]**: em cada jeito, parado e andar do mesmo lugar.

**Consequência para os jeitos de se mexer (56):** inclinar, olhar em volta e pausar são números. Com a **mesma** animação de andar, cada pessoa pode ter o seu jeito sem baixar nada.


**O olhar, pesquisado em dezembro de 2026.** No código do Overgrowth ([aschar.as](https://github.com/WolfireGames/overgrowth/blob/main/Data/Scripts/aschar.as)), cada personagem tem um alvo para a cabeça e outro para o tronco, com quanto cada um obedece: `head_look` e `torso_look`. Os olhos têm alvo próprio. O que foi lido com certeza:
- Na conversa, a cabeça, o tronco e os olhos apontam para alvos escolhidos, cada um com a sua força.
- A visão é um cone na frente da cabeça. O que entra nele e não está escondido é "notado" pela pessoa.
- Num trecho que o Claude não conseguiu ler inteiro, os olhos trocam de alvo ao acaso a cada 0,8 a 2 segundos, e o tronco segue a cabeça em parte. **Não confirmado.**
- O arquivo tem 580 mil letras. Os números de limite e de suavidade não foram achados.

**Feito em dezembro de 2026:** as peças `Atencao` e `Olhar`, e os desenhos de conferência no F6.

**O que isso quer dizer, em linguagem simples:** gente olha antes de virar. A cabeça vai primeiro para onde a pessoa vai, para quem fala ou para o perigo; o peito acompanha um pouco, e o corpo vem depois. Parada, a pessoa olha em volta de vez em quando. Sem isso, o corpo parece um boneco que gira inteiro.

**Os desenhos de conferência** da foto que o dono trouxe ("Draw COM line", "Draw head look", "Draw jump trajectory"...) não estão no trecho lido do código. Pelos nomes: o centro de massa, para onde a cabeça olha, o caminho previsto do pulo, a puxada da mão e o alvo do cotovelo. Servem para ver, na tela, o que o código decidiu.

### O código do Overgrowth, lido em dezembro de 2026

O dono baixou o repositório para `_Arquivo/Pasta temporaria do OverGrowth`. O personagem está em `Data/Scripts/aschar.as`, a inteligência dos inimigos em `enemycontrol.as`, e o resto do motor em C++, em `Source`. Os scripts são em AngelScript, parecido com C. **Não dá para copiar o código**, porque ele depende do motor deles. Dá para copiar as ideias e os números. Os modelos e os movimentos não vêm junto, só o código. Os desenhos de conferência da foto do dono **não estão no repositório**: são de outro projeto, inspirado na palestra.

**O olhar** (`UpdateEyeLookTarget`, `UpdateHeadLook`, `DoHeadIK`, `DoChestIK`):
- Para onde olha, nesta ordem: um alvo forçado, como o inimigo ou o alvo de um arremesso; o jogador olha para onde a câmera olha; um NPC olha o que a "situação" diz; e, sem nada, uma direção ao acaso. Correndo, o jogador alterna entre o caminho e o alvo, num ritmo que soma duas ondas (`sin(t*3) + sin(t*2,3)`).
- **Olhadela ao acaso:** a cada 0,8 a 2 segundos, uma direção na metade da frente, misturada meio a meio com a frente, e um pouco para cima ou para baixo.
- **A cabeça não vira de uma vez:** é uma mola, com velocidade e freio. Um NPC parado tem a cabeça "preguiçosa": mola mole e muito freio. O jogador e quem luta viram rápido.
- **Limites:** a cabeça vira até 52° para o lado e 46° para cima ou para baixo, e o peito até 57°. A cabeça fica 11° inclinada para baixo, e um tremor mínimo, de 0,06°, evita que ela pareça parada demais.
- **Divisão:** o pescoço e a cabeça dividem a virada meio a meio. O peito divide a dele entre duas juntas da coluna, e os braços acompanham o peito.
- **Quando não olha:** durante cambalhotas e arremessos. Defendendo, olha menos. O peito só gira em pé, no chão.
- **Equilíbrio:** depois de virar a cabeça e o peito, o corpo todo é empurrado de lado, para o centro de massa não sair de cima dos pés.
- **Falando**, a cabeça balança de leve, com quatro ondas somadas, mais forte quanto mais a pessoa fala.
- Os olhos se mexem por deformação do rosto: olhar para a direita, a esquerda, para cima e para baixo.

**A luta** (`UpdateAttacking`, `UpdateHitReaction`):
- **O golpe tem três versões,** alta, média e baixa, e o jogo mistura as três pela altura do alvo. Aqui, quem leva o punho à altura do alvo é a `Investida`.
- **Ímã:** até o golpe acertar, quem ataca é puxado aos poucos para perto do alvo, 10% por quadro, se estiver a menos de um metro. E não fica em cima de quem caiu.
- **Reação:** a defesa escolhe o movimento pela altura do golpe e pelo lado de onde vem. Quem apanha tem reação leve ou forte conforme a defesa que ainda tem. A reação dura no máximo 0,6 s, e dá para sair dela depois de 0,1 s.
- **Câmera lenta no golpe final:** quando o último inimigo cai, o jogo fica a 10% da velocidade por 0,7 s.
- Quem cai vira boneco de pano, com a física puxando pelo golpe.

**A inteligência na luta** (`enemycontrol.as`), base para a tarefa 87:
- Cada inimigo sorteia o que fazer: defender, esperar e atacar, correr e atacar, ou provocar. Mais agressivo, ataca mais. O líder do grupo é um pouco mais agressivo.
- Esperando, fica a 1,5 a 3 m. Antes de atacar, espera 0 a 1,4 s ao acaso, para os inimigos não atacarem juntos.
- **Defesa:** o inimigo vê quanto falta para o golpe do outro chegar e defende na hora. Com pouca habilidade, defende 0,4 s atrasado. Em grupo, defende pior. Depois de apanhar no chão algumas vezes, defende mais.

**Caminhos:** um documento deles (`Docs/Markdown/Thoughts on How The AI Moves Around.md`) propõe ligar os dois lados de um obstáculo no mapa de caminhos. É o que a nossa `Passagem` já faz. Também propõe o NPC testar um pulo, se o caminho ficar mais curto.

**Penduras:** `ledgegrab.as` faz a pessoa se pendurar numa beirada e andar de lado, com as mãos e os pés presos à parede. Fica para o parkour avançado.

**Hitstop**, pesquisado em dezembro de 2026, por pedido do dono. É a parada dos dois lutadores no instante do acerto. Quem bate fica parado no quadro do golpe, e quem apanha, no primeiro quadro da reação, tremendo ([Smash Wiki](https://ssbwiki.com/Hitlag), [Sakurai](https://sourcegaming.info/2015/11/11/thoughts-on-hitstop-sakurais-famitsu-column-vol-490-1/)). Os dois param o mesmo tempo. Golpe leve, 2 a 4 quadros; médio, 5 a 8; mais de 20 parece defeito ([Game Juice](https://gamejuice.pages.dev/articles/hit-stop-frame-trick)). Em jogos de luta, 9 a 13 quadros. Parar o jogo inteiro também para os efeitos, então o melhor é parar só os dois ([Uhiyama Lab, Godot](https://uhiyama-lab.com/en/notes/godot/hit-feedback-hitstop/)). Os jogos de hoje preferem o hitstop ao tremor de câmera, como notou o dono. A palestra do Skullgirls na GDC 2014 diz que não se faz jogo de luta sem ele.
### Velocidades: gente de verdade, jogos e animação (dezembro de 2026)

Pesquisado para a tarefa 104. Os números do Vila estão no fim.

**Gente de verdade, em m/s**

| O que | Velocidade | Fonte |
|---|---|---|
| Andar, no passo que a pessoa escolhe | 1,1 a 1,5 (estudos diferentes: [1,12](https://pmc.ncbi.nlm.nih.gov/articles/PMC10884095/table/T1), 1,32, [1,51 em jovens](https://pmc.ncbi.nlm.nih.gov/articles/PMC3756042)) | estudos de marcha |
| Andar devagar, normal e rápido | 0,94 / 1,32 / 1,77, com 96 / 112 / 126 passos por minuto e passos de 0,59 / 0,71 / 0,84 m | [estudo de cadência](https://pmc.ncbi.nlm.nih.gov/articles/PMC6029645) [R] |
| Andar de costas: devagar, normal e rápido | 0,43 / **0,92** / 1,68 | [ISBS 2005](https://ojs.ub.uni-konstanz.de/cpa/article/view/1194/1081) [R] |
| Passo de lado longo, jovens | **0,84** de pico (não diz se foi no passo escolhido) | [tabela de estudo](https://pmc.ncbi.nlm.nih.gov/articles/PMC4362666/table/T2) [R] |
| Trote leve / corredor de distância / velocista | 2,7 / 4,5 / 11,2 | [theodox](https://theodox.github.io/pages/pub/one_foot_in_front) |
| Passo de boxe | Não achamos medida em m/s. O passo de lado de boxe é empurrado: o pé do lado vai primeiro e o outro acompanha | [glossário](https://graphsearch.epfl.ch/fr/concept/3537648) [R] |

**Como a gente acelera:** até o passo escolhido, mais a cadência (passos por minuto); depois, mais a passada. O artigo do theodox diz que a passada pesa mais que a cadência: um andar rápido cobre 2,5 vezes o chão de um calmo, com só 33% mais passos. Regra de bolso: passada (dois passos) ≈ 83% da altura.

**Jogos, em m/s**

| Jogo ou sistema | Andar | Correr | Fonte |
|---|---|---|---|
| ALS (Unreal) | 1,5 | 3,5 (disparar 6) | código, `pesquisa2.md` L3 |
| Sugestão de um vendedor de mocap para a Unreal 5 | 1,5 | 4 (disparar 6) | [mocaponline](https://mocaponline.com/blogs/mocap-news/run-cycle-animation) [F] |
| Dead by Daylight | 2,26 | 4,0 | [wiki](https://deadbydaylight.wiki.gg/wiki/Speed) [F] |
| World of Warcraft | 2,3 | 6,4 | [wiki](https://warcraft.wiki.gg/wiki/Running) [F] |
| Max Payne / Halo / God of War | | 5,5 / 6,9 / 7,5 | theodox |

Jogos de ação correm mais rápido que gente; jogos lentos e de terror ficam perto de 3 a 4 [F].

**De lado e de costas nos jogos:** é comum serem mais lentos que para a frente. Num jogo clássico ([GuildWiki](https://guildwiki.gamepedia.com/Movement_speed) [F]), de lado é 3/4 da frente e de costas é 2/3. Na Unreal, a prática é uma velocidade máxima por rumo, misturada entre os rumos, e não deixar correr de lado nem de costas ([fórum](https://forums.unrealengine.com/t/implementing-speed-decrease-if-character-strafe-left-right-backwards-how-you-do-this/103318) [F]).

**Acelerar a animação:** ninguém dá um limite em número. O consenso:
- Só mudar o ritmo é o jeito simples e "irreal" (theodox).
- O certo é ter movimentos gravados em várias velocidades e misturar; ou mudar o tamanho da passada (Stride Warping da Unreal, onde 1 é normal e 0,5 é meia passada: [manual](https://dev.epicgames.com/documentation/unreal-engine/pose-warping-in-unreal-engine)); e manter o ritmo perto de 1 ([fórum](https://forums.unrealengine.com/t/walking-animation-creates-tiny-steps-at-low-speeds-at-normal-speeds-works-fine/415728) [F]).
- O Lyra, da Epic, junta ritmo, passada e travar o pé ([blog da Epic](https://www.unrealengine.com/tech-blog/adapting-lyra-animation-to-your-ue5-game)).
- O ALS limita o ritmo entre 0 e 3, mas encurta a passada antes de acelerar.
- Correr com mais de 260 passos por minuto parece ridículo; para ir mais rápido, mais tempo no ar e passada mais longa (theodox).

**Para o Vila (números medidos em `mulher_p2`, dezembro de 2026):**

| Movimento | Gravado | No jogo, na época | Gente de verdade |
|---|---|---|---|
| Andar | 1,13 | 1,5 | 1,3 a 1,5 |
| Correr | 2,7 | 3,4 | trote 2,7; corrida 4,5 |
| De costas | 1,23 | 1,5 | 0,9 |
| De lado | 0,54 | 1,5 (npc29: 0,7) | até 0,84 |
| Guarda | 0,2 a 0,65 | 1,3 (npc29: 0,25 a 0,85) | sem medida |

## Mixamo

**Não achei uma lista dos "melhores".** Os nomes abaixo vêm de um [catálogo com descrições](https://github.com/pink-pig-djw/mixamoLibrary) **[F]**. A escolha e a ordem são do Claude Code, e quem decide é o dono, vendo no site.

| Jeito | Parado | Andar |
|---|---|---|
| Comum | `Breathing Idle` (já temos), `Idle - Weight Shift` | `Walking`, `Standard Walk` |
| Mulher | `Idle - Female` | `Female Walk` |
| Idoso | `Old Man Idle` | `Old Man Walk` |
| Alegre | `Happy Idle` | `Happy Walk` |
| Triste | `Sad Idle` | `Sad Walk` |

| Para todos | Nomes |
|---|---|
| Sentar | `Stand To Sit`, `Sitting Idle`, `Sit To Stand`, `Sitting Talking` |
| Pular | `Jump` |
| Correr | `Jogging`, `Running` |
| Parado de vez em quando | `Looking Around`, `Bored` |
| Conversa | `Talking`, `Waving`, `Head Nod Yes`, `Shaking Head No`, `Pointing` |
| Caixa | `Picking Up`, `Putting Down` |

### O que já baixamos

A lista, com o que é cada um, está em `assets.md`. No site há também o **Farming Pack**, com 25 movimentos de uma vez.

**O que se mediu nos braços.** 100% é a distância do meio do corpo ao ombro. Mão perto de zero cruza o peito.

| Movimento | Cotovelo abre até | A mão chega a |
|---|---|---|
| `Walk_Loop`, do Quaternius, o andar da época | 156% | 156% |
| `Female Walk` | 186% | 177% |
| `Treadmill Running`, o correr da época | 238% | 51% |
| `Slow Run` | 222% | 116% |
| `Run Forward`, que passa do limite do corpo | 218% | 126% |
| `Standard Run` | 236% | 114% |
| `Jogging` | 183% | 52% |

**Overdrive zero não traz dado novo.** A mesma corrida passou de 19 para 36 quadros, e os ossos diferem 0,4 grau em média: o site só preenche o meio. O que ajuda a achar defeito é filmar o nosso jogo devagar.

**Como baixar** ([guia 1](https://afk.ai/guides/maximo-animation-mixamo-guide), [guia 2](https://www.gojo.blog/mixamo-guide/)):

- FBX Binary, 30 fps, Keyframe Reduction `none`, Without Skin.
- `In Place` marcado em andar e correr.
- Cada movimento em uma pasta com o assunto. Em outra velocidade, ganha número ou adjetivo. Em câmera lenta, vai para a pasta `01`.
- `Character Arm-Space` um pouco maior, se a mão entrar no corpo.
- `Overdrive` muda a velocidade: deixar no meio.

## Outras fontes de movimento, grátis

- **Quaternius:** os pacotes que já temos trazem coisas sem uso: `Walk_Formal_Loop`, `Idle_Talking_Loop`, `Idle_FoldArms_Loop`, `Sitting_Enter`, `Sitting_Exit`, `Sitting_Talking_Loop`, `PickUp_Table`, `Farm_Harvest`, `Farm_PlantSeed`, `Farm_Watering`, `TreeChopping_Loop`, `Fixing_Kneeling`. O [primeiro pacote](https://quaternius.itch.io/universal-animation-library) ganhou a versão 3.0 em junho de 2026. Conferir se a nossa é a nova.
- **[Open Animation Libraries](https://github.com/catprisbrey/Godot4-OpenAnimationLibraries):** bibliotecas já prontas para a Godot, usadas por muita gente. Pedem o esqueleto padrão da Godot, e o nosso tem outros nomes de osso.
- **[Mesh2Motion](https://mesh2motion.org):** mais de 170, CC0, em GLB ou FBX. Parte é do Quaternius.
- **[Cinevva](https://cinevva.itch.io/animations):** 260, CC0, do Quaternius e do MakeHuman.

## Corpo que aceita qualquer movimento (21/12/2026)

A pergunta do dono: todo movimento novo, do Mixamo ou de outro lugar, vai chegar deformado e pedir conserto? **Não.** A indústria separa o problema em três camadas, e cada uma tem ferramenta pronta. As duas fotos do dono, com o ombro murcho num soco, são da camada 1.

**Como fazemos hoje (lido no código):** o `dar_esqueleto.mjs` prende cada ponto da pele aos ossos do ponto mais próximo no corpo doador, e depois aplica regras feitas à mão: "o lado do peito não pode seguir o braço, senão o ombro afunda", "o cotovelo dobra só perto da junta". Os movimentos prontos passam por uma adaptação nossa, o `animacoes_prontas.mjs`, que gira cada osso para a direção do original. Cada defeito novo vira mais uma regra.

### Camada 1: como a pele segue os ossos

| Jeito | O que é | Para nós |
|---|---|---|
| **Copiar do doador com "preenchimento"** | Estudo da Epic Games, SIGGRAPH Asia 2023 ([página](https://www.dgp.toronto.edu/~rinat/projects/RobustSkinWeightsTransfer/index.html)). Copia só onde a cópia é segura e calcula o resto pela vizinhança. Resolve justamente axila, entre as pernas e peito, onde o "ponto mais próximo" é do tronco e devia ser do braço. [Código](https://github.com/rin-23/RobustSkinWeightsTransferCode) livre (MIT), em Python. Há um complemento do Blender que usa a mesma ideia ([80.lv](https://80.lv/articles/grab-this-one-click-blender-tool-for-effortless-weight-transfers)) | **O mais direto.** Troca o nosso "ponto mais próximo" pelo método certo, sem mudar o resto da receita. O artigo em PDF não abriu: os detalhes ainda não foram lidos |
| **Programa que monta esqueleto e pele** | AccuRIG, da Reallusion: grátis com conta, o mais elogiado para ombros em humanos, espera A-pose e sai em FBX ([teste de 2026](https://www.strayspark.studio/blog/ai-auto-rigging-showdown-2026-tripo-meshy-cascadeur-mixamo)) **[F]**. O do Tripo afunda o ombro ao levantar o braço, no mesmo teste. UniRig, código aberto do Tripo e de Tsinghua ([GitHub](https://github.com/VAST-AI-Research/UniRig)), feito para qualquer bicho, não só gente | Alternativa, se o método acima não bastar. Passo manual para o dono, fora da nossa receita |
| **Ossos de ajuda e torção** | Um osso a mais no ombro e no braço, que gira menos, espalha a dobra ([fórum](https://polycount.com/discussion/125656/problem-rigging-skinning-arm-shoulder-in-3d-s-max)) **[F]**. A Godot 4.5 e 4.6 já fazem isso sozinhas: `CopyTransformModifier3D` e `BoneTwistDisperser3D` ([4.6](https://godotengine.org/article/inverse-kinematics-returns-to-godot-4-6/)) | Depois da pele certa, para o que sobrar no ombro e no antebraço |
| **Forma corretiva** | O corpo ganha uma forma "certa" para o braço levantado, que entra conforme o ângulo ([exemplo](https://github.com/crspytopgn/openlinks2003/pull/253)) **[F]** | Último recurso: dá trabalho por pose |
| Pele por quatérnio duplo | Guarda o volume na torção, mas incha o lado de fora ([Kavan, 2008](https://users.cs.utah.edu/~ladislav/kavan08geometric/kavan08geometric.pdf)). A Godot não tem; só uma [demonstração](https://godotengine.org/asset-library/asset/2062) com shader | Não vale agora |

### Camada 2: levar o movimento de um esqueleto para outro

- **A Godot já faz isso**, na importação: `BoneMap` e `SkeletonProfileHumanoid` ([manual](https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/retargeting_3d_skeletons.html)). O manual diz: modelo em A-pose pede `Fix Silhouette`, e `Normalize Position Tracks` acerta a altura do quadril, o que evita pé escorregando entre corpos de alturas diferentes.
- **O manual, lido inteiro:** a pose de referência é T-pose, de frente para +Z, com +Y do osso pai para o filho. `Overwrite Axis` é "a opção mais importante" para dividir movimentos, mas estraga modelos cuja pose de descanso importa. Para esses, o manual indica adaptar durante o jogo (`RetargetModifier3D`). `Unimportant Positions` desligado pode mudar o corpo. `Fix Silhouette` pode errar o pé conforme o salto; dá para excluir ossos dele.
- **A causa mais comum de braço torto** é a pose de descanso diferente entre os dois esqueletos. O Mixamo é em T-pose; a nossa é A-pose.
- **Um caso igual ao nosso,** em Godot ([CraterBowl #388](https://github.com/bpenwell/CraterBowl/issues/388)): Mixamo para o esqueleto da Universal Animation Library. Erro máximo de 0,2°, mas os dedos afundam até 17 cm no chão quando a mão apoia, porque os braços têm outro tamanho. A solução deles: a camada 3. Aviso deles: `Fix Silhouette` torceu o tronco em 90°.
- **Estúdios:** um esqueleto só para todos e, para as proporções diferentes, metas nas mãos e nos pés (Mortal Rite, Proletariat). Ver "Para o dono ver com calma".

### Camada 3: tocar o mundo

- **Na Godot 4.6, a cinemática inversa voltou** ([anúncio](https://godotengine.org/releases/4.6/)): `TwoBoneIK3D` para pernas e braços, e mais 18 peças que mudam ossos depois da animação.
- **Pé no chão:** um raio para baixo de cada pé e um `TwoBoneIK3D` por perna, rodando no `_physics_process` ([guia](https://www.strayspark.studio/blog/godot-46-inverse-kinematics-procedural-animation)) **[F]**. A ordem das peças importa.
- **Mão em objeto e parede:** um raio do ombro até onde a mão quer ir; se bate, a mão para antes. Ninguém publicou isto pronto na Godot.
- **O corpo inteiro** não atravessa parede pela cápsula, com `move_and_slide`. Braço e perna, só pela cinemática inversa.

### Movimentos novos, grátis

- **[KinemIQ](https://kinemiq.app/free-game-animations/):** o catálogo do site tem 537 movimentos. Baixar os grátis não gasta as 5 exportações do mês da conta do dono. **Usam o mesmo esqueleto da Universal Animation Library**, com os mesmos nomes de osso: entram na nossa receita como os do Quaternius. Os 276 de captura de gente, grátis, já estão em `_Arquivo/Biblioteca de animacoes/05 - KinemIQ mocap (ACCAD e 100STYLE)`, com o `catalog.json` e as licenças no `LEIA-ME.txt`. São 165 de andar, 44 parados, 37 golpes, 18 de mulher, e do 100STYLE 97 jeitos de andar, cada um para a frente, de lado e de costas (bravo, bêbado, mãos no bolso, braços cruzados, mancando...). Os do Quaternius do site são os que já temos.
- **[Universal Animation Library 2](https://quaternius.itch.io/universal-animation-library-2):** a continuação da que já usamos, CC0.
- **[Universal Base Characters](https://quaternius.com/packs/universalbasecharacters.html):** já em `_Arquivo/Biblioteca de animacoes/04`. A versão grátis traz só o corpo "Superhero", mulher e homem, em glTF: 65 ossos, os mesmos da biblioteca, **sem ossos de torção** e sem formas corretivas, 15 mil triângulos. Não é o nosso estilo. Serve de doador de pele feita por artista, nesse esqueleto.

### O que isso muda para nós

1. **Medir antes:** um teste que roda todos os movimentos da npc26 e lista o pior primeiro (ombro murcho, pé no chão, mão dentro de objeto).
2. **Camada 1:** trocar o "ponto mais próximo" do `dar_esqueleto.mjs` pela cópia com preenchimento, e tirar as regras feitas à mão que ficarem sem uso.
3. **Camada 3:** pés no chão com `TwoBoneIK3D`. Vale para todos os movimentos de uma vez.
4. **Camada 2:** comparar a nossa adaptação com a da Godot, no mesmo teste.

Cada passo se confere pelo número do teste 1, e não pelo olho do dono.

## Movimentos e parkour (22/12/2026)

### Por que um salto de cerca parece falso

Conferir nesta ordem. As causas são das fontes; a ordem é do Claude Code.

1. **Perde o embalo.** O salto rápido apoia uma mão só, passa as pernas de lado e quase não interrompe a corrida ([Mocap Online](https://mocaponline.com/blogs/mocap-news/parkour-animation-games-guide)). A freada e uma perna depois da outra é a queixa de jogadores em outro jogo ([Bohemia](https://feedback.bistudio.com/T96108)).
2. **O apoio escorrega.** A mão na cerca e o pé do impulso ficam presos no lugar enquanto tocam.
3. **Um movimento só para tudo.** Altura, largura e velocidade diferentes pedem ajuste do caminho do corpo, e não esticar a animação inteira ([Gears of War 4](https://history.siggraph.org/wp-content/uploads/2022/09/2017-Talks-Bollo_High-Performance-Animation-in-Gears-of-War-4.pdf)). Andando e correndo deviam ser dois saltos.
4. **A volta ao passo.** Se a corrida recomeça com o pé trocado, o passo falha (a mesma palestra).

### Movimentos para experimentar

| Grupo | Já baixado, sem uso (Quaternius) | Falta achar ou fazer |
|---|---|---|
| Descanso e conversa | `Sitting_Enter`, `Sitting_Exit`, `Sitting_Talking_Loop`, `Idle_Talking_Loop`, `Idle_FoldArms_Loop` | sentar no chão, encostar na parede |
| Trabalho | `PickUp_Table`, `Farm_Harvest`, `Farm_PlantSeed`, `Farm_Watering`, `TreeChopping_Loop`, `Fixing_Kneeling`, `Consume`; varrer e martelar, na Kalungis (ver "Aumentar os movimentos") | |
| Luz | `Idle_Torch_Loop`, `Idle_Lantern_Loop` | andar com tocha |
| Combate | `OverhandThrow`, `Sword_Block`, `Sword_Dash`, `Shield_OneShot` | empurrão, tropeço, cambalear ferido |
| Deslocamento | os jeitos de andar do 100STYLE (KinemIQ): mancando, mãos no bolso | virar no lugar, arrancar e frear, deslizar agachado, rolar ao cair do alto, pendurar na beirada, equilibrar em viga, engatinhar |
| Em dupla | | dar pezinho, ajudar a levantar, amparar, entregar na mão |

Os pacotes vendidos juntam quase sempre os mesmos: arrancar, frear, virar no lugar, pular obstáculo, subir, pendurar, deslizar e rolar ao cair ([Unity](https://assetstore.unity.com/packages/3d/animations/locomotion-anim-bundle-pack-282989), [Fab](https://www.fab.com/listings/a821a0ae-bbe7-4ee5-a29e-eeca36b01540)). Não achei a lista de movimentos de jogos de vila como Zelda ou Stardew.

### Resposta aos comandos

Só o começo, para a 155. A pesquisa funda é a 156.

- Toque guardado precisa de prazo curto, e o mais novo substitui o antigo ([explicação](https://medium.com/@yosispring/input-buffering-action-canceling-and-also-forbidden-knowledge-47a3f8a95151)).
- Golpe sem trecho que se possa interromper deixa a luta dura. O comum é liberar esquiva e outro golpe logo depois do acerto ([Bugnet](https://bugnet.io/blog/how-to-fix-attack-canceling-feeling-unresponsive)).
- Parada no impacto: 30 a 50 ms no golpe leve e 60 a 100 no forte, segundo um texto só **[R]**. As nossas vão de 60 a 140.

### Arremesso

A curva da mira se desenha simulando a queda passo a passo, com a mesma gravidade ([fórum da Godot](https://forum.godotengine.org/t/need-help-predicting-trajectory/139526)). Depois de rebater, a previsão não vale. Dano por peso e velocidade: não achei fonte.

## Combate: a pesquisa funda (tarefa 156, 22/12/2026)

**Já aplicada, na 157 e na 178:** os itens 1 a 9 da ordem abaixo estão no jogo, e as três perguntas viraram regras provisórias, que se ligam e desligam. O que vale hoje está no `regras_do_jogo.md`, "Combate", e em `dados/combate.json`. Falta o som. O "nosso" daqui é o de antes.

Não repete os achados A1 a A16 do `pesquisa2.md`, a luta do Overgrowth nem o hitstop, que estão mais acima. **[S]** é sugestão do Claude: não veio de fonte. "Nosso" é medido por conta, pela duração dos movimentos e por `golpes.json`, sem rodar o jogo: confirmar nos bonecos da 125.

### O que mais importa

1. **O primeiro soco é o mais lento da sequência,** e é ele que o jogador sente. Leva 0,43 s para acertar, e os seguintes, de 0,27 a 0,34. No Veloren, golpe comum acerta em 0,15 a 0,25 s.
2. **Quem apanha não tem como sair.** O balanço dura uns 0,9 s, e o próximo soco chega em 0,3. Como a sequência termina derrubando, o primeiro acerto vale os quatro. Com NPC que revida, isso vale contra o jogador também.
3. **Quem cai fica fora da luta uns 6 s.** O nocaute mais longo do Veloren dura 3.
4. **O golpe vai no mais perto, e não em quem o jogador quer.** Com um inimigo só, não se nota. Com três, erra.

### 1. Os nossos tempos ao lado dos de outros

| | Nosso | Outros | Fonte |
|---|---|---|---|
| Golpe comum, até acertar | Curto 0,43 s. Direto 0,27. Gancho 0,31. Gancho de baixo 0,34 | 0,15 a 0,25 s | Veloren, espada e machado: preparo de 0,10 a 0,20, e acerto no meio do golpe |
| Golpe comum, inteiro | 0,79 a 1,17 s, mas emenda no acerto | 0,3 a 0,4 s | Veloren |
| Golpe forte, até acertar | Soco 0,76 s. Chute 0,85. Espada de cima 0,67 | Até 1 s de carga, à escolha do jogador | Veloren, `heavy_slam` |
| Espada comum | 0,26 e 0,32 s | 0,15 a 0,25 s | Veloren |
| Balançar | 0,9 s, sem saída | 0,4 s o leve, 0,7 o médio, 1,5 o pesado | Veloren, `poise.rs` |
| | | No máximo 0,6 s, com saída em 0,1 | Overgrowth |
| No chão, até levantar | 2,2 caindo, 1 parado, 2,9 levantando: uns 6 s | 3 s | Veloren |
| Esquiva | 0,8 s, imune do começo ao fim, sem poder interromper | 0,05 de preparo, 0,36 andando, 0,125 de volta | Veloren, rolamento |

O golpe de mão vazia do Veloren acerta na hora e demora 0,9 s para voltar: rápido para sair, caro para errar.

### 2. Resposta e cancelamento

- **Dois jeitos de aceitar o botão,** e um bom jogo usa os dois: guardar o pedido até a janela abrir, ou obedecer na hora, se ela já está aberta. O pedido guardado pode ser trocado por outro. **Já temos os dois** ([designer do God of War](https://www.gamedeveloper.com/game-platforms/combat-canceled-i-god-of-war-i-action-game-design)).
- **Antes do acerto, os jogos se dividem** (mesma fonte):

| Jogo | Antes do acerto | Para quem |
|---|---|---|
| Ninja Gaiden | Nada interrompe | Quem quer aprender o sistema |
| God of War | Defesa, esquiva e pulo interrompem quase todo golpe comum. Andar, só depois do acerto. Os golpes mais fortes, nada interrompe | Quem quer que o jogo faça o que ele espera |

- Hoje somos o Ninja Gaiden. **[S]** O do God of War combina mais: o combate não é o único foco, o jogador não é forte, e defender a tempo é cooperar. **Muda uma regra escrita:** pergunta 1.
- **[S] O soco curto:** aumentar o `ritmo` de 1,3 para uns 2,0 dá 0,28 s. Se ficar feio, cortar o começo parado do movimento, como o `trim` do A2.

### 3. Mira: em quem o golpe vai

- **O que os outros fazem** ([motor Ravenwhisp, passo a passo](https://ravenwhisp.github.io/Ravenwhisp/blog/implementing-directional-target-selection-for-player-combat)): tiram os mortos e os longe, tiram quem está fora de um cone na direção pedida, e dão nota aos que sobram. **A direção pesa mais que a distância.** O alvo só troca se o novo for claramente melhor.
- Uma nota pronta e simples: ângulo vezes distância, e ganha a menor ([Edward McNeill](https://www.gamedeveloper.com/design/selecting-by-weighted-angle)).
- **Pegar o inimigo sem travar a mira** é um dos truques que o designer do Nier Automata cita ([quatro designers](https://www.gamesradar.com/four-veteran-combat-designers-on-how-to-make-a-battle-system-memorable)).
- **[S] Para nós:** `_na_frente` ganha a direção que o jogador aperta.
  - Com direção: a nota acima, em um cone de 120°.
  - Sem direção: continua em quem já estava encarando, enquanto ele estiver a até 4 m e de pé. Hoje troca sozinho quando outro chega mais perto.
  - Vale igual para o NPC, com a direção do alvo dele.

### 4. Distância

- O nosso passo até o alvo e o empurrão já fazem o que o Overgrowth faz com o ímã.
- **[S]** Conferir se o empurrão não tira o alvo do alcance do próximo soco: os quatro empurram de 1,5 a 1,6 m/s, e cada um tem o seu `alcance`. O teste é acertar os quatro em um boneco, com ele encostado na parede e solto.
- **[S]** Golpe que não alcança ninguém deve custar mais para voltar que golpe que acerta. É o que dá sentido à distância. Hoje os dois soltam no mesmo tempo.

### 5. Reação de quem apanha

- **A reação cresce com o golpe.** No Smash, o tempo preso é calculado pela força do empurrão ([Smash Wiki](https://ssbwiki.com/Hitstun)). No Veloren são quatro degraus. Aqui, soco fraco e forte balançam igual.
- **Sempre existe uma saída.** No Overgrowth, sai em 0,1 s. No Veloren, há um tempo depois do atordoamento em que não se soma outro.
- **[S] Para nós, sem barra nova:**
  - O balanço ganha `solta`, como os golpes: 0,35 s no soco comum, 0,5 no gancho. Depois disso, dá para defender ou esquivar, e ainda não para bater. O movimento continua até o fim, se a pessoa não fizer nada.
  - Levantar mais rápido na luta: 3 s ao todo. Os movimentos são longos: subir `RITMO_DE_LEVANTAR`, e deixar defender ou rolar no fim.
  - 0,5 s sem poder ser acertada ao ficar em pé, para não cair de novo na hora.

### 6. Peso do golpe

Já temos parada, tremor, empurrão, lascas e punho que encosta. O que falta, na ordem do que rende mais:

1. **Som.** Não há nenhum citado nas regras do combate. Um som para cada resultado (acertou, defendeu, errou) diz o que houve sem olhar números, e tem de sair no mesmo instante do contato. Camadas: estalo agudo, corpo, grave. O grave dá o peso ([eXputer](https://exputer.com/features/what-makes-combat-hits-feel-heavy-action-games/)). Precisa de arquivos: o dono decide.
2. **Contraste.** Se todo golpe pesa, nenhum pesa. As paradas vão de 0,07 a 0,14 s: o soco curto pode cair para 0,05 **[S]**.
3. **O impacto é desenhado depois.** No Sifu, os atores não se batem, e os animadores acrescentam o impacto na captura ([GamesRadar](https://www.gamesradar.com/sifu-developers-talk-about-its-160-moves-each-was-designed-for-a-particular-situation)). É o que o `golpe_no_alvo` da npc41 faz.

### 7. Defesa, esquiva e desequilíbrio

- **Defender não pode ser a resposta para tudo.** No Sifu, defender enche rápido a barra de estrutura, e quem enche fica aberto. Esquivar abre espaço, e aparar desequilibra o outro ([PlayStation Blog](https://blog.playstation.com/2021/11/18/how-sifus-kung-fu-combat-works/)). Cada ataque tem uma defesa que não serve, e assim nenhuma basta ([análise](https://steventus.substack.com/p/deep-design-dive-sifu)).
- **Hoje a nossa defesa é de graça e segura tudo pela frente.** Contra bonecos, não importa. Contra NPC que revida, ficar defendendo ganha.
- **[S] O mais barato, sem barra:** golpe forte e chute quebram a defesa: não ferem, mas balançam quem defendia. Pergunta 2.
- **Barra de desequilíbrio** continua no avançado. Quando vier, copiar uma ideia do Sifu: a do jogador esvazia depressa e a do inimigo devagar, para dar para trocar de alvo sem perder o que se fez.
- **Esquiva: a direção é a graça.** Imune por pouco tempo, quem esquiva contra o golpe passa, e quem foge na mesma direção é alcançado ([Critpoints](https://critpoints.net/2017/07/25/how-iframes-augment-dodge-rolls/)). A nossa só vai para trás e é imune os 0,8 s inteiros.
- **[S]** Imune só nos primeiros 0,35 s, e `solta` em 0,45 s, como o `rolar` já tem. Esquivar para os lados: pergunta 3.

### 8. Muitos contra um, para a 87

- **Todos os quatro designers da mesma matéria usam truques escondidos,** e dois se repetem: limitar quantos atacam ao mesmo tempo, e segurar o ataque de quem está fora da tela. O de Valhalla cuida também da posição e da hora de cada um.
- **No Sifu,** quase sempre um só ataca por vez. Dois, quando o jogador se encosta na parede. O golpe do inimigo é curto e bem marcado.
- **O jeito de fazer,** do Kingdoms of Amalur: cada golpe tem um peso, e a soma dos que miram alguém não passa da capacidade dele. Quem espera fica em lugares em volta, em círculo ([livro Game AI Pro, capítulo 28](http://www.gameaipro.com/GameAIPro/GameAIPro_Chapter28_Beyond_the_Kung-Fu_Circle_A_Flexible_System_for_Managing_NPC_Attacks.pdf)) **[R]**.
- **[S] Para nós é melhor ainda,** porque o jogador não é especial: a capacidade é de **cada pessoa**, e vale para o NPC cercado também. Um número em `npcs.json`: o ferreiro aguenta dois, a criança, zero.

### 9. O que a câmera de cima muda

- **Vista de cima, a distância é fácil de ver e a altura é difícil.** Soco alto e baixo quase não se distinguem. O que diz o golpe é o braço abrindo para o lado e o tronco girando **[S]**. Conferir as poses de preparo dos quatro socos na câmera do jogo.
- **Para onde a pessoa está virada tem de importar.** Uma crítica ao Hades 2 diz que ele ficou pior de ler que o primeiro porque os golpes rápidos pegam em volta toda do chefe e o seguem: só a distância conta. O ritmo bom era entrar, bater e sair ([nex-3](https://nex-3.com/blog/hades-ii-has-a-legibility-problem/)). É opinião de uma pessoa.
- **Mostrar quem é o alvo.** Um jogo com câmera como a nossa, Lunarium, pôs contorno e sinal no inimigo em foco, para dar para ler a luta ([80.lv](https://80.lv/articles/how-lunarium-blends-hand-painted-2d-art-with-3d-environments)) **[R]**. **[S]** Um anel fino no chão, só em guarda.
- **O cenário tapa.** Lutar atrás da casa depende da 32.
- **Aviso do golpe:** contra o jogador, o preparo do NPC tem de ser mais longo que o do jogador. **[S]** Usar os mesmos golpes com `ritmo` menor para o NPC, uns 0,5 s até acertar, e um lutador experiente mais rápido.

### A fila de golpes, e a janela do botão (22/12/2026)

O dono viu dois chutes saírem de dois toques rápidos. Causa: o pedido valia 0,45 s em qualquer ponto do golpe.

- **O padrão:** cada golpe tem três partes (preparar, acertar, voltar). Nas duas primeiras, o botão é ignorado. Só na volta se aceita o próximo, e muitos jogos perdoam quem aperta um pouco antes.
- **Tamanho dessa folga:** [Smash Ultimate](https://www.ssbwiki.com/Buffer), 9 quadros (0,15 s), só no fim do movimento; [Tekken 8](https://www.hotspawn.com/fgc/guides/tekken-8-taking-advantage-of-the-input-buffer), até 8 (0,13 s), e vale só o último botão; pulo de plataforma, 0,12 s ([GameDev.net](https://gamedev.net/news/4298-your-players-hate-missed-jump-inputs-heres-why/)).
- **Folga grande irrita:** em [Lords of the Fallen](https://steamcommunity.com/app/1501750/discussions/0/591770590786909622), jogadores reclamam de golpe a mais que não pediram.
- **Não achado:** o número oficial do Elden Ring.

### Ordem do que aplicar, para a 157 [S]

Cada item se mede sozinho nos bonecos. Os cinco primeiros não mudam regra nenhuma.

| Ordem | O quê | Onde | Como saber que deu certo |
|---|---|---|---|
| 1 | Soco curto acerta em 0,28 s | `golpes.json` | Tempo do botão ao acerto, antes e depois, e a tira de quadros sem salto |
| 2 | Mira pela direção apertada, e fica no alvo | `luta.gd`, `_na_frente` | Três bonecos: apertando para o da esquerda, acerta o da esquerda, mesmo com outro mais perto |
| 3 | Os quatro socos alcançam, com e sem parede | `golpes.json` | Quatro acertos em quatro, nos dois casos |
| 4 | Balanço com `solta`, e reação maior no golpe maior | `golpes.json`, `tombo.gd` | Quem apanha defende o terceiro soco, se pedir a tempo |
| 5 | Levantar em 3 s, e 0,5 s sem ser acertada | `tombo.gd` | Tempo do chão ao controle |
| 6 | Errar custa mais que acertar | `luta.gd` | O golpe no ar solta 0,15 s depois do que acerta |
| 7 | Esquiva imune só no começo, e com saída | `manobras.json`, `manobra.gd` | Golpe aos 0,2 s passa, e aos 0,5 s acerta |
| 8 | Anel no alvo | Peça nova | Foto na câmera do jogo |
| 9 | As respostas do dono: perguntas 1, 2 e 3 | `luta.gd` | |
| 10 | Som | Espera os arquivos | |

O 4 e o 5 vêm antes de qualquer NPC que revida (87): sem eles, o primeiro acerto decide a luta.

### Perguntas para o dono

1. **Desistir do soco no meio.** Hoje, começou, vai até acertar. Deixar a defesa e a esquiva cortarem o soco comum antes de acertar? O golpe forte continuaria sem volta. Sugiro sim.
2. **Quebrar a defesa.** Golpe forte e chute passam a abrir a guarda de quem defende, sem ferir? Sugiro sim: sem isso, ficar defendendo sempre ganha.
3. **Esquivar para os lados e para a frente,** e não só para trás? Sugiro sim. Precisa de movimentos novos, ou do rolamento curto.

### Fontes de número

Veloren, lido no código em 22/12/2026: [golpes de espada](https://gitlab.com/veloren/veloren/-/tree/master/assets/common/abilities/sword), [machado](https://gitlab.com/veloren/veloren/-/blob/master/assets/common/abilities/axe/triple_chop.ron), [reações](https://gitlab.com/veloren/veloren/-/blob/master/common/src/comp/poise.rs) e [rolamento](https://gitlab.com/veloren/veloren/-/blob/master/common/src/comp/ability.rs). É um jogo de voxel, com câmera atrás da pessoa e não de cima.

**Procurado e não achado:** os tempos do Hades, e um designer explicando golpe corpo a corpo visto de cima.

## Ensinar a cooperar, som e interface (tarefa 63, 22/12/2026)

Marcas: sem marca, lido na fonte; **[R]**, só o resumo da busca; **[F]**, fórum; **[S]**, sugestão do Claude. Voz e princípios de cooperação já estavam em "Voz dos moradores (19)" e "Cooperar sem irritar": aqui só entra o que faltava.

### 1. Ensinar o jogador a cooperar

| O que fazem | Onde | Para nós **[S]** |
|---|---|---|
| **O número na coisa diz quantos precisam.** Uma pastilha com 1 chama o único Pikmin; a de 5 e a caixa com 10 ensinam a juntar mais, sem texto. Tudo em um lugar pequeno e sem perigo | [Pikmin, os primeiros dez minutos](https://articles.retroware.com/2022/01/10/pikmins-first-ten-minutes-are-totally-brilliant/) | Quem tenta erguer sozinho a caixa grande vê quantos faltam: "1 de 2" |
| **O companheiro aponta, e não a luz do cenário.** Trico cutuca a porta até o jogador entender | [The Last Guardian](https://www.gamedeveloper.com/game-platforms/how-i-the-last-guardian-i-sacrifices-gameplay-to-build-companionship) | O morador olha e aponta para o que precisa. Já temos o olhar e o gesto de apontar |
| A primeira coisa do jogo é **ajudar o companheiro**: tirar as lanças dele | The Last Guardian **[R]** | O primeiro contato é o morador pedindo ajuda, e não o jogador dando ordem |
| **O companheiro é útil cedo.** Primeiro resolve algo que o jogador não consegue; só depois mostra a fraqueza. Se dá para fazer sem ele, vale pouco; se só atrapalha, é fardo | [A Good Companion](https://www.gamedeveloper.com/design/a-good-companion---balancing-emotions-and-practicality-when-designing-companion-characters) | A primeira tarefa junto precisa ser impossível sozinho |
| O companheiro parece ter vontade própria, **sem ser imprevisível**. Se é só um botão a mais do jogador, não é parceiro | [Thinking About Elizabeth](https://www.gamedeveloper.com/design/thinking-about-elizabeth-part-2) | Ele propõe e diz por quê. Aceito, faz sempre o combinado |
| Quatro tipos de cooperação: esperar o outro na porta; dar conta por ser difícil demais para um; cada um só sabe a sua parte; **qualquer um faz qualquer parte, e trocam de lugar**. O último cria mais empatia | [Four atoms of co-op](https://www.gamedeveloper.com/design/the-four-atoms-of-cooperative-video-games) | O nosso é o último, porque o jogador é igual aos moradores |
| Pouco texto (um autor sugere no máximo oito palavras na tela), na hora em que serve, e nunca tudo no começo | [Playful Teaching](https://www.gamedeveloper.com/design/playful-teaching-how-to-create-fun-and-immersive-tutorials) | A tecla aparece na coisa, como já é. Nada de tela de instruções |

**Cinco passos para a 148, em um cenário de teste [S]:**

1. **Ver:** dois moradores erguem uma caixa grande perto do jogador.
2. **Ser chamado:** um morador tenta outra sozinho, não consegue, olha para o jogador, chama e diz "Me ajuda?".
3. **Fazer:** o jogador segura a outra ponta. A caixa sobe só com os dois.
4. **Precisar:** o jogador tenta uma sozinho. Aparece "1 de 2", e o morador mais perto olha.
5. **Chamar:** o jogador chama, e o morador vem. Daí em diante, sem ajuda na tela.

Recusar o passo 2 não pode ter castigo: o morador chama outro. O pedido se repete pouco: uma vez, e de novo só bem depois.

### 2. Som

O jogo não tem nenhum som hoje.

| Assunto | O que se sabe | Fonte |
|---|---|---|
| **Não repetir** | A Godot já tem a peça: sorteia entre várias gravações sem repetir a última, e varia tom e volume | [AudioStreamRandomizer](https://docs.godotengine.org/en/stable/classes/class_audiostreamrandomizer.html) |
| Quantas gravações | De 3 a 6 por som, e 4 a 6 para passos. Uma só com o tom variando soa falsa | [Game Juice](https://gamejuice.pages.dev/articles/audio-variation-sound-pool) **[R]** |
| Peso do golpe | Um baque grave por baixo do som principal | **[F]** |
| **Muita gente** | `max_distance` cala e poupa quem está longe. Cada fonte toca 1 som por vez, e o novo corta o velho, a não ser que se aumente `max_polyphony` | [AudioStreamPlayer3D](https://docs.godotengine.org/en/stable/classes/class_audiostreamplayer3d.html) |
| Voz por letras | Animal Crossing junta o som de cada letra; A Short Hike só apita conforme o texto aparece. Um autor tentou um som solto por fala, e pareceu aleatório | [Springbound](https://brycetown.substack.com/p/springbound-devlog-4-making-critters-talk) |

**De onde baixar, quando o dono pedir:** Kenney, tudo CC0: [Impact Sounds](https://kenney.nl/assets/impact-sounds) (130), [RPG Audio](https://kenney.nl/assets/rpg-audio) (50, com passos) e [Interface Sounds](https://kenney.nl/assets/interface-sounds) (100).

**Cuidado nosso [S]:** a câmera fica a 25 m do foco. O ouvido da Godot fica na câmera, a não ser que se ponha um `AudioListener3D` no jogador. Sem ele, tudo soaria longe e quase igual.

**Ordem [S]:** ouvido no jogador e volume nas Opções (geral, efeitos, vozes); passos por tipo de chão, no apoio do pé que o jogo já mede; golpes e tombos; pegar e soltar; voz curta ao falar; ambiente e música por último. Uma tabela `sons` diz as gravações, o tom, o volume e o alcance de cada um.

### 3. Interface

| Regra | Fonte | Nós |
|---|---|---|
| Letra no computador: 18 pontos ou mais de altura em 1080p, e poder crescer até o dobro | [Xbox 101](https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/101) | O texto normal é 18 em uma tela de 648 de altura, ou 30 em 1080p. Passa. Com a 137, vai de 80% a 150% |
| A letra dentro do desenho da tecla segue a mesma regra | Xbox 101 **[R]** | A dica acompanha o tamanho da interface |
| Trocar qualquer tecla, e poder **ligar em vez de segurar** | [Xbox 107](https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/107) | A troca veio na 137. Ligar em vez de segurar, para correr e defender, ainda não |
| O que importa não pode depender só de cor, só de som ou só de algo no mundo | guia de padrões **[R]** | Emoção forte: rosto, sinal e, depois, som |
| Ajuda ao lado de cada escolha, em palavras simples | [Xbox 114](https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/114) | A roda já diz por que uma opção está apagada |

### O que o dono respondeu (22/12/2026)

- **Morador pedindo ajuda:** não é o começo do jogo. Pode virar um **cenário de teste**, mas ainda é cedo. O foco é a estrutura, e não a história.
- **"1 de 2" na caixa grande:** pode, como algo temporário, durante o desenvolvimento.
- **Som e voz:** cedo demais. Entre voz por letras e som curto, como em Zelda Breath of the Wild, decide-se depois, pelo que combinar com a arte dos personagens.

Não achado: uma palestra dos autores de It Takes Two, Overcooked ou Portal 2 sobre como ensinam a cooperar. O que há é análise de terceiros.

## Galeria do Tripo (22/12/2026)

Olhada pela busca do site (`studio.tripo3d.ai/pt?keyword=...`), só as miniaturas da primeira tela de cada busca, sem baixar nada. Buscas: hand painted anime character, anime head, hairstyle, hair, stylized hair, facial expression, low poly head, low poly stylized villager, farmer.

- **Estilo igual ao nosso: não achei.** Os anime são lisos e muito detalhados, de estatueta. Os mais próximos são `mikudancing` (menina de uniforme, em T) e `etomeoni` (cabeça de homem facetada).
- **Rosto:** a cabeça do `etomeoni` mostra tristeza só com a sobrancelha inclinada, a pálpebra baixa e a boca reta. Lê-se bem de longe: é a referência mais útil para a 115.
- **Expressões:** quase nada. O `kbbhargav2005` tem uma folha com olhos, narizes, bocas e sobrancelhas soltos, no caminho de trocar partes do rosto.
- **Cabelo:** o melhor grupo. Mechas grossas, que combinam com o nosso: `carla.godinho` (curto, masculino), `zicore.sec` (longo com franja), `Mirelune` (coque solto), `zasakraea` (quatro cortes) e `gutrezen1` (peças de cabelo separadas). Servem de ideia para desenhos nossos.
- **Fora do pedido:** `Jorge Garcia` tem um fazendeiro com a enxada no ombro, boa pose para comparar com a nossa.

## Peças por pessoa: medido (tarefa 64, 21/12/2026)

`node testes/rodar.mjs medir pecas` (`testes/medir.gd`, `_medir_pecas`): 100 pessoas iguais passeando, além das ~30 do mapa, Godot 4.8 Forward+, sem vsync, 300 quadros. Duas rodadas, diferença de até 0,1 ms. Corpo `mulher_p2`; 5 peças = + `coque`, `calca_larga`, `pes_rodin`. "Juntadas" = uma MeshInstance3D com uma superfície por peça, cada peça com as próprias ligações aos ossos (binds repetidos na Skin), LOD refeito com `ImporterMesh.generate_lods`.

| Caso | Quadro (câmera normal) | Quadro (longe, todos na tela) | Desenhos, longe |
|---|---|---|---|
| Só o mapa | 2,6 ms | | 107 |
| 2 peças | 5,1 ms | 5,6 ms | 425 |
| 5 peças | 5,9 ms | 6,5 ms | 548 |
| 5 juntadas | 6,8 ms | 7,4 ms | 569 |

- **Peça a mais custa ~0,3 ms por 100 pessoas** com todas na tela. 5 peças em 100 pessoas cabem folgado em 16 ms.
- **Juntar em uma malha com várias superfícies piora** (~+0,9 ms): cada superfície continua sendo um desenho, e a malha juntada perde o recorte por peça e a compressão dos vértices. Não juntar assim.
- O que reduziria desenhos é **uma superfície por pessoa**: mesmo material, com a folha única de imagens (tarefa 61). Não medido ainda.
- A física (~5 ms com 100) pesa tanto quanto o desenho e não depende das peças.

## Roupas e peças: detalhes

- **A roupa copia do corpo** como cada ponto segue os ossos. No Blender é o Data Transfer ([guia](https://forum.godotengine.org/t/3d-rpg-clothing-and-inventory-system-using-godot-4-and-blender/114842)).
- **Emenda invisível:** pontos e pesos idênticos em tornozelo, cintura, gola, ombro e punho ([fórum](https://forum.godotengine.org/t/making-npcs-with-interchangeable-clothes-and-heads/145616)) **[F]**.
- **Não fazer uma pessoa por roupa:** 10 roupas viram 10 arquivos para refazer ([fórum](https://forum.godotengine.org/t/managing-scalability-of-skeleton-animation-and-outfits-for-3d-characters-from-blender-to-godot/130681)) **[F]**.

## Tamanho e desempenho

### A régua: o corpo atual (tarefa 133, 22/12/2026)

`node testes/rodar.mjs medir regua`: metade `homem`, metade `mulher_p5`, todas na tela, no zoom longe, em uma área vazia, sem vsync, 300 quadros. RTX 4070, com a Godot do dono aberta. Média de três rodadas, com diferença de até 1,9 ms. Em ms por quadro; para 60 quadros por segundo, o limite é 16,7.

| Pessoas | Paradas | Paradas, objeto na mão | Andando, objeto na mão | Física, andando |
|---|---|---|---|---|
| 20 | 2,3 | 2,4 | 2,9 | 3,2 a 4,3 |
| 50 | 3,3 | 4,5 | 7,5 | 7,4 a 8,8 |
| 100 | 6,3 | 9,1 | **23,6** | 13,1 a 13,7 |

- **50 andando cabem com folga. 100 andando, não:** uns 42 quadros por segundo. 100 paradas cabem.
- **O peso é de quem anda,** e quase todo na física (corpo, caminho e decisões), e não no desenho: de 50 para 100 andando, o quadro triplica, e os desenhos só vão de 330 para 590. Ordem que isso sugere: 134 antes de 55 e 54.
- **O custo por pessoa é constante:** a suspeita de multidão não se confirmou (134). Explicação provável do salto de 50 para 100, ainda sem prova com janela: acima de 16,7 ms, a Godot faz mais de um passo da física por quadro. O `medir` agora mostra esse número.
- **Depois da 134, 55 e 62,** sem janela, 100 andando com objeto na mão, mediana: 25,3 para 19,3 ms na tela, e 23,5 para 11,2 fora dela. O que mais pesa agora: `move_and_slide` (uns 2,5 ms) e a Empunhadura (1,5 ms). **Com janela e tudo parado, uma rodada (23/12/2026):** 100 andando com objeto na mão, 17,7 ms (eram 23,6), com 1,06 passo da física por quadro; fora da tela, 4,9. 50 andando, 6,6 (eram 7,5). 100 paradas, 6,8, sem mudança.


| Assunto | O que fazem | Nós |
|---|---|---|
| Movimentos | Riot: só os quadros que fazem falta, e menos números por giro. Ficou com 25% ([Riot](https://www.riotgames.com/en/news/compressing-skeletal-animation-data)). O melhor de hoje, o [ACL](https://nfrechette.github.io/2026/12/12/acl_v2.2.0/), chega a 4% | Tarefa 54. Tirar no nosso script o que não faz falta (bastam 35%) e depois `compress()`. O `optimize()` da Godot, num teste rápido, quase não tirou nada |
| Fora da tela | Desligar a animação com `VisibleOnScreenEnabler3D` | Tarefa 55 |
| Longe ou muita gente | Animar cada grupo em um quadro diferente: modo manual e `advance()`. No [teste da proposta](https://github.com/godotengine/godot/pull/111730), de 7 a 8 ms para 4. Ainda não é oficial, mas dá para fazer por código | Tarefa 55, se precisar |
| `AnimationTree` | Pesa mais que o `AnimationPlayer` ([fórum](https://forum.godotengine.org/t/skeletons-lagging-game-even-not-actively-simulated/103690)) **[F]** | Usamos o `AnimationPlayer` |
| Imagens | Base mais paleta no lugar de imagens repetidas tirou 500 MB ([itch.io](https://itch.io/devlog/28336/new-map-new-monster-and-technical-blog-on-using-a-shader-to-render-paletted-images-efficiently-on-unity.amp)) **[R]** | Já fazemos com as cores |
| Variedade | GTA 6 tem quase mil conjuntos de movimento só para gente de rua ([Creative Bloq](https://www.creativebloq.com/news/gta-6s-npcs-are-built-to-the-same-visual-standard-as-jason-and-lucia)) | Tarefa 56, com números em vez de mil arquivos |

## Mão e escalada (22/12/2026)

- **Mão de personagem feito por IA:** dedo colado ou torto é defeito comum quando a mão é pequena na imagem ([Meshy](https://help.meshy.ai/en/articles/16102152-fix-character-pose-face-and-hand-issues-in-meshy)); a preparação automática dá uma mão boa só de longe ([Meshy](https://www.meshy.ai/topics/ai-3d-basics/can-ai-rig-and-animate-a-3d-character)). Não achei um roteiro pronto para gerar só a mão e emendar.
- **Quantas juntas:** três por dedo é o citado para dobrar bem, com 150 a 250 triângulos por mão em personagem bem simples ([Tripo](https://www.tripo3d.ai/blog/explore/smart-mesh-topology-for-hands-fingers-low-poly)). A nossa tinha duas, e uns 600 triângulos.
- **Trocar o modelo da mão,** aberta por fechada, no lugar de dobrar os dedos: é usado em projetos pequenos ([exemplo](https://github.com/shuyi56/emberwood/pull/50)), e é como o Ocarina of Time faz (de memória, sem fonte lida).
- **Mãos gratuitas:** [WRAD ARMS](https://wriks.itch.io/wrad-arms), braços em primeira pessoa, com .glb. Antes delas, o `Universal Base Characters`, que já temos. Nada baixado.
- **Escada:** no movimento do Mixamo, o espaço das mãos é maior que o dos pés, e em degraus iguais os dois não batem ([Adobe](https://community.adobe.com/questions-696/ladder-climb-animation-has-different-spacing-for-hands-vs-feet-589760)). Quem resolve faz cada passo terminar exatamente em um degrau ([VanillaLoop](https://forums.unrealengine.com/t/vanillaloop-ladder-system/2855334.md)).
- **Muro:** ajustar o caminho em duas partes, primeiro subir até a beirada e depois avançar por cima dela ([exemplo no estilo de Destiny 2](https://forums.unrealengine.com/t/treetys-realistic-true-first-person-movement-template-v1-ledge-traversal-questions/2836807.md)).

## O bloqueio: punhos e olhos (23/12/2026)

O dono pediu para ver como os jogos fazem, antes de escolher.

- **No boxe,** a guarda alta põe as luvas na têmpora ou na testa, com os cotovelos junto das costelas ([Evolve MMA](https://evolve-mma.com/blog/smart-ways-to-break-down-the-high-guard-in-boxing/)), e um vão pequeno entre as mãos, para enxergar ([Gulf Times](https://www.gulf-times.com/story/624191/Boxing-for-beginners)).
- **Em jogo,** a pose tem de ser entendida só pela silhueta, vista da câmera do jogo, mais do que parecer real de todo lado ([Dan Fornace](https://fornace.medium.com/fighting-game-design-with-dan-fornace-the-power-of-silhouettes-915fde48318f)). Armadilha comum: braços que viram um bloco confuso na frente do tronco ([Animotion X](https://www.animotionx.com/en/post/how-to-create-a-readable-silhouette-in-gameplay-animation)).
- **Não achado:** alguém descrevendo a pose de bloqueio de um jogo certo (procurei Sifu, Yakuza, Sleeping Dogs, Tekken e Street Fighter).
- **Usar (escolha do Claude):** punhos na têmpora, olhos livres no vão, cotovelos fechados. É a pose da npc43, com um acerto: a 180.

## Parar e virar correndo, mirar andando, puxar pela mão (23/12/2026)

- **Virar correndo:** quem vira 180° põe o peso na perna de apoio antes de sair para o outro lado ([Animation Mentor](https://www.animationmentor.com/?p=46272)). No exemplo da Epic, o Lyra, a virada começa a partir de uns 60° de diferença, segundo um [relato no fórum](https://forums.unrealengine.com/t/ue5-6-locomotion-state-machine-pivot-direction-change-occasionally-fails-to-trigger/2732550.md).
- **Parar:** o movimento de parar só começa em certos pontos da passada, senão a pessoa dá um passo a mais ([fórum](https://github.com/guip97/phase-blending)).
- **Mirar andando:** as pernas fazem o andar, e só o tronco e os braços fazem a mira ([Unity](https://docs.unity3d.com/Manual/AnimationLayers.html)). Não achei a velocidade padrão: escolher e ajustar em tabela.
- **Puxar pela mão:** no Fable 3 dá para levar ou arrastar alguém, conforme a situação ([GamesRadar](https://www.gamesradar.com/uk/fable-iii-a-quite-literal-hands-on)). No ICO, correr de mão dada às vezes parece desajeitado, com puxões ([Destructoid](https://www.destructoid.com/yorda-vs-elika-gameplay-ai-and-human-empathy/)). Não achei a distância entre os dois.

## Conjuntos de andar e correr (23/12/2026)

| Fonte | O que tem | Serve? |
|---|---|---|
| [ACCAD, Male 2 e Female 1](https://accad.osu.edu/research/motion-lab/system-data) | BVH, grátis. A mesma pessoa andando e correndo, com partidas, paradas e viradas. O homem tem 149 gravações ([lista](https://accad.osu.edu/sites/accad.osu.edu/files/ACCAD_mocap_Data_Male_2.pdf)), a mulher, 81 | O melhor achado. Falta medir a velocidade |
| Kalungis, pasta `06` | Partida, parada e virada, só do andar | Não: 0,7 m/s, e virar 90 graus parado leva cerca de 2 s |
| 100STYLE `neutral`, na pasta `05` | Andar e correr em curva, sem passagens | Não: cerca de 0,8 e 1,5 m/s |
| [Game Animation Sample, da Epic](https://www.unrealengine.com/blog/game-animation-sample) | Mais de 500, muito completo | Não: só para uso na Unreal |

## Tabela pai de movimentos: como os outros fazem (23/12/2026)

Pedido do dono: o conceito é conhecido, e o que falta para uma base completa? **É conhecido, e tem nome em cada motor.** Sem marca: lido na fonte. **[R]**: só o resumo da busca. **[S]**: sugestão do Claude.

| Onde | Como é | O que ensina |
|---|---|---|
| **Unity,** [Animator Override Controller](https://docs.unity3d.com/Manual/AnimatorOverrideController.html) **[R]** | O filho troca os movimentos e mantém a estrutura, as regras e as passagens do pai | A lista de nomes é do pai. O filho só troca o conteúdo |
| **Unreal,** [filho de Animation Blueprint](https://dev.epicgames.com/documentation/en-us/unreal-engine/animation-blueprint-override-in-unreal-engine) | O filho só deve trocar os movimentos. Mudar o esqueleto ou criar camadas nele não é aceito | Regra nova entra no pai, nunca no filho |
| **Lyra,** [exemplo da Epic](https://dev.epicgames.com/documentation/en-us/unreal-engine/animation-in-lyra-sample-game-in-unreal-engine) | Um corpo principal, e uma base de que **todas as armas** herdam (`ABP_ItemAnimLayersBase`). O que está na mão decide parado, começar, parar, virar e a mira. As pernas e o tronco são separados por osso | É a tabela pai da pegada (202): o objeto muda o jeito de andar, e não só a mão |
| **CryEngine,** [escolha do fragmento](https://www.cryengine.com/docs/static/engines/cryengine-3/categories/1114113/pages/15011906) | Pede-se a ação, e etiquetas dizem a situação (arma, ferido). Ganha a versão que combina com mais etiquetas; a sem etiqueta vem sempre por último. Várias iguais: sorteio | A regra de reserva: sem versão própria, vale a comum, e nunca falta movimento |
| **Hytale,** jogo voxel ([guia da comunidade](https://ijaco25.github.io/guides/hytale_json_systems_review/)) **[R]** | Cada item diz o nome de um conjunto de movimentos de quem o segura (Default, Block, Sword, Axe, Bow...), e os arquivos herdam com `Parent` | O mais parecido com o nosso caso. A página dos conjuntos não abriu |
| **ALS** (`pesquisa2.md`, L1) | Uma camada só da parte de cima, por cima da mesma caminhada: caixa, barril, tocha, ferido, armas | Uma caminhada boa serve a todos os jeitos de segurar |
| **Pose por tipo de pegada** ([fórum da Unreal](https://forums.unrealengine.com/t/hand-ik-with-different-grips/1318018)) | Mais de 30 armas e 10 cabos: uma pose por tipo, um deslocamento fixo por objeto, e uma curva que solta a mão quando o movimento precisa dela | Falta em nós: a curva que diz quando a segunda mão larga o cabo |

**Por que vale para nós:** consertar o andar uma vez conserta em todos; pessoa ou objeto novo começa completo, e só diz a diferença; e o que falta aparece como linha vazia. **O risco:** mudar o pai muda todos os filhos, inclusive os aprovados. Por isso `aprovar comparar` vem depois de toda mudança no pai.

### O que uma base completa tem, e o que nós temos

**Retrato de antes da 207.** O que falta hoje é a coluna `falta` do `movimentos.json`.

A lista junta os pacotes vendidos de movimento ([Unity](https://assetstore.unity.com/packages/3d/animations/unarmed-locomotion-pack-248136) **[R]**), o [Golaem](https://help.autodesk.com/cloudhelp/ENU/GOLAEM-Maya/files/tutorials/assets-conversion-0/converting-motions/glm_creating-locomotion-set.html) e o ALS. Não há uma lista oficial.

| Movimento | Nós |
|---|---|
| Parado, andar, correr | Temos |
| Começar e parar, andando e correndo | Temos, na npc47 e na npc48. Só para a frente |
| Parado com variações: trocar o peso de perna, coçar, espreguiçar | Temos três, da npc50 em diante. Os guias pedem de 3 a 8 |
| Virar no lugar, 90 e 180 graus, para os dois lados | Temos, da npc50 em diante |
| Meia-volta andando e correndo | Por código (`firma_o_pe`), sem gravação |
| De lado e de costas | Temos andando. **Faltam** as diagonais gravadas. Correndo, só para a frente |
| Agachar e levantar, como passagem; agachado de lado e de costas | Temos, da npc50 em diante |
| Pular: impulso, ar e pouso, parado e correndo | Prontos na npc52 (204) |
| Sentar e levantar, como passagem | Temos, da npc50 em diante |
| Pegar do chão e da mesa, pôr no chão | Prontos na npc53 (205, 213) |
| Andar cansado ou ferido | **Falta.** Pode ser só o tronco, por cima do andar |

### Regras para a tabela pai [S]

1. **O pai tem todos os nomes.** Um filho nunca inventa um nome que o pai não tem.
2. **Reserva em ordem:** pessoa + pegada; depois só a pegada; depois só a pessoa; depois o pai.
3. **Pernas e tronco separados.** A pegada troca o tronco e os braços, e só mexe nas pernas se o peso pedir, como na caixa.
4. **As passagens também na tabela:** de qual para qual, em quanto tempo e em que pé. Feito: `movimentos.json` e `arranques.json`.
5. **Etiquetas são dados,** e não lógica ([Holden](https://theorangeduck.com/page/tags-ranges-masks)): "pé no chão", "segunda mão solta", "pode interromper", com começo e fim, na linha do movimento.
6. **Um conjunto, um estilo:** não misturar andar de braço alto com correr de braço baixo (Golaem). Cada passo que repete tem um apoio por pé.
7. **Um teste da base:** acusa nome do pai sem movimento e filho com nome desconhecido.

**Na Godot 4.8:** o [`TwoBoneIK3D`](https://docs.godotengine.org/en/stable/classes/class_twoboneik3d.html) já leva um braço até um alvo com o cotovelo escolhido. As nossas `Maos` fazem isso; comparar na 203 antes de escrever mais. A sincronia de ciclos e os filtros por osso são do [`AnimationTree`](https://docs.godotengine.org/en/stable/tutorials/animation/animation_tree.html), que não usamos por pesar mais.

**Não deu para confirmar:** como o Hytale define parado, andar e correr por item; e quais peças a Lyra pede por arma, além das citadas.

## Tabelas pai em geral: o padrão e o mais avançado (24/12/2026)

Pergunta do dono: "o que é aprovado sobe para o pai" é o padrão de mercado, e qual é a forma mais avançada? Continua a "Tabela pai de movimentos", acima. Sem marca: lido na fonte. **[R]**: só o resumo da busca. **[S]**: sugestão do Claude.

| Onde | Como é | O que ensina |
|---|---|---|
| [Game Programming Patterns](https://gameprogrammingpatterns.com/prototype.html) | JSON com o campo `prototype`: o que falta no filho se procura no pai | É o nosso `como`. É o padrão básico |
| [Unity, variantes](https://docs.unity3d.com/Manual/PrefabVariants.html) | O filho guarda só as diferenças. Há um botão que passa as diferenças para o pai, e a tela mostra de quem ele vem | "Subir o aprovado" é uma operação comum, com ferramenta própria |
| [Cataclysm: DDA](https://docs.cataclysmdda.org/JSON/JSON_INHERITANCE.html), JSON, milhares de linhas | `copy-from`, e mais: `relative` e `proportional` (90% do pai), `extend` e `delete` (listas) | **Avisa contra herança em corrente:** recria a repetição que queria tirar. Pede um ou dois níveis, e só para o que o grupo **sempre** tem em comum |
| [RimWorld](https://spdskatr.github.io/RWModdingResources/abstracts) | Pai `Abstract`: só modelo, nunca aparece no jogo. Valor simples: o filho troca. **Lista: soma à do pai** | O pai não precisa ser uma pessoa. Dizer se a lista troca ou soma |
| [Caves of Qud](https://wiki.cavesofqud.com/wiki/Modding:Objects) | Um pai (herança), e `mixin`: copia também as partes de outro, com ordem de prioridade | Pai curto **mais** pacotes |
| [Unreal, Mass](https://dev.epicgames.com/documentation/en-us/unreal-engine/overview-of-mass-entity-in-unreal-engine), para multidões | A pessoa é uma lista de `Traits` (desviar, olhar), e pode ter um pai de que herda outros | O mesmo |
| [Lyra](https://dev.epicgames.com/documentation/en-us/unreal-engine/abilities-in-lyra-in-unreal-engine) | Conjunto de habilidades: vem da pessoa, do equipamento ou da fase, e sai junto com o que o deu | A espada na mão traz as habilidades dela |
| [Minecraft Bedrock](https://learn.microsoft.com/en-us/minecraft/creator/documents/entitybehaviorintroduction) | O que está sempre ligado, e grupos que um evento liga e desliga (bebê) | Pacote também serve para estado que passa |
| [Unreal, Proxy Table e Chooser](https://dev.epicgames.com/documentation/en-us/unreal-engine/dynamic-asset-selection-in-unreal-engine) | Uma tabela por situação (mãos vazias, pistola), com as mesmas linhas (parado, andar); outra escolhe pela situação | É o que `trocas` faz em `pegadas.json` |
| [OpenUSD](https://openusd.org/release/glossary.html), de cinema | Muitas fontes, e uma ordem fixa e escrita de quem ganha | Com mais de uma fonte, a ordem precisa ser uma só, e escrita |
| **Hytale,** voxel com NPCs ([manual da Hypixel](https://hytalemodding.dev/en/docs/official-documentation/npc/2-getting-started-with-templates), [entrevista](https://hytale.com/news/2019/4/an-introduction-to-building-npc-behaviors)) | `Abstract` (modelo com `Parameters`, cada um com valor e descrição), `Variant` (diz o modelo e só o que muda) e peças `Component`, chamadas pelo nome | **O caso mais parecido com o nosso:** pai curto, mais peças, mais variante |
| **Larian,** [Divinity](https://docs.larian.game/Visual_resource_panel) | Cada corpo tem uma **lista curta de conjuntos de movimentos, em ordem**. O jogo desce por ela até achar o movimento. Um conjunto solto serve a qualquer corpo com o mesmo esqueleto. O trocado por script não desce: se falta, não toca nada | **O modelo para desfazer a nossa corrente de 16.** E a troca pela situação também precisa de reserva |
| [Dungeon Siege, GDC 2002](https://www.gamedevs.org/uploads/data-driven-game-object-system.pdf) | Pais que "especializam" outros, resolvidos **uma vez, ao carregar**. Um ramo só para os modelos de teste. O editor mostra e desfaz a diferença | Feito para menos de 100 modelos, chegou a mais de 7.300: vigiar o tamanho. Separar o que é de teste |
| [Estudo de herança de dados, de memononen](https://github.com/memononen/data_inheritance) | Marcar o que o filho trocou, em vez de comparar com o pai | **Valor que escorrega:** se o filho disse 3 e o pai virou 3, não apagar a linha do filho, ou ele muda junto na próxima. Listas são a parte difícil |
| [Traits, Schärli e outros, 2003](https://scg.unibe.ch/archive/papers/Scha03aTraits.pdf) | Com "o último ganha", acrescentar algo a um pacote pode trocar em silêncio o de outro | **Dois pacotes com a mesma coluna: acusar erro,** e a pessoa decide |
| [StoryFlow](https://storyflow-editor.com/docs/data-assets/) | Uma tabela da família inteira, com o valor pronto e a marca do que é herdado | A ferramenta que mostra de onde veio cada valor |

**Conclusão:** herdar de um pai é o padrão. **O mais avançado não é um pai maior, e sim pai curto + pacotes + escolha pela situação,** com uma ordem só de quem ganha. Corrente comprida é o erro conhecido, e a nossa tem 16 conjuntos, do `homem_armado` ao `mundo`. Motion matching escolhe o quadro sozinho, sem tabela de passagens: exige centenas de gravações do mesmo ator, e não serve para nós **[S]**.

### Como ficaria aqui [S], sem aprovação do dono

1. **Pai:** um ou dois níveis. Só o que todos têm.
2. **Pacotes com nome:** `luta`, `furtivo`, `maos_firmes`, `expressoes`. A pessoa diz quais tem.
3. **Ordem única:** a pessoa ganha do pacote, e o pacote ganha do pai. Dois pacotes com a mesma coluna é erro, a não ser que a pessoa diga o valor.
4. **Subir o aprovado:** o pacote aprovado entra no pai. Quem é antigo fica preso ao que tinha, e `aprovar comparar` prova.
5. **Ver de onde veio cada valor:** uma ferramenta que mostra a pessoa pronta, com a fonte de cada coluna. Sem ela, ninguém acha o erro.

6. **Movimentos, depois:** uma lista curta de conjuntos em ordem, como a da Larian, no lugar da corrente.

**Não confirmado:** como outros estúdios grandes (Guerrilla, Naughty Dog, Bungie) fazem por dentro. Nenhuma fonte achada.

## O que completa a base (23/12/2026)

Para o plano do `pendencias.md`. **Conclusão: não é preciso baixar nada.** O que falta está em `_Arquivo/Biblioteca de animacoes/`, e o homem do ACCAD (`07`) é o mesmo do andar e da corrida da npc47 e da npc48.

**Medido nos arquivos** (corpo ajustado para 1,78 m; "chão" é a altura mais baixa das mãos):

| Arquivo | Dura | Velocidade | O que se viu |
|---|---|---|---|
| `Male2_A5_PickUpBox` | 6,0 s | parado | Mãos a 0,20 m do chão, quadril a 0,41 aos 2,9 s |
| `Male2_A6_BoxLift` | 11,1 s | parado | Não abaixa: quadril a 0,97, mãos nunca abaixo de 0,93 |
| `Male2_B19_WalkToPickUpBox` | 5,5 s | 1,5 m/s, para, e volta a andar | Mãos a 0,28 m, por volta dos 3,4 s |
| `Male2_B20_WalkWithBox` | 4,6 s | 1,7 m/s | Mãos a 1,10 m |
| `Male2_B21_PutDownBoxToWalk` | 5,4 s | parado, depois 1,7 | Mãos a 0,23 m, por volta de 1,8 s |
| `Male2_C20`, `C22`, `C23` | 0,8 a 2,7 s | até 5,4 m/s | Pegar, levar e largar correndo. Rápido demais para o jogo |
| `Male2_B17_WalkToHop` / `B18_WalkToLeap` | 3,8 / 4,2 s | 2,2 / 3,5 m/s no salto | 0,27 / 0,60 s no ar |
| `Male2_C19_RunToJumpToWalk` | 2,6 s | 3,7 m/s | 0,63 s no ar |
| `Male2_B15` / `C16_RunTurnAround` | 6,9 / 3,5 s | 1,5 / 3,9 m/s | Meia-volta. A de correr freia e retoma em cerca de 1,5 s |
| `Female1_B19`, `B20`, `B21`, `C20` | 4,0 a 9,5 s | 1,2 a 1,4 m/s com a caixa | Os mesmos, da mesma mulher |

O ACCAD não tem pulo parado: fica o do Mixamo, que já usamos. Empurrar: `Push_Loop` (Quaternius) e `A_Vend_Push_Cart` (Kalungis).

**Como os outros fazem:**

- **Pulo:** pular até 0,12 s depois de sair da beirada; o botão apertado até 0,12 s antes de pousar fica guardado; soltar cedo corta a subida pela metade ([uhiyama-lab](https://uhiyama-lab.com/en/notes/unity/unity-jump-feel-coyote-time-buffer/)). O último não serve para nós: a altura é a de uma pessoa [S].
- **Pegar:** o movimento é escolhido pela altura; a correção da mão cresce até o toque, e só nele o objeto passa para a mão ([Arrival in Hell](https://gamedeveloper.com/design/arrival-in-hell-dev-blog-5-picking-up-objects-with-ik)). É a 213.

**Pacotes grátis lidos no Fab, não baixados:**

| Pacote | O que tem | Serve? |
|---|---|---|
| [Motifect Locomotion](https://www.fab.com/listings/021d0450-017e-4262-8769-03953338dacc) | 45, em FBX, 9 MB: andar cansado, com peso, correr de lado, pular, passar por cima, meia-volta | **Reserva para a 208.** É gerado por IA, e não gravado: medir o pé antes. O mesmo autor tem Injured (30) |
| [VanillaLoop Free Sample](https://www.fab.com/listings/5b737d10-b4cd-4294-8f6b-757b9088039d) | 15: pegar a 1 m, erguer, empurrar, puxar corda, picareta, escada | Os melhores para nós, mas só para Unreal e Unity. O resto do conjunto é pago |
| [Free Animation Library](https://www.fab.com/listings/481ef75b-892b-424f-a213-f1cc058c9c19) | Mais de 100: agachar, nadar, escalar, portas, dormir | Só para Unreal |
| [Game Animation Sample](https://www.fab.com/listings/880e319a-a59e-4ed2-b268-b32dac7fa016), da Epic | Mais de 500, de andar e transpor | Só para Unreal, projeto inteiro |

Nenhum grátis de "carregar caixa" apareceu na busca do Fab. O nosso é melhor.

## Aumentar os movimentos (24/12/2026)

Pedido do dono. **Conclusão: o gargalo não é achar movimento, é aproveitar.** Há centenas sem uso em `_Arquivo/Biblioteca de animacoes/`. O que vale baixar está em "Segunda busca de fontes", abaixo. **[S]** é sugestão do Claude.

### O que há guardado e serve à vila

**Kalungis (pasta `06`), 116 arquivos, a melhor fonte de trabalho.** 17 ofícios têm a volta (`_Loop`) separada, quase todos com `_Start` e `_End`. É o começo, meio e fim que a base pede. Medido nos arquivos, no corpo original, 25 amostras por movimento:

| Ofício | Volta | Mãos, de uma à outra, na volta | Altura das mãos | O que pede |
|---|---|---|---|---|
| `Alch_Grind` | 6,1 s | 0,11 a 0,18 m | 0,86 a 1,00 | Bancada, pilão |
| `Bake_Knead` | 6,2 | 0,11 a 0,46 | 0,83 a 1,18 | Bancada |
| `Cook_Chop` | 6,5 | 0,15 a 0,45 | 0,83 a 1,22 | Bancada, faca |
| `Cook_Stir_Pot` | 9,6 | 0,30 a 0,33 | 0,97 a 1,29 | Panela, colher |
| `Alch_Stir_Cauldron` | 7,6 | 0,25 a 0,77 | 0,87 a 1,29 | Caldeirão |
| `Heal_Mix_Remedy` | 11,6 | 0,22 a 0,83 | 0,87 a 1,59 | Bancada |
| `Scribe_Write` | 5,1 | 0,11 a 0,26 | 0,81 a 0,89 | Mesa alta, pena |
| `Lib_Shelve` | 6,9 | 0,36 a 0,90 | 0,81 a 1,54 | Estante |
| `Lib_Read_Seated` | 14,2 | 0,29 a 0,40 | 0,69 a 0,86 | Banco, livro |
| `Live_Milk` | 6,6 | 0,16 a 0,24 | 0,40 a 0,68 | Animal |
| `Fish_Row` | 3,4 | 0,23 a 0,29 | 0,77 a 1,35 | Barco |
| `Smith_Hammer_Anvil` | 3,9 | 0,52 a 1,09 | esquerda 0,65 a 0,79; direita 0,85 a 1,76 | Bigorna, martelo |
| `Smith_Bellows` | 7,7 | 0,31 a 1,05 | 0,37 a 1,10 | Fole |
| `Smith_Grind_Blade` | 13,0 | 0,67 a 0,73 | 0,87 a 1,34 | Rebolo, lâmina |
| `Tail_Sew` / `Tail_Weave` | 13,7 / 9,4 | 0,12 a 0,57 / 0,19 a 0,66 | 0,76 a 0,98 / 0,67 a 1,47 | Agulha / tear |
| `Stable_Feed_Horse` | 14,8 | 0,07 a 0,81 | 0,84 a 1,45 | Animal |

Inteiros, sem a volta separada: `Farm_Hoe` (20 s), `Farm_Scythe` (21), `Farm_Sow` (16,5), `Maid_Sweep` (17), `Maid_Scrub` (9,7), `Wood_Saw` (25), `Wood_Chisel`, `Craft_Carve`, `Craft_Sand`, `Inn_Pour`, `Inn_Wipe_Counter`, `Serv_Pour_Drink`, `Serv_Carry_Tray` (anda), `Merch_Show_Item`, `Merch_Haggle_Gesture`, `Heal_Bandage`, `Vend_Push_Cart` (anda). A volta tem de ser cortada por nós.

**O que as medidas dizem [S]:**

- **O começo gravado é lento para jogo:** de 4 a 12 s em 12 dos 17 ofícios. Para o morador serve; para o jogador, cortar para cerca de 1 s ou entrar direto na volta.
- **A altura da bancada quase se repete:** o ponto mais baixo das mãos fica entre 0,81 e 0,88 m em moer, amassar, cortar e escrever. Um móvel só, com o tampo pouco abaixo disso, atende a vários ofícios. Confirmar no nosso corpo.
- **Mãos a distância fixa são as fáceis:** mexer panela, remar, escrever, moer. Na enxada, no trecho em que capina, também: de 0,40 a 0,48 m. A variação maior, até 0,95, é da entrada e da saída. A conta da lâmina está na 193, no `pendencias.md`.

**Quaternius 1 e 2: curtos, de jogo.** `Interact` 2,0 s, `PickUp_Table` 0,8, `Consume` 1,3, `Chest_Open` 1,4, `Farm_Harvest` 2,5, `Farm_PlantSeed` 2,8, `Farm_Watering` 3,8, `TreeChopping_Loop` 1,0, `Fixing_Kneeling` 5,2, `Idle_Torch_Loop`, `Idle_Lantern_Loop`, `Idle_FoldArms_Loop`, `Idle_Talking_Loop`, `Sitting_Talking_Loop`, `Idle_Rail_Loop` (apoiado na grade), `LayToIdle` (levantar deitado). **Os de interagir usam sobretudo a mão esquerda** (`Interact`: 1,56 m contra 0,12 da direita), e por isso servem com a ferramenta na direita: abrir baú ou porta sem largar a enxada.

**Outros:** ACCAD, 220 sem uso (engatinhar, deitar e levantar, viradas, reverência, e os da mulher `Female1`); Mixamo, 36 (puxar peso, girar com a caixa, colher fruta, arrancar planta, carrinho de mão, conversar); Explosive (ferido, atordoado, reviver, diagonais).

### Fontes novas, lidas

| Fonte | O que é | Veredito |
|---|---|---|
| [MoCap Central, amostra](https://www.mocapcentral.com/resources/sample-pack) | 126 gravados em estúdio, dedos incluídos, começo e fim limpos. Assunto misturado. A página não abriu a lista de nomes | **A melhor reserva.** Ver a lista antes de pedir o download |
| [HUMOTO, amostra](https://github.com/adobe-research/humoto) | Gente com objeto, **com o movimento do objeto junto**, no esqueleto do Mixamo, limpo por artistas, 30 quadros. 10% abertos no GitHub: beber da caneca, servir, sentar e beber, erguer cadeira, tirar cesto da prateleira de cima, pegar cadeira caída, arrastar mesa. O resto só por pedido, com prioridade a laboratórios | **A única que traz o objeto gravado.** Útil como régua de como a mão e o objeto andam juntos. Só para pesquisa: não pôr no jogo sem o dono decidir |
| [CMU convertida](https://rancidmilk.itch.io/free-character-animations) | Mais de 2000 | Não: o próprio autor avisa de tremido, e não há dedos |
| [MocapFlow](https://github.com/mocapflow/Free-Mocap-Library-FBX-GLB) | Trechos de 5 s | Não: soltos, sem conjunto |

### A ordem [S]

O critério é a base, e não a quantidade: entra só o que tem uso no jogo, em conjunto do mesmo ator, com começo, volta e fim.

1. **Vida parada:** conversar em pé e sentado, braços cruzados, apoiar na grade. Curtos, sem objeto, e aparecem em todo morador.
2. **Interagir com a mão livre:** `Interact`, `Chest_Open`, `Consume`, `Farm_Harvest`, `Farm_PlantSeed`, `Farm_Watering`.
3. **Trabalho em bancada:** moer, amassar, cortar, mexer panela. Mãos firmes, corpo parado, e um móvel só.
4. **Ferramenta comprida:** capinar, varrer, foice, serrar, machado. Pede antes a ferramenta seguir a linha das duas mãos (193).
5. **Empurrar e puxar:** só se o dono quiser algo que se empurre (214).
6. **Mulheres,** com `Female1` (188).

### Segunda busca de fontes (24/12/2026)

Pedido do dono, pelo ganho que o npc_z06 e o npc_z08 deram. Páginas lidas. Só o do Kevin Iglesias foi baixado e visto em movimento. **[S]** é sugestão do Claude.

**Já em casa:** `visitantes/kirbycope/Mixamo.res` (npc_z06) tem 208 movimentos, listados por dentro. Servem a ideias da base:

- **Arco (255), 25:** `Bow Draw`, `Bow Standing Draw Arrow`, `Aim Idle 01`, `Aim Walk` para 4 lados, `Fire Arrow`, andar e correr para 4 lados, saltar, cair.
- **Outros:** `Fishing Cast` e `Fishing Idle`; `Button Pushing`; `Petting Animal`; pendurar e andar na beirada (`Braced Hang`, `Free Hanging`); `Swimming`, `Treading Water`; `Sword And Shield` (23); `Standing Throw`.
- Cuidado: o primeiro quadro costuma vir repetido (`movimento_novo.md`).

| Fonte nova | O que tem | Veredito [S] |
|---|---|---|
| [Kevin Iglesias, aldeão](https://kevdev.itch.io/human-villager-animations-free) | 62 arquivos, **homem e mulher**: arar, pescar inteiro (lançar, esperar, brigar, puxar), colher, martelar no chão, minerar | **Baixado (09), no npc_z09 e no npc_z10.** Curtos, de jogo. Trazem corpos, ferramentas e cenário |
| [Kevin Iglesias, arqueiro](https://kevdev.itch.io/human-archer-animations-free) | 136 arquivos, homem e mulher: atirar de frente, tirar e guardar arco e flecha, andar e correr para 8 lados | **Baixado (09), nos mesmos.** Traz o guardar, que falta no npc_z06, e o arco, a flecha e a aljava |
| [Kevin Iglesias, básico](https://kevdev.itch.io/basic-motions-free) | 118 arquivos, homem e mulher: parado, falar, virar, andar e correr para 8 lados | **Baixado (09):** dá o pulo e a queda aos dois visitantes |
| [MoCap Central, amostra](https://www.mocapcentral.com/resources/sample-pack) | 126 gravados, com dedos: comer, beber, bêbado, mancar, engatinhar, equilibrar, em dupla | **Baixar 2º.** O download passa por uma loja: é com o dono |
| [Anderson Rohr](https://www.3dart.it/en/free-mocap-anderson-rohr-fbx-packs/) | 176 gravados, 9 pacotes: limpar, conversar, plateia, dia a dia moderno, esporte | Só os de conversar (17) e plateia (22), para a vida parada (243) |
| [CORE4D](https://github.com/leolyliu/CORE4D-Instructions) | **Duas pessoas rearrumando o mesmo objeto**, com o objeto gravado. Aberto. Formato de pesquisa (`.npy`, corpo SMPL-X) | Régua para a carga a dois. Exige conversor novo: só se a cooperação pedir |

**Não servem:** [Humane Basics](https://oudarya.itch.io/human-basics) e [KayKit](https://kaylousberg.itch.io/kaykit-character-animations) (básico, e já temos parecido); [Mesh2Motion](https://mesh2motion.org) (parte é do Quaternius). **Pagos, fora:** [carregar e empurrar, 35](https://www.fab.com/listings/b41098bd-1499-4582-af9c-87a2e361eb57), da mesma Kalungis; [cumprimentar e trocar item em dupla, 176](https://www.fab.com/listings/d1d73f0e-ff08-4f24-bf7c-6a00aef6af77).

**Não encontrado, grátis e pronto para jogo:** dar pezinho, ajudar a levantar, entregar na mão. Abrir porta e puxar alavanca: só pagos nesta busca; em casa há `Interact` e `Chest_Open` (Quaternius) e a porta da Low Poly Girl.

### Proporções: Link, Zelda, os nossos e os dos pacotes (24/12/2026)

Dúvida do dono: os corpos diferentes explicam os bugs? Medido pelas juntas de cada arquivo, em % da altura total, com o cabelo. Desenhos: `_Copias/proporcoes/`.

| % da altura | Link | Zelda | npc65 | npc66 | Mixamo (boneco Y) | Kevin, homem | Kevin, mulher |
|---|---|---|---|---|---|---|---|
| Perna, do quadril ao tornozelo | 50,4 | 51,8 | 44,4 | 44,6 | 46,3 | 44,0 | 45,3 |
| Altura da junta do ombro | 77,5 | 78,3 | 75,1 | 74,9 | 80,4 | 80,0 | 80,2 |
| Braço, do ombro ao cotovelo | 13,8 | 14,0 | 11,8 | 11,6 | 15,3 | 12,9 | 13,3 |
| Antebraço | 11,6 | 12,1 | 12,6 | 12,8 | 15,5 | 10,7 | 11,0 |
| Braço inteiro | 25,4 | 26,1 | 24,4 | 24,4 | 30,8 | 23,6 | 24,3 |
| De um ombro ao outro | 16,5 | 15,2 | 22,0 | 17,0 | 21,0 | 22,0 | 18,1 |

- **As nossas juntas estão no lugar certo** dentro do corpo, vistas de frente. A diferença é do corpo desenhado.
- **Só os nossos têm o antebraço maior que o braço.** Ombro mais baixo, com o cotovelo na mesma altura.
- **Link e Zelda são pernudos;** o Link tem ombro estreito. A cabeça tem quase a mesma altura (Link 17, npc65 16, Zelda 16, npc66 17,5), mas os olhos deles ficam mais embaixo: a 37% e 39% da cabeça, contando do queixo; na npc65, a uns 46%; na npc66, a uns 40% (os dois nossos lidos no desenho).
- **Isto causa os bugs? Um deles, sim, medido:** a caneca na mesa. O nosso braço esticado tem 43 cm, onde o do Mixamo teria uns 55, e o tronco curvava 52° para completar. Dobrar mais o joelho baixou para uns 38°. Nos outros, não está provado [S]. A favor: o braço do Mixamo é 26% maior que o nosso. Copiando só os giros, a mão para em outro lugar, e é por isso que ela pede correção ao segurar. Contra: a npc55 e a npc64 têm o mesmo corpo, e a diferença dos socos era o limite do ombro.
- **A npc67, de proporção nova (25/12/2026),** em % da altura: braço 14,2, antebraço 13,2, braço inteiro 27,5, perna 46,7, ombro a ombro 20,9. O braço ganhou 5,5 cm e a perna 4,5. **O braço maior ajudou:** o tronco curva menos ao tirar da mesa de 0,75 m (caneca 33° contra 39°, espada 29 contra 36, enxada 37 contra 42, graveto 27 contra 35).
- **O corpo do Kevin Iglesias é o mais parecido com o nosso** em braço inteiro, perna e largura do ombro. Os movimentos dele devem pedir menos correção [S].

## Pessoa e objeto: o que falta na nossa estrutura (24/12/2026)

Continua "NPC e objetos" e "Propor, combinar e fazer junto". **Conclusão: a parte de achar, reservar e ocupar está no padrão. Falta separar a ação do objeto, e dar resultado à ação.**

| Quem | Como faz | Nós |
|---|---|---|
| [The Sims](https://qrg.northwestern.edu/papers/Files/Programming_Objects_in_The_Sims.pdf) | O objeto traz a lista de interações, cada uma com o teste se aparece agora e o quanto oferece | Temos: `Interagivel`, `aceita`, `opcoes`. Falta oferecer (13) |
| [Conan Exiles](https://www.conanexiles.com/wp-content/wiki/3607822381.html) | Cada lugar do objeto tem quatro estados: desligado, livre, reservado (a caminho) e em uso. Tem listas de **condições** e de **funções** que se somam, distância e giro aceitos, e tempo para desligar e religar. **Duas saídas:** pedida, que termina o movimento, e forçada, na hora | Temos reserva, ocupante e as duas saídas (`ocupacao.gd`: `deixar` e `soltar`). A condição em dado é só `exige`, um tipo de objeto. Falta o desligado: planta colhida, que volta depois |
| [Unreal, Smart Objects](https://dev.epicgames.com/documentation/en-us/unreal-engine/smart-objects-in-unreal-engine) | Atividades no mapa, usadas por reserva. O detalhe da página não abriu | Igual, no geral |
| [Unreal, Motion Warping](https://dev.epicgames.com/documentation/en-us/unreal-engine/motion-warping-in-unreal-engine) | Só em um trecho marcado do movimento o corpo é levado ao alvo | Temos algo assim no pegar (`pegar.json`) |
| [Unreal, Contextual Animation](https://vorixo.github.io/devtricks/contextual-anim/) | Uma tabela com papéis serve para duas pessoas **e para pessoa com objeto parado**, como a cadeira | É a 149. Fazer uma tabela só para os dois casos |
| [Zelda, a palestra](https://www.thumbsticks.com/gdc-17-breath-of-the-wild-science-lies) | Elementos (fogo, água) mudam o estado de materiais e uns aos outros; **material não muda material.** Poucas regras, muitas combinações | É o modelo para a 135: o objeto declara **o que é**, e não com quem combina |

### Proposta [S], sem aprovação do dono

Hoje o jeito de usar mora na classe do item (`classes_de_item.json`, coluna `usar`): a enxada faz sempre a mesma coisa, em qualquer lugar. Separar em quatro perguntas, cada uma em uma tabela:

| Pergunta | Onde fica |
|---|---|
| **Como se segura?** | `pegadas.json` e `classes_de_item.json`: já existem |
| **O que se faz?** | **Nova:** uma linha por ação (capinar, cortar, mexer, encher), com começo, volta e fim, a mão que manda, a altura do trabalho, o instante em que faz efeito, e se dá para interromper |
| **Onde se faz?** | O `Posto` diz só o lugar e a ação que aceita. Bancada e fogão deixam de precisar de código próprio |
| **O que muda?** | A 135: ação + o que a coisa é = resultado. `cavar` em `terra` = `terra_cavada`. Vale para a enxada de hoje e para a pá de amanhã |

Ganhos: movimento novo entra em uma linha; ferramenta nova herda as ações da classe; jogador e morador usam a mesma tabela.

**Cinco relações, da mais simples à mais difícil:** levar (pronto); pegar e pôr (pronto; falta pôr em lugar certo, como gancho e prateleira); usar parado em um lugar; usar no mundo, com resultado (135); entre duas pessoas (150, 149). A 135, a 149 e a 150 esperam a permissão do dono.

## Procurado e não encontrado

| Assunto | O que procurei | O que achei no lugar | Como resolver |
|---|---|---|---|
| **Corpo e roupa** | Homem e mulher devem ter a mesma malha? | Ninguém compara | Decidir pelo teste da primeira roupa |
| | Separar sozinho a roupa do corpo em um modelo que já existe, casca só | Estudos de 2026 sem código publicado. Na prática, geram as peças separadas | Cortar à mão ou gerar separado |
| | Emenda em estilo de planos retos, pintado à mão | A regra do osso só, que não depende do estilo | Testar na npc04 |
| | Peso de várias malhas por pessoa, com 100 pessoas, na Godot | Só a regra: cada peça é mais um desenho, e mais um na sombra. **Ninguém mediu na Godot** | **Medido por nós (21/12/2026), ver "Peças por pessoa: medido"** |
| | Quem já usou `set_bone_skin_scale` em jogo | Só o manual. Tem dias de vida | Tarefa 59 |
| **Movimento** | Lista dos melhores do Mixamo | Catálogos com nomes | O dono escolher, vendo |
| | Correr natural, passo a passo, em código | O autor do Little Polygon prometeu a parte 3, e ela não aparece no site | A palestra do Overgrowth |
| | Regras para câmera de cima com 6 cabeças | Conselhos para pixel art | Comparar na fila de moradores |
| | Movimentos feitos para meio anime | Nada grátis e específico | Mixamo com inclinação e pausas por código |
| | Como Red Dead Redemption 2, Assassin's Creed e Kingdom Come montam o trabalho dos moradores | Nenhuma palestra: só tutoriais e projetos pequenos | Conan Exiles e The Sims bastam |
| | Um movimento só para várias ferramentas | As peças soltas, em Unity | Testar na 193 |
| **Cooperação** | Jogo em que o jogador é mais fraco que os NPCs e depende deles | Em [Bellwright](https://store.steampowered.com/app/1812450/Bellwright/) e Little King's Story, os moradores fazem quase tudo, mas o jogador **manda**. Igual, nenhum. O mais perto é o [Crosston Tavern](https://escholarship.org/content/qt4075b3xc/qt4075b3xc_noSplash_6db6155550fc28beefa0cade5fdc21fc.pdf), um protótipo em que os moradores têm os próprios objetivos e o jogador só influencia **[R]** | É a parte nova do jogo. Testar com o dono |
| | NPC e jogador carregando algo juntos, com curvas | Duas pessoas e uma viga, sem explicar a curva | Tarefa 31 |
| | Dar pezinho ou segurar porta com um NPC | Só a técnica de mover em dupla | Quando chegar a tarefa 12 |
| **Casas** | NPC dentro da casa com o telhado fechado | Nada | Regra nossa |
| | Construção voxel ou low poly, com pessoa low poly | Só sobre personagens | O dono decide, olhando |
| **Bastidores** | Valheim, Animal Crossing, Coral Island, Palia e Dinkum contando como fizeram | Resenhas e listas | Seguir sem |
| | Palestras da GDC de 2026 sobre personagens em peças | Só os títulos | Ver a lista no alto |
| **Arquivos** | Tamanhos de imagem e triângulos por roupa no Dota 2 | A página oficial abre sem o texto | Usar a nossa medida |
| | Coordenadas da imagem do personagem de World of Warcraft | Página bloqueada | Não precisamos |
| | Quanto a malha compacta da Godot economiza | O anúncio não traz o número | Sem efeito: já está ligada |
| | Pilha de folhas com pessoas de várias peças, na Godot | Só as regras do manual, e nenhum exemplo | Testar com 2 modelos |
| | Como Stardew e RimWorld convertem progresso antigo | Páginas bloqueadas | Factorio, Cataclysm e Thrive bastam |
| **Programas** | Que placa de vídeo o Hunyuan3D-Part pede | Não está escrito | Só se formos usar |

## Personagens prontos com movimento (23/12/2026)

Pedido do dono: mais referências para os visitantes, quanto mais completo o movimento, melhor. Vistos: Fab (311 anúncios grátis lidos por dentro), Sketchfab (667 modelos animados, pelo número de movimentos), itch.io, loja da Godot, Unity, Tripo e GitHub. **Baixados e abertos:** pastas 07 a 13 do `assets.md`. Quadros: `_Docs/candidatos_movimento.png`.

**No mapa, por decisão do dono:** Scarlet (npc_z05), 3D Player Controller (npc_z06), Low Poly Girl (npc_z07) e RPG Animations (npc_z08). **O que cada um ensina:**

1. **Scarlet Demon:** o estilo mais perto do nosso, e começo e parada da corrida feitos pelo autor. Não agacha nem empurra.
2. **3D Player Controller:** o movimento mais completo. O corpo é um manequim. [Demonstração no navegador](https://timothycope.com/godot-3d-player-controller-addon/).
3. **Motion Matching Demo:** pessoa gravada, sem laço. É a referência de "natural". Usar como visitante pede cortar as gravações ou rodar o programa do autor.
4. **KayKit:** cabeçudo, mas completo no dia a dia: senta, deita, pega.
5. **Rosalie:** só para ver andar e parar.

**Achados e não baixados:**

| O que | Por quê |
|---|---|
| Unity-chan (31), PicoChan e RPG Tiny Hero Duo | Só pela loja da Unity, com conta e termos |
| [Magnum Motion Lite](https://posthuman-interactive.itch.io/magnum-motion-lite), 85 | São os movimentos do Quaternius, que já temos |
| [Medieval Assassin Girl](https://www.fab.com/listings/2986b290-90ed-4a0e-a891-cacf442033f9), 49 | O `.fbx` oferecido é `base_mesh`, de 8 MB: pelo nome e pelo tamanho, só o corpo. Os movimentos devem vir na versão da Unreal. Não foi aberto |
| [GASP na Godot](https://github.com/yunikeil/Godot-Motion-Matching-GASP), 1.374 | Precisa da Unreal para montar. A versão pronta é um `.exe` de autor pouco conhecido: não rodar |
| [Biblioteca da Ready Player Me](https://github.com/readyplayerme/animation-library), uns 120, homem e mulher | Só movimento, sem personagem. Reserva |
| Link do Ocarina of Time (573) e treinadores do Pokémon Masters (39), no Sketchfab | Tirados de jogos comerciais |
| Tripo | A galeria tem corpos com ossos, mas nenhum filtro de movimento |

## Vilas com muita gente e lutas ao longe (24/12/2026, tarefa 198)

Pedido do dono: o máximo de pessoas possível, com NPCs lutando ao longe contra "monstros" ou outros NPCs. **[lido]** é a página aberta; **[resumo]**, só o resumo da busca; **[nosso]**, medido ou lido no projeto.

| O que os outros fazem | Fonte |
|---|---|
| **S.T.A.L.K.E.R.:** duas vidas. A uns 150 m do jogador, a pessoa inteira. Mais longe, sem animação, som nem caminho detalhado: anda por um mapa grosso de pontos. **A luta longe não é encenada: cada lado joga na sua vez, e o resultado sai de uma fórmula com sorte.** Alguém pode fugir ou morrer. Quem viu o fato vira notícia para o jogador | [entrevista com o autor](https://www.gamedeveloper.com/game-platforms/interview-inside-the-ai-of-i-s-t-a-l-k-e-r-i-) **[lido]** |
| **Veloren:** o mesmo desenho, "carregado" e "simulado"; o simulado decide 1 vez a cada 10 quadros | `pesquisa2.md`, V1 e V18 **[lido]** |
| **Bannerlord:** o contrário, todos inteiros e em paralelo na batalha. O conjunto é limitado por uma opção de tamanho | [blog](https://www.gamebanshee.com/k4h4h) **[resumo]** |
| **The Magic Circle:** cada criatura pensa na sua vez, em rodízio; aliado, em luta ou na tela pensa sempre, e por mais um tempo depois | [artigo](https://gamedeveloper.com/programming/optimizing-ai-for-the-magic-circle) **[resumo]** |
| **Milhares de NPCs, palestra da GDC:** níveis de detalhe para a IA, sem que quem escreve as rotinas precise saber deles | [GDC](https://gdcvault.com/play/1035718/Supporting-Thousands-of-NPCs-in) **[resumo]** |
| **Godot, 1000 animados:** palestra de 04/2026 diz que 100 `AnimationPlayer` já pesam, e que uma mudança recente na Godot ajuda. Não diz qual, nem tem código | [GodotCon](https://talks.godotengine.org/godotcon-ams-2026/talk/RXLHDR/) **[lido]** |
| **Godot, 300 a 36 quadros por segundo** em computador fraco: sem corpo de física, no chão por raio, animação desligada fora da tela | [fórum](https://forum.godotengine.org/t/performance-of-crowds-of-animated-rigged-characters-in-3d/130409) **[lido]** |

**O que isto diz para nós.** O corpo inteiro cabe em 80 pessoas **[nosso]**. Mais que isso não vem de aliviar uma peça: vem de não ter o corpo inteiro em quem está longe. **Proposta do Claude, em três faixas, uma por vez e medindo cada uma:**

1. **Perto:** como hoje.
2. **À vista, mas longe:** o mesmo corpo, que anda, pensa e se anima em passos alternados. A animação já reveza acima de 60 à vista **[nosso]**. Falta o passo do `Humano`, que é a maior parte do custo.
3. **Fora de vista e longe:** sem corpo. Só um registro: quem é, onde está, o que faz, quanta vida tem. Anda em linha entre pontos do mapa. A luta se decide por turnos e fórmula, com os números de `golpes.json`. Ao chegar perto, o corpo aparece no lugar certo, com a vida que sobrou.

A faixa 3 é a que permite centenas, e precisa que a pessoa exista sem o corpo: é a mesma peça de que o salvar precisa. **Limite do mapa de hoje [nosso]:** ele tem 90 m de lado, e do alto se vê quase tudo. Nele só a faixa 2 ajuda; a 3 pede mapa maior (132).

### Segunda busca, por ajudante (24/12/2026)

**[lido]** e **[resumo]** são do ajudante; a principal não reabriu as páginas. Medidas são dos autores, em outras máquinas.

- **Não há atalho na Godot para centenas de corpos inteiros.** Caminho: passo alternado para quem está longe, e figurante leve, sem corpo, para multidão.
- **Passo alternado sem tranco:** nos passos pulados, somar velocidade × tempo à posição. O `move_and_slide` usa sempre o tempo de um passo só. Estimativa, com 60 de 100 longe: 3 ms a 1/2, 4,6 a 1/4.
- **Antes disso, medir:** dos 10,3 ms do `Humano`, só uns 5,8 têm dono. Suspeitos, não medidos: `pedir_passagem`, `acompanhar_queda`, `corpo_ocupado`, `desviar` e os `test_move` de `subir_degrau`. Em um [relato](https://github.com/godotengine/godot/issues/93184) **[lido]**, o culpado era o degrau do próprio usuário.
- **Figurante com a animação gravada em textura:** [plugin da antzGames](https://github.com/antzGames/Godot_Vertex_Animation_Textures_Plugin) **[lido]**, 2000 figuras a 349 quadros por segundo; menos de 8192 vértices, sem mistura de movimentos, grava pelo Blender. [Alternativa](https://github.com/GalamilGames/godot-vertex-animation-plugin) **[lido]** que grava da Godot, sem números.
- **Pessoa como registro:** 4000 inimigos 2D em listas, 12,5 ms, contra 91,3 em nós ([artigo](https://forum.godotengine.org/t/thousands-of-2d-enemies-in-plain-gdscript-flat-arrays-a-counting-sort-grid-and-multimesh/146378) **[lido]**). GDScript basta para centenas.
- **Assassin's Creed Unity:** 40 pessoas completas e 10 mil figurantes, trocados sem se notar ([GDC](https://www.gdcvault.com/play/1022141/Massive-Crowd-on-Assassin-s) **[resumo da palestra]**). **É o modelo a seguir [Claude]:** número fixo de corpos completos, reaproveitados.
- **Não agora:** threads por pessoa (as peças se consultam muito) e trocar de motor.
- **Experimento de um dia, em cópia (257):** contar passos de física por quadro com 100 pessoas; cronometrar cada peça; repetir a 30 passos, só para saber se a física em dobro é o gargalo; pôr 60 em 1 a cada 2 e 1 a cada 4. Passa com 100 abaixo de 16,6 ms, sem tranco nem corpo na parede.

### Medidas com 100 pessoas (257, por ajudante, 24/12/2026)

100 npc60 passeando, sem janela, com o jogo do dono aberto: valem as proporções, não os milissegundos.

- **Onde vai o tempo dos scripts por passo (11,7 ms):** `Humano` 68%, sendo `move_and_slide` 25%, acelerar 7%, `animador.mover` 7%, girar 6%, `subir_degrau` 5%; `Rosto` 8%; `Cabeca` com `Pernas` 6%; `Atencao` 4%; gravador da tecla 9, 1%; sem dono, 12%. **Nenhum desperdício achado:** a maior peça é da Godot.
- **A física em dobro existe.** A 60 passos por segundo, 1,6 a 4,8 passos por quadro (quadro de 26 a 81 ms); a 30 passos, sempre menos de 1 (8 a 13 ms). Cada passo custa uns 13 ms, e o atraso se acumula.
- **Passo alternado em 60 das 100:**

| | Completo | 1 a cada 2 | 1 a cada 4 |
|---|---|---|---|
| Scripts por passo | 11,1 ms | 9,3 (-16%) | 7,4 (-34%) |
| Quadro, mediana | 25,5 ms | 16,7 | 10,8 |
| Maior giro em um passo | 28° | 51° | 87° |
| Maior salto em altura | 2,0 cm | 5,7 | 20,1 |
| Pessoas mais de 2 cm dentro de parede ou objeto | 0 | 1 (9,6 cm) | 16 (até 21 cm) |

- **Conclusão:** 1 a cada 4 deste jeito está descartado. 1 a cada 2 chega ao limite de 16,6 ms sem folga, e com 1 pessoa entrando na parede: **não passou no critério.** Serviria só fora da tela, com passo completo para quem está perto de parede ou degrau. **Não testado:** essa trava, a imagem, a janela com a placa de vídeo, e o computador livre. O protótipo não foi guardado.
- **O que ficou no jogo (25/12/2026):** o passo leve, em que a pessoa segue andando na mesma velocidade em vez de parar. Só anda reto, no chão, sem curva fechada, e até onde já olhou que está livre (0,3 m). Em blocos alternados, sem janela e com o computador ocupado: à vista, 20,9 para 18,0 ms; fora da tela, 16,1 para 13,6. Dentro de parede, objeto ou pessoa: 0 cm, com 40 apertadas. Mais passos leves seguidos (11) e olhar mais longe (0,6 m) não renderam mais.
- **Não pesam:** mover o corpo (0,2 ms por 100), a suavização da Godot, o desvio entre pessoas e as três áreas de cada uma (uns 2 ms juntas). **Pesa** o passo inteiro: o `move_and_slide` sozinho, uns 0,07 ms por pessoa.

## Repositórios novos e réguas de estilo (24/12/2026, por ajudante)

| Projeto **[lido]** | O que ler | Que pergunta responde |
|---|---|---|
| [MineColonies](https://github.com/ldtteam/minecolonies), Java | `TravellingManager.java`, `IWorkOrder.java` | NPC viajando sem corpo; como descrever uma obra. **O melhor** |
| [working_villages](https://github.com/theFox6/working_villages), Lua | `jobs/builder.lua` | Parar e retomar obra: o próximo bloco fica no marco da obra, não no NPC |
| [godot-goap-demo](https://github.com/Void-n-Null/godot-goap-demo), C# | `ResourceReservationManager.cs` | Dois NPCs não irem ao mesmo objeto |
| [GdPlanningAI](https://github.com/WahahaYes/GdPlanningAI) | `examples/objects/` | Estação nova sem mexer no NPC: o objeto oferece as ações |
| [godot_voxel](https://voxel-tools.readthedocs.io/en/latest/streams/) | página de gravação | Salvar só o que mudou |
| [voxelgame](https://github.com/Zylann/voxelgame) | `random_ticks.gd` | O mundo mudar sem percorrer tudo |
| [VoxeLibre](https://github.com/VoxeLibre/VoxeLibre), Lua | `mcl_bows/bow.lua` | Números do arco (255): carga cheia em 0,5 s, flecha a 40 m/s, andar lento ao puxar |
| [GodotIK](https://github.com/monxa/GodotIK) | `addons/libik/script/` | Limitar o cotovelo ao puxar a corda |

- **Lacuna:** nenhum projeto aberto na Godot com braço de arco por IK.
- **Proporção, fonte fraca (guia de desenho):** anime de 6 a 8 cabeças; ombro de 1,5 a 2 cabeças; mão de 2/3 do antebraço; pé do tamanho do antebraço; olho de 1/5 da largura da cabeça. É faixa, não aprovação.
- **Sombreado:** [Team Fortress 2](https://www.valvearchive.com/archive/Other%20Files/Publications/Mitchell-IllustrativeRenderingInTF2%28Siggraph07%29.pdf) **[lido em trechos]**: luz suavizada e depois rampa, contorno de luz, sombra fria e não preta, mais contraste no peito que no pé. [Dungeon & Fighter](https://www.invenglobal.com/articles/22927/natural-toon-shading-techniques-from-a-dungeon-fighter-technical-artist-at-neople) **[lido]**: cor de sombra escolhida por parte.
- **Personagens originais grátis, para comparar:** [Universal Base Characters](https://quaternius.itch.io/universal-base-characters) **[lido]** e [Base Rigged Stylized Humanoid](https://opengameart.org/content/base-rigged-stylized-humanoid-character-yw) **[resumo]**, o mais perto do estilo.
- **Para pesquisar depois:** o que o NPC fez enquanto estava longe; devolver a tarefa quando ele falha; gravação segura do progresso.

## Itens prontos para trocar os provisórios (24/12/2026, tarefa 258)

Por ajudante, que leu páginas e listas, sem ver os modelos: a combinação com o cenário é estimativa. Nada baixado. Antes de baixar, conferir o `LEIA-ME.txt` do Arquivo Morto.

- **Base sugerida: KayKit,** de um autor só, cores simples em uma imagem de degradês. [Adventurers](https://github.com/KayKit-Game-Assets/KayKit-Character-Pack-Adventures-1.0), **que já temos** (espadas, machados, flecha, aljava, escudos, caneca); [RPG Tools Bits](https://kaylousberg.itch.io/rpg-tools-bits) (picareta, machado, martelo, bigorna, lanterna); [Dungeon Remastered](https://github.com/KayKit-Game-Assets/KayKit-Dungeon-Remastered-1.0) (barril, caixa, baú, mesa, cadeira, cama, prateleira).
- **Completam:** [Medieval Hexagon](https://github.com/KayKit-Game-Assets/KayKit-Medieval-Hexagon-Pack-1.0) (balde, saco, carrinho, alvo), [Resource Bits](https://kaylousberg.itch.io/resource-bits) (madeira, pedra), [Restaurant Bits](https://github.com/KayKit-Game-Assets/KayKit-Restaurant-Bits-1.0) (comida).
- **De outros autores, a recolorir:** [cestos](https://rg-poly.itch.io/medieval-props-small-pack-low-poly), [enxada](https://poly.pizza/m/qSLKS3hk81), [enxada, pá e graveto](https://hakanbacon.itch.io/tools-n-sticks), [arco em repouso e puxado, lança](https://assetlab3d.itch.io/low-poly-medieval-weapon-shield-pack).
- **Sem boa opção:** banco comprido (fica o nosso) e feixe de lenha.
- **Teste feito [nosso]:** espada, machadinha, flecha e caneca do Adventurers, no tamanho das nossas (`_Copias/bloco_258/itens_4.png`, sempre a nossa à esquerda). **De longe, leem-se melhor; na mão, destoam:** lâmina com o triplo da largura, estilo de brinquedo, e a mão da npc60 não fecha no cabo (12,6 mm dentro na espada e 15 na machadinha; o limite é 5). Servem para móveis, caixas e barris, que ninguém fecha a mão em volta **[suposição, não testado]**. Para ferramentas e armas, melhor as nossas, um pouco mais largas e com mais cor.

## Colocar com cuidado e objeto que crava (24/12/2026, tarefa 254)

- **Colocar em posição exata:** o costume é mostrar um fantasma do objeto no lugar, verde se cabe e vermelho se não, refeito a cada quadro ([exemplo](https://assetstore-fallback.unity.com/packages/tools/input-management/object-placement-288722)) **[resumo]**. Já temos o `cabe_em` e o `ser_posto` do `Carregavel` **[nosso]**.
- **Cravar:** ao bater, zerar as velocidades, `freeze` e prender ao que foi atingido, para ir junto com ele ([fórum](https://forum.godotengine.org/t/throw-spear-rigidbody2d-and-freeze-it-on-impact/130421)) **[resumo]**. Dois perigos: o giro já mudou quando a batida é avisada, e objeto rápido atravessa parede fina. A cura dos dois é um raio à frente a cada passo, que diz onde vai bater antes de bater.
- **Quanto entra** por material não apareceu em nenhuma fonte: será coluna nossa.
