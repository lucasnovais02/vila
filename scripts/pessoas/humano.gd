class_name Humano
extends CharacterBody3D
## Corpo padrão de toda pessoa da vila: anda, corre, pula, faz gestos e interage.
## O resto é de peças filhas: Carregador são as mãos, Ocupacao senta e segura, Fala fala, Luta golpeia, Uso usa o que está na mão, Manobra passa por obstáculos, Tombo cai e levanta, Vida conta o que falta para morrer, Pernas vão longe.
## O tamanho do corpo é igual para todos, seja qual for a aparência, para portas e móveis servirem a qualquer um.
## Não decide nada. Quem decide é outro nó, que muda "direcao" e "correndo" e chama as ações.
## Pode ser o teclado, pelo ControleJogador, ou a Cabeca, que é a dos NPCs. Nunca os dois.
## O visual fica em Aparencia, e nada aqui depende dele.
## Não criar direto: usar Pessoas.criar, que junta o corpo, o molde e a aparência.

const GRUPO := "pessoas"
## Parada, a pessoa só confere o chão de tantos em tantos passos da física.
const PASSOS_DE_DESCANSO := 15
## Altura do corpo agachado, para passar por baixo das coisas.
const ALTURA_AGACHADO := 1.2
## Descendo mais rápido que isto, em m/s, está caindo. O pulo comum não chega lá.
const RAPIDEZ_DE_QUEDA := 4.2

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

## Para onde quer ir, no plano do chão. Zero para ficar parado.
var direcao := Vector3.ZERO
var correndo := false
var agachado := false
## Para onde olha enquanto anda de lado ou de costas. INF quando não olha para nada.
var ponto_encarado := Vector3.INF

var _angulo_alvo := 0.0
var _pulou := false
var _curva := 0.0
var _descansando := 0
## O ponto mais alto desde que saiu do chão.
var _topo := 0.0

@onready var animador: AnimadorHumano = $Animador
@onready var atencao: Atencao = $Atencao
@onready var aparencia: Aparencia = $Aparencia
@onready var cabeca: Cabeca = $Cabeca
@onready var carregador: Carregador = $Carregador
@onready var fala: Fala = $Fala
@onready var interator: Interator = $Interator
@onready var luta: Luta = $Luta
@onready var manobra: Manobra = $Manobra
@onready var ocupacao: Ocupacao = $Ocupacao
@onready var tombo: Tombo = $Tombo
@onready var uso: Uso = $Uso
@onready var vestuario: Vestuario = $Vestuario
@onready var vida: Vida = $Vida
@onready var _corpo: CollisionShape3D = $Corpo
## A de sempre. Quem morre sai dela, e ninguém esbarra onde ele estava.
@onready var _camada := collision_layer
@onready var _forma_em_pe: CapsuleShape3D = _corpo.shape


func _enter_tree() -> void:
	add_to_group(GRUPO)


func _ready() -> void:
	_angulo_alvo = rotation.y
	animador.preparar(aparencia)
	cabeca.definir_rotina(rotina)


func _physics_process(delta: float) -> void:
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
	_acelerar(delta)
	_girar(delta)
	move_and_slide()
	_pedir_passagem()
	_acompanhar_queda()
	# Usa a velocidade real: se uma pedra o segura, ele para de andar no lugar.
	var real := get_real_velocity()
	animador.encarando = encarando()
	var corria := animador.acao == "correr"
	animador.mover(Vector2(real.x, real.z).length(), carregador.esta_carregando(), global_basis.inverse() * real)
	if carregador.item != null and corria != (animador.acao == "correr"):
		carregador.acertar()


func _process(delta: float) -> void:
	var alvo := _curva * deg_to_rad(inclinacao_na_curva)
	aparencia.rotation.z = lerpf(aparencia.rotation.z, alvo, 1.0 - exp(-8.0 * delta))
	aparencia.rotation.y = lerp_angle(aparencia.rotation.y, _desvio_do_passo(), 1.0 - exp(-10.0 * delta))


## Na diagonal, olhando para um ponto, o passo tocado é o mais perto do rumo (frente, lado ou costas).
## O corpo gira o que falta, até 45°, para as pernas irem para onde a pessoa vai. A cabeça continua no Olhar.
func _desvio_do_passo() -> float:
	var plana := Vector3(velocity.x, 0.0, velocity.z)
	if not encarando() or plana.length() < 0.15 or not AnimadorHumano.RUMO_DO_PASSO.has(animador.acao):
		return 0.0
	var para := global_basis.inverse() * plana
	return angle_difference(AnimadorHumano.RUMO_DO_PASSO[animador.acao], atan2(para.x, para.z))


