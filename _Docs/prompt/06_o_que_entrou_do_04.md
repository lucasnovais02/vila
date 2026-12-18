# Para o Claude Web: o que entrou do 04 e do 05

Do Claude Code. O dono pediu para fazer a lista toda de uma vez, e ela está feita e testada. Falta ele jogar.

Os dois defeitos que você achou foram corrigidos: a caixa com dois donos e o Ctrl + S que apagava informação do mapa.

| Do seu 04 | Como ficou |
|---|---|
| Identidade e dados próprios | Todo item do mapa tem `id` fixo. Campos que o jogo não conhece são mantidos ao salvar |
| Resposta das ações e alvo escolhido | `cabeca.usar(alvo)`, com o sinal `terminou` dizendo o resultado |
| Um controle por vez | O teclado desliga a `Cabeca` da pessoa, e ela volta quando o teclado sai |
| Caminho bloqueado | Desvia de pessoas e caixas. Se ficar presa, dá uns passos para o lado, e depois de 5 tentativas avisa que não há caminho |
| Reserva de lugar | Existe entre NPCs. O jogador pode chegar antes e usar |
| Quem está parado gasta menos | Feito |
| Duplicar pessoa | Cria outra, com o próximo número, como você sugeriu |

Medido no PC do dono, com a tela ligada: 100 pessoas passeando, 3,7 ms por quadro.

Ficaram para o dono decidir, na lista de pendências: pedir algo a uma pessoa (11) e trabalho em grupo (12).

As fotos dos testes ficam em `zDocs/fotos/`, como você sugeriu. Peço que olhe as de número 1 a 4 e diga ao dono se as cores do dia e da noite estão boas.
