extends "res://testes/base.gd"
## "1 de 2" na caixa grande enquanto falta gente. Temporário: sai junto com scripts/interacao/contagem.gd.


func testar() -> void:
	var grande := objeto("caixa_grande") as CargaPesada
	var conta: Label3D = grande.get_node("Contagem")
	var gente: Array[Humano] = [jogador, pessoa(2), pessoa(3)]
	for quem in gente:
		quem.cabeca.definir_rotina("")
	conferir("sem ninguém, nada escrito", not conta.visible)
	await _segurar(gente[0], grande)
	conferir("uma pessoa: 1 de 2", conta.visible and conta.text == "1 de 2", conta.text)
	await _segurar(gente[1], grande)
	conferir("com gente bastante, some", not conta.visible and grande.erguida())
	gente[1].ocupacao.deixar()
	await esperar(1.0)
	conferir("uma soltou: volta", conta.visible and conta.text == "1 de 2" and not grande.erguida(), conta.text)
	gente[0].ocupacao.deixar()
	await esperar(1.0)
	conferir("ninguém segura: some", not conta.visible)

	grande.pessoas_necessarias = 3 # o número é do objeto
	await _segurar(gente[0], grande)
	conferir("outra carga, outro número: 1 de 3", conta.text == "1 de 3", conta.text)
	await _segurar(gente[1], grande)
	conferir("2 de 3", conta.visible and conta.text == "2 de 3", conta.text)
	await _segurar(gente[2], grande)
	conferir("e some com os três", not conta.visible and grande.erguida())


func _segurar(quem: Humano, carga: CargaPesada) -> void:
	carga.alca_livre(quem).interagir(quem)
	await ate(quem.ocupacao.chegou, 5.0)
	await esperar(0.3)
