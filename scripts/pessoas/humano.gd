class_name Humano
extends CharacterBody3D
## Corpo padrão de toda pessoa da vila: anda, corre, pula, faz gestos e interage.
## O resto é de peças filhas: Carregador são as mãos, Ocupacao senta e segura, Fala fala, Pernas vão longe.
## O tamanho do corpo é igual para todos, seja qual for a aparência, para portas e móveis servirem a qualquer um.
## Não decide nada. Quem decide é outro nó, que muda "direcao" e "correndo" e chama as ações.
## Pode ser o teclado, pelo ControleJogador, ou a Cabeca, que é a dos NPCs. Nunca os dois.
## O visual fica em Aparencia, e nada aqui depende dele.
## Não criar direto: usar Pessoas.criar, que junta o corpo, o molde e a aparência.

const GRUPO := "pessoas"
## Parada, a pessoa só confere o chão de tantos em tantos passos da física.
const PASSOS_DE_DESCANSO := 15

@export_group("Velocidade", "velocidade_")
@export var velocidade_andando := 1.5
@export var velocidade_correndo := 3.4
@export var velocidade_carregando := 1.0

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

## Para onde quer ir, no plano do chão. Zero para ficar parado.
var direcao := Vector3.ZERO
var correndo := false

var _angulo_alvo := 0.0
var _pulou := false
var _curva := 0.0
var _descansando := 0

@onready var animador: AnimadorHumano = $Animador
@onready var aparencia: Aparencia = $Aparencia
@onready var cabeca: Cabeca = $Cabeca
@onready var carregador: Carregador = $Carregador
@onready var fala: Fala = $Fala
@onready var interator: Interator = $Interator
@onready var ocupacao: Ocupacao = $Ocupacao
@onready var vestuario: Vestuario = $Vestuario
@onready var _corpo: CollisionShape3D = $Corpo


func _enter_tree() -> void:
	add_to_group(GRUPO)


func _ready() -> void:
	_angulo_alvo = rotation.y
	animador.preparar(aparencia)
	cabeca.definir_rotina(rotina)


func _physics_process(delta: float) -> void:
	if ocupacao.em_transicao():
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
	_acelerar(delta)
	_girar(delta)
	move_and_slide()
	_pedir_passagem()
	if _pulou and is_on_floor() and velocity.y <= 0.0:
		_pulou = false
		animador.pousar()
	# Usa a velocidade real: se uma pedra o segura, ele para de andar no lugar.
	var real := get_real_velocity()
	animador.mover(Vector2(real.x, real.z).length(), carregador.esta_carregando())


func _process(delta: float) -> void:
	var alvo := _curva * deg_to_rad(inclinacao_na_curva)
	aparencia.rotation.z = lerpf(aparencia.rotation.z, alvo, 1.0 - exp(-8.0 * delta))


# ---------- ações

func pular() -> void:
	if not pode_interagir() or carregador.esta_carregando():
		return
	carregador.soltar_mao()
	var gravidade := get_gravity().length()
	velocity.y = sqrt(2.0 * altura_do_pulo * gravidade)
	_pulou = true
	animador.pular(2.0 * velocity.y / gravidade)


## Faz um gesto, se o modelo souber. Com as mãos ocupadas, só os que usam a cabeça.
func gesticular(nome: String) -> void:
	if pode_gesticular(nome):
		animador.gesticular(nome)


func pode_gesticular(nome: String) -> bool:
	return not carregador.esta_carregando() or aparencia.gestos.get(nome, []).size() == 1


## Pega o que está ao alcance. Com algo nas mãos, sempre solta, inclusive a mão de alguém.
func pegar_ou_soltar() -> void:
	if carregador.esta_carregando():
		carregador.soltar()
	elif carregador.de_mao_dada() != null:
		carregador.soltar_mao()
	elif ocupacao.presa_por(Interagivel.Modo.PEGAR):
		ocupacao.deixar()
	elif pode_interagir():
		interator.interagir(Interagivel.Modo.PEGAR)


## Usa o que está ao alcance: senta, enche o balde, fala. Sentado, levanta.
func usar() -> void:
	if ocupacao.presa_por(Interagivel.Modo.USAR):
		ocupacao.deixar()
	elif pode_interagir():
		interator.interagir(Interagivel.Modo.USAR)


## Vira para um ponto do mundo.
func olhar_para(ponto: Vector3) -> void:
	if not ocupacao.ativa():
		_virar_para(ponto - global_position)


## Para na hora, sem embalo.
func frear() -> void:
	velocity = Vector3.ZERO
	_curva = 0.0


## Fica virada para este ângulo, até que algo a faça virar de novo.
func fixar_giro(angulo: float) -> void:
	_angulo_alvo = angulo


