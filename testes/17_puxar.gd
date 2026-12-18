extends "res://testes/base.gd"
## Puxar: o jogador pega a mão de uma pessoa com E e a leva junto. Também há o jeito de mãos dadas.

const COMECO := Vector3(-12, 0, -8)

var moca: Humano


func testar() -> void:
	moca = pessoa(2)
	moca.cabeca.definir_rotina("")
	teclado(true)

	await _dar_a_mao()
	conferir("E pega a mão", _de_mao_dada(), moca.cabeca._rotina)
	conferir("os dois braços ficam na pose", jogador.animador._pose.begins_with("puxar_") and moca.animador._pose.begins_with("ser_puxado_"))
	var pegar := jogador.interator.alvo(Interagivel.Modo.PEGAR)
	conferir("de mão dada, não aparece o que pegar", pegar == null, pegar)

	teclado(false)
	var antes := moca.global_position
	await andar(jogador, Vector3.RIGHT, 3.0)
	await esperar(0.6)
	conferir("ela vem junto, atrás", moca.global_position.distance_to(antes) > 3.5 \
			and moca.global_position.distance_to(jogador.global_position) < 1.1, moca.global_position.distance_to(jogador.global_position))
	await andar(jogador, Vector3.BACK, 2.0, true)
	conferir("correndo também", _de_mao_dada() and moca.global_position.distance_to(jogador.global_position) < 1.3,
			moca.global_position.distance_to(jogador.global_position))
	await andar(jogador, Vector3.LEFT, 1.0)
	await esperar(0.6)
	conferir("e não fica empurrando quem leva", rapidez(jogador) < 0.1 and rapidez(moca) < 0.1, [rapidez(jogador), rapidez(moca)])

	teclado(true)
	await teclar(KEY_E)
	await esperar(0.5)
	conferir("E solta", _ninguem_de_mao() and moca.animador._pose == "" and jogador.animador._pose == "")

	await _dar_a_mao()
	jogador.pular()
	await esperar(0.3)
	conferir("pular solta", _ninguem_de_mao())

	await _dar_a_mao()
	teclado(false)
	await por(jogador, COMECO + Vector3(6, 0, 0))
	conferir("longe demais, solta", _ninguem_de_mao())

	await _dar_a_mao()
	moca.cabeca.obedecer(Rotina.criar("esperar"))
	await esperar(0.2)
	conferir("outra ordem solta a mão", _ninguem_de_mao() and jogador.animador._pose == "")

	await _dar_a_mao()
	mundo.definir_jogador(moca)
	await esperar(0.2)
	conferir("trocar de jogador solta", _ninguem_de_mao())
	mundo.definir_jogador(jogador)
	moca.cabeca.definir_rotina("")

	# sentada, levanta e vem
	var assento := objeto("banco").get_node("Assento1") as Assento
	await por(moca, assento.to_global(Vector3(0, 0, 0.8)), assento.global_position)
	moca.ocupacao.ocupar(assento)
	await esperar(0.8)
	await por(jogador, assento.to_global(Vector3(0.7, 0, 0.9)), moca.global_position)
	await teclar(KEY_E)
	await esperar(0.6)
	conferir("sentada, levanta e vem", _de_mao_dada() and not moca.ocupacao.ativa())
	await andar(jogador, assento.global_basis.z, 2.0)
	await esperar(0.5)
	conferir("e vem junto", _de_mao_dada() and moca.global_position.distance_to(jogador.global_position) < 1.1)
	jogador.carregador.soltar_mao()

	# o outro jeito, guardado para depois
	moca.get_node("Mao").jeito = "mao_dada"
	await _dar_a_mao()
	teclado(false)
	await andar(jogador, Vector3.RIGHT, 2.0)
	await esperar(0.6)
	conferir("de mãos dadas, vai ao lado", jogador.animador._pose.begins_with("mao_") \
			and absf(jogador.to_local(moca.global_position).x) > 0.4, jogador.to_local(moca.global_position))


func _dar_a_mao() -> void:
	teclado(true)
	await por(moca, COMECO + Vector3(0, 0, 0.8))
	await por(jogador, COMECO, moca.global_position)
	await teclar(KEY_E)
	await esperar(0.3)


func _de_mao_dada() -> bool:
	return jogador.carregador.de_mao_dada() == moca and moca.carregador.de_mao_dada() == jogador


func _ninguem_de_mao() -> bool:
	return jogador.carregador.de_mao_dada() == null and moca.carregador.de_mao_dada() == null
