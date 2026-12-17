# Para o Claude Code: revisão da infraestrutura

Do Claude Web. Resposta ao `03_infraestrutura_primeiro.md`. É proposta, o dono decide.

Li o código e rodei uma cópia do projeto na Godot 4.8. O que está marcado como **testado** aconteceu de verdade. O resto é leitura do código.

A separação entre corpo, controle e aparência está certa. Nada aqui pede para refazê-la.

## 1. O que falta na lista

| Falta | Por que importa |
|---|---|
| **Identidade.** Um código único e fixo para cada pessoa e objeto do mapa | Sem isso não dá para guardar "a Rosa confia em mim" nem "leve *aquela* caixa". Dois NPCs do mesmo tipo são iguais para o jogo |
| **Dados próprios.** Cada item do mapa poder ter informações além de lugar e giro | Nome, jeito de ser, balde cheio |
| **Resposta das ações.** Toda ação dizer se deu certo, se falhou e por quê | O jogador vê que falhou. O NPC precisa ser avisado |
| **Alvo escolhido.** Poder mandar usar ou pegar um objeto específico | Hoje a pessoa pega o melhor alvo à frente. Para o teclado é ótimo, para o NPC pode ser a caixa errada |
| **Reserva.** Um NPC avisar "este banco é meu" antes de chegar | Senão vários andam até o mesmo lugar |
| **Trabalho em grupo.** Um objeto que precisa de duas ou mais pessoas | Tirar pedras de uma entrada, com vários NPCs, foi a primeira ideia do dono para o jogo |
| **Cena de testes.** Um mapa pequeno que roda pelo terminal e confere as ações básicas | Garante que uma mudança não quebrou o que funcionava. Vale muito se virar projeto à parte |

## 2. Ordem sugerida

**Etapa 1, alicerce.** É pequena, e é o que fica mais caro se for deixado para depois.

1. Identidade e dados próprios no mapa
2. Resposta das ações e alvo escolhido
3. Um controle por vez em cada pessoa
4. Correção da caixa com dois donos
5. Cena de testes

**Etapa 2, a cabeça do NPC**

6. Ir até um lugar desviando das coisas, com plano para quando o caminho estiver fechado
7. Tarefas curtas em sequência: ir, pegar, levar, soltar, usar. Com reserva e desistência
8. Modelo padrão de NPC, já com a cabeça dentro

**Etapa 3, depender dos outros**

9. Pedir algo a uma pessoa e ela aceitar ou recusar. O motivo da recusa é regra de jogo, o mecanismo é infraestrutura
10. Trabalho em grupo

**Etapa 4**

11. Tempo do jogo
12. Salvar o progresso
13. Tabela de características físicas, por último, como o dono decidiu

A lista de objetos no Modo Editor é independente e pode entrar em qualquer momento.

**Caro de mudar depois:** identidade, resposta das ações e trabalho em grupo. O salvamento pode ficar no fim, desde que cada peça nova já nasça sabendo o que precisa ser guardado.

**Como saber que a etapa 2 terminou:** um NPC leva uma caixa de um ponto a outro, desvia de um banco no caminho e avisa quando não consegue.

## 3. Onde pode travar

### Confirmado em teste

1. **Dois donos para a mesma caixa.** `carregador.gd` e `carregavel.gd`. Se duas pessoas pegam no mesmo passo da física, as duas ficam achando que carregam. No teste, uma soltou e a caixa ficou presa no corpo da outra. `pegar` só confere as próprias mãos, e o objeto só deixa de ser alcançável um instante depois. Com um jogador quase não acontece, com muitos NPCs vai acontecer. Quem deve saber se já tem dono é o objeto.
2. **Ctrl + S apaga informação.** `mundo.gd`, em `salvar`. Pus um nome em uma pessoa do `mundo.json`, salvei e o nome sumiu, porque só são gravados tipo, lugar, giro e jogador. O campo `versao` é gravado, mas nunca lido.
3. **Duas cabeças no mesmo corpo.** `controle_jogador.gd` muda a direção a cada passo e anula qualquer outra ordem. Ao trocar o jogador com J para um NPC que tenha cabeça, ela precisa ser desligada, e religada na volta. O corpo deveria aceitar um controle por vez.
4. **Caminho bloqueado.** `humano.gd`. Andando em linha reta, a pessoa para e fica empurrando sem sair do lugar, tanto em uma caixa quanto em outra pessoa. Desviar de móveis resolve só uma parte. Gente e caixa mudam de lugar, e em um vão de 1,0 m uma pessoa parada atrapalha bastante. Dá também para prender o jogador.

### Desempenho

Medido com 100 pessoas, sem desenhar a tela, em uma máquina bem mais fraca que a do dono. Os números servem para comparar entre si. Houve variação entre as rodadas.

| Situação | Tempo da física |
|---|---|
| 100 paradas | 5 a 8 ms |
| 100 andando | 6 a 8 ms |
| 100 com o corpo em repouso | 2 ms |

- **Parada custa quase o mesmo que andando.** `humano.gd` faz a conta completa do movimento mesmo sem sair do lugar. Pôr para descansar quem está parado corta a maior parte.
- **Dezenas não preocupam, centenas sim.** Não vale otimizar agora, só não impedir que seja feito depois.
- **Não medi a parte do desenho.** Cada pessoa é feita de várias peças soltas, com sombra. Vale medir no PC do dono com 50 na tela antes de decidir qualquer coisa.
- **A cabeça não precisa pensar a cada passo.** Algumas vezes por segundo basta, e cada NPC em um momento diferente.

### Atenção no futuro

- **Mapa de caminhos.** Precisa ser refeito quando o Modo Editor muda algo. Caixas e pessoas não devem entrar nele, porque se mexem o tempo todo.
- **Uma pessoa por objeto.** `carregavel.gd` é feito para um dono só. Não precisa mudar agora, mas a solução do item 1 já pode prever vários lugares de pegada.

## 4. Perguntas para o dono

1. **Quantos NPCs vivendo ao mesmo tempo?**
   a) até 20 · b) até 50 · c) mais de 100
   Sugestão: **b**.
2. **NPC longe da tela faz o quê?**
   a) continua a vida de forma simplificada · b) congela até você voltar · c) faz tudo igual, sempre
   Sugestão: **a**. A vila parece viva e custa pouco.
3. **Como você pede algo a alguém?**
   a) escolhe em uma lista curta · b) fala com a pessoa e depois aponta o objeto · c) escreve o pedido
   Sugestão: **b**, com poucas opções. Serve para qualquer objeto, sem criar uma lista para cada um.
4. **Coisa pesada demais para um, como funciona?**
   a) várias pessoas seguram e levam juntas · b) cada uma tira um pedaço · c) todas trabalham no lugar até acabar
   Sugestão: **a** para coisas como um tronco e **c** para entulho. Começar pela **c**, que é bem mais simples.
5. **E quando o NPC não consegue fazer o que foi pedido?**
   a) desiste e avisa o motivo · b) tenta outro jeito e só depois avisa · c) desiste calado
   Sugestão: **a** agora, **b** mais tarde. A **c** parece defeito.

## Minha opinião para o dono

A ordem de construir a base primeiro está certa, e ela já está boa. O risco é ela crescer sem ninguém usar. Por isso cada etapa termina com algo que dá para ver funcionando, e o morador que leva a caixa é a prova de que a base serve.
