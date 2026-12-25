class_name Humano
extends CharacterBody3D
## Corpo padrão de toda pessoa da vila: anda, corre, pula, faz gestos e interage.
## O resto é de peças filhas: Carregador são as mãos, Ocupacao senta e segura, Fala fala, Luta golpeia, Uso usa o que está na mão, Arremesso o joga longe, Manobra passa por obstáculos, Tombo cai e levanta, Passo anda e vira, Pausa para a animação de quem ninguém vê, Estatura agacha, Vida conta o que falta para morrer, Pernas vão longe.
## O tamanho do corpo é igual para todos, seja qual for a aparência, para portas e móveis servirem a qualquer um.
## Não decide nada. Quem decide é outro nó, que muda "direcao" e "correndo" e chama as ações.
## Pode ser o teclado, pelo ControleJogador, ou a Cabeca, que é a dos NPCs. Nunca os dois.
## O visual fica em Aparencia, e nada aqui depende dele.
## Não criar direto: usar Pessoas.criar, que junta o corpo, o molde e a aparência.

const GRUPO := "pessoas"
## Parada, a pessoa só confere o chão de tantos em tantos passos da física.
const PASSOS_DE_DESCANSO := 15

@export_group("Velocidade", "velocidade_")
@export var velocidade_agachado := 0.8
@export var velocidade_andando := 1.5
@export var velocidade_correndo := 3.4
@export var velocidade_carregando := 1.0
@export var velocidade_em_guarda := 1.3
@export var velocidade_na_escada := 0.75

@export_group("Movimento")
@export var aceleracao := 9.0
## No ar quase não dá para mudar de direção.
@export var aceleracao_no_ar := 2.5
@export var rapidez_do_giro := 10.0
## O bastante para subir no assento de um banco (0,44 m), mas não em um muro.
@export var altura_do_pulo := 0.6
## Quanto o corpo deita para dentro da curva, em graus.
@export var inclinacao_na_curva := 9.0

## Como os outros a chamam.
@export var nome := ""
## O que a pessoa faz por conta própria: o nome de um arquivo de scripts/rotinas, ou vazio.
@export var rotina := ""
## O que responde quando alguém fala com ela, uma frase por vez.
@export var falas: Array = []
## Sabe andar de lado e de costas olhando para um ponto, fora da guarda. É a movimentação nova, da npc28 em diante.
@export var anda_de_lado := false
## Quantas vezes, no máximo, as pernas aceleram sobre a velocidade em que o passo foi gravado, em guarda e andando de lado ou de costas.
## Mais rápido que isso, a pessoa anda mais devagar. Zero é sem limite, como era antes. Da npc29 em diante, 1,3.
@export var ritmo_maximo := 0.0
## Passa pela cerca sem perder a velocidade. Da npc40 em diante.
@export var no_embalo := false

## O corpo que colide vai junto no golpe, e o punho encosta em quem apanha. Da npc41 em diante.
@export var golpe_no_alvo := false

## Correndo, vira e para com o pé firme no chão: a curva fechada perde velocidade, a meia-volta freia antes de sair, e a parada se vê. Ver Passo.
@export var firma_o_pe := false

## Mirando um arremesso, o jogador anda devagar para todo lado. Só para quem anda_de_lado.
@export var mira_andando := false

## O rosto muda com o que acontece com ela: luta, dor, conversa, alegria. Ver Rosto.
@export var expressoes := false

## Segura como diz a coluna "firme" de dados/pegadas.json: a ferramenta de cabo comprido sempre com as duas mãos, e a espada longe das pernas. E leva o balde pela alça, e não nos braços.
@export var pega_firme := false

## Leva a carga pesada pela alça de corda, e não com as palmas na face: ver Alca. Da npc61 em diante.
@export var pega_na_alca := false

## Trocando de movimento duas vezes seguidas, a segunda parte da pose em que ela está: ver AnimadorHumano. Da npc61 em diante.
@export var emenda_trocas := false

## Pegando e pondo, a mão chega deitada ao cabo, e cada dedo para no chão ou na mesa: ver DedosNoChao.
@export var dedos_no_chao := false

