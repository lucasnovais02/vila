extends "res://testes/base.gd"

var grande: CargaPesada
var moca: Humano
var velho: Humano


func testar() -> void:
	await esperar_caminhos()
	grande = objeto("caixa_grande") as CargaPesada
	moca = pessoa(2)
	velho = pessoa(3)
	for quem: Humano in [moca, velho]:
		quem.cabeca.definir_rotina("")
		await por(quem, Vector3(25, 0, 25))
	await _sozinho()
	await _em_dupla()
	await _parede_e_soltar()
	await _desistir_e_avisar()
	await _tres()
	await _levar_os_dois()
	await _progresso_e_editor()
	await _espera_sem_fim()


func _sozinho() -> void:
	await _ir_para_a_caixa()
	var dica: Label3D = controle.get_node("DicaPegar")
	conferir("mostra E Segurar", dica.visible and dica.text == "E  Segurar", dica.text)
	await teclar(KEY_E)
	await esperar(0.6)
	var onde := jogador.global_position
	conferir("segura, com a mão nela", jogador.ocupacao.ativa() and animacao(jogador) == "segurar", animacao(jogador))
	conferir("e diz que falta gente", jogador.fala.text == "Pesada demais! Falta gente.", jogador.fala.text)
	var caixa_em := grande.global_position
	await segurar(KEY_S)
	await esperar(1.0)
	await soltar(KEY_S)
	await teclar(KEY_SPACE)
	await teclar(KEY_F)
	await esperar(0.5)
	conferir("fica travado: não anda, não pula e não larga com F", jogador.ocupacao.ativa() and jogador.global_position.distance_to(onde) < 0.01)
	conferir("a caixa nem se mexe", grande.global_position.distance_to(caixa_em) < 0.01 and not grande.erguida())
	await teclar(KEY_E)
	await esperar(0.6)
	conferir("E de novo solta", not jogador.ocupacao.ativa() and jogador.pode_interagir())
	await segurar(KEY_D)
	await esperar(0.5)
	await soltar(KEY_D)
	conferir("e volta a andar", jogador.global_position.distance_to(onde) > 0.4)


func _em_dupla() -> void:
	# a ajuda é pedida pela roda
	await por(jogador, grande.global_position + Vector3(0, 0, 3))
	await por(moca, jogador.global_position + Vector3(0.9, 0, 0), jogador.global_position)
	jogador.olhar_para(moca.global_position)
	await esperar(0.5)
	await segurar(KEY_F)
	await esperar(0.4)
	await mirar_na_roda("Caixa grande...")
	await soltar(KEY_F)
	await mirar_na_roda("Ajude a erguer")
	await teclar(KEY_F)
	await ate(moca.ocupacao.chegou, 20)
	conferir("ela vai e segura sozinha, esperando", moca.ocupacao.ativa() and not grande.erguida() and animacao(moca) == "segurar")
	conferir("segura do lado de onde veio", moca.global_position.z > grande.global_position.z, moca.global_position)
	await por(jogador, grande.global_position + Vector3(0, 0, -1.15), grande.global_position)
	await teclar(KEY_E)
	await esperar(1.2)
	conferir("com dois, a caixa sobe", grande.erguida() and grande.get_node("Modelo").position.y > 0.4, grande.get_node("Modelo").position.y)
	conferir("os dois passam a carregar", animacao(jogador) == "carregar_parado" and animacao(moca) == "carregar_parado")
	var antes := grande.global_position
	await segurar(KEY_W)
	await esperar(3.0)
	var rapidez_do_grupo := grande.rapidez()
	var andou := animacao(moca)
	await soltar(KEY_W)
	await esperar(0.6)
	conferir("andam juntos com o teclado", grande.global_position.distance_to(antes) > 1.8 and andou == "carregar_andar", grande.global_position.distance_to(antes))
	conferir("mais devagar que sozinho", absf(rapidez_do_grupo - grande.velocidade) < 0.05, rapidez_do_grupo)
	conferir("cada um continua no seu lado", absf(moca.global_position.distance_to(grande.global_position) - 0.83) < 0.02 and absf(jogador.global_position.distance_to(grande.global_position) - 0.83) < 0.02)
	conferir("os pés no chão, até no degrau da praça", absf(jogador.global_position.y) < 0.06 and absf(moca.global_position.y) < 0.06 and absf(grande.global_position.y) < 0.08, [jogador.global_position.y, moca.global_position.y, grande.global_position.y])


