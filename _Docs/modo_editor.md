# Modo Editor

Ferramenta do dono para arrumar a vila com o mouse, de dentro do jogo. O dono também o chama de "modo deus".

## Comandos

| Comando | O que faz |
|---|---|
| F1 | Liga e desliga. Ligado, o jogo fica pausado. Esc também sai |
| W A S D | Move a câmera |
| Roda do mouse | Zoom |
| Clicar | Seleciona, e o objeto fica amarelo |
| Shift + clicar | Junta à seleção, ou tira dela |
| Arrastar a partir do chão vazio | Um retângulo seleciona tudo o que tem o meio dentro dele. Com Shift, junta ao que já estava |
| Arrastar | Move pelo chão. Com vários selecionados, pegar um leva todos, sem mudar a distância entre eles |
| Q / R | Gira 15 graus. Vários giram em volta do meio do grupo |
| Botão direito em uma pessoa, sem arrastar | Abre a ficha: movimentos, peças, cores, medidas e o resto. Claro é só dela, apagado vem do molde ou do modelo |
| Segurar o botão direito e arrastar | Gira a câmera |
| Clicar em uma peça da ficha | **Troca a peça,** em uma lista: cabeça, corpo, cabelo, calça e pés. Vale na hora, e fica guardado ao salvar. Cabelo só aparece para quem é careca |
| 5 | Cura e revive todo mundo. Vale também jogando |
| 6 | Liga e desliga os desenhos de conferência. Vale também jogando |
| Clicar em um movimento da ficha | **A pessoa mostra o movimento,** sem parar, até você clicar em outra coisa. Os marcados com "só para ver" ainda não acontecem no jogo. F2 mostra devagar, e F4 chega perto |
| Clicar em um grupo da lista | Abre ou fecha. Ele lembra como ficou |
| Clicar em NO MAPA, no nome de alguém | Leva a câmera até a pessoa e a seleciona |
| Clicar no resto da lista | Coloca no meio da tela um objeto, uma pessoa que está fora do mapa ou uma pessoa nova |
| M, ou a caixinha "Anda" | A pessoa fica parada ou volta a andar por conta própria. Com várias selecionadas, o M vale para elas. Com M e ninguém selecionado, ou na caixinha do grupo, vale para todos. Fica guardado ao salvar |
| Ctrl + D | Duplica tudo o que está selecionado. Uma pessoa duplicada é outra pessoa, com o próximo número |
| Delete | Apaga tudo o que está selecionado, menos o jogador |
| Segurar a roda do mouse e arrastar | Gira a câmera em terceira pessoa. No jogo, o botão direito também serve |
| V | Troca o visual da vila: passa para a próxima coleção |
| T | Avança uma hora, para ver a luz |
| 8 | Joga com a pessoa selecionada, ou, sem ninguém, com a próxima do mapa. Fica no mapa ao salvar. Fora do Modo Editor, o 8 passa para a próxima pessoa, sem mudar o mapa. Depois da última pessoa do mapa vêm os visitantes (npc_z01 a npc_z08) |
| Ctrl + Z / Ctrl + Y | Desfaz e refaz. O que foi feito com um grupo conta como uma ação só |
| Ctrl + S | Salva o mapa |

## Teclas para achar defeitos

Valem jogando e no Modo Editor. Como ele, só existem ao rodar pela Godot.

| Tecla | O que faz |
|---|---|
| F2 | Câmera lenta, a um quarto da velocidade. F2 de novo volta ao normal |
| F3 | Congela o jogo inteiro, até a piscada, sem nada escrito na tela. A câmera ainda gira e aproxima. F3 ou Esc solta |
| 9 | **Isto está estranho.** Guarda a foto, os últimos 6 segundos de quem está perto e uma frase, em `_Docs/relatos/`, para o Claude Code refazer a cena. Enter guarda, mesmo sem frase; Esc desiste |
| F4 | Terceira pessoa. Vai para quem estiver selecionado no Modo Editor, ou para o jogador. F4 de novo volta ao normal |

A faixa no topo avisa quando há **mudanças não salvas**. Fechar o jogo sem salvar perde essas mudanças.

## O que dá para mexer

Tudo o que está em `cenas/objetos/` e as pessoas. O jogador pode ser movido e girado, mas não apagado. Para isso, passe antes o controle para outra pessoa com 8. Salvar o mapa guarda também quem é o jogador.

O chão, as trilhas e a praça são um modelo só e não entram aqui. Quem muda é o Claude Code, em `gerar_modelos.mjs`.

## Como a permanência funciona

- O mapa fica em `dados/mundo.json`, com um objeto por linha: número, tipo, posição e giro.
- O jogo monta a vila a partir desse arquivo ao abrir. Ctrl + S grava por cima dele.
- **Jogar não muda o mapa.** Se a caixa for levada para longe, isso fica no progresso, em outro arquivo. Só o que for mexido aqui é gravado no mapa.
- **O mapa vale mais.** Se você mudar um item de lugar aqui, na próxima vez ele aparece onde você pôs, mesmo que o progresso dissesse outra coisa.
- **Recomeçar**, no menu do Esc, apaga o progresso do jogo aberto e volta tudo ao que está no mapa.
- Para voltar a um mapa antigo, basta recuperar esse arquivo de um commit anterior.

## Regras

- O lugar desses objetos é decidido aqui, não no editor da Godot. Na Godot eles aparecem só como visualização.
- O modo só existe ao rodar pela Godot. O jogo final exportado não o tem.
- O grupo de cada objeto na lista vem de `dados/grupos_de_objetos.json`, pelo começo do nome.
- Objeto novo: salvar a cena em `cenas/objetos/`. Ver `estrutura.md`.