## Para onde quer ir, no plano do chão. Zero para ficar parado.
var direcao := Vector3.ZERO
var correndo := false
var agachado: bool:
	get: return estatura.agachado
## Para onde olha enquanto anda de lado ou de costas. INF quando não olha para nada.
var ponto_encarado := Vector3.INF

## O número de ordem desta pessoa. O que se faz de vez em quando, cada uma faz em um passo diferente. O número que a Godot dá a cada coisa não serve: em pessoas criadas em fila, ele cai sempre no mesmo passo.
var vez := 0

static var _criadas := 0

var _ocupado := false
## Só durante a parte do passo da física em que a resposta não muda: ver corpo_ocupado.
var _ja_sei_se_ocupado := false
var _descansando := 0

@onready var animador: AnimadorHumano = $Animador
@onready var arremesso: Arremesso = $Arremesso
@onready var atencao: Atencao = $Atencao
@onready var aparencia: Aparencia = $Aparencia
@onready var cabeca: Cabeca = $Cabeca
@onready var carregador: Carregador = $Carregador
@onready var estatura: Estatura = $Estatura
@onready var fala: Fala = $Fala
@onready var interator: Interator = $Interator
@onready var luta: Luta = $Luta
@onready var manobra: Manobra = $Manobra
@onready var ocupacao: Ocupacao = $Ocupacao
@onready var passo: Passo = $Passo
@onready var pausa: Pausa = $Pausa
@onready var tombo: Tombo = $Tombo
@onready var uso: Uso = $Uso
@onready var vestuario: Vestuario = $Vestuario
@onready var vida: Vida = $Vida
## A de sempre. Quem morre sai dela, e ninguém esbarra onde ele estava.
@onready var _camada := collision_layer


func _init() -> void:
	vez = _criadas
	_criadas += 1


func _enter_tree() -> void:
	add_to_group(GRUPO)
	add_to_group(Luta.ALVOS)


func _ready() -> void:
	passo.fixar_giro(rotation.y)
	aparencia.pega_firme = pega_firme
	aparencia.emenda_trocas = emenda_trocas
	animador.preparar(aparencia)
	cabeca.definir_rotina(rotina)
	if expressoes:
		add_child(Rosto.new(self))


func _physics_process(delta: float) -> void:
	if minha_vez(PASSOS_DE_DESCANSO):
		aparencia.desviar((not manobra.preso() or manobra.desvia()) and not ocupacao.ativa() and not ocupacao.em_transicao() and estatura.perto_de_parede())
		pausa.conferir()
		animador.pode_variar = carregador.item == null and carregador.de_mao_dada() == null and not fala.ativa() and not pausa.parada()
	if ocupacao.em_transicao() or manobra.preso():
		return
	if ocupacao.ativa():
		ocupacao.acompanhar()
		return
	if _pode_descansar():
		_descansando += 1
		if _descansando % PASSOS_DE_DESCANSO != 0:
			return
	else:
		_descansando = 0
	if passo.andar_leve(delta):
		return
	# até o corpo andar, nada o ocupa nem o solta: basta perguntar uma vez
	_ocupado = corpo_ocupado()
	_ja_sei_se_ocupado = true
	passo.acelerar(delta)
	passo.girar(delta)
	var subiu := passo.subir_degrau(delta)
	_ja_sei_se_ocupado = false
	if not subiu:
		move_and_slide()
	passo.pedir_passagem()
	passo.acompanhar_queda()
	# Usa a velocidade real: se uma pedra o segura, ele para de andar no lugar.
	var real := get_real_velocity()
	animador.encarando = encarando()
	animador.arranque.quer = "" if rumo() == Vector3.ZERO else "correr" if correndo else "andar"
	animador.arranque.livre = passo.arranque_livre()
	var corria := animador.acao == "correr"
	var rapidez := Vector2(real.x, real.z).length()
	# mirando, as pernas andam para todo lado mesmo com os braços cheios
	animador.mover(rapidez, carregador.esta_carregando() and not (arremesso.mira_andando() and rapidez > 0.15), global_basis.inverse() * real)
	if carregador.item != null and corria != (animador.acao == "correr"):
		carregador.acertar()
	passo.contar_leves(real)