func _parede_e_soltar() -> void:
	# o grupo inteiro bate na parede, não só a caixa
	var parede := StaticBody3D.new()
	var forma := CollisionShape3D.new()
	forma.shape = BoxShape3D.new()
	forma.shape.size = Vector3(8, 2, 0.4)
	parede.add_child(forma)
	parede.position = grande.global_position + Vector3(0, 1, 2.6)
	cena.add_child(parede)
	teclado(false)
	jogador.direcao = Vector3.BACK
	await esperar(5.0)
	jogador.direcao = Vector3.ZERO
	var mais_perto := maxf(maxf(jogador.global_position.z, moca.global_position.z), grande.global_position.z + 0.5)
	conferir("ninguém atravessa a parede", mais_perto < parede.position.z - 0.1 and grande.rapidez() < 0.05, parede.position.z - mais_perto)
	teclado(true)
	parede.queue_free()

	await teclar(KEY_E)
	await esperar(2.6)
	conferir("quando um solta, ela desce", not grande.erguida() and grande.get_node("Modelo").position.y < 0.01)
	conferir("quem ajudava avisa e fica livre", moca.fala.text == "Pronto!" and not moca.ocupacao.ativa(), moca.fala.text)
	conferir("ninguém fica preso dentro dela", jogador.cabe_em(jogador.global_position) and moca.cabe_em(moca.global_position))


## Mandar uma pessoa só: ela tenta, desiste e volta para contar.
func _desistir_e_avisar() -> void:
	moca.cabeca.definir_rotina("")
	await por_objeto(grande, Vector3(8, 0, 6.5))
	await por(moca, Vector3(5, 0, 7))
	await por(jogador, Vector3(-3, 0, 4), Vector3(-3, 0, 9))
	var ordem := Rotina.criar("tentar_erguer")
	ordem.carga = grande
	ordem.quem_pediu = jogador
	moca.cabeca.obedecer(ordem)
	conferir("aceita tentar", moca.fala.text == "Vou tentar!")
	await ate(moca.ocupacao.chegou, 20)
	await esperar(2.0)
	conferir("tenta de verdade por um tempo", moca.ocupacao.ativa() and animacao(moca) == "segurar")
	# o jogador muda de lugar enquanto ela tenta
	await por(jogador, Vector3(-4, 0, -4), Vector3(-9, 0, -4))
	await ate(func() -> bool: return moca.fala.text.begins_with("Não consigo mover"), 40)
	conferir("desiste, acha quem pediu e conta", moca.fala.text == "Não consigo mover aquela caixa sem ajuda.", moca.fala.text)
	await esperar(0.5)
	var rumo := jogador.global_position.direction_to(moca.global_position)
	conferir("parada na frente dele, olhando para ele", moca.global_position.distance_to(jogador.global_position) < 1.8
			and rumo.dot(jogador.global_basis.z) > 0.5 and moca.cabeca.pernas.esta_de_frente_para(jogador.global_position), rumo.dot(jogador.global_basis.z))
	conferir("a caixa ficou livre para outros", grande.falta_gente() == 2 and grande.alca_livre(velho) != null)

	# se a ajuda chega antes de ela desistir, dá certo
	moca.cabeca.definir_rotina("")
	await por(moca, grande.global_position + Vector3(0, 0, 2.5))
	var outra := Rotina.criar("tentar_erguer")
	outra.carga = grande
	outra.quem_pediu = jogador
	moca.cabeca.obedecer(outra)
	await ate(moca.ocupacao.chegou, 20)
	await por(jogador, grande.alca_livre(jogador).to_global(Vector3(0, 0, -0.35)), grande.global_position)
	jogador.pegar_ou_soltar()
	await esperar(7.0)
	conferir("com ajuda a tempo, ela não desiste", grande.erguida() and moca.ocupacao.ativa())
	jogador.pegar_ou_soltar()
	await esperar(2.6)
	conferir("e no fim avisa que acabou", moca.fala.text == "Pronto!", moca.fala.text)


