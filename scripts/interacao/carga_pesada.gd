class_name CargaPesada
extends CharacterBody3D
## Objeto que uma pessoa sozinha não levanta. Cada uma segura uma Alca, e quando há gente bastante
## ele sobe e o grupo anda junto, virando aos poucos para passar um atrás do outro. Quem manda na direção é o jogador, se estiver entre eles.

## Alguém passou a segurar ou soltou.
signal gente_mudou

const GRUPO := "cargas_pesadas"
const TEMPO_PARA_ERGUER := 0.5
## Radianos por segundo. Mais que isto, quem segura teria de correr de lado.
const RAPIDEZ_DO_GIRO := 0.7
## Medindo se há espaço, o grupo é visto a esta altura do chão, para um degrau não contar.
const ACIMA_DO_DEGRAU := 0.06
## Graus que o grupo experimenta sair do rumo para dar a volta em algo.
const DESVIOS: Array[float] = [25.0, 50.0, 75.0, 100.0, 130.0]

@export var pessoas_necessarias := 2
@export var altura_erguida := 0.42
## Com o mínimo de gente. Cada pessoa a mais ajuda um pouco.
@export var velocidade := 0.8
@export var ajuda_de_cada_um := 0.15
@export var aceleracao := 3.0
## Onde a mão esquerda segura, com a carga no chão, visto da Alca. A direita é o espelho. Zero, não há onde fechar a mão, e ela só encosta na face.
@export var onde_se_segura := Vector3.ZERO
## O que sobe e desce. O corpo fica no chão, porque é nele que as pessoas pisam.
@export var o_que_sobe: Array[Node3D]

## NPC com a ordem de levar a carga a algum lugar.
var guia: Humano

var _erguida := false
var _altura := 0.0
var _base: Array[float] = []
var _movimento: Tween
## Espaço que cada pessoa ocupa, para o grupo não atravessar paredes. Alça → forma.
var _corpos: Dictionary[Alca, CollisionShape3D] = {}

@onready var _alcas: Array = find_children("*", "Alca", false)


func _enter_tree() -> void:
	add_to_group(GRUPO)


func _ready() -> void:
	for no in o_que_sobe:
		_base.append(no.position.y)
	for alca: Alca in _alcas:
		var forma := CollisionShape3D.new()
		forma.shape = CapsuleShape3D.new()
		forma.shape.radius = 0.22
		forma.shape.height = 1.76
		forma.position = alca.position + Vector3.UP * 0.9
		forma.disabled = true
		add_child(forma)
		_corpos[alca] = forma


func _physics_process(delta: float) -> void:
	var rumo := quem_manda().direcao if _erguida else Vector3.ZERO
	var plana := velocity.slide(Vector3.UP).move_toward(rumo * _velocidade_do_grupo(), aceleracao * delta)
	velocity = Vector3(plana.x, velocity.y + get_gravity().y * delta if not is_on_floor() else 0.0, plana.z)
	_girar(rumo, delta)
	move_and_slide()
	_pedir_passagem()
	for alca: Alca in _ocupadas():
		alca.ocupante.global_position = alca.onde_ficar()
		alca.ocupante.rotation.y = alca.global_rotation.y
		alca.ocupante.passo.fixar_giro(alca.global_rotation.y)
	if not _erguida and is_on_floor() and _ocupadas().is_empty():
		set_physics_process(false) # parada no chão, não gasta nada
		_erguer(false)


func erguida() -> bool:
	return _erguida


func rapidez() -> float:
	return get_real_velocity().slide(Vector3.UP).length()


## Quem dá a direção: o jogador, se estiver segurando, ou a primeira pessoa que pediu para guiar.
func quem_manda() -> Humano:
	var pessoas := _ocupadas().map(func(alca: Alca) -> Humano: return alca.ocupante)
	for pessoa: Humano in pessoas:
		if not pessoa.cabeca.ligada:
			return pessoa
	return guia if guia in pessoas else pessoas[0]


## O rumo para dar a volta no que estiver na frente, sem sair do lado em que já começou: -1 ou 1. Sem nada na frente, ou sem saída, é o mesmo rumo.
func desviar(rumo: Vector3, longe: float, lado: float) -> Vector3:
	if _cabe(global_transform, rumo * longe):
		return rumo
	for vira: float in [lado, -lado]:
		for graus in DESVIOS:
			var outro := rumo.rotated(Vector3.UP, deg_to_rad(graus * vira))
			if _cabe(global_transform, outro * longe):
				return outro
	return rumo


## Alguém segura, mas não é gente bastante.
func espera_ajuda() -> bool:
	return not _ocupadas().is_empty() and falta_gente() > 0


func falta_gente() -> int:
	return maxi(0, pessoas_necessarias - _ocupadas().size())


