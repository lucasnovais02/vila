extends "res://testes/base.gd"

var moca: Humano
var velho: Humano


func testar() -> void:
	await esperar_caminhos()
	moca = pessoa(2)
	velho = pessoa(3)
	for quem: Humano in [moca, velho]:
		quem.cabeca.definir_rotina("")
	conferir("três lugares no mapa", lugar("X") != null and lugar("Y") != null and lugar("Z") != null)
	conferir("quatro caixas em X", lugar("X").soltos("caixa").size() == 4)
	conferir("sem capim em cima dos tapetes", _capim_em(lugar("Z")) == 0 and _capim_em(lugar("X")) == 0)
	conferir("nomes das pessoas", moca.nome == "Moça 02" and velho.nome == "Velho 03", [moca.nome, velho.nome])
	await _pela_roda()
	await _recado()
	await _levar_em_dupla()
	await _limites()
	await _progresso()


## "Espere em Z", escolhido como o jogador escolhe.
func _pela_roda() -> void:
	var roda: Roda = controle.get_node("%Roda")
	await por(moca, Vector3(0, 0, 5))
	await por(jogador, Vector3(0.9, 0, 5), moca.global_position)
	await segurar(KEY_F)
	await esperar(0.4)
	await mirar_na_roda("Espere em...")
	await soltar(KEY_F)
	conferir("abre a segunda roda", roda.aberta and roda._titulo == "Esperar onde?", roda._titulo)
	await mirar_na_roda("Z")
	await botao_do_mouse(Vector2(400, 400), true)
	await botao_do_mouse(Vector2(400, 400), false)
	conferir("clicar confirma, e ela responde", not roda.aberta and moca.fala.text == "Vou esperar em Z.", moca.fala.text)
	await ate(func() -> bool: return lugar("Z").contem(moca.global_position), 20)
	await esperar(1.5)
	conferir("ela vai e fica em Z", lugar("Z").contem(moca.global_position) and rapidez(moca) < 0.05, moca.global_position)
	await por(jogador, moca.global_position + Vector3(0.9, 0, 0.1), moca.global_position)
	await segurar(KEY_F)
	await esperar(0.4)
	await mirar_na_roda("Leve caixas...")
	await soltar(KEY_F)
	await mirar_na_roda("X")
	await teclar(KEY_F)
	conferir("terceira roda, sem o lugar de origem", roda.aberta and opcoes_da_roda() == ["Y", "Z"], opcoes_da_roda())
	await teclar(KEY_ESCAPE)
	conferir("Esc cancela tudo", not roda.aberta and not menu.visible and moca.cabeca.esta_esperando())


## "Busque o velho e peça para ele esperar em Z."
func _recado() -> void:
	await por(moca, Vector3(-4, 0, 6))
	await por(velho, Vector3(6, 0, -6))
	var ordem := Rotina.criar("esperar")
	ordem.onde = lugar("Z")
	var recado := Rotina.criar("recado")
	recado.destinatario = velho
	recado.ordem = ordem
	moca.cabeca.obedecer(recado)
	await ate(func() -> bool: return moca.fala.visible and moca.fala.text.begins_with("Velho"), 30)
	conferir("chega e dá o recado", moca.fala.text == "Velho 03! Espere em Z." and moca.global_position.distance_to(velho.global_position) < 2.0, moca.fala.text)
	await esperar(1.0)
	conferir("dá tempo de ler antes da resposta", moca.fala.ativa() and not velho.cabeca.esta_esperando())
	await ate(velho.cabeca.esta_esperando, 10)
	conferir("ele responde", velho.fala.text == "Vou esperar em Z.", velho.fala.text)
	await ate(func() -> bool: return lugar("Z").contem(velho.global_position), 40)
	conferir("e vai sozinho até Z", lugar("Z").contem(velho.global_position), velho.global_position)


