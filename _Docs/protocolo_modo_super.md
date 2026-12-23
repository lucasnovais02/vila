# Protocolo Modo Super

Uma conversa do Claude Code coordena vários ajudantes, que trabalham ao mesmo tempo. Criado em 22/12/2026, neste projeto. Serve para qualquer outro.

No manual do Claude Code, os ajudantes se chamam **subagentes** (*subagents*). "Modo Super" é o nome que o dono deu ao jeito de usar.

## Para o dono

**Como ligar, em qualquer projeto.** Copiar este arquivo para o projeto novo e colar isto na conversa:

> Leia o protocolo_modo_super.md e trabalhe no Modo Super. Autorizo até três ajudantes ao mesmo tempo, cada um na sua cópia do projeto. Você coordena, confere, junta e testa. Antes de começar, me mostre as rodadas em uma tabela e espere o meu sim. Depois, vá até o fim da rodada sem parar para perguntar, e anote as dúvidas para o final.

**O que cabe a você**

1. Aprovar a rodada.
2. Deixar a conversa aberta e o PC ligado.
3. Não editar, enquanto isso, os arquivos que o Claude disser que vai mexer.
4. No fim, testar o que foi feito, responder às dúvidas e fazer o commit.

**Quando vale a pena**

| Vale | Não vale |
|---|---|
| Várias tarefas que não mexem nos mesmos arquivos | Uma tarefa só, ou pequena |
| O resultado se confere por teste ou medida | Só dá para saber olhando e gostando |
| Pesquisar assuntos separados | Uma tarefa precisa do resultado da outra |
| Há limite de uso sobrando | O limite está no fim: cada ajudante gasta o seu |

**O risco:** fica pronto mais rápido do que você consegue ver. Por isso cada rodada acaba com você testando, antes da próxima.

## Para a IA que coordena

**Antes**

1. O dono autorizou os ajudantes, quantos, e aprovou a rodada. Sem isso, não abrir.
2. Dividir pelos **arquivos que cada tarefa muda,** e não pelo tamanho. Duas no mesmo arquivo: uma espera, ou o prompt diz exatamente que linha cada uma acrescenta.
3. Uma cópia por ajudante, com o ponto de partida guardado ao lado. Aqui: `node testes/ajudante.mjs criar NOME`. Em outro projeto, copiar essa ferramenta e trocar as listas do começo, ou usar um `git worktree` para cada um, se o dono permitir Git.
4. Testar que a cópia roda sozinha, sem dividir com as outras pasta temporária, dados salvos ou porta de rede.

**O prompt de cada ajudante.** Ele não viu a conversa: o que não está escrito, ele não sabe.

- A pasta dele, em caminho completo, e que é a única em que pode escrever.
- O que ler primeiro: as regras do projeto e os arquivos da tarefa.
- O que o dono precisa ver no fim, e os cuidados que já se conhecem.
- Quais arquivos são dele, quais são dos outros, e quais ninguém muda.
- Proibições: Git, internet, baixar, abrir outros ajudantes, fechar programas que não abriu.
- "Pronta quando", em itens que um teste confere.
- Falhou duas vezes, mudar de caminho; na terceira, parar e contar.
- O que o relato final traz: arquivos mudados, resultado real dos testes, dúvidas, e as escolhas feitas no lugar do dono.

**Quantos ajudantes**

| Tarefa | Quantos | O que limita |
|---|---|---|
| Mexe no projeto e testa | 3, ou 4 se os arquivos são bem separados | Conflitos, a conferência de quem coordena, que é um por vez, e o processador: no PC do dono (8 núcleos, 32 GB), 4 testando juntos chegaram a 100% |
| Só lê ou pesquisa | 5 ou 6 | O limite de uso |

**O peso é dos testes, e não dos ajudantes.** Enquanto pensa ou escreve, o ajudante quase não usa o PC. O que enche o processador é coincidirem várias suítes inteiras. Dizer no prompt: durante o trabalho, só os testes do assunto; a suíte inteira, uma vez, no fim. Medir o uso por alguns minutos antes de concluir que há folga: uma olhada só engana.