## A melhor alça livre para quem vem ajudar, ou null: do lado oposto a quem já segura
## ou está a caminho, ou a mais perto.
func alca_livre(para_quem: Humano, menos: Array[Alca] = []) -> Alca:
	var melhor: Alca = null
	var menor := INF
	for alca: Alca in _alcas:
		if alca in menos or not alca.esta_livre(para_quem):
			continue
		var nota := alca.global_position.distance_to(para_quem.global_position)
		if _alcas.any(func(outra: Alca) -> bool: return not outra.esta_livre(para_quem) and outra.position.dot(alca.position) < 0.0):
			nota -= 100.0
		if nota < menor:
			menor = nota
			melhor = alca
	return melhor


## Chamada pela alça quando alguém chega. Sobe assim que houver gente bastante.
func conferir_forca() -> void:
	set_physics_process(true)
	for alca: Alca in _ocupadas():
		alca.ocupante.add_collision_exception_with(self)
		add_collision_exception_with(alca.ocupante)
	_erguer(falta_gente() == 0)
	if falta_gente() > 0:
		for alca: Alca in _ocupadas():
			alca.ocupante.fala.dizer(Textos.de("falas.pesada_demais"))
	gente_mudou.emit()


## Chamada pela alça quando alguém solta.
func perder(quem: Humano) -> void:
	_erguer(falta_gente() == 0 and not _ocupadas().is_empty())
	gente_mudou.emit()
	_voltar_a_bater.call_deferred(quem.get_instance_id()) # depois de sumir o volume que guardava o lugar dela, senão a carga dá um salto


## Recebe o número, e não a pessoa, porque ela pode sumir do jogo antes.
func _voltar_a_bater(numero: int) -> void:
	var quem := instance_from_id(numero) as Humano
	if quem and not _alcas.any(func(alca: Alca) -> bool: return alca.ocupante == quem):
		quem.remove_collision_exception_with(self)
		remove_collision_exception_with(quem)


func guardar() -> Dictionary:
	return {"lugar": Posicao.para_lista(global_transform), "altura": _altura}


func restaurar(estado: Dictionary, mundo: Mundo) -> void:
	mundo.mostrar_em(self, Posicao.de_lista(estado.lugar))
	_mudar_altura(estado.get("altura", 0.0)) # quem a segurava volta em seguida, e ela já está no alto


## Chamada quando o Modo Editor ou o mapa salvo muda o objeto de lugar.
func ao_ser_posicionado() -> void:
	velocity = Vector3.ZERO
	for alca: Alca in _ocupadas():
		alca.ocupante.ocupacao.soltar()
	set_physics_process(true)


## Se o grupo inteiro cabe aqui e no caminho até lá.
func _cabe(onde: Transform3D, ate := Vector3.ZERO) -> bool:
	return not test_move(onde.translated(Vector3.UP * ACIMA_DO_DEGRAU), ate)


## Com duas pessoas, uma vai na frente e a outra atrás: assim o grupo é mais estreito. Sem espaço para virar, continua como está.
func _girar(rumo: Vector3, delta: float) -> void:
	var ocupadas := _ocupadas()
	if rumo == Vector3.ZERO or ocupadas.size() != 2:
		return
	var de_um_ao_outro: Vector3 = ocupadas[0].global_position - ocupadas[1].global_position
	var falta := wrapf(atan2(rumo.x, rumo.z) - atan2(de_um_ao_outro.x, de_um_ao_outro.z), -PI / 2.0, PI / 2.0)
	var virada := Transform3D(Basis(Vector3.UP, clampf(falta, -RAPIDEZ_DO_GIRO * delta, RAPIDEZ_DO_GIRO * delta)) * global_basis, global_position)
	if _cabe(virada):
		global_basis = virada.basis.orthonormalized()


## Quem está parado na frente sai.
func _pedir_passagem() -> void:
	for i in get_slide_collision_count():
		var pessoa := get_slide_collision(i).get_collider() as Humano
		if pessoa != null and _erguida:
			pessoa.cabeca.dar_passagem(quem_manda().direcao)


func _erguer(sobe: bool) -> void:
	for alca: Alca in _alcas:
		_corpos[alca].set_deferred("disabled", not sobe or alca.ocupante == null)
	var altura := altura_erguida if sobe else 0.0
	if sobe == _erguida and is_equal_approx(_altura, altura):
		return
	_erguida = sobe
	if _movimento != null:
		_movimento.kill()
	_movimento = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	_movimento.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_movimento.tween_method(_mudar_altura, _altura, altura, TEMPO_PARA_ERGUER)


func _mudar_altura(altura: float) -> void:
	_altura = altura
	for i in o_que_sobe.size():
		o_que_sobe[i].position.y = _base[i] + altura


## Quanto está erguida agora, em metros.
func altura() -> float:
	return _altura


func _ocupadas() -> Array:
	return _alcas.filter(func(alca: Alca) -> bool: return alca.ocupante != null and alca.ocupante.ocupacao.chegou())


func _velocidade_do_grupo() -> float:
	return velocidade + ajuda_de_cada_um * maxi(0, _ocupadas().size() - pessoas_necessarias)
