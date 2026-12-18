# Para o Claude Code: animações e modelos prontos

Do Claude Web, a pedido do dono. Ele decidiu que não vale a pena brigar para criar o que já existe de graça, e citou a corrida como exemplo. É pesquisa e sugestão, ele ainda não aprovou nenhum pacote nem tarefa nova.

Não baixei nem testei nada. O que está aqui vem das páginas dos autores e de relatos em fóruns e no GitHub, alguns de versões anteriores à 4.8.

## O ponto principal

As animações prontas são feitas para modelos **com esqueleto**. Os nossos são de peças soltas, então não servem direto.

Sugestão: dar aos nossos personagens um esqueleto humanoide padrão, com cada peça presa inteira a um osso, para o visual de cubos não entortar. A partir daí, qualquer animação humanoide serve para todos, inclusive para os moldes futuros da tarefa 10.

**Fazer o esqueleto já nascer igual ao do Quaternius.** Quase todo problema relatado vem de **adaptar a animação de um esqueleto para outro diferente**. Como nós geramos os modelos por código, podemos evitar isso, fazendo o nosso esqueleto já nascer **com os mesmos ossos, nomes e pose de repouso do esqueleto do Quaternius**. Assim a animação entraria quase sem adaptação.

O que sobra para resolver é a diferença de proporção entre o corpo deles e o nosso, principalmente a altura do quadril.

`aparencia.gd` já aceita esqueleto e nomes de animação diferentes, então o resto do jogo não deveria mudar. O `acenar`, que mexe em partes pelo nome, é o que merece mais atenção. Como fazer é com você.

## Animações

