extends Rotina
## Pega um objeto de uma mão, e fica com ele. Livre de novo, a pessoa anda por aí com o que pegou.

const TENTATIVAS := 3

var objeto: ObjetoDeMao

var _falhas := 0


func decidir(cabeca: Cabeca) -> void:
	var carregador := cabeca.humano.carregador
	if carregador.item != null and carregador.item == objeto:
		cabeca.concluir("Peguei!")
	elif not is_instance_valid(objeto) or not objeto.is_inside_tree():
		cabeca.desistir("Sumiu.")
	elif objeto.dono != null:
		cabeca.desistir("Já pegaram %s." % objeto.dados().nome)
	elif _falhas >= TENTATIVAS:
		cabeca.desistir("Não consigo chegar.")
	else:
		carregador.soltar()
		cabeca.usar(objeto.pegar)


func durante(cabeca: Cabeca, _delta: float) -> void:
	if is_instance_valid(objeto) and objeto.dono != null:
		cabeca.parar() # outra pessoa pegou antes: "decidir" conta


func ao_terminar(_cabeca: Cabeca, resultado: Cabeca.Resultado) -> void:
	if resultado != Cabeca.Resultado.FEZ and resultado != Cabeca.Resultado.INTERROMPIDO:
		_falhas += 1


func pausa(_humano: Humano) -> float:
	return 0.5


func pedido() -> String:
	return "Pegue %s." % objeto.dados().nome


func resposta() -> String:
	return "Vou pegar!"


func guardar(mundo: Mundo) -> Dictionary:
	return {"objeto": mundo.id_de(objeto)}


func restaurar(estado: Dictionary, mundo: Mundo) -> bool:
	objeto = mundo.item_de(int(estado.objeto)) as ObjetoDeMao
	return objeto != null
