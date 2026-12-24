# Erros e lições: personagem novo

Para a IA que for criar ou consertar um personagem. Escrito pelo Claude Code em 21/12/2026, a pedido do dono, depois da cabeça da npc33. **Ler antes de gerar, julgar ou consertar um modelo.** A receita está em `estrutura.md`, "Do desenho ao NPC"; aqui está só onde se errou e como não repetir.

## A regra que resume tudo

**Se o personagem no jogo não parece o desenho, o defeito está entre o desenho e o jogo até prova em contrário.** Só pedir desenho novo depois de pôr lado a lado: o desenho do novo e o desenho do aprovado. Se os dois desenhos combinam, o desenho está inocente.

## O caso: a cabeça da npc33

O dono dizia que a cabeça estava errada. Foram quatro diagnósticos meus antes do certo:

| Nº | O que eu disse | O que era | O que desmentiu |
|---|---|---|---|
| 1 | O desenho é musculoso demais, bravo e de pescoço comprido: pedir outro ao ChatGPT | Cabeça gerada junto com o corpo (rosto chato, olho pintado na borda) e sem `tamanho_da_cabeca` 1,13, que a mulher tem | O dono mandou olhar o perfil |
| 2 | Falta uma folha só do rosto: pedir ao ChatGPT | A folha que já existia bastava: as 4 cabeças foram recortadas dela e ampliadas 4x | O dono pôs os desenhos do homem e da mulher lado a lado: combinavam |
| 3 | Olhos escuros e sonolentos por falta de resolução no recorte (230 pontos) | A malha não tinha o branco do olho, e o meu `tapar` fechou o buraco com a cor do cílio | Reler a foto da régua: cinza do fundo onde devia haver branco |
| 4 | A versão D do Tripo tem o olho inteiro, como um globo: pintar (20 créditos) | Olho vazado: via-se o fundo da cabeça por dentro | A pintura pronta. A contagem de bordas abertas na altura do olho já dizia isso antes de pagar |

O recorte de 230 pontos, culpado no nº 3, foi o que gerou a cabeça usada hoje: a resolução não era o problema.

## Por que culpei o ChatGPT

1. **O desenho era a única etapa que não era minha.** Culpar a entrada dispensava revisar as minhas etapas.
2. **Descrevi diferenças em vez de procurar a causa.** Músculo, sobrancelha e pescoço eram diferenças reais, mas não eram a queixa. Listar o que se vê não é diagnosticar.
3. **Olhei procurando o que já esperava achar.** O dono falava da cabeça, e eu falei do corpo.
4. **Pulei um passo escrito.** O `estrutura.md` já dizia: cabeça sozinha sai muito melhor que a do corpo inteiro. A da mulher foi feita assim.
5. **Não comparei a linha da tabela.** `careca_mulher` tinha `tamanho_da_cabeca`; `homem_p3`, não.
6. **Teste passando virou "está bom".** Os testes medem osso, pele e encaixe. Nenhum mede se o rosto é bonito ou do mesmo estilo.
7. **Mostrei ao dono antes de olhar de perto.** Ele virou o meu conferente.

## Como o motivo foi achado

Não foi por ideia melhor, foi por comparar cada etapa com a do modelo aprovado:

1. Desenho do novo contra desenho do aprovado: iguais em estilo.
2. Linha do novo contra linha do aprovado em `preparados.json` e `modelos.json`: faltavam a cabeça à parte e o tamanho.
3. Malha que saiu do Tripo, antes da nossa receita: íris em pedaço solto, sem branco. Contar pedaços soltos e bordas abertas mostrou.
4. Olhos ampliados 3x, os dois na mesma imagem: só aí apareceram o branco na frente da íris e o branco sob a sobrancelha. No retrato inteiro pareciam bons.

## O que fazer na próxima vez

Nesta ordem. Parar na primeira etapa em que o novo e o aprovado diferem.

1. **Ouvir a queixa literalmente.** Se o dono diz "cabeça", olhar a cabeça. Repetir em uma frase o defeito visto antes de propor conserto. Se não vir o defeito, dizer que não viu.
2. **Desenho:** novo e aprovado lado a lado. As vistas concordam entre si? (A primeira folha do homem tinha boxer na frente e slip atrás: esse defeito era mesmo do desenho.)
3. **Receita:** comparar as linhas das tabelas coluna por coluna. Coluna que só o aprovado tem é suspeita.
4. **Corpo e cabeça gerados separados.** Cabeça: 2.000 polígonos, quatro vistas. Se a folha é de corpo inteiro, recortar as cabeças.
5. **Antes de pagar a pintura,** exportar sem pintura, que é grátis, e conferir: pedaços soltos, bordas abertas na altura dos olhos, olho por dentro. Borda aberta no olho sem pedaço na frente é olho vazado.
6. **Régua dos olhos** (`medir_modelo.mjs olhos nome`): cinza dentro do olho é buraco, não sombra. Ver `tapar` em `estrutura.md`.
7. **Estúdio contra o aprovado:** `node testes/rodar.mjs estudio npc31 npcNN`, e de perto `cabeca`, `maos` e `ombros`. Como usar: `estrutura.md`, "O estúdio". Só depois mostrar ao dono.
8. **Conserto novo, olhar de novo de perto.** Dois dos quatro erros acima foram consertos meus que criaram outro defeito ou não foram olhados.

**Antes de gastar crédito ou pedir algo ao dono,** responder por escrito: que prova mostra que a causa é essa? Se a resposta é "deve ser" ou "provavelmente", falta uma conferência de graça.

## O caso do perfil da npc33 e da npc35

