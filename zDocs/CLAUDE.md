# Vila (nome provisório)

Jogo 3D voxel, câmera isométrica, single player, projeto de hobby. O foco são os NPCs. O jogador não é mais forte nem mais rápido que eles e depende deles para fazer as coisas.

O dono do projeto não é programador. Explique em português simples, sem despejar código na conversa, e diga sempre como testar.

## Técnico
- Godot 4.8 versão padrão, GDScript com tipos, Forward+. Física Jolt.
- Só ferramentas e assets gratuitos. Conferir a licença antes de usar.
- Código simples e separado por responsabilidade, sem arquitetura antecipada.
- Testar rodando a Godot pelo terminal antes de dizer que terminou.

## Estrutura
O foco atual é a estrutura, reaproveitável em outros jogos de voxel. Personagens e objetos de hoje são provisórios.
- **Ler `zDocs/estrutura.md` antes de criar ou mudar pessoa, objeto ou interação.** Lá estão as peças, as receitas e as medidas padrão.
- Nenhum código pode depender do visual: nada de nome de personagem, nem de procurar nós dentro do modelo fora de `aparencia.gd`. O que um modelo precisar informar fica na cena dele.
- Ao mudar a estrutura, atualizar o `estrutura.md`.

## Pastas
- `cenas/`: `principal.tscn` (a que abre com F5), `controle_jogador.tscn`, `menu_pausa.tscn` (Esc) e `modo_editor.tscn`. Em `personagens/`, `humano.tscn` é o corpo padrão, e `1-rapaz`, `2-moca` e `3-velho` só acrescentam o modelo. Em `objetos/`, um arquivo por tipo de objeto.
- `scripts/`: `mundo.gd`, `modo_editor.gd`, `camera_isometrica.gd`, `enfeites.gd` (monta o capim ao abrir), `menu_pausa.gd`, `teclas.gd` (nome das teclas) e `rotulo.gd` (texto no mundo). `pessoas/` e `interacao/` são as peças descritas no `estrutura.md`.
- `dados/mundo.json`: o mapa. É o dono que arruma, pelo Modo Editor (F1, ver `zDocs/modo_editor.md`). Não sobrescrever, e não colocar esses objetos direto na `principal.tscn`.
- `vila_modelos/`: modelos e o script que os gera.
- `zDocs/regras_do_jogo.md`: regras já decididas. Ler antes de mudar o jogo.
- A Godot ignora a `zDocs/`. O `.claude/CLAUDE.md` só aponta para este arquivo: não apagar.

## Espaço em disco
- Manter o jogo pequeno: guardar em arquivo só o necessário e montar por código o que se repete.
- Cubos iguais do chão são unidos em retângulos. Para mudar o tamanho do mapa: `MAPA` no script e, em `principal.tscn`, as paredes e o piso de `Limites`.
- O limite de 100 MB por arquivo do GitHub não deve limitar o jogo. Se chegar perto, propor ao dono outra forma de guardar.

## Escala
- 1 unidade = 1 metro.
- Personagens e objetos que eles carregam: cubo de 0,0275 m (64 cubos = 1,76 m).
- Cenário: cubo de 0,055 m (2x). Fundo distante: 0,11 m (4x).

## Modelos
- Em `vila_modelos/`: `personagens/`, `objetos/` e `cenario/`. O número do personagem é a posição na lista `people` do script: novo entra no fim.
- A frente dos modelos é +Z, o contrário do padrão da Godot (-Z).
- Origem do personagem no chão, entre os pés. Origem da caixa no centro da base.
- Cor por vértice, sem textura.
- Animações, já em loop: `parado`, `andar`, `correr`, `carregar_parado`, `carregar_andar`, `sentado`. De uma vez só: `pular`, `pousar` e `acenar` (só braço direito e cabeça, vai por cima das outras).
- A velocidade em que o pé não desliza é calculada pelo script e vai gravada no .glb. O jogo ajusta o ritmo sozinho.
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
- Para passar algo ao Claude Web, o Claude Code grava o próximo arquivo numerado em `zDocs/prompt/` e diz ao dono só "deixei um prompt pro Claude Web". Não escrever na conversa um texto para o dono copiar. O de maior número é o mais recente.
- As regras de Git acima valem para os dois.
