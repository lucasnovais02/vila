extends Rotina
## Fica parada, aqui mesmo ou em um lugar com nome. Se precisar sair da frente de alguém, volta.

var onde: Lugar

var _vaga: Variant
var _avisou := false


func decidir(cabeca: Cabeca) -> void:
	if onde == null:
		return
	if not is_instance_valid(onde) or not onde.is_inside_tree():
		cabeca.desistir("O lugar não existe mais.")
	elif _vaga == null:
		_vaga = onde.reservar_vaga(cabeca.humano)
		if _vaga == null:
			cabeca.desistir("Não cabe mais ninguém em %s." % onde.nome)
	elif cabeca.pernas.distancia_ate(_vaga) > 0.5:
		cabeca.ir_ate(_vaga, 0.2)
	elif not _avisou:
		_avisou = true
		cabeca.humano.fala.dizer("Cheguei em %s." % onde.nome)


func ao_terminar(cabeca: Cabeca, resultado: Cabeca.Resultado) -> void:
	if resultado == Cabeca.Resultado.SEM_CAMINHO and onde != null:
		cabeca.desistir("Não consigo chegar em %s." % onde.nome)


func ao_sair(cabeca: Cabeca) -> void:
	if is_instance_valid(onde):
		onde.liberar_vaga(cabeca.humano)


func pausa(_humano: Humano) -> float:
	return 0.5


func pedido() -> String:
	return "Espere em %s." % onde.nome if onde != null else "Espere aqui."


func resposta() -> String:
	return "Vou esperar em %s." % onde.nome if onde != null else "Eu espero."


func guardar(mundo: Mundo) -> Dictionary:
	return {"onde": mundo.id_de(onde)} if onde != null else {}


func restaurar(estado: Dictionary, mundo: Mundo) -> bool:
	onde = mundo.item_de(int(estado.get("onde", 0))) as Lugar
	return onde != null or not estado.has("onde")
