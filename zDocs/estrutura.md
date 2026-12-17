# Estrutura

Como o projeto é montado, para criar coisas novas sem mexer no que já funciona. Os personagens e objetos atuais são provisórios: o que importa aqui são as regras entre as peças.

## A ideia

O código trata de **corpos** e **ações**. O visual é uma camada por cima, que pode ser trocada a qualquer momento.

| Peça | Faz | Não sabe |
|---|---|---|
| Humano | Anda, corre, pula, senta, carrega | Quem manda nele, nem como ele aparece |
| Controle | Decide o que o Humano faz. Hoje é o teclado, depois a cabeça do NPC | Como o Humano se mexe |
| Aparência | Mostra o modelo e diz qual animação serve para cada ação | Regras do jogo |
| Interagível | Diz o que acontece quando alguém usa ou pega algo | Quem é a pessoa |
| Mundo | Monta e salva o mapa | O que cada objeto faz |

## Receitas

### Trocar a aparência de uma pessoa

1. Abrir a cena dela, por exemplo `cenas/personagens/2-moca.tscn`.
2. Dentro de `Aparencia`, trocar o modelo. A frente precisa olhar para +Z e os pés ficam no chão. Girar e mudar o tamanho do modelo ali é permitido.
3. Se ele não foi feito pelo nosso gerador, preencher `Modelo de fora` no nó `Aparencia`:
   - `nomes`: qual animação do modelo serve para cada ação, como `andar` → `Walking_A`
   - `partes_do_aceno`: nomes do braço e da cabeça no modelo
   - `passo_...`: velocidade em que o pé não desliza

Ações possíveis: `parado`, `andar`, `correr`, `carregar_parado`, `carregar_andar`, `sentado`, `pular`, `pousar`, `acenar`. O que faltar é trocado pela mais parecida ou pulado, sem quebrar nada. Serve modelo de partes soltas ou com esqueleto.

### Criar uma pessoa

Copiar `2-moca.tscn` com outro nome, na mesma pasta, e trocar o modelo.

### Criar um objeto

Salvar a cena em `cenas/objetos/`. O nome do arquivo vira o tipo usado em `dados/mundo.json`, e nenhum código precisa mudar. Se tiver interação, a colisão fica na cena, não no modelo 3D, para o visual poder ser trocado. Pedras e chão, que são só cenário, podem trazer a colisão no modelo.

### Dar uma interação ao objeto

Pôr um nó `Area3D` na camada `interagiveis`, com um script que estende `Interagivel`:

| Campo | Para que serve |
|---|---|
| `modo` | `PEGAR` é o botão E, `USAR` é o F |
| `acao` | O texto na tela, como "Abrir" |
| `exige` | O que precisa estar nas mãos, como `balde` |
| `aviso` | O que a pessoa diz quando falta o que é exigido |

O script só escreve o que acontece em `interagir`. Para sentar, já existe `assento.gd`: um nó por lugar.

### Mudar quem é o jogador

No Modo Editor, selecionar a pessoa e apertar J. No código, é `definir_jogador`, no `Mundo`, que avisa o teclado e a câmera.

### Criar um comando de teclado

1. Cadastrar a tecla em Projeto > Configurações do Projeto > Mapa de Entrada.
2. Usar em `controle_jogador.gd`.
3. Acrescentar uma linha em `CONTROLES`, no `menu_pausa.gd`. O nome da tecla aparece sozinho.

## Medidas que todos respeitam

| O que | Medida |
|---|---|
| Corpo de qualquer pessoa | 0,44 m de largura por 1,76 m de altura |
| Vão de porta | Pelo menos 1,0 m por 2,1 m |
| Altura de assento | 0,44 m |
| Pulo | 0,6 m |
| Obstáculo que não se sobe | Mais de 0,75 m |