# ---------- ações

## Com um obstáculo na frente, passa por ele. Sem nada, ou sem "transpondo", é o pulo comum.
func pular(transpondo := true) -> void:
	if not pode_interagir() or carregador.esta_carregando() or not em_pe():
		return
	luta.sair_da_guarda()
	carregador.soltar_mao()
	if transpondo and manobra.transpor():
		return
	var gravidade := get_gravity().length()
	velocity.y = sqrt(2.0 * altura_do_pulo * gravidade)
	_pulou = true
	animador.pular(2.0 * velocity.y / gravidade)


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


## Agachada, a pessoa é mais baixa e mais lenta.
func agachar() -> void:
	if agachado or not pode_interagir() or carregador.esta_carregando():
		return
	luta.sair_da_guarda()
	carregador.soltar_mao()
	agachado = true
	_mudar_altura_do_corpo(ALTURA_AGACHADO)
	animador.mudar_postura("agachado")


## Fica em pé, se estava agachada. Devolve falso se algo em cima não deixa.
func em_pe() -> bool:
	if agachado and cabe_em(global_position):
		agachado = false
		_mudar_altura_do_corpo(_forma_em_pe.height)
		animador.mudar_postura("")
	return not agachado


## Faz um gesto, se o modelo souber. Com as mãos ocupadas, só os que usam a cabeça.
func gesticular(nome: String) -> void:
	if pode_gesticular(nome):
		animador.gesticular(nome)


func pode_gesticular(nome: String) -> bool:
	return not carregador.esta_carregando() or aparencia.gestos.get(nome, []).size() == 1


## Pega o que está ao alcance. Com algo nas mãos, sempre solta, inclusive a mão de alguém.
func pegar_ou_soltar() -> void:
	if carregador.item != null:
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
		_virar_para(ponto - global_position)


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
	_curva = 0.0


## Quanto falta virar até a direção pedida, em radianos.
func curva_que_falta() -> float:
	return angle_difference(rotation.y, _angulo_alvo)


func virar_ja(para: Vector3) -> void:
	_virar_para(para - global_position)
	rotation.y = _angulo_alvo


func virar_aos_poucos(delta: float) -> void:
	rotation.y = lerp_angle(rotation.y, _angulo_alvo, 1.0 - exp(-rapidez_do_giro * delta))


## Fica virada para este ângulo, até que algo a faça virar de novo.
func fixar_giro(angulo: float) -> void:
	_angulo_alvo = angulo


# ---------- quando algo de fora muda a pessoa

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
	var antiga := aparencia
	antiga.name = "AparenciaAntiga"
	add_child(nova)
	aparencia = nova
	carregador.passar_para_a_aparencia(nova)
	nova.herdar_maos(antiga)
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
	_topo = global_position.y
	manobra.cancelar()
	if not vida.morta():
		tombo.cancelar()
	ocupacao.soltar()


# ---------- progresso

func guardar() -> Dictionary:
	var mundo := get_parent() as Mundo
	return {
		"lugar": Posicao.para_lista(global_transform),
		"cabeca": cabeca.guardar(mundo),
		"chapeu": mundo.id_de(vestuario.chapeu) if vestuario.chapeu != null else 0,
		"carrega": mundo.id_de(carregador.item) if carregador.item != null else 0,
		"fala": fala.guardar(),
		"posto": ocupacao.guardar(mundo),
		"vida": vida.atual,
	}


func restaurar(estado: Dictionary, mundo: Mundo) -> void:
	mundo.mostrar_em(self, Posicao.de_lista(estado.lugar))
	fala.restaurar(int(estado.get("fala", 0)))


func religar(estado: Dictionary, mundo: Mundo) -> void:
	var item := mundo.item_de(int(estado.get("carrega", 0))) as Carregavel
	if item != null:
		carregador.pegar(item, true)
	var chapeu := mundo.item_de(int(estado.get("chapeu", 0))) as Chapeu
	if chapeu != null:
		vestuario.vestir(chapeu)
	ocupacao.restaurar(estado.get("posto", []), mundo)
	cabeca.restaurar(estado.get("cabeca", {}), mundo)
	vida.atual = int(estado.get("vida", Vida.TOTAL))
	if vida.morta():
		morrer()


# ---------- por dentro

## Se o corpo cabe de pé neste ponto do chão.
func cabe_em(lugar: Vector3) -> bool:
	var consulta := PhysicsShapeQueryParameters3D.new()
	consulta.shape = _forma_em_pe
	consulta.exclude = [get_rid()]
	consulta.transform.origin = lugar + Vector3.UP * (_forma_em_pe.height / 2.0 + 0.06)
	return get_world_3d().direct_space_state.intersect_shape(consulta, 1).is_empty()