- **O dono viu, eu não.** Eu tinha posto as duas de perfil lado a lado, e as duas tinham o mesmo defeito: comparar o novo com outro igualmente errado não mostra nada. **Comparar com o desenho.**
- **O queixo recuado era da nossa receita,** e se provou medindo o mesmo ponto no arquivo do Tripo e no do jogo. Quando a forma não parece o desenho, medir antes e depois da receita.
- **Medida feita para um corpo não serve para todos:** a do pescoço era de mulher.
- **Três remendos no mesmo cabelo foi sinal de peça errada.** Aumentar, limpar e recortar só trocavam um defeito por outro. Refazer a peça custou 120 créditos e resolveu de primeira.

## Medida que acusa sem haver defeito

Do mesmo dia, no teste `40`:

- **Virilha do `homem_p2`:** milhares de erros em triângulos menores que 1 cm², nas dobras do pano. Nada visível.

**O contrário também aconteceu, e foi pior: a medida estava certa e eu a desmenti.** O `40` acusava o ombro ao comemorar (0,03). Olhei uma tira de filme com a pessoa pequena, não vi nada, e escrevi que era "a dobra natural da junta". De perto (`estudio npc26 npc30 npc31 ombros comemorar:0.5`), o defeito é evidente: o lado do peito sobe com o braço e vira uma aba, e o ombro afunda. Não ver em imagem pequena não prova que não existe.

Medida e imagem têm de concordar. Se discordam, descobrir qual das duas está errada antes de consertar o modelo.

## Defeito que só existe com o jogo rodando

O dono viu o bloqueio errado; o estúdio, não, porque só fotografava movimentos prontos. O bloqueio é montado na hora por `maos.gd`. **Ao aprovar um corpo ou mexer em mãos, luta ou manobra, rodar também `estudio ... vivo`.**

E provar o teste novo: desfazer o conserto e ver se ele falha. O primeiro teste do bloqueio passava com o defeito.

## Mão no ar: olhar o movimento antes de corrigir a mão

- **Na escada, o plano era puxar cada mão até um degrau. Era remendo.** Medir a altura de mãos e pés no mundo, quadro a quadro, mostrou que o movimento já os segura parados a cada 0,22 m; errados estavam a altura do corpo e o espaço dos degraus. Medir o movimento primeiro.
- **`get_bone_global_pose` fora do `skeleton_updated` devolve o movimento puro,** sem as mãos de `maos.gd`. Para conferir contato, ler dentro do sinal, como no teste `36`.
- **Refazer todos os corpos muda também os antigos,** que recebem as regras criadas desde a última vez. O `homem_base` deixou de alcançar a caixa grande assim, e só a suíte inteira viu.

## Olhar a pose sem o objeto

Eu disse que a mão na caixa "mudou um pouco" e que só tinha olhado a pose sem a caixa. Com a caixa, a mão estava de punho fechado. **Pose de segurar se olha com o objeto** (`estudio ... vivo caixa`).

## O degrau no ombro da npc34: a foto melhorou, e o corpo piorou

O degrau no alto do ombro, em guarda, vem da largura da troca em cima, na coluna `axila` (0,08). Provados: 0,065 e 0,073 tiram o degrau na guarda, mas o ombro afunda nos outros movimentos (0,16 → 0,10) e há mais triângulos ruins (1053 → 1137 e 1099); 0,10 a 0,16 entortam a gola. **Desfeito.** Uma pose boa não aprova uma receita: rodar o `40` antes de ficar com ela. **Resolvido em 22/12/2026** por outro caminho: alisar o peso só no alto do ombro (`alisa_em_cima`). A dedução de que faltavam pontos na malha estava errada.

## Teste passando, e o dono não aprovou (npc53, 23/12/2026)

- **Todos os testes passavam, e os ombros estavam caídos.** Nenhum comparava com a pessoa anterior. Agora o `54` compara, e os quadros se olham lado a lado.
- **O que o dono descreve é o que se vê, e não a causa.** "A perna cruza" era a coxa fina vista de lado. Medir antes de mexer no que a frase aponta.
- **Olhar também o que não mudou.** O dente no ombro ao comemorar estava ali desde a npc45, e só apareceu ao olhar cada quadro do filme.
- **Medida que piora pode ter trocado de referência.** No `40`, o "volume" caiu a 0 quando a pele do ombro passou do peito para a clavícula. Provar medindo os mesmos pontos nos dois corpos, e só depois mudar o limite.

## Texto vencido lido como se fosse de hoje (24/12/2026)

O dono notou: parte dos erros da sessão veio de documento desatualizado. A revisão achou estes tipos, e o conferidor de nomes não via nenhum, porque todo nome citado existia:

- **O estado mudou, e a frase ficou:** "o F5 abre a tela inicial", "a esquiva só vai para trás", "nome em `PASSOS`".
- **"Hoje", "falta" e "nosso" em pesquisa** falam do dia em que ela foi escrita.
- **Lista copiada do código** envelhece sozinha. Melhor apontar para a tabela.
- **"O mais novo" e "hoje: `homem_p19`"** vencem no corpo seguinte. Escrever "do `homem_p19` em diante".
- **Pergunta já respondida** deixada mais abaixo no mesmo arquivo.

**Antes de agir por uma frase dessas, conferir na tabela ou no código.** Ao terminar um bloco, procurar em `_Docs/` o nome do que mudou, e não só abrir o arquivo do assunto.

## Ainda sem prova

- **A cara brava vem do desenho.** A sobrancelha inclinada está mesmo na folha, mas não se comparou quanto o Tripo acentuou.
