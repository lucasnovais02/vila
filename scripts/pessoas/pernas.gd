class_name Pernas
extends Node
## Leva o Humano até um lugar sem ficar preso: segue o caminho, desvia de pessoas e caixas, pula o que é
## baixo e tenta pelos lados. Não sabe por que está indo. Quem manda é a Cabeca.

enum Andamento { INDO, CHEGOU, SEM_CAMINHO }

## Se em um segundo andou menos que isto, está presa em alguém ou em alguma coisa.
const AVANCO_MINIMO := 0.25
const TEMPO_DE_DESVIO := 0.6
const TENTATIVAS := 5
## Mais baixo que isto dá para pular. Mais alto, só contornando.
const ALTURA_DE_PULAR := 0.55
## O centro de um poço não é alcançável, mas a beira dele é.
const FOLGA_NO_FIM := 0.4

@export var humano: Humano
@export var caminho: NavigationAgent3D

var _andando := false
var _destino := Vector3.ZERO
var _perto := 0.3
## O objeto que veio buscar, para não tentar pular por cima dele.
var _buscando: Node
var _desvio := 0.0
## Para descobrir se está presa.
var _relogio := 0.0
var _ultimo_lugar := Vector3.ZERO
var _tentativas := 0
## O mapa de caminhos já ficou pronto. Dali em diante ele só é trocado por outro, então basta perguntar até a primeira vez.
var _achou_mapa := false


func _ready() -> void:
	caminho.velocity_computed.connect(_seguir_velocidade)
	caminho.link_reached.connect(_usar_passagem)


# ---------- andar

func comecar(lugar: Vector3, perto: float, buscando: Node = null) -> void:
	_destino = lugar
	_perto = perto
	_buscando = buscando
	_tentativas = 0
	_desvio = 0.0
	_marcar_lugar()
	caminho.avoidance_priority = 0.5 # quem anda desvia de quem está parado
	caminho.target_position = lugar


## Muda o lugar para onde já está indo. Serve para alvo que se mexe.
func mudar_destino(lugar: Vector3) -> void:
	if lugar.distance_to(_destino) > 0.3:
		_destino = lugar
		caminho.target_position = lugar


## Para sem esquecer o destino. O próximo "andar" continua.
func pausar() -> void:
	_andando = false
	humano.direcao = Vector3.ZERO
	_marcar_lugar()


func parar() -> void:
	pausar()
	_tentativas = 0
	caminho.avoidance_priority = 1.0


## Chamada a cada passo da física enquanto quer chegar.
func andar(delta: float) -> Andamento:
	# O mapa de caminhos leva um instante para ficar pronto, e no meio de um pulo não há o que decidir.
	if not _tem_mapa() or not humano.pode_interagir():
		return Andamento.INDO
	_andando = true
	if distancia_ate(_destino) <= _perto:
		return Andamento.CHEGOU
	var proximo := caminho.get_next_path_position()
	if caminho.is_navigation_finished():
		return Andamento.CHEGOU if distancia_ate(_destino) <= _perto + FOLGA_NO_FIM else Andamento.SEM_CAMINHO
	if _desvio > 0.0:
		_desvio -= delta
	elif _parou_de_avancar(delta):
		_tentativas += 1
		if _tentativas >= TENTATIVAS:
			return Andamento.SEM_CAMINHO
		_tentar_sair()
	else:
		caminho.velocity = _rumo(proximo) * humano.passo.velocidade_maxima()
	return Andamento.INDO


# ---------- perguntas sobre lugares

func distancia_ate(lugar: Vector3) -> float:
	return distancia_entre(humano.global_position, lugar)


## Se está perto o bastante do lugar para onde veio.
func ao_alcance(lugar: Vector3) -> bool:
	return distancia_ate(lugar) <= _perto + FOLGA_NO_FIM + 0.2


## Sem contar a diferença de altura.
static func distancia_entre(a: Vector3, b: Vector3) -> float:
	return (b - a).slide(Vector3.UP).length()