func _tres() -> void:
	for quem: Humano in [moca, velho]:
		quem.cabeca.definir_rotina("")
	await por_objeto(grande, Vector3(14, 0, 14))
	await por(moca, Vector3(14, 0, 17))
	await por(velho, Vector3(17, 0, 14))
	for quem: Humano in [moca, velho]:
		quem.cabeca.obedecer(_ordem_de_ajudar())
	await ate(grande.erguida, 20)
	conferir("dois NPCs erguem sem o jogador, um de cada lado", grande.erguida() and moca.global_position.distance_to(velho.global_position) > 1.6, moca.global_position.distance_to(velho.global_position))
	await esperar(1.0)
	conferir("e esperam alguém dar a direção", grande.rapidez() < 0.01)
	var livre := grande.alca_livre(jogador)
	await por(jogador, livre.to_global(Vector3(0, 0, -0.35)), grande.global_position)
	await teclar(KEY_E)
	await esperar(0.8)
	teclado(false)
	jogador.direcao = Vector3.RIGHT
	await esperar(2.0)
	conferir("com três é mais rápido, e o jogador manda", absf(grande.rapidez() - 0.95) < 0.05 and grande.global_position.x > 15.0, grande.rapidez())
	jogador.direcao = Vector3.ZERO
	teclado(true)
	jogador.ocupacao.deixar()
	await esperar(1.0)
	conferir("se um dos três sai, os outros dois aguentam", grande.erguida())


## "Chame o velho e levem os dois para Y", sem o jogador na direção.
func _levar_os_dois() -> void:
	for quem: Humano in [moca, velho]:
		quem.cabeca.definir_rotina("")
	await por_objeto(grande, Vector3(-6.5, 0, 6.5)) # com a praça inteira no caminho
	await por_objeto(objeto("caixa"), lugar("Y").global_position) # e uma caixa pequena já ocupando o meio de Y
	await por(jogador, Vector3(-12, 0, 8))
	await por(moca, Vector3(-11, 0, 8), Vector3(-12, 0, 8))
	await por(velho, Vector3(-2, 0, 9))
	var mandar := {}
	for opcao: Opcao in Pedidos.para_pessoa(moca, jogador, moca.cabeca.obedecer):
		if opcao.nome == "Caixa grande...":
			mandar = {"passo": opcao}
	for escolha: String in ["Chame alguém e leve...", "Velho 03", "Y"]:
		var opcoes: Array[Opcao] = mandar.passo.proximas.call()
		mandar.passo = opcoes.filter(func(opcao: Opcao) -> bool: return opcao.nome == escolha)[0]
	mandar.passo.fazer.call()
	conferir("ela aceita chamar ajuda", moca.fala.text == "Vou chamar Velho 03.", moca.fala.text)
	await ate(grande.erguida, 40)
	conferir("os dois erguem juntos", grande.erguida() and moca.ocupacao.ativa() and velho.ocupacao.ativa())
	var perto_do_poco := INF
	var parada := 0.0
	for i in 60 * 90:
		await physics_frame
		perto_do_poco = minf(perto_do_poco, grande.global_position.distance_to(objeto("poco").global_position))
		parada += 1.0 / 60.0 if grande.rapidez() < 0.1 else 0.0
		if not grande.erguida():
			break
	await ate(func() -> bool: return moca.fala.text == "Pronto!", 3)
	conferir("dizem que terminaram, mesmo com o meio ocupado", moca.fala.text == "Pronto!", moca.fala.text)
	conferir("levam até Y, sozinhos", lugar("Y").contem(grande.global_position), grande.global_position)
	conferir("contornando o poço, sem travar no caminho", perto_do_poco > 1.4 and parada < 4.0, [perto_do_poco, parada])
	await esperar(3.0)
	conferir("no fim, os dois ficam livres", not moca.ocupacao.ativa() and not velho.ocupacao.ativa())

	# mandar levar sem ninguém para ajudar: tenta e volta para contar
	for quem: Humano in [moca, velho]:
		quem.cabeca.definir_rotina("")
	await por(jogador, grande.global_position + Vector3(4, 0, 3))
	var ordem := Rotina.criar("levar_pesada")
	ordem.carga = grande
	ordem.quem_pediu = jogador
	ordem.para = lugar("Z")
	moca.cabeca.obedecer(ordem)
	await ate(func() -> bool: return moca.fala.text.begins_with("Não consigo mover"), 40)
	conferir("sozinha, desiste e avisa", moca.fala.text.begins_with("Não consigo mover"), moca.fala.text)
	for quem: Humano in [moca, velho]:
		quem.cabeca.definir_rotina("")
		quem.cabeca.obedecer(_ordem_de_ajudar())
	await ate(grande.erguida, 40)
	conferir("com um lado bloqueado, seguram por outro", grande.erguida())
	conferir("com os pés no chão, mesmo com ela apoiada em outra caixa", absf(moca.global_position.y) < 0.08 and absf(velho.global_position.y) < 0.08, [moca.global_position.y, velho.global_position.y])