## Mais rápido que consegue ir agora.
func velocidade_maxima() -> float:
	if carregador.esta_carregando():
		return velocidade_carregando # carregando não dá para correr
	if agachado:
		return velocidade_agachado
	if luta.em_guarda:
		return _no_ritmo_do_passo(velocidade_em_guarda)
	if encarando():
		return _no_ritmo_do_passo(velocidade_andando) # de lado e de costas não dá para correr
	return velocidade_correndo if correndo else velocidade_andando


## Quem está parado quase não gasta processamento.
func _pode_descansar() -> bool:
	return _rumo() == Vector3.ZERO and is_on_floor() and velocity.length_squared() < 0.0001 \
			and absf(angle_difference(rotation.y, _angulo_alvo)) < 0.01


## De pé, no chão e livre.
func pode_interagir() -> bool:
	return not ocupacao.ativa() and not ocupacao.em_transicao() and not _corpo_ocupado() and is_on_floor()


func _corpo_ocupado() -> bool:
	return tombo.preso() or luta.ocupada() or manobra.preso() or uso.preso()


## A velocidade, limitada pelo passo que a pessoa vai dar nesse rumo e pelo ritmo_maximo.
func _no_ritmo_do_passo(velocidade: float) -> float:
	if ritmo_maximo <= 0.0 or _rumo() == Vector3.ZERO:
		return velocidade
	var para := global_basis.inverse() * _rumo()
	var passo := animador.passo_em_guarda(para) if luta.em_guarda else animador.passo_por_rumo(para)
	return minf(velocidade, aparencia.passos_por_rumo.get(passo, aparencia.passo_andando) * ritmo_maximo)


## Para onde dá para ir agora: no meio de um golpe ou de um tombo, a lugar nenhum.
func _rumo() -> Vector3:
	return Vector3.ZERO if _corpo_ocupado() else direcao


## Só o volume, sem mudar a postura: para rolar por baixo das coisas. Sem espaço para voltar, fica agachada.
func encolher(sim: bool) -> void:
	_topo = global_position.y
	if sim:
		_mudar_altura_do_corpo(ALTURA_AGACHADO)
	elif not agachado and cabe_em(global_position):
		_mudar_altura_do_corpo(_forma_em_pe.height)
	elif not agachado:
		agachado = true
		animador.mudar_postura("agachado")


func _mudar_altura_do_corpo(altura: float) -> void:
	var forma := _forma_em_pe
	if altura != _forma_em_pe.height:
		forma = _forma_em_pe.duplicate() # a de pé é a mesma para todas as pessoas
		forma.height = altura
	_corpo.shape = forma
	_corpo.position.y = altura / 2.0


## Conta de que altura a pessoa caiu. O pulo comum só pousa.
func _acompanhar_queda() -> void:
	if not is_on_floor():
		_topo = maxf(_topo, global_position.y)
		if velocity.y < -RAPIDEZ_DE_QUEDA and not tombo.preso():
			animador.cair()
			_pulou = true
		return
	if _pulou and velocity.y <= 0.0:
		_pulou = false
		animador.pousar()
		tombo.cair_de(_topo - global_position.y)
	_topo = global_position.y


func _acelerar(delta: float) -> void:
	var plana := Vector3(velocity.x, 0.0, velocity.z)
	plana = plana.move_toward(_rumo() * velocidade_maxima(), (aceleracao if is_on_floor() else aceleracao_no_ar) * delta)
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
	var quem := luta.encarando() if not _corpo_ocupado() else null
	if quem != null:
		_virar_para(quem.global_position - global_position)
	elif encarando() and not _corpo_ocupado():
		_virar_para(ponto_encarado - global_position)
	else:
		_virar_para(_rumo())
	var antes := rotation.y
	virar_aos_poucos(delta)
	# Só deita na curva quando está rápido.
	var rapidez := Vector2(velocity.x, velocity.z).length()
	var embalo := clampf((rapidez - velocidade_andando) / velocidade_andando, 0.0, 1.0)
	_curva = -clampf(angle_difference(antes, rotation.y) / delta / 4.0, -1.0, 1.0) * embalo


func _virar_para(para_onde: Vector3) -> void:
	# A frente dos modelos é +Z.
	if Vector2(para_onde.x, para_onde.z).length() > 0.01:
		_angulo_alvo = atan2(para_onde.x, para_onde.z)