| Pacote | Licença | O que interessa |
|---|---|---|
| [Universal Animation Library](https://quaternius.itch.io/universal-animation-library), Quaternius | CC0 | 45 grátis. Locomoção, empurrar e sentar existem na coleção, mas a página não diz quais estão na parte grátis |
| [Universal Animation Library 2](https://quaternius.itch.io/universal-animation-library-2), Quaternius | CC0 | 42 grátis. Parado e andando **carregando**, acenar, plantar, colher |
| [Character Animations](https://kaylousberg.itch.io/kaykit-character-animations), KayKit | CC0 | Mais de 100. Andar, correr, pular, sentar, deitar, acenar, cavar, martelar, picareta, pescar. Feito para bonecos cabeçudos, pode ficar estranho nos nossos |

Começaria pelas duas do Quaternius, de proporção mais humana. A do KayKit fica como reserva para trabalho com ferramentas.

**Evitar o Mixamo neste projeto.** Pode ser usado em jogos, mas não permite distribuir os arquivos originais de animação, e a base pode ir para um GitHub público um dia.

## Problemas relatados

| Problema | Causa apontada | Saída apontada | Fonte |
|---|---|---|---|
| Osso fica torto depois de trocar de animação | Uma animação mexe em um osso que a seguinte não mexe, e ele fica onde estava | Todas mexerem em todos os ossos, ou ligar `deterministic` no AnimationPlayer. A segunda pode dar tranco na troca | [Fórum da Godot](https://forum.godotengine.org/t/bone-poses-getting-messed-up-when-going-from-one-retargeted-animation-to-another/130611) |
| Ossos parados somem da animação ao importar | A Godot remove trilhas que não mudam | `remove_immutable_tracks=false` na importação | [GitHub](https://github.com/bpenwell/CraterBowl/issues/388) |
| Tronco gira uns 90 graus | Opção `fix_silhouette` ligada | Deixar desligada | [GitHub](https://github.com/bpenwell/CraterBowl/issues/388) |
| Personagem meio preso na pose em T | Modelo e animação com poses de repouso diferentes | Os dois na mesma pose antes de adaptar | [Fórum da Godot](https://forum.godotengine.org/t/retargeted-animations-look-weird/108751) |
| Membros entortam em personagem voxel | O modelo foi preso ao esqueleto de forma automática | Cada peça presa inteira a um osso | [itch.io](https://itch.io/post/9785426) |

## Muitos NPCs

Segundo um [relato no fórum](https://forum.godotengine.org/t/performance-of-crowds-of-animated-rigged-characters-in-3d/130409), mais de 50 personagens animados na tela é viável, e mais de 200 desligando a animação de quem está longe ou fora da tela. As dicas:

- AnimationPlayer em vez de AnimationTree. Já é o que usamos.
- Poucos ossos. O esqueleto do Quaternius tem 65, boa parte nos dedos. Vale ver se dá para deixar os dedos de fora.
- O deslocamento deve vir do código, nunca da animação. Já é assim aqui.

## Objetos e cenário em voxel

| Pacote | Licença | O que é |
|---|---|---|
| [Medieval Theme Voxels](https://opengameart.org/content/medieval-theme-voxels-asset-pack) | CC0 | 363 modelos em `.vox` |
| Voxel pack 06, Medieval assets, no itch.io | CC0 | Objetos medievais |

O nosso cubo de cenário tem 0,055 m, e pacote com cubo maior vai parecer de outro jogo. O problema mais repetido é a mistura de estilos. Para nós, isso vira três perguntas antes de aceitar um pacote:

1. O cubo tem, ou pode ter, o nosso tamanho?
2. As cores podem passar para a nossa paleta?
3. A licença é CC0, ou CC-BY com crédito?

---

# Terceira tabela, a dos modelos

**A ideia é do dono.** Ele provavelmente vai usar personagens gratuitos da internet, gosta de voxel em estilo anime, e quer usar a vila como lugar de teste para ver qual modelo fica melhor. "Vanilla" é o nosso visual atual. Ainda não pediu para fazer.

## Como se encaixa

| Tabela | Diz | Exemplo |
|---|---|---|
| NPCs | Quem é | npc01 usa o molde rapaz |
| Moldes | Como é | rapaz anda a 1,5 m/s e usa a aparência rapaz |
| **Modelos**, nova | Como aparece | rapaz, na coleção vanilla, é `1-rapaz.glb` |

O campo `aparencia` de `moldes.json` já aponta para o visual. A tabela nova entra depois dele, e as outras duas não precisam mudar.

## Coleções

Os modelos ficam agrupados em **coleções**, como os pacotes de textura do Minecraft. Uma escolha só troca a vila inteira:

| Aparência | vanilla | chibi |
|---|---|---|
| rapaz | 1-rapaz.glb | knight.glb |
| moca | 2-moca.glb | cleric.glb |
| velho | 3-velho.glb | não tem, usa o vanilla |

## Comportamento esperado

1. **O que falta em uma coleção usa o vanilla.** Dá para testar um pacote com um personagem só.
2. **Trocar com o jogo aberto**, no Modo Editor, para comparar na hora, na mesma praça e na mesma luz.
3. **Uma pessoa pode usar um modelo de outra coleção**, como exceção só dela.
4. **Trocar o modelo não muda mais nada**: nem lugar, nem progresso, nem o tamanho do corpo.
5. Foto automática da praça em cada coleção. Assim o dono compara pelo celular.

## O que cada modelo precisa informar

- arquivo, e ajuste de tamanho, giro e altura
- nome das animações, quando forem diferentes das nossas
- autor, link e licença. Isso já serve de arquivo de créditos

## Cuidado com o estilo chibi

O corpo padrão tem 1,76 m. Um boneco cabeçudo com essa altura tem perna e braço curtos, então sentar, carregar e acenar podem ficar deslocados. Talvez o ponto de carga e a altura ao sentar precisem de ajuste por modelo.

## Candidatos para o teste

Não baixei nenhum. Tudo vem das páginas dos autores, conferir a licença de novo ao baixar.

**Para começar**

| Pacote | Licença | Observação |
|---|---|---|
| [Voxel Chibi Adventurers](https://zaddyfi.itch.io/chibi-adventurers), ZaddyFi | CC0 na parte grátis | 14 heróis grátis, com armas e chapéus. `.vox` e `.glb` com esqueleto, peças separadas, uma paleta só |
| [Voxel Nature Kit](https://zaddyfi.itch.io/nature-kit), ZaddyFi | CC0 na parte grátis | 121 modelos de natureza, **do mesmo autor**, então deve combinar com os personagens. Frente em +Z, como os nossos. Cubo de 0,1 m, o nosso é 0,055 m |

**Estilo anime**

| Pacote | Licença | Observação |
|---|---|---|
| [Voxel Maids](https://staycalmlad.itch.io/voxel-maids), StayCalmLad | O autor libera uso em qualquer projeto e modificação, sem citar uma licença formal | `.vox` e `.obj`. Sem esqueleto |
| [Chibi boys](https://sketchfab.com/3d-models/chibi-boys-voxel-file-free-9960f7e2eadd4fb49ee0253f141c6413) | CC-BY, exige crédito | Vem com o arquivo voxel. A página não fala em esqueleto |
| [Voxel Chibi Character](https://sketchfab.com/3d-models/voxel-chibi-character-4a69f000378941a3b2a546ee4dbb6cab) | CC-BY, exige crédito | A página não fala em esqueleto |

**Referência de rosto:** [Chibi Voxel Adventurers](https://kenji-game.itch.io/chibi-voxel-adventurers-character-pack), de kenji-game, tem quatro expressões: normal, piscando, sorrindo e triste. É feito para Unity e não confirmei preço nem licença. Vale pela ideia, porque expressão é importante em um jogo de NPCs.

**Não usar**

- Pacotes do monogon (maxparata). Vários são CC-BY-ND, que proíbe distribuir versão modificada, e ele não permite redistribuir os arquivos. Não combina com uma base pública.
- Pacote sem licença escrita. O Voxel Chibi Fox Hat Girls é um deles, bonito, mas seria preciso perguntar ao autor.
- Personagem de anime conhecido, mesmo marcado como grátis.

Modelo com esqueleto próprio e animação do Quaternius é justamente o caso em que aparecem os problemas relatados mais acima.

---

# Fechamento

## Regra sugerida

Dar preferência a CC0. CC-BY serve, desde que o crédito ao autor apareça no jogo. Anotar autor, link e licença de tudo, mesmo quando não for obrigatório.

## Teste pequeno antes de mudar tudo

Um só personagem, com esqueleto, usando a corrida pronta, ao lado do atual. Se o dono achar melhor, vira tarefa e vale para todos. Se não, nada foi perdido.