## Os dois com a mesma ordem dividem as quatro caixas.
func _levar_em_dupla() -> void:
	await por(jogador, Vector3(20, 0, 20))
	await por(moca, Vector3(-9, 0, 2))
	await por(velho, Vector3(-9, 0, 4))
	for quem: Humano in [moca, velho]:
		quem.cabeca.obedecer(ordem_de_levar("X", "Y"))
	var levou := {}
	var falas := []
	await ate(func() -> bool:
		for quem: Humano in [moca, velho]:
			if quem.carregador.item != null:
				levou[quem.carregador.item] = quem
			if quem.fala.text not in falas:
				falas.append(quem.fala.text)
		return lugar("Y").soltos("caixa").size() == 4 and "Pronto!" in falas, 240)
	await esperar(1.5)
	conferir("as quatro caixas chegam em Y", lugar("Y").soltos("caixa").size() == 4 and lugar("X").soltos("caixa").is_empty(), lugar("Y").soltos("caixa").size())
	conferir("os dois trabalharam", levou.values().has(moca) and levou.values().has(velho))
	var alturas := lugar("Y").soltos("caixa").map(func(caixa: Carregavel) -> float: return caixa.global_position.y)
	conferir("uma ao lado da outra, sem empilhar", not alturas.is_empty() and alturas.max() < 0.15, alturas)
	conferir("avisa que acabou", "Pronto!" in falas, falas)


func _limites() -> void:
	moca.cabeca.definir_rotina("")
	velho.cabeca.definir_rotina("")
	moca.cabeca.obedecer(ordem_de_levar("X", "Z"))
	await esperar(1.0)
	conferir("sem caixas, avisa", moca.fala.text == "Não há caixas em X.", moca.fala.text)
	# mudar de ideia no meio do caminho
	moca.cabeca.definir_rotina("")
	await por(moca, Vector3(10, 0, -3))
	moca.cabeca.obedecer(ordem_de_levar("Y", "X"))
	await ate(moca.carregador.esta_carregando, 20)
	var caixa := moca.carregador.item
	moca.cabeca.obedecer(Rotina.criar("esperar"))
	await esperar(1.0)
	conferir("ordem nova interrompe, sem perder a caixa", caixa != null and moca.carregador.item == caixa and rapidez(moca) < 0.05)
	moca.carregador.soltar()
	moca.cabeca.obedecer(ordem_de_levar("Y", "Z"))
	await esperar(0.5)
	var z := lugar("Z")
	mundo.retirar(z)
	await ate(func() -> bool: return moca.fala.text == "O lugar não existe mais.", 30)
	conferir("lugar apagado: avisa e para", moca.fala.text == "O lugar não existe mais.", moca.fala.text)
	mundo.adicionar(z)


func _progresso() -> void:
	moca.cabeca.definir_rotina("")
	moca.carregador.soltar()
	await por(moca, Vector3(8, 0, -3))
	await por(velho, Vector3(-20, 0, 8))
	moca.cabeca.obedecer(ordem_de_levar("Y", "X"))
	var recado := Rotina.criar("recado")
	recado.destinatario = moca
	recado.ordem = Rotina.criar("esperar")
	recado.ordem.onde = lugar("X")
	velho.cabeca.obedecer(recado)
	await ate(moca.carregador.esta_carregando, 20)
	progresso.guardar()
	await abrir()
	var dela := pessoa(2).cabeca._rotina
	var dele := pessoa(3).cabeca._rotina
	conferir("a ordem continua ao reabrir", dela.para_guardar(mundo).rotina == "levar" and dela.para == lugar("X") and pessoa(2).carregador.esta_carregando())
	conferir("e o recado também", dele.para_guardar(mundo).rotina == "recado" and dele.ordem.onde == lugar("X"))

	# tapete novo pelo Modo Editor
	await teclar(KEY_F1)
	editor._selecionar(lugar("Z"))
	await teclar(KEY_D, true)
	conferir("tapete novo recebe a próxima letra", (editor._selecionado as Lugar).nome == "A", (editor._selecionado as Lugar).nome)
	await teclar(KEY_S, true)
	await teclar(KEY_F1)
	await abrir()
	conferir("nome e cor ficam no mapa", lugar("A") != null and lugar("A").cor == "#4d9e58" and lugar("X").cor == "#3f74d1")


func _capim_em(onde: Lugar) -> int:
	var quantos := 0
	for bloco: MultiMeshInstance3D in cena.get_node("Cenario/Enfeites").get_children():
		for i in bloco.multimesh.instance_count:
			quantos += int(onde.contem(bloco.global_transform * bloco.multimesh.get_instance_transform(i).origin))
	return quantos
