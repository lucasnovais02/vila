class_name Interator
extends Area3D
## Encontra o que está ao alcance da pessoa e interage com o melhor alvo.

## Quanto vale estar de frente para o alvo, comparado a estar perto, em metros.
const PESO_DE_OLHAR := 0.5

@export var dono: Humano


## O que seria pego ou usado agora, ou null.
func alvo(modo: Interagivel.Modo) -> Interagivel:
	return _melhor(modo, func(opcao: Interagivel) -> bool: return opcao.aceita(dono))


func interagir(modo: Interagivel.Modo) -> void:
	var escolhido := alvo(modo)
	if escolhido != null:
		escolhido.interagir(dono)
		return
	var recusado := _melhor(modo, func(opcao: Interagivel) -> bool: return opcao.falta_algo(dono))
	if recusado != null:
		dono.olhar_para(recusado.global_position)
		dono.fala.dizer(Textos.de(recusado.aviso))


func _melhor(modo: Interagivel.Modo, serve: Callable) -> Interagivel:
	var escolhido: Interagivel = null
	var menor := INF
	for area in get_overlapping_areas():
		var opcao := area as Interagivel
		# Algo apagado agora ainda aparece na lista por um instante, já fora do mapa.
		if opcao == null or not opcao.is_inside_tree() or dono.is_ancestor_of(opcao):
			continue
		if opcao.modo != modo or not serve.call(opcao):
			continue
		var caminho := opcao.global_position - dono.global_position
		caminho.y = 0.0
		var nota := caminho.length() - PESO_DE_OLHAR * caminho.normalized().dot(dono.global_basis.z)
		if nota < menor:
			menor = nota
			escolhido = opcao
	return escolhido