# ---------- ações

## Com um obstáculo na frente, passa por ele. Sem nada, ou sem "transpondo", é o pulo comum.
func pular(transpondo := true) -> void:
	if not _livre() or carregador.esta_carregando() or not em_pe():
		return
	luta.sair_da_guarda()
	carregador.soltar_mao()
	if transpondo and is_on_floor() and manobra.transpor():
		return
	passo.pulo.pular()


## Correndo, rola. Parada ou andando, agacha. Agachada, levanta.
func agachar_ou_rolar() -> void:
	if agachado:
		em_pe()
	elif correndo and velocity.length() > velocidade_andando * 1.2 and pode_interagir() and not carregador.esta_carregando():
		luta.sair_da_guarda()
		carregador.soltar_mao()
		manobra.rolar()
	else:
		agachar()


## Faz um gesto, se o modelo souber. Com as mãos ocupadas, só os que usam a cabeça.
func gesticular(nome: String) -> void:
	if pode_gesticular(nome):
		animador.gesticular(nome)


func pode_gesticular(nome: String) -> bool:
	return not (carregador.esta_carregando() or carregador.pega.ativa()) or aparencia.gestos.get(nome, []).size() == 1


## Pega o que está ao alcance. Com algo nas mãos, sempre solta, inclusive a mão de alguém: elas se abrem na hora, e o corpo segue o que fazia.
func pegar_ou_soltar() -> void:
	if carregador.item != null:
		if not carregador.pega.a_caminho():
			carregador.soltar()
	elif carregador.de_mao_dada() != null:
		carregador.soltar_mao()
	elif ocupacao.presa_por(Interagivel.Modo.PEGAR):
		ocupacao.deixar()
	elif pode_interagir() and em_pe():
		luta.sair_da_guarda()
		interator.interagir(Interagivel.Modo.PEGAR)


## Usa o que está ao alcance: senta, enche o balde, fala. Sem nada perto, usa o que está na mão. Sentado, levanta.
func usar() -> void:
	if ocupacao.presa_por(Interagivel.Modo.USAR):
		ocupacao.deixar()
	elif pode_interagir() and em_pe():
		if carregador.na_mao() != null and interator.alvo(Interagivel.Modo.USAR) == null:
			uso.usar()
			return
		luta.sair_da_guarda()
		interator.interagir(Interagivel.Modo.USAR)


## Vira para um ponto do mundo.
func olhar_para(ponto: Vector3) -> void:
	if not ocupacao.ativa():
		passo.virar_para(ponto - global_position)


## Anda olhando para este ponto, de lado ou de costas se preciso. Só vale para quem anda_de_lado.
func encarar(ponto: Vector3) -> void:
	ponto_encarado = ponto


func parar_de_encarar() -> void:
	ponto_encarado = Vector3.INF


func encarando() -> bool:
	return anda_de_lado and ponto_encarado != Vector3.INF and not luta.em_guarda


## Para na hora, sem embalo.
func frear() -> void:
	velocity = Vector3.ZERO
	passo.endireitar()


func virar_ja(para: Vector3) -> void:
	passo.virar_ja(para)


## Agachada, a pessoa é mais baixa e mais lenta.
func agachar() -> void:
	estatura.agachar()


func em_pe() -> bool:
	return estatura.em_pe()


func cabe_em(lugar: Vector3) -> bool:
	return estatura.cabe_em(lugar)


# ---------- quando algo de fora muda a pessoa

func aceita_golpe() -> bool:
	return not tombo.no_chao()


## Onde um golpe encosta nela. Ver Aparencia.mira.
func mira(parte: String) -> Vector4:
	return aparencia.mira(parte)


func apanhar(de: Humano, golpe: Dictionary) -> void:
	luta.apanhar(de, golpe)


## Chamada pelo Voo de um objeto que bateu nela. Devolve se a defesa segurou.
func ser_atingido(para_longe: Vector3, golpe: Dictionary, onde: Vector3) -> bool:
	return luta.ser_atingido(para_longe, golpe, onde)


