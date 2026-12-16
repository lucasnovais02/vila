# Vila (nome provisório)

Jogo 3D voxel, câmera isométrica, single player, projeto de hobby. O foco são os NPCs. O jogador não é mais forte nem mais rápido que eles e depende deles para fazer as coisas.

O dono do projeto não é programador. Explique em português simples, sem despejar código na conversa, e diga sempre como testar.

## Técnico
- Godot 4.8 versão padrão, GDScript com tipos, Forward+. Física Jolt.
- Só ferramentas e assets gratuitos. Conferir a licença antes de usar.
- Código simples e separado por responsabilidade, sem arquitetura antecipada.
- Testar rodando a Godot pelo terminal antes de dizer que terminou.

## Pastas
- `cenas/`: `principal.tscn` (a que abre com F5), `jogador.tscn`, `moca.tscn`, `velho.tscn` e `caixa.tscn`.
- `scripts/`: `jogador.gd` (andar e animar), `carregador.gd` (pegar e soltar), `caixa.gd` e `camera_isometrica.gd`.
- `shaders/`: `chao_voxel.gdshader`, que varia o tom de cada cubo do chão.
- `vila_modelos/cenario/`: `chao.glb` e `pedra_1.glb` a `pedra_3.glb`, gerados pelo mesmo script dos personagens, já com colisão.
- `zDocs/regras_do_jogo.md`: as regras do jogo já decididas. Ler antes de criar ou mudar qualquer coisa do jogo.
- `zDocs/`: este arquivo, as regras do jogo e a pasta `prompt/`. A Godot ignora a pasta. O `.claude/CLAUDE.md` só aponta para cá, para o Claude Code ler estas regras sozinho: não apagar.

## Escala
- 1 unidade = 1 metro.
- Personagens e objetos que eles carregam: cubo de 0,0275 m (64 cubos = 1,76 m).
- Cenário: cubo de 0,055 m (2x). Fundo distante: 0,11 m (4x).

## Modelos
- Em `vila_modelos/`: `personagens/rapaz.glb`, `moca.glb`, `velho.glb` e `objetos/caixa.glb`.
- A frente dos modelos é +Z, o contrário do padrão da Godot (-Z).
- Origem do personagem no chão, entre os pés. Origem da caixa no centro da base.
- Cor por vértice, sem textura.
- Animações, já em loop: `parado`, `andar`, `carregar_parado`, `carregar_andar`.
- Velocidade em que o pé não desliza, em m/s: rapaz e velho 1,5 andando e 1,0 carregando. Moça 1,1 e 0,9. Em outra velocidade, ajustar `speed_scale` na proporção.
- Para carregar, colocar a caixa como filha do nó `ponto_carga`, na posição zero.
- Os .glb são gerados por `node vila_modelos/ferramentas/gerar_modelos.mjs`, a partir da raiz do projeto (Node, sem dependências). Para mudar ou criar modelo, editar o script e rodar, nunca editar o .glb.

## Git
Quem cuida do Git é o dono. Regras para o Claude:
- Nunca fazer commit.
- Nunca publicar nem enviar nada para a internet (push).
- Nunca fazer pull request nem merge.
- Não criar branch sem permissão do dono.
- Este projeto não pode usar a conta institucional do dono, só a pessoal.

## Quem faz o quê
- Claude Code: é o único que mexe no código, nas cenas, nos modelos e neste arquivo. Também testa na Godot.
- Claude Web: ideias, revisão e prompts. Pode ler a pasta toda, mas só escreve em `zDocs/prompt/`, em .md.
- O dono decide. Um arquivo em `zDocs/prompt/` é proposta: o Claude Code só executa quando o dono pedir.
- As regras de Git acima valem para os dois.