**Fila contínua, e não ondas.** Acabou um, conferir, juntar, testar e já abrir o próximo com uma cópia nova, sem esperar os outros. Quem espera o mais lento perde o ganho. Começar pelas tarefas que destravam outras.

**Uso consciente e eficiente de tokens (vai resumido no prompt de cada ajudante).** Pedido do dono em 22/12/2026. Não é gastar o mínimo: é cada token servir para algo, sem cortar o que evita erro. Os ajudantes gastam o mesmo limite de uso, que é um só.

- **Cada teste responde a uma dúvida.** Sem dúvida, não rodar. Passou e nada mudou: não repetir, a não ser defeito que só aparece às vezes.
- **Juntar as mudanças e testar de uma vez.** Durante o trabalho, só o teste do assunto. A suíte inteira, uma vez, no fim.
- **Não conferir duas vezes a mesma coisa.** O ajudante confere o assunto dele. O que é do projeto todo (aqui: `novo_jogo`, `aprovar comparar`, `medir`) é de quem coordena, uma vez, depois de juntar.
- **Imagem custa caro:** abrir só a que decide algo, várias cenas em uma folha só. Número se confere por medida.
- **Ler só o trecho,** não reler o que já leu, e mostrar só o fim da resposta de um comando.
- **Bom o bastante, parar.** Melhoria que ninguém pediu vira uma linha no relato. Relato curto: até uma página.
- **O que não se corta:** o teste do defeito relatado, a suíte depois de juntar, e olhar o que aparece na tela. Refazer custa mais.
- **Limite perto do fim:** menos ajudantes, começando pelo que o dono pediu. Parado pelo limite, o ajudante continua de onde parou, com uma mensagem: não abrir outro do zero.

**Durante**

- Não refazer o trabalho deles, nem adivinhar resultado antes de chegar.
- Medir desempenho só com todos parados: dividem o mesmo processador.
- Continuar disponível para o dono.

**Ao receber cada um**

1. `ver`: conferir se só mudou o que era dele. Conferir também se o projeto original continua intacto.
2. **Ler a mudança.** O relato é o que ele acha que fez, e não prova.
3. `juntar`, um de cada vez. Com conflito, resolver à mão, entendendo os dois lados.
4. A suíte inteira depois de **cada** junção. Dois trabalhos certos podem dar errado juntos.
5. Atualizar os documentos e só então aceitar o próximo.

**No fim da rodada:** o que mudou, até três fotos, uma lista de uns 10 minutos para o dono testar, e as dúvidas. Esperar por ele antes da próxima.

## O que já se aprendeu

- O maior atraso não era escrever código. Eram as esperas: perguntar, levar recado entre conversas, juntar.
- Várias conversas abertas lado a lado fazem do dono o mensageiro. Uma só, que coordena, não.
- **Um limite de testes por computador, e não por pasta.** Aqui, `testes/vagas.mjs`: 8 Godot no total, com prioridade baixa. Resolveu os 100% de processador, e a suíte ficou três vezes mais rápida.
- **Falhou depois de juntar? Primeiro, descobrir se já falhava antes:** o mesmo teste, 20 vezes, no código de antes e no de agora. Em 22/12/2026, três falhas ao juntar eram dos testes, e não do jogo: tempo contado em dobro, situação que dependia de onde a anterior acabou, e um teste que escrevia na pasta que os outros usavam.
- **Dois ajudantes que mudam o mesmo trecho de um arquivo comum** (a base dos testes, uma lista) dão conflito pequeno: resolver à mão, e não proibir.
- Rodar tudo junto acha defeito que cada parte sozinha não mostra. Em 22/12/2026, um erro antigo só apareceu com os testes em paralelo.
- **Quatro ajudantes gastaram o limite de cinco horas antes de acabar,** em 22/12/2026. O prompt pedia conferências que quem coordena repetia depois.
- **Dois trabalhos certos que juntos dão erro:** o combate perguntava à manobra algo que os passos da escalada não tinham. Nenhum teste dos dois pegava; a leitura pegou. Ao juntar, procurar quem usa o que o outro mudou.
- **Rascunho do ajudante** fica em `_rascunho/`, que o `ajudante.mjs` ignora. Não precisa apagar para juntar.
- Acrescentar aqui o que cada rodada ensinar.