## Cai, larga tudo e não obedece mais, até "reviver".
func morrer(de_brucos := false) -> void:
	vida.atual = 0
	luta.sair_da_guarda()
	tombo.morrer(de_brucos)
	collision_layer = 0


## Cura, e levanta quem estava morto.
func reviver() -> void:
	var estava_morta := vida.morta()
	vida.atual = Vida.TOTAL
	if estava_morta:
		collision_layer = _camada
		tombo.levantar()


## O que ela faz por conta própria. Vazio é ficar parada.
func mudar_rotina(nova: String) -> void:
	rotina = nova
	cabeca.definir_rotina(nova)


func anda_sozinho() -> bool:
	return rotina != ""

## Troca o visual sem mexer em mais nada: lugar, ordens e o que carrega continuam.
func vestir(nova: Aparencia) -> void:
	arremesso.desistir()
	pausa.voltar()
	var antiga := aparencia
	antiga.name = "AparenciaAntiga"
	add_child(nova)
	aparencia = nova
	nova.pega_firme = pega_firme
	nova.emenda_trocas = emenda_trocas
	carregador.passar_para_a_aparencia(nova)
	nova.herdar_maos(antiga)
	vestuario.ajustar()
	animador.preparar(nova)
	antiga.queue_free()


## Solta o que carrega, solta a mão e sai do posto na hora, sem animação.
func parar_tudo() -> void:
	cabeca.parar()
	arremesso.interromper()
	carregador.soltar()
	carregador.soltar_mao()
	ocupacao.soltar_e_afastar()


## Muda de lugar na hora. Quem chama garante que ninguém está olhando.
func aparecer_em(lugar: Vector3) -> void:
	global_position = lugar
	ao_ser_posicionado()
	reset_physics_interpolation()


## Chamada quando o Modo Editor ou o mapa salvo muda a pessoa de lugar.
func ao_ser_posicionado() -> void:
	velocity = Vector3.ZERO
	passo.esquecer_queda()
	manobra.cancelar()
	arremesso.desistir()
	if not vida.morta():
		tombo.cancelar()
	ocupacao.soltar()


# ---------- progresso

func guardar() -> Dictionary:
	return ProgressoDaPessoa.guardar(self)


func restaurar(estado: Dictionary, mundo: Mundo) -> void:
	ProgressoDaPessoa.restaurar(self, estado, mundo)


func religar(estado: Dictionary, mundo: Mundo) -> void:
	ProgressoDaPessoa.religar(self, estado, mundo)


# ---------- por dentro

## Quem está parado quase não gasta processamento.
func _pode_descansar() -> bool:
	return rumo() == Vector3.ZERO and is_on_floor() and velocity.length_squared() < 0.0001 \
			and absf(passo.curva_que_falta()) < 0.01


## De pé, no chão e livre.
func pode_interagir() -> bool:
	return _livre() and is_on_floor()


func _livre() -> bool:
	return not ocupacao.ativa() and not ocupacao.em_transicao() and not corpo_ocupado()


## Uma vez a cada tantos passos da física.
func minha_vez(passos: int) -> bool:
	return (Engine.get_physics_frames() + vez) % passos == 0


## O que ela faz agora depende de onde estão as mãos ou o corpo. Então a animação não pode parar, mesmo fora da tela.
func pose_importa() -> bool:
	return corpo_ocupado() or luta.em_guarda or ocupacao.em_transicao() or carregador.esta_carregando() \
			or carregador.de_mao_dada() != null or not animador.em_ciclo()


func corpo_ocupado() -> bool:
	if _ja_sei_se_ocupado:
		return _ocupado
	return tombo.preso() or luta.ocupada() or manobra.preso() or uso.preso() or arremesso.preso()


## Para onde dá para ir agora: no meio de um golpe ou de um tombo, a lugar nenhum. Mirando, depende de quem mira.
func rumo() -> Vector3:
	return direcao if arremesso.mira_andando() or not corpo_ocupado() else Vector3.ZERO