## O abraço da morte: duas caixas, uma pessoa em cada, as duas esperando ajuda.
func _espera_sem_fim() -> void:
	seed(5)
	await abrir()
	await esperar_caminhos()
	grande = objeto("caixa_grande") as CargaPesada
	moca = pessoa(2)
	velho = pessoa(3)
	for quem: Humano in [moca, velho]:
		quem.cabeca.definir_rotina("")
	await por(jogador, Vector3(-20, 0, -20))
	await por_objeto(grande, Vector3(14, 0, 14))
	var outra := mundo.criar("caixa_grande", Transform3D(Basis.IDENTITY, Vector3(22, 0, 14))) as CargaPesada
	mundo.adicionar(outra)
	for par: Array in [[moca, grande], [velho, outra]]:
		await por(par[0], par[1].global_position + Vector3(0, 0, 3))
		var ordem := Rotina.criar("ajudar")
		ordem.carga = par[1]
		par[0].cabeca.obedecer(ordem)
	await ate(func() -> bool: return grande.espera_ajuda() and outra.espera_ajuda(), 20)
	conferir("cada um fica preso na sua", grande.espera_ajuda() and outra.espera_ajuda())
	await ate(func() -> bool: return grande.erguida() or outra.erguida(), 60)
	conferir("um cansa, larga a dele e vai ajudar o outro", grande.erguida() or outra.erguida())
	mundo.retirar(outra)
	outra.queue_free()
	await por_objeto(grande, Vector3(14, 0, 14))
	velho.cabeca.definir_rotina("")
	moca.cabeca.definir_rotina("")
	moca.cabeca.obedecer(_ordem_de_ajudar())
	await ate(func() -> bool: return moca.fala.text == "Cansei de esperar.", 60)
	conferir("sem outra caixa, cansa e vai embora", moca.fala.text == "Cansei de esperar." and not moca.ocupacao.ativa(), moca.fala.text)


func _progresso_e_editor() -> void:
	var onde := grande.global_position
	progresso.guardar()
	await abrir()
	grande = objeto("caixa_grande") as CargaPesada
	conferir("ao reabrir, ninguém precisou segurar de novo", grande.erguida())
	await esperar(1.5)
	conferir("ao reabrir, ela está onde parou e ainda nas mãos deles", grande.erguida() and Pernas.distancia_entre(grande.global_position, onde) < 0.1, [grande.global_position, onde])
	await teclar(KEY_F1)
	conferir("o Modo Editor solta todo mundo", not pessoa(2).ocupacao.ativa() and not pessoa(3).ocupacao.ativa())
	editor._selecionar(grande)
	await teclar(KEY_DELETE)
	await teclar(KEY_F1)
	await esperar(0.5)
	conferir("sem nada pesado no mapa, a opção aparece apagada", Pedidos.para_pessoa(pessoa(2), jogador, Callable())[4].impedimento == "Não há nada pesado")


func _ir_para_a_caixa() -> void:
	await por(jogador, grande.global_position + Vector3(0, 0, 1.15), grande.global_position)


func _ordem_de_ajudar() -> Rotina:
	var ordem := Rotina.criar("ajudar")
	ordem.carga = grande
	return ordem
