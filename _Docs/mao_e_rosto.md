# Mão com ferramentas, e rosto

Pedido do dono em 21/12/2026: vem **antes das roupas**. Como a mão segura graveto, espada, enxada e caneca; e como fica o rosto lutando, apanhando e conversando. **A mão está feita (21/12/2026),** com os quatro objetos. O rosto o dono aprovou fazer em 22/12/2026, em uma pessoa nova. Falta fazer.

# Parte 1: a mão

## O que já temos

- Quatro ossos por mão: `Hand`, `Fingers` (os quatro dedos juntos), `Pontas` e `Thumb`. Dá para abrir, fechar e envolver um cabo. Não dá para mexer um dedo só.
- `maos.gd`: leva a palma a um ponto, com o cotovelo certo. Serve à segunda mão. As contas estão no `braco.gd`. Mão aberta em caixa (21/12/2026). `dedos.gd`: fecha cada mão em uma pegada de `dados/pegadas.json`.
- **Objeto em uma mão (21/12/2026):** graveto, caneca, enxada e espada. As peças, as tabelas e a receita de objeto novo estão no `estrutura.md`.
- **Movimentos, já baixados** (`_Arquivo/Biblioteca de animacoes/`), sem precisar de nada novo:

| Uso | Quaternius 1 (`02`) | Quaternius 2 (`03`) | Mixamo (`00`) |
|---|---|---|---|
| Espada | `Sword_Idle`, `Sword_Attack` | `Sword_Regular_A`, `_B`, `_C` e as voltas `_Rec`, `Sword_Regular_Combo`, `Sword_Heavy_Combo`, `Sword_Block`, `Sword_Dash` | |
| Escudo | | `Idle_Shield_Loop`, `Idle_Shield_Break`, `Shield_OneShot`, `Shield_Dash` | |
| Machado | | `TreeChopping_Loop` | |
| Roça | | `Farm_Harvest`, `Farm_PlantSeed`, `Farm_Watering` | `Dig And Plant Seeds`, `Pick Fruit` |
| Luz | `Idle_Torch_Loop` | `Idle_Lantern_Loop` | |
| Beber e comer | | `Consume` | |
| Consertar, arremessar | `Fixing_Kneeling` | `OverhandThrow` | |

