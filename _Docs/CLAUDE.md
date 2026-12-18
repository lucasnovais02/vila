# Vila (nome provisório)

Jogo 3D voxel, câmera isométrica, single player, projeto de hobby. O foco são os NPCs. O jogador não é mais forte nem mais rápido que eles e depende deles para fazer as coisas.

O dono do projeto não é programador. Explique em português simples, sem despejar código na conversa, e diga sempre como testar.

## Técnico
- Godot 4.8 versão padrão, GDScript com tipos, Forward+. Física Jolt.
- Só ferramentas e assets gratuitos. O projeto é hobby, sem venda: licença não impede testar nem se inspirar. Anotar autor e origem, e avisar o dono só se um arquivo de terceiros que não permite redistribuir for entrar no Git.
- Código simples e separado por responsabilidade, sem arquitetura antecipada.
- Testar rodando a Godot pelo terminal antes de dizer que terminou.

## Estrutura
O foco atual é a estrutura, reaproveitável em outros jogos de voxel. Personagens e objetos de hoje são provisórios.
- **Ler `zDocs/estrutura.md` antes de criar ou mudar pessoa, objeto ou interação.** Lá estão as peças, as receitas e as medidas padrão.
- Nenhum código pode depender do visual: nada de nome de personagem, nem de procurar nós dentro do modelo fora de `aparencia.gd`. O que um modelo precisar informar fica na cena dele.
- Ao mudar a estrutura, atualizar o `estrutura.md`.

## Limpeza e organização
Regra do dono. Ao terminar cada tarefa, antes de entregar, rever o código que mudou e o que está em volta:
1. **Limpar.** Tirar o que não é mais usado: código, arquivos, nomes antigos e anotações vencidas.
2. **Procurar um jeito mais inteligente** de fazer a mesma coisa, com menos código e menos espaço:
   - **Componente:** o que se repete em dois lugares vira uma peça só.
   - **Token:** valor usado em mais de um lugar, como medida, cor ou tempo, ganha um nome e fica em um lugar só.
   - **Tabela genérica:** coisas do mesmo tipo viram linhas de dados, com um código só que lê todas.
3. **Numerar e classificar.** Pastas e tabelas separadas por utilidade. Dentro de cada grupo, ordem numérica para o que tem número e alfabética para o resto. Número é fixo e nunca é reaproveitado. A ordem só muda quando ela tem função, como a de uso em um menu.
4. **Pensar em escala.** Perguntar se funciona com 100 no lugar de 3. Preparar o formato para crescer, sem criar sistema que ainda não tem uso.
5. **Testar de novo.** A limpeza não pode mudar o que o jogo faz.

Dizer ao dono, em poucas linhas, o que foi limpo. Se a melhoria for grande, não fazer junto: pôr em `zDocs/pendencias.md`.

## Pastas
- A lista de pastas e peças está no `zDocs/estrutura.md`. A cena que abre com F5 é `cenas/principal.tscn`.
- `dados/mundo.json` é o mapa, e o dono arruma pelo Modo Editor (F1, ver `zDocs/modo_editor.md`). Não sobrescrever, e não colocar esses itens direto na `principal.tscn`.
- `testes/`: rodar `node testes/rodar.mjs` uma vez, ao terminar uma mudança no jogo. Não entregar com teste falhando.
- `vila_modelos/`: modelos e o script que os gera.
- `zDocs/regras_do_jogo.md`: regras já decididas. Ler antes de mudar o jogo.
- `zOutros/`: pacotes baixados e coisas guardadas pelo dono, fora do Git. Serve também de backup: **só ler, nunca alterar o que já existe lá**. O que for usado é copiado para dentro do projeto, com autor e licença anotados. O nosso visual está guardado em `Biblioteca de animacoes/00 - Vanilla`.
- `zArquivo/`: ainda não existe. Criar só se um dia for preciso mexer em um arquivo do `zOutros/`: copiar para lá e alterar a cópia.
- A Godot ignora `testes/`, `zDocs/` e `zOutros/`, por causa do arquivo `.gdignore` em cada uma. O `.claude/CLAUDE.md` só aponta para este arquivo: não apagar.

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
- Não lembrar nem cobrar o dono sobre commit, e não segurar tarefa por causa disso. Ele cuida.
- Nunca publicar nem enviar nada para a internet (push).
- Nunca fazer pull request nem merge.
- Não criar branch sem permissão do dono.
- Este projeto não pode usar a conta institucional do dono, só a pessoal.

## Uso eficiente de tokens
Pedido do dono. Gastar no que muda o jogo, não em repetição:
- Ler só o trecho de que precisa, e não reler o que já está na conversa.
- Pedir aos comandos só a parte útil da resposta, sem listas longas.
- Juntar mudanças pequenas e testar de uma vez.
- Resposta curta: o que mudou, o que conferir e o que falta decidir.
- Durante o trabalho, rodar só o teste do assunto. A suíte inteira, uma vez, no fim.
- Não repetir um teste que passou, a não ser que o defeito seja do tipo que aparece às vezes.
- Tirar e olhar fotos só quando algo visual mudou, e só as que mudaram. No máximo duas ou três.
- `medir` e sementes extras da bagunça, só quando a mudança pode afetar isso ou o dono pedir.
- Mudança só em texto ou documento não precisa de teste.

## Trabalho pelo celular
O dono costuma acompanhar pelo celular, com o PC ligado, sem poder jogar na hora.
- A lista de tarefas é `zDocs/pendencias.md`. Seguir o "Como funciona" de lá e manter a lista em dia.
- Uma tarefa por vez, a não ser que o dono peça várias seguidas.
- Se algo visual mudou, mandar as fotos de `node testes/rodar.mjs fotos` para ele ver o resultado. Dizer o que só dá para conferir jogando.
- Os testes já rodam em uma cópia. Não rodar o jogo de verdade para testar, porque isso grava no progresso dele.

## Quem faz o quê
- Claude Code: é o único que mexe no código, nas cenas, nos modelos e neste arquivo. Também testa na Godot.
- Claude Web: ideias, revisão e prompts. Pode ler a pasta toda, mas só escreve em `zDocs/prompt/`, em .md.
- O dono decide. Um arquivo em `zDocs/prompt/` é proposta: o Claude Code só executa quando o dono pedir.
- Para passar algo ao Claude Web, o Claude Code grava o próximo arquivo numerado em `zDocs/prompt/` e diz ao dono só "deixei um prompt pro Claude Web". Não escrever na conversa um texto para o dono copiar. O de maior número é o mais recente.
- As regras de Git acima valem para os dois.