# ---------- quando algo de fora muda a pessoa

## O que ela faz por conta própria. Vazio é ficar parada.
func mudar_rotina(nova: String) -> void:
	rotina = nova
	cabeca.definir_rotina(nova)


func anda_sozinho() -> bool:
	return rotina != ""

## Troca o visual sem mexer em mais nada: lugar, ordens e o que carrega continuam.
func vestir(nova: Aparencia) -> void:
	var antiga := aparencia
	antiga.name = "AparenciaAntiga"
	add_child(nova)
	aparencia = nova
	if carregador.esta_carregando():
		carregador.item.reparent(nova.ponto_carga, false)
	vestuario.ajustar()
	animador.preparar(nova)
	antiga.queue_free()


## Solta o que carrega, solta a mão e sai do posto na hora, sem animação.
func parar_tudo() -> void:
	cabeca.parar()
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
	ocupacao.soltar()


# ---------- progresso

func guardar() -> Dictionary:
	var mundo := get_parent() as Mundo
	return {
		"lugar": Posicao.para_lista(global_transform),
		"cabeca": cabeca.guardar(mundo),
		"chapeu": mundo.id_de(vestuario.chapeu) if vestuario.chapeu != null else 0,
		"carrega": mundo.id_de(carregador.item) if carregador.esta_carregando() else 0,
		"fala": fala.guardar(),
		"posto": ocupacao.guardar(mundo),
	}


func restaurar(estado: Dictionary, mundo: Mundo) -> void:
	mundo.mostrar_em(self, Posicao.de_lista(estado.lugar))
	fala.restaurar(int(estado.get("fala", 0)))


func religar(estado: Dictionary, mundo: Mundo) -> void:
	var item := mundo.item_de(int(estado.get("carrega", 0))) as Carregavel
	if item != null:
		carregador.pegar(item)
	var chapeu := mundo.item_de(int(estado.get("chapeu", 0))) as Chapeu
	if chapeu != null:
		vestuario.vestir(chapeu)
	ocupacao.restaurar(estado.get("posto", []), mundo)
	cabeca.restaurar(estado.get("cabeca", {}), mundo)


# ---------- por dentro

## Se o corpo cabe de pé neste ponto do chão.
func cabe_em(lugar: Vector3) -> bool:
	var consulta := PhysicsShapeQueryParameters3D.new()
	consulta.shape = _corpo.shape
	consulta.exclude = [get_rid()]
	consulta.transform.origin = lugar + _corpo.position + Vector3.UP * 0.06
	return get_world_3d().direct_space_state.intersect_shape(consulta, 1).is_empty()


## Mais rápido que consegue ir agora.
func velocidade_maxima() -> float:
	if carregador.esta_carregando():
		return velocidade_carregando # carregando não dá para correr
	return velocidade_correndo if correndo else velocidade_andando


## Quem está parado quase não gasta processamento.
func _pode_descansar() -> bool:
	return direcao == Vector3.ZERO and is_on_floor() and velocity.length_squared() < 0.0001 \
			and absf(angle_difference(rotation.y, _angulo_alvo)) < 0.01


## De pé, no chão e livre.
func pode_interagir() -> bool:
	return not ocupacao.ativa() and not ocupacao.em_transicao() and is_on_floor()


func _acelerar(delta: float) -> void:
	var plana := Vector3(velocity.x, 0.0, velocity.z)
	plana = plana.move_toward(direcao * velocidade_maxima(), (aceleracao if is_on_floor() else aceleracao_no_ar) * delta)
	velocity.x = plana.x
	velocity.z = plana.z
	if not is_on_floor():
		velocity += get_gravity() * delta


## Quem esbarra em uma pessoa parada pede licença, e ela sai da frente.
func _pedir_passagem() -> void:
	for i in get_slide_collision_count():
		var outra := get_slide_collision(i).get_collider() as Humano
		if outra != null and direcao != Vector3.ZERO:
			outra.cabeca.dar_passagem(direcao)


func _girar(delta: float) -> void:
	_virar_para(direcao)
	var antes := rotation.y
	rotation.y = lerp_angle(rotation.y, _angulo_alvo, 1.0 - exp(-rapidez_do_giro * delta))
	# Só deita na curva quando está rápido.
	var rapidez := Vector2(velocity.x, velocity.z).length()
	var embalo := clampf((rapidez - velocidade_andando) / velocidade_andando, 0.0, 1.0)
	_curva = -clampf(angle_difference(antes, rotation.y) / delta / 4.0, -1.0, 1.0) * embalo


func _virar_para(para_onde: Vector3) -> void:
	# A frente dos modelos é +Z.
	if Vector2(para_onde.x, para_onde.z).length() > 0.01:
		_angulo_alvo = atan2(para_onde.x, para_onde.z)
