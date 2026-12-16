class_name Carregador
extends Area3D
## Pega a caixa mais próxima dentro desta área e solta a que está nas mãos.

@export var jogador: Jogador
@export var ponto_carga: Node3D
## Volume da caixa na frente do rapaz. Só vale enquanto ele carrega.
@export var forma_carga: CollisionShape3D

var _caixa: Caixa


func esta_carregando() -> bool:
	return _caixa != null


func _unhandled_input(evento: InputEvent) -> void:
	if not evento.is_action_pressed("interagir"):
		return
	if esta_carregando():
		_soltar()
	else:
		_pegar()


func _pegar() -> void:
	var caixa := _caixa_mais_proxima()
	if caixa == null:
		return
	_caixa = caixa
	jogador.olhar_para(caixa.global_position)
	caixa.ser_pega(ponto_carga)
	forma_carga.set_deferred("disabled", false)


func _soltar() -> void:
	forma_carga.set_deferred("disabled", true)
	_caixa.ser_solta(jogador)
	_caixa = null


func _caixa_mais_proxima() -> Caixa:
	var escolhida: Caixa = null
	var menor := INF
	for corpo in get_overlapping_bodies():
		var caixa := corpo as Caixa
		if caixa == null:
			continue
		var distancia := global_position.distance_squared_to(caixa.global_position)
		if distancia < menor:
			menor = distancia
			escolhida = caixa
	return escolhida
