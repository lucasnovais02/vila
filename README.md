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
| Espaço | Pular, ou passar pelo obstáculo da frente |
| Alt | Andar de lado e de costas, segurando |
| C | Agachar. Correndo, rola |
| G | Acenar. Segurando, mostra mais gestos |
| R | Pôr e tirar o chapéu |
| E | Pegar e soltar, e puxar uma pessoa pela mão |
| F | Usar: sentar, encher o balde, falar. Segurando, mostra mais opções |
| T | Mirar e arremessar o que está nas mãos, segurando |
| Botão esquerdo | Usar o que está na mão |
| Q | Entrar e sair da guarda. Nela: botão esquerdo soca, segurado é o soco forte, botão direito defende, Espaço chuta e Shift esquiva |
| Roda do mouse | Aproximar e afastar a câmera |
| Botão direito, arrastando | Girar a câmera, fora da guarda |
| Esc | Menu de pausa, com a lista de controles |
| F1 | Modo Editor, para arrumar o mapa (só ao rodar pela Godot) |

## Pastas

| Pasta | Conteúdo |
|---|---|
| `cenas/` | Cenas da Godot. A principal é `principal.tscn` |
| `dados/` | O mapa e as tabelas de pessoas |
| `scripts/` | Código do jogo, em GDScript |
| `shaders/` | O que a placa de vídeo pinta: chão, pessoas e silhueta |
| `testes/` | Testes automáticos. Rodar com `node testes/rodar.mjs tudo` |
| `novo_jogo/` | O que cria um jogo novo com esta base |
| `visitantes/` | Personagens prontos de outros autores, para comparar |
| `vila_modelos/` | Personagens, objetos e cenário em `.glb`, e o script que os gera |
| `_Docs/` | Regras, estrutura, tarefas e ideias. Começar por `_Docs/CLAUDE.md` |

## Modelos

Todos os `.glb` saem de scripts, sem programa de modelagem. As pessoas de hoje vêm de modelos prontos, adaptados pelos scripts: ver `_Docs/estrutura.md`. Para mudar as de cubos, os objetos ou o chão, edite `vila_modelos/ferramentas/gerar_modelos.mjs` e rode, na pasta do projeto, com o [Node.js](https://nodejs.org) instalado:

```
node vila_modelos/ferramentas/gerar_modelos.mjs
```

Não edite os arquivos `.glb` diretamente, porque o script os substitui.
