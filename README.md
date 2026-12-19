# Vila

Jogo 3D em voxel com câmera isométrica, para um jogador, feito na Godot. "Vila" é um nome provisório.

## Como rodar

1. Baixe a [Godot 4.8](https://godotengine.org/download), versão padrão.
2. Baixe ou clone este repositório.
3. Na Godot, clique em **Importar** e escolha o arquivo `project.godot`.
4. Espere a importação terminar e aperte **F5**.

## Controles

| Comando | Ação |
|---|---|
| W A S D | Andar |
| Shift | Correr, segurando junto com a direção |
| Espaço | Pular |
| G | Acenar. Segurando, mostra mais gestos |
| R | Pôr e tirar o chapéu |
| E | Pegar e soltar, e puxar uma pessoa pela mão |
| F | Usar: sentar, encher o balde, falar. Segurando, mostra mais opções |
| Roda do mouse | Aproximar e afastar a câmera |
| Esc | Menu de pausa, com a lista de controles |
| F1 | Modo Editor, para arrumar o mapa (só ao rodar pela Godot) |

## Pastas

| Pasta | Conteúdo |
|---|---|
| `cenas/` | Cenas da Godot. A principal é `principal.tscn` |
| `dados/` | O mapa e as tabelas de pessoas |
| `scripts/` | Código do jogo, em GDScript |
| `shaders/` | Efeito visual do chão |
| `testes/` | Testes automáticos. Rodar com `node testes/rodar.mjs` |
| `vila_modelos/` | Personagens, objetos e cenário em `.glb`, e o script que os gera |
| `_Docs/` | Regras, estrutura, tarefas e ideias. Começar por `_Docs/CLAUDE.md` |

## Modelos

Os modelos são gerados por código, sem programa de modelagem. Para mudar um deles, edite `vila_modelos/ferramentas/gerar_modelos.mjs` e rode, na pasta do projeto, com o [Node.js](https://nodejs.org) instalado:

```
node vila_modelos/ferramentas/gerar_modelos.mjs
```

Não edite os arquivos `.glb` diretamente, porque o script os substitui.
