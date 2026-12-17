extends "res://testes/base.gd"

var _resultado := -1


func testar() -> void:
	var quem := pessoa(2)
	quem.cabeca.definir_rotina("") # sem vontade própria, para o teste mandar
	pessoa(3).cabeca.definir_rotina("")
	quem.cabeca.terminou.connect(func(resultado: Cabeca.Resultado) -> void: _resultado = resultado)
	var feito := Cabeca.Resultado.FEZ

	conferir("mapa de caminhos pronto", await esperar_caminhos())

	await por(quem, Vector3(0, 0, 3))
	quem.cabeca.ir_ate(Vector3(0.2, 0, -9))
	conferir("sai da praça contornando o poço", await _fim(25) == feito and quem.global_position.distance_to(Vector3(0.2, 0, -9)) < 0.6, quem.global_position)

	var pedra := objeto("pedra_1")
	var lado := Vector3(2.5, 0, 0)
	await por(quem, pedra.global_position + lado)
	quem.cabeca.ir_ate(pedra.global_position - lado)
	conferir("contorna uma pedra", await _fim(20) == feito, quem.global_position)

	# gente e caixa no caminho
	await por(quem, Vector3(14, 0, 10))
	await por(pessoa(3), Vector3(14, 0, 13))
	await por_objeto(objeto("caixa"), Vector3(14, 0, 15))
	quem.cabeca.ir_ate(Vector3(14, 0, 18))
	conferir("desvia de pessoa e de caixa paradas", await _fim(25) == feito, quem.global_position)
	await por(quem, Vector3(14, 0, 10))
	await por(pessoa(3), Vector3(14, 0, 18))
	quem.cabeca.ir_ate(Vector3(14, 0, 18))
	pessoa(3).cabeca.ir_ate(Vector3(14, 0, 10))
	conferir("duas pessoas de frente passam", await _fim(25) == feito, quem.global_position)

	quem.cabeca.ir_ate(Vector3(80, 0, 0))
	conferir("lugar impossível: avisa que não tem caminho", await _fim(60) == Cabeca.Resultado.SEM_CAMINHO, quem.global_position)

	# usar objetos
	var banco := objeto("banco", 1)
	await por(quem, Vector3(0, 0, -4))
	quem.cabeca.usar(banco.get_node("Assento1"))
	conferir("vai até o banco e senta", await _fim(25) == feito and banco.get_node("Assento1").ocupante == quem)
	await esperar(0.6)
	var outro := pessoa(3)
	outro.cabeca.usar(banco.get_node("Assento1"))
	conferir("lugar ocupado não é reservado", not (banco.get_node("Assento1") as Assento).esta_livre(outro) and not outro.ocupacao.ativa())

	var caixa := objeto("caixa") as Carregavel
	await por_objeto(caixa, Vector3(4.5, 0, 4.5))
	quem.cabeca.usar(caixa.get_node("Pegar"))
	conferir("levanta, vai até a caixa e pega", await _fim(30) == feito and quem.carregador.item == caixa)
	quem.cabeca.ir_ate(Vector3(-5, 0, -5), 0.4)
	conferir("leva a caixa pelo meio da praça", await _fim(40) == feito and caixa.global_position.distance_to(Vector3(-5, 1, -5)) < 1.0, caixa.global_position)
	quem.carregador.soltar()
	await esperar(0.8)

	var balde := objeto("balde") as Balde
	quem.cabeca.usar(balde.get_node("Pegar"))
	await _fim(30)
	quem.cabeca.usar(objeto("poco").get_node("Agua"))
	conferir("busca o balde e enche no poço", await _fim(30) == feito and balde.cheio)
	quem.carregador.soltar()

	# dois donos
	await por_objeto(caixa, Vector3(14, 0, 14))
	await por(quem, Vector3(13.4, 0, 14))
	await por(outro, Vector3(14.6, 0, 14))
	var primeiro := quem.carregador.pegar(caixa)
	var segundo := outro.carregador.pegar(caixa)
	conferir("a caixa só tem um dono", primeiro and not segundo and outro.carregador.item == null)
	quem.carregador.soltar()

	# teclado e cabeça no mesmo corpo
	quem.cabeca.ir_ate(Vector3(30, 0, 14))
	await esperar(0.5)
	mundo.definir_jogador(quem)
	await esperar(0.5)
	conferir("o teclado desliga a cabeça", _resultado == Cabeca.Resultado.INTERROMPIDO and rapidez(quem) < 0.01)
	conferir("e liga a de quem era o jogador", jogador.cabeca.ligada)

	# vontade própria
	seed(3)
	outro.cabeca.definir_rotina("passear")
	var sentou := false
	var andou := 0.0
	var antes := outro.global_position
	for i in 60 * 90:
		await physics_frame
		sentou = sentou or outro.ocupacao.ativa()
		andou = maxf(andou, outro.global_position.distance_to(antes))
	conferir("passeia e senta sozinho", andou > 3.0 and sentou, andou)


func _fim(segundos: float) -> int:
	_resultado = -1
	for i in int(segundos * 60):
		if _resultado >= 0:
			break
		await physics_frame
	return _resultado
