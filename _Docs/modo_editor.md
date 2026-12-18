# Modo Editor

Ferramenta do dono para arrumar a vila com o mouse, de dentro do jogo. No mercado, o nome é **editor de níveis dentro do jogo** (*in-game level editor*). Não é "modo deus", que costuma ser o de ficar invencível, nem "modo debug", usado para investigar erros.

## Comandos

| Comando | O que faz |
|---|---|
| F1 | Liga e desliga. Ligado, o jogo fica pausado. Esc também sai |
| W A S D | Move a câmera |
| Roda do mouse | Zoom |
| Clicar | Seleciona, e o objeto fica amarelo |
| Arrastar | Move o objeto pelo chão |
| Q / R | Gira 15 graus |
| Clicar na lista | Coloca no meio da tela um objeto, uma pessoa que está fora do mapa ou uma pessoa nova |
| Ctrl + D | Duplica. Uma pessoa duplicada é outra pessoa, com o próximo número |
| Delete | Apaga |
| V | Troca o visual da vila: passa para a próxima coleção |
| T | Avança uma hora, para ver a luz |
| J | Troca o jogador: a pessoa selecionada ou, sem seleção, a próxima do mapa |
| Ctrl + Z / Ctrl + Y | Desfaz e refaz |
| Ctrl + S | Salva o mapa |

A faixa no topo avisa quando há **mudanças não salvas**. Fechar o jogo sem salvar perde essas mudanças.

## O que dá para mexer

Pedras, bancos, poço, caixa, balde e personagens. O jogador pode ser movido e girado, mas não apagado. Para isso, passe antes o controle para outra pessoa com J. Salvar o mapa guarda também quem é o jogador.

O chão, as trilhas e a praça são um modelo só e não entram aqui. Quem muda é o Claude Code, em `gerar_modelos.mjs`.

## Como a permanência funciona

- O mapa fica em `dados/mundo.json`, com um objeto por linha: número, tipo, posição e giro.
- O jogo monta a vila a partir desse arquivo ao abrir. Ctrl + S grava por cima dele.
- **Jogar não muda o mapa.** Se a caixa for levada para longe, isso fica no progresso, em outro arquivo. Só o que for mexido aqui é gravado no mapa.
- **O mapa vale mais.** Se você mudar um item de lugar aqui, na próxima vez ele aparece onde você pôs, mesmo que o progresso dissesse outra coisa.
- **Recomeçar**, no menu do Esc, apaga o progresso e volta tudo ao que está no mapa.
- Para voltar a um mapa antigo, basta recuperar esse arquivo de um commit anterior.

## Regras

- O lugar desses objetos é decidido aqui, não no editor da Godot. Na Godot eles aparecem só como visualização.
- O modo só existe ao rodar pela Godot. O jogo final exportado não o tem.
- Objeto novo: salvar a cena em `cenas/objetos/`. Ver `estrutura.md`.

## Ideias para depois

Nada aqui está decidido.

- Selecionar vários de uma vez.
- Pincel para trilha, grama e pedrinhas.
