extends "res://testes/base.gd"
## Toda ordem precisa funcionar com a pessoa sentada. Veio de um defeito que o dono encontrou:
## a moça sentada dizia "Vou ajudar!" e continuava no banco.

var grande: CargaPesada
var moca: Humano
var velho: Humano
var assento: Assento


func testar() -> void:
	await esperar_caminhos()
	grande = objeto("caixa_grande") as CargaPesada
	moca = pessoa(2)
	velho = pessoa(3)
	assento = objeto("banco").get_node("Assento1")
	await por(jogador, Vector3(-15, 0, -15))

	# o caso do dono, como ele fez
	await _sentar(moca)
	velho.cabeca.definir_rotina("")
	await por(velho, Vector3(0, 0, 5))
	velho.cabeca.obedecer(_ordem("chamar_ajuda", {
		"destinatario": moca,
		"ordem": _ordem("ajudar", {"carga": grande}),
		"depois": _ordem("levar_pesada", {"carga": grande, "quem_pediu": jogador, "para": lugar("Y"), "paciencia": 25.0}),
	}))
	await ate(func() -> bool: return moca.fala.text == "Vou ajudar!", 30)
	await ate(grande.erguida, 40)
	conferir("sentada, ela levanta e vem ajudar", grande.erguida() and moca.ocupacao.posto is Alca)
	await ate(func() -> bool: return lugar("Y").contem(grande.global_position) and not grande.erguida(), 60)
	conferir("e os dois levam a caixa", lugar("Y").contem(grande.global_position), grande.global_position)

	await _cada_ordem("tentar_erguer", {"carga": grande, "quem_pediu": jogador}, func() -> bool: return moca.ocupacao.posto is Alca)
	await _cada_ordem("esperar", {"onde": lugar("Z")}, func() -> bool: return lugar("Z").contem(moca.global_position))
	await _cada_ordem("levar", {"de": lugar("X"), "para": lugar("Z")}, func() -> bool: return moca.carregador.esta_carregando())
	await _cada_ordem("seguir", {"lider": jogador}, func() -> bool: return moca.global_position.distance_to(jogador.global_position) < 3.0)
	await _cada_ordem("recado", {"destinatario": velho, "ordem": _ordem("esperar", {})}, func() -> bool: return velho.cabeca.esta_esperando())

	await _cada_ordem("ir_para", {"onde": lugar("Z")}, func() -> bool: return moca.fala.text == "Cheguei em Z.")
	var lista := _ordem("varios_passos", {})
	lista.passos.assign([_ordem("ir_para", {"onde": lugar("Z")}), _ordem("esperar", {"onde": lugar("Y")})])
	await _cada_ordem("varios_passos", {"passos": lista.passos}, func() -> bool: return lugar("Y").contem(moca.global_position))

	# com uma caixa pequena nas mãos
	moca.cabeca.definir_rotina("")
	await por(moca, Vector3(3, 0, 8))
	moca.carregador.pegar(objeto("caixa"))
	moca.cabeca.obedecer(_ordem("ajudar", {"carga": grande}))
	await ate(func() -> bool: return moca.ocupacao.posto is Alca, 40)
	conferir("de mãos ocupadas, larga o que tem e vai ajudar", moca.ocupacao.posto is Alca and moca.carregador.item == null)
	moca.cabeca.definir_rotina("")
	await por(moca, Vector3(3, 0, 8))
	moca.carregador.pegar(objeto("caixa"))
	moca.cabeca.liberar()
	await esperar(0.5)
	conferir("liberada, não fica com a caixa nas mãos", moca.carregador.item == null)

	# a caixa muda de lugar enquanto ela vai
	moca.cabeca.definir_rotina("")
	await por_objeto(grande, Vector3(8, 0, 6.5))
	await por(moca, Vector3(-8, 0, 8))
	moca.cabeca.obedecer(_ordem("ajudar", {"carga": grande}))
	await esperar(3.0)
	await por_objeto(grande, Vector3(-3, 0, 12))
	await ate(func() -> bool: return moca.ocupacao.chegou(), 25)
	conferir("se a caixa muda de lugar, vai atrás dela", moca.ocupacao.posto is Alca and moca.global_position.distance_to(grande.global_position) < 1.0, moca.global_position)

	# esperar aqui, sentada, é continuar sentada
	await _sentar(moca)
	moca.cabeca.obedecer(_ordem("esperar", {}))
	await esperar(3.0)
	conferir("\"espere aqui\" deixa sentada", moca.ocupacao.posto == assento)

	# sem espaço para levantar
	var parede := StaticBody3D.new()
	var forma := CollisionShape3D.new()
	forma.shape = BoxShape3D.new()
	forma.shape.size = Vector3(4, 2, 1)
	parede.add_child(forma)
	parede.position = assento.to_global(Vector3(0, 1, 0.95))
	parede.rotation.y = assento.global_rotation.y
	cena.add_child(parede)
	moca.cabeca.obedecer(_ordem("esperar", {"onde": lugar("Z")}))
	await esperar(12.0)
	conferir("se não dá para levantar, desiste e avisa", moca.fala.text != "Vou esperar em Z." and not (moca.cabeca._rotina is Cabeca.ESPERAR), moca.fala.text)


func _cada_ordem(nome: String, valores: Dictionary, deu_certo: Callable) -> void:
	velho.cabeca.definir_rotina("")
	await por(velho, Vector3(-3, 0, 8))
	await _sentar(moca)
	moca.cabeca.obedecer(_ordem(nome, valores))
	await ate(deu_certo, 60)
	conferir("sentada, atende: " + nome, deu_certo.call(), moca.fala.text)


func _sentar(quem: Humano) -> void:
	quem.cabeca.definir_rotina("")
	quem.carregador.soltar()
	await por(quem, assento.to_global(Vector3(0, 0, 0.8)), assento.global_position)
	quem.ocupacao.ocupar(assento)
	await esperar(0.8)


func _ordem(nome: String, valores: Dictionary) -> Rotina:
	var rotina := Rotina.criar(nome)
	Tabela.aplicar(valores, rotina)
	return rotina