Não há movimento de enxada. A nossa capina é feita por poses do braço e do tronco. Os pacotes que podem ter um: Farming Pack do Mixamo (login do dono) e [KayKit](https://kaylousberg.itch.io/kaykit-character-animations), CC0, não conferido.

## O que os outros fazem

- **Uma pose de mão por tipo de pegada, e não por objeto.** Um estúdio com mais de 30 armas e 10 cabos usa uma pose por tipo de cabo e corrige a diferença com um deslocamento ([fórum da Unreal](https://forums.unrealengine.com/t/hand-ik-with-different-grips/1318018)).
- **O objeto diz onde se segura:** um marcador no cabo, e outro para a segunda mão, que vai até ele dobrando ombro e cotovelo ([Unreal](https://forums.unrealengine.com/t/weapon-hand-location-during-animations/210913)). Nós já temos a parte de dobrar.
- **Erros comuns deles:**
  - O pulso vai ao marcador, e não a palma. O nosso `_pulso_de` já resolve.
  - A segunda mão chega um quadro atrasada, por ler o lugar no mundo. Ler o marcador em relação à mão que segura.
  - O objeto fica certo em um movimento e torto em outro, porque cada fonte gira o osso da mão de um jeito, até 130 graus ([fórum da Godot](https://forum.godotengine.org/t/best-practice-for-attaching-weapons-items-to-a-characters-hand-across-many-animations-godot-4/141270)). Os nossos movimentos passam todos pelo `animar_pecas.mjs`, no mesmo esqueleto. **Medir isto primeiro.**
- **Quantas pegadas existem:** a ciência conta [33](https://www.eng.yale.edu/grablab/pubs/Feix_THMS2016.pdf), em três famílias: força, precisão e intermediária. Com os dedos juntos, bastam 6.

## O que se aprendeu fazendo

- **O giro da mão combina** nos movimentos de espada do Quaternius e nos dois corpos: só o cotovelo saía para fora em três, e `vira_cotovelo`, do `animacoes.json`, resolve.
- **`Sword_Attack` e `TreeChopping_Loop` não servem para a enxada.** No primeiro, a mão esquerda atravessa o peito; no segundo, a lâmina não chega ao chão.
- **Correndo, o balanço do homem levava o graveto para dentro da cabeça.** Por isso a pose `arma_correndo`.
- **O fim do cabo entra na barriga** se as mãos seguram longe dele. As da enxada ficam a 13 e 42 cm da ponta de trás.
- **Falta, se o dono pedir:** as pegadas `gancho` (alça do balde, lanterna) e `pinca` (semente, flor); encher a caneca no poço; a enxada mudar o chão.

# Parte 2: o rosto

## O que já temos

- O rosto é uma pintura só, na textura da cabeça. A sobrancelha e a boca são pintadas junto da pele. O `pessoa.gdshader` fecha a pálpebra por cima, e a tabela diz onde está o olho.
- A cabeça vira (Olhar), escolhe para onde (Atencao) e balança ao falar.

## O que os outros fazem

| Jeito | Bom | Ruim | Para nós |
|---|---|---|---|
| **Trocar desenhos** de olho, sobrancelha e boca | Barato, combina com anime, a troca seca é aceita. Foi o do Wind Waker: [7 olhos, 6 sobrancelhas e 9 bocas](https://medium.com/@gordonnl/links-expressions-eb7beae2c62c) que se combinam | Não muda o contorno | **O indicado** |
| Deformar a malha | Suave, dá para misturar | A cabeça precisa ser feita para isso, e as nossas do Tripo não são. Refazer a cada cabeça | Não |
| Ossos no rosto | Bom para o queixo | O mesmo | Talvez só o queixo, um dia |
| [Uma cabeça para cada expressão](https://gamedeveloper.com/design/how-facial-expressions-were-made-in-y2k) (jogo Y2K) | Muda até o contorno | Muito trabalho por pessoa | Não |

- **Na Godot,** o número da expressão pode ser de cada pessoa sem criar um material para cada uma (`instance uniform`, como o `pisca` de hoje), mas a imagem não pode: todas usam a mesma folha de desenhos ([fórum](https://forum.godotengine.org/t/cannot-use-per-instance-for-uniform-sampler2d/86647)).
- **De longe o rosto não se lê.** Na nossa câmera, quem fala é o corpo. O rosto aparece no F4, em conversa e em evento. Não achei estudo sobre isso; vem de comentários de jogadores de luta e do nosso próprio tamanho na tela.

## Proposta

1. **Apagar da pintura** a sobrancelha e a boca, uma vez por cabeça, no preparo do modelo, e guardar a cor delas.
2. **Uma folha de desenhos** para todos: 6 sobrancelhas e 8 bocas em cinza, pintadas com a cor de cada pessoa. O olho usa a pálpebra que já existe, parando no meio do caminho.
3. **Tabela `dados/expressoes.json`:** cada expressão é uma combinação, com o quanto a pálpebra fecha.

| Expressão | Quando | Sobrancelha | Olho | Boca |
|---|---|---|---|---|
| `neutra` | Sempre | A dela | Aberto | A dela |
| `atenta` | Em guarda | Baixa no meio | Um pouco fechado | Reta |
| `esforco` | Golpe, erguer caixa | Baixa | Apertado | Dentes |
| `dor` | Apanhou, durante o hitstop | Torta, alta no meio | Fechado | Aberta torta |
| `medo` | Susto, queda | Alta | Bem aberto | Aberta pequena |
| `alegre` | Comemorar, ser ajudada | Alta em arco | Um pouco fechado | Sorriso |
| `triste` | Recado ruim, desistir | Alta no meio | Um pouco fechado | Para baixo |
| `falando` | Enquanto a Fala mostra texto | A da emoção | A da emoção | Alterna 3 bocas |

4. **Peça nova, Rosto:** recebe acontecimentos (luta, vida, fala, gesto) e escolhe. Uma expressão forte interrompe a fraca, e a fraca volta depois. A Aparencia mostra.
5. **Prova na próxima pessoa numerada,** com a mulher e depois com o homem: `neutra` tem de ficar igual ao rosto aprovado. Se não ficar, parar.

**O risco está no item 1.** Se apagar a sobrancelha estragar a pele, o plano B é um desenho por cima, da cor da pele, como a pálpebra já faz.

## O que o dono decide

- Os desenhos da folha: feitos pelo ChatGPT, no estilo das cabeças, ou pintados por código.
