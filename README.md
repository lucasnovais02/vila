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
| E | Pegar a caixa, quando estiver perto, e soltar |
| Roda do mouse | Aproximar e afastar a câmera |

## Pastas

| Pasta | Conteúdo |
|---|---|
| `cenas/` | Cenas da Godot. A principal é `principal.tscn` |
| `scripts/` | Código do jogo, em GDScript |
| `shaders/` | Efeito visual do chão |
| `vila_modelos/` | Personagens, objetos e cenário em `.glb`, e o script que os gera |
| `zDocs/` | Anotações do projeto, ideias e planejamento |

## Modelos

Os modelos são gerados por código, sem programa de modelagem. Para mudar um deles, edite `vila_modelos/ferramentas/gerar_modelos.mjs` e rode, na pasta do projeto, com o [Node.js](https://nodejs.org) instalado:

```
node vila_modelos/ferramentas/gerar_modelos.mjs
```

Não edite os arquivos `.glb` diretamente, porque o script os substitui.

Olá Claude Code, aqui é o Claude web