func esta_de_frente_para(lugar: Vector3) -> bool:
	return humano.global_basis.z.dot(_rumo(lugar)) > 0.95


func esta_andando() -> bool:
	return _andando


func esta_na_tela(lugar: Vector3) -> bool:
	var camera := humano.get_viewport().get_camera_3d()
	# Dos pés à cabeça, com uma folga em volta.
	for altura: float in [-1.0, 1.0, 3.0]:
		if camera.is_position_in_frustum(lugar + Vector3.UP * altura):
			return true
	return false


## Se dá para andar de um lugar ao outro, e o destino é mesmo um lugar de pisar.
func tem_caminho(de: Vector3, ate: Vector3) -> bool:
	var pontos := NavigationServer3D.map_get_path(caminho.get_navigation_map(), de, ate, true)
	return not pontos.is_empty() and (pontos[-1] - ate).slide(Vector3.UP).length() < 0.4 \
			and (pontos[0] - de).slide(Vector3.UP).length() < 0.4


# ---------- por dentro

## A Godot devolve a velocidade já ajustada para não bater em pessoas e caixas.
func _seguir_velocidade(velocidade: Vector3) -> void:
	if _andando and _desvio <= 0.0:
		humano.direcao = (velocidade / humano.passo.velocidade_maxima()).slide(Vector3.UP).limit_length(1.0)


## O caminho passa por cima de uma cerca, um muro ou uma escada.
func _usar_passagem(detalhes: Dictionary) -> void:
	var passagem := detalhes.owner as Passagem
	if _andando and passagem != null and humano.pode_interagir() and not humano.carregador.esta_carregando() and passagem.serve(humano):
		passagem.usar(humano, detalhes.link_exit_position)


func _rumo(lugar: Vector3) -> Vector3:
	return (lugar - humano.global_position).slide(Vector3.UP).normalized()


## Confere de segundo em segundo se saiu do lugar.
func _parou_de_avancar(delta: float) -> bool:
	_relogio += delta
	if _relogio < 1.0:
		return false
	var parou := humano.global_position.distance_to(_ultimo_lugar) < AVANCO_MINIMO
	_marcar_lugar()
	if not parou:
		_tentativas = 0
	return parou


## Pula, se o que atrapalha é baixo, ou dá uns passos para um lado e depois para o outro.
func _tentar_sair() -> void:
	if _obstaculo_baixo():
		humano.direcao = _rumo(_destino)
		humano.pular(false) # o NPC só passa por cima onde há uma Passagem
		_desvio = TEMPO_DE_DESVIO / 2.0 # segue em frente no ar e logo depois de cair
		return
	_desvio = TEMPO_DE_DESVIO
	var lado := 1.0 if _tentativas % 2 == 1 else -1.0
	humano.direcao = (humano.global_basis.x * lado - humano.global_basis.z * 0.4).normalized()
	caminho.target_position = _destino


## Algo logo à frente que bate na canela, mas não na cintura: uma caixa, por exemplo.
func _obstaculo_baixo() -> bool:
	var embaixo := _na_frente(0.15)
	if embaixo == null or (is_instance_valid(_buscando) and embaixo.is_ancestor_of(_buscando)):
		return false
	return _na_frente(ALTURA_DE_PULAR) == null


func _na_frente(altura: float) -> Node:
	var de := humano.global_position + Vector3.UP * altura
	var raio := PhysicsRayQueryParameters3D.create(de, de + _rumo(_destino) * 0.8, 1, [humano.get_rid()])
	return humano.get_world_3d().direct_space_state.intersect_ray(raio).get("collider")


func _marcar_lugar() -> void:
	_relogio = 0.0
	_ultimo_lugar = humano.global_position


func _tem_mapa() -> bool:
	if not _achou_mapa:
		var mapa := caminho.get_navigation_map()
		_achou_mapa = NavigationServer3D.map_get_iteration_id(mapa) > 0 \
				and NavigationServer3D.map_get_closest_point_owner(mapa, humano.global_position).is_valid()
	return _achou_mapa
