extends "res://testes/base.gd"
## Ninguém fica preso: cada rotina, posta em uma situação impossível, acaba e diz o motivo.
## E ninguém desiste à toa: o que só demora continua até dar certo.

## Um cercado sem porta, longe de tudo.
const CELA := Vector3(-30, 0, -30)
## Um corredor fechado de um lado só. Para sair do fundo dele, primeiro é preciso se afastar do destino.
const FUNDO := Vector3(30, 0, 15)
const COMPRIDO := 24.0
const CAMPO := Vector3(-25, 0, 20)
## Segundos em que qualquer ordem impossível tem de ter acabado.
const DEMORA_MAXIMA := 100.0

var moca: Humano
var velho: Humano
var grande: CargaPesada
## O que foi dito desde o começo do caso.
var _ditas: Array[String] = []


func testar() -> void:
	seed(7)
	await _preparar()
	await _levar_impossivel()
	await _esperar_impossivel()
	await _falar_impossivel()
	await _caixa_grande_impossivel()
	await _pegar_e_usar_impossivel()
	await _seguir_impossivel()
	await _arremessar_impossivel()
	await _varios_passos_impossivel()
	await _cercada_por_todos_os_lados()
	await _o_que_so_demora()
	await _demora_com_a_caixa_grande()
	await _passos_que_demoram()
	await _reabrir_no_meio()


# ---------- o que é impossível

func _levar_impossivel() -> void:
	var x := lugar("X")
	var y := lugar("Y")
	var caixa := x.soltos("caixa")[0]
	await _arrumar(moca, CAMPO)
	await por_objeto(x, CELA)
	await por_objeto(caixa, CELA)
	await _acaba("levar: caixas cercadas", moca, ordem_de_levar("X", "Y"), ["Não consigo chegar."])
	await por_objeto(x, CAMPO + Vector3(5, 0, 0))
	await por_objeto(caixa, x.global_position)
	await por_objeto(y, CELA)
	await _arrumar(moca, CAMPO)
	await _acaba("levar: destino cercado", moca, ordem_de_levar("X", "Y"), ["Não consigo chegar."])
	conferir("levar: a caixa não se perde", moca.carregador.item == null and caixa.dono == null and caixa.global_position.y > -0.1 and caixa.is_inside_tree(), caixa.global_position)
	# os dois tapetes no mesmo lugar: a caixa entregue continua na origem
	await por_objeto(caixa, x.global_position)
	await por_objeto(y, x.global_position + Vector3(1.0, 0, 0))
	await _acaba("levar: um tapete em cima do outro", moca, ordem_de_levar("X", "Y"), ["Pronto!", "Não há caixas em X."])
	# uma parede que não está no mapa de caminhos, no meio do tapete de destino
	await por_objeto(caixa, x.global_position)
	await por_objeto(y, CAMPO + Vector3(5, 0, 8))
	var redoma := _redoma(y.global_position, 1.0)
	await _acaba("levar: vagas atrás de uma parede", moca, ordem_de_levar("X", "Y"), ["Não consigo chegar."])
	redoma.free()
	await por_objeto(caixa, x.global_position)
	await _arrumar(moca, CAMPO)
	await _acaba("levar: outra pessoa pega a caixa antes", moca, ordem_de_levar("X", "Y"), ["Não há caixas em X."], func(segundos: float) -> void:
		if segundos > 1.0 and jogador.carregador.item == null:
			jogador.carregador.pegar(caixa))
	jogador.carregador.soltar()
	await por_objeto(caixa, x.global_position)
	await _arrumar(moca, CAMPO)
	await _acaba("levar: a origem some", moca, ordem_de_levar("X", "Y"), ["O lugar não existe mais."], _some_depois_de(x, 1.0))
	mundo.adicionar(x)


func _esperar_impossivel() -> void:
	var z := lugar("Z")
	await _arrumar(moca, CAMPO)
	await por_objeto(z, CELA)
	await _acaba("esperar: lugar cercado", moca, _ordem("esperar", {"onde": z}), ["Não consigo chegar em Z."])
	await por_objeto(z, CAMPO + Vector3(6, 0, 0))
	var redoma := _redoma(z.global_position, 1.3)
	await _acaba("esperar: o tapete atrás de uma parede", moca, _ordem("esperar", {"onde": z}), ["Não consigo chegar em Z."])
	redoma.free()
	await _arrumar(moca, CAMPO)
	await _acaba("esperar: o lugar some", moca, _ordem("esperar", {"onde": z}), ["O lugar não existe mais."], _some_depois_de(z, 1.0))
	mundo.adicionar(z)


func _falar_impossivel() -> void:
	for nome: String in ["recado", "avisar", "chamar_ajuda"]:
		await _arrumar(moca, CAMPO)
		await _arrumar(velho, CELA)
		await _acaba(nome + ": pessoa cercada", moca, _de_falar(nome), ["Não consigo chegar em Velho 03."])
	for correndo: bool in [false, true]:
		await _arrumar(moca, CAMPO)
		await _arrumar(velho, CAMPO + Vector3(3, 0, 0))
		await _acaba("recado: a pessoa %s em círculos sem parar" % ("corre" if correndo else "anda"), moca, _de_falar("recado"),
				["Não consigo chegar em Velho 03.", "Velho 03! Espere aqui."], func(segundos: float) -> void: _rodar_em_circulo(velho, segundos, correndo))
		velho.correndo = false
		velho.direcao = Vector3.ZERO
	await _arrumar(moca, CAMPO)
	await _arrumar(velho, CAMPO + Vector3(8, 0, 0))
	await _acaba("recado: a pessoa some do mapa", moca, _de_falar("recado"), ["Não achei a pessoa."], _some_depois_de(velho, 1.0))
	mundo.adicionar(velho)
	await _arrumar(moca, CAMPO)
	await _arrumar(velho, CAMPO + Vector3(8, 0, 0))
	await _acaba("recado: a pessoa morre", moca, _de_falar("recado"), ["Velho 03 não responde."], func(segundos: float) -> void:
		if segundos > 1.0 and not velho.vida.morta():
			velho.morrer())
	velho.reviver()
	await esperar(3.0)


func _caixa_grande_impossivel() -> void:
	var y := lugar("Y")
	await _arrumar(moca, CAMPO)
	await _arrumar(velho, CAMPO + Vector3(0, 0, 3))
	await por_objeto(grande, CELA)
	await _acaba("ajudar: caixa cercada", moca, _ordem("ajudar", {"carga": grande}), ["Não consigo chegar."])
	await _acaba("tentar erguer: caixa cercada", moca, _ordem("tentar_erguer", {"carga": grande, "quem_pediu": velho}), ["Não consigo chegar."])
	await por_objeto(grande, CAMPO + Vector3(5, 0, -8))
	await _arrumar(velho, CELA)
	await _acaba("tentar erguer: ninguém ajuda, e quem pediu está cercado", moca, _ordem("tentar_erguer", {"carga": grande, "quem_pediu": velho}), ["Não consigo chegar em Velho 03."])
	await _arrumar(moca, CAMPO)
	await _arrumar(velho, CAMPO + Vector3(9, 0, -8))
	velho.cabeca.obedecer(_ordem("ajudar", {"carga": grande}))
	await _acaba("ajudar: ninguém diz para onde levar", moca, _ordem("ajudar", {"carga": grande}), ["Ninguém disse para onde levar.", "Pronto!"])
	await ate(func() -> bool: return velho.cabeca._rotina == null, 5.0)
	conferir("ajudar: quem larga primeiro diz o motivo", "Ninguém disse para onde levar." in [moca.fala.text, velho.fala.text], [moca.fala.text, velho.fala.text])
	conferir("ajudar: e a outra pessoa também fica livre", velho.cabeca._rotina == null and not grande.erguida() and not moca.ocupacao.ativa() and not velho.ocupacao.ativa())
	# o grupo fechado por paredes que não estão no mapa de caminhos
	await _arrumar(moca, CAMPO)
	await _arrumar(velho, CAMPO + Vector3(9, 0, -8))
	await por_objeto(grande, CAMPO + Vector3(5, 0, -8))
	await por_objeto(y, CAMPO + Vector3(18, 0, -8))
	var redomas := []
	velho.cabeca.obedecer(_ordem("ajudar", {"carga": grande}))
	await _acaba("levar a caixa grande: fecham o caminho no meio", moca, _ordem("levar_pesada", {"carga": grande, "quem_pediu": jogador, "para": y, "paciencia": 25.0}),
			["A caixa ficou presa."], func(_segundos: float) -> void:
		if grande.erguida() and grande.global_position.x > CAMPO.x + 7.0 and redomas.is_empty():
			redomas.append(_redoma(grande.global_position, 2.2)))
	conferir("levar a caixa grande: ninguém continua segurando", not moca.ocupacao.ativa())
	for redoma: Node in redomas:
		redoma.free()
	await _arrumar(velho, CAMPO + Vector3(0, 0, 3))
	await _arrumar(moca, CAMPO)
	await _acaba("ajudar: a caixa some", moca, _ordem("ajudar", {"carga": grande}), ["A caixa sumiu."], _some_depois_de(grande, 1.0))
	mundo.adicionar(grande)


func _pegar_e_usar_impossivel() -> void:
	var graveto := mundo.criar("graveto", Transform3D(Basis.IDENTITY, CELA)) as ObjetoDeMao
	mundo.adicionar(graveto)
	await _arrumar(moca, CAMPO)
	await _acaba("pegar: objeto cercado", moca, _ordem("pegar_objeto", {"objeto": graveto}), ["Não consigo chegar."])
	await por_objeto(graveto, CAMPO + Vector3(6, 0, 0))
	await _acaba("pegar: outra pessoa pega antes", moca, _ordem("pegar_objeto", {"objeto": graveto}), ["Já pegaram o graveto."], func(segundos: float) -> void:
		if segundos > 1.0 and graveto.dono == null:
			jogador.carregador.pegar(graveto))
	jogador.carregador.soltar()
	await por_objeto(graveto, CAMPO + Vector3(6, 0, 0))
	await _arrumar(moca, CAMPO)
	await _acaba("pegar: o objeto some", moca, _ordem("pegar_objeto", {"objeto": graveto}), ["Sumiu."], _some_depois_de(graveto, 1.0))
	mundo.adicionar(graveto)
	await _acaba("usar: sem nada na mão", moca, _ordem("usar_objeto", {}), ["Não tenho nada na mão."])
	# sentada, com a parede na frente: não dá para levantar. Só quem tem dedos leva em uma mão
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"))
	Pessoas.npcs["npc80"] = {"molde": "feminino", "pecas": {"cabeca": "mulher_p5", "corpo": "mulher_p5"}}
	var assento := objeto("banco").get_node("Assento1") as Assento
	var quem := mundo.criar("npc80", Transform3D(Basis.IDENTITY, assento.to_global(Vector3(0, 0, 0.8)))) as Humano
	mundo.adicionar(quem)
	quem.rotina = ""
	await _arrumar(quem, assento.to_global(Vector3(0, 0, 0.8)))
	quem.carregador.pegar(graveto)
	quem.ocupacao.ocupar(assento)
	await esperar(0.8)
	conferir("está sentada, com o graveto na mão", quem.carregador.na_mao() == graveto and quem.ocupacao.posto == assento)
	var parede := _parede(assento.to_global(Vector3(0, 1, 0.95)), Vector3(4, 2, 1), cena)
	parede.rotation.y = assento.global_rotation.y
	await esperar(0.1) # a física só vê a parede no passo seguinte
	await _acaba("usar: sentada, sem espaço para levantar", quem, _ordem("usar_objeto", {}), ["Não consigo usar isto agora."])
	parede.free()
	await esperar(0.2)
	quem.cabeca.obedecer(_ordem("usar_objeto", {}))
	await ate(quem.uso.ativo, 5.0)
	conferir("usar: sentada, com espaço, levanta e usa", quem.uso.ativo() and not quem.ocupacao.ativa(), quem.fala.text)
	await _arrumar(quem, Vector3(0, 0, -25))


func _seguir_impossivel() -> void:
	await _arrumar(moca, CELA + Vector3(8, 0, 0))
	await por(jogador, CELA)
	await _acaba("seguir: quem ela segue está cercado", moca, _ordem("seguir", {"lider": jogador}), ["Não consigo alcançar %s." % jogador.nome])
	await _arrumar(moca, CELA + Vector3(20, 0, 0))
	moca.cabeca.obedecer(_ordem("seguir", {"lider": jogador}))
	await esperar(1.0)
	var corria := moca.correndo
	moca.cabeca.liberar()
	conferir("seguir: quem para de seguir para de correr", corria and not moca.correndo)
	conferir("seguir: antes de desistir, avisa que ficou para trás", "Espera aí!" in _ditas, _ditas)
	await _arrumar(velho, CAMPO + Vector3(6, 0, 0))
	await _arrumar(moca, CAMPO)
	await _acaba("seguir: a pessoa some", moca, _ordem("seguir", {"lider": velho}), ["Não achei a pessoa."], _some_depois_de(velho, 2.0))
	mundo.adicionar(velho)
	await _arrumar(velho, CAMPO + Vector3(6, 0, 0))
	velho.morrer()
	await _acaba("seguir: a pessoa morreu", moca, _ordem("seguir", {"lider": velho}), ["Velho 03 não responde."])
	velho.reviver()
	await esperar(3.0)
	# pela mão
	for caso: String in ["vai para longe", "some"]:
		await _arrumar(moca, CAMPO)
		await _arrumar(velho, CAMPO + Vector3(0.8, 0, 0))
		moca.fala.calar()
		moca.get_node("Mao").interagir(velho)
		var pela_mao := moca.cabeca._rotina
		await esperar(0.5)
		if caso == "some":
			mundo.retirar(velho)
		else:
			velho.global_position += Vector3(6, 0, 0)
		await _espera_acabar("pela mão: quem leva " + caso, moca, pela_mao, ["Não consigo acompanhar."], Callable())
		conferir("pela mão: quem leva %s, e as mãos ficam livres" % caso, moca.carregador.de_mao_dada() == null and velho.carregador.de_mao_dada() == null)
		if caso == "some":
			mundo.adicionar(velho)


## Com os dois braços, que é como joga quem não tem dedos.
func _arremessar_impossivel() -> void:
	var z := lugar("Z")
	var graveto := objeto("graveto") as ObjetoDeMao
	var jogar := _ordem("arremessar", {"alvo": z})
	await _arrumar(moca, CAMPO)
	await _acaba("arremessar: sem nada na mão", moca, jogar, ["Não tenho nada na mão."])
	await _com_o_graveto(graveto)
	await por_objeto(z, CELA)
	await _acaba("arremessar: lugar cercado por muros altos", moca, _ordem("arremessar", {"alvo": z}), ["Não consigo chegar.", "Tem algo no caminho.", "É longe demais, e não consigo chegar mais perto."])
	await _com_o_graveto(graveto)
	await por_objeto(z, CAMPO + Vector3(4, 0, 0))
	await _arrumar(velho, z.global_position)
	await _acaba("arremessar: alguém parado em cima do lugar", moca, _ordem("arremessar", {"alvo": z}), ["Tem alguém no caminho."])
	await _com_o_graveto(graveto)
	await por_objeto(z, CAMPO + Vector3(14, 0, 0))
	await _acaba("arremessar: o lugar some", moca, _ordem("arremessar", {"alvo": z}), ["Não achei mais onde jogar."], _some_depois_de(z, 1.0))
	mundo.adicionar(z)
	await _com_o_graveto(graveto)
	await _arrumar(velho, CAMPO + Vector3(6, 0, 0))
	velho.morrer()
	await _acaba("arremessar: em quem morreu", moca, _ordem("arremessar", {"alvo": velho}), ["Velho 03 não responde."])
	velho.reviver()
	await esperar(3.0)
	await _com_o_graveto(graveto)
	await _arrumar(velho, CAMPO + Vector3(5, 0, 0))
	await _acaba("arremessar: em quem corre em círculos sem parar", moca, _ordem("arremessar", {"alvo": velho}),
			["Vou jogar em Velho 03.", "Tem algo no caminho.", "Tem alguém no caminho.", "Não consigo chegar.", "Não consigo jogar daqui."], func(segundos: float) -> void: _rodar_em_circulo(velho, segundos, true))
	velho.correndo = false
	velho.direcao = Vector3.ZERO
	moca.carregador.soltar()


func _com_o_graveto(graveto: ObjetoDeMao) -> void:
	await _arrumar(moca, CAMPO)
	moca.carregador.pegar(graveto, true)
	await esperar(0.3)


## Preso em um passo, para nele. O motivo é o do passo.
func _varios_passos_impossivel() -> void:
	var y := lugar("Y")
	var z := lugar("Z")
	await _arrumar(velho, CAMPO + Vector3(0, 0, -10))
	await _arrumar(moca, CAMPO)
	await por_objeto(objeto("graveto"), CAMPO + Vector3(0, 0, 10))
	await por_objeto(z, CAMPO + Vector3(4, 0, 0))
	await por_objeto(y, CELA)
	await _acaba("vários passos: o lugar do segundo está cercado", moca, _passos([_ordem("ir_para", {"onde": z}), _ordem("ir_para", {"onde": y}), _ordem("largar_objeto", {})]),
			["Parei no passo 2 de 3. Não consigo chegar em Y."])
	await _arrumar(moca, CAMPO)
	await _acaba("vários passos: nada para largar no segundo", moca, _passos([_ordem("ir_para", {"onde": z}), _ordem("largar_objeto", {})]), ["Parei no passo 2 de 2. Não tenho nada na mão."])


func _passos(quais: Array) -> Rotina:
	var lista := _ordem("varios_passos", {})
	lista.passos.assign(quais)
	return lista


## Entre quatro paredes que o mapa de caminhos não conhece, nenhuma ordem de ir a algum lugar dura para sempre.
func _cercada_por_todos_os_lados() -> void:
	await por_objeto(lugar("X"), CAMPO + Vector3(12, 0, 0))
	await por_objeto(get_first_node_in_group(Carregavel.GRUPO), CAMPO + Vector3(12, 0, 0))
	await por_objeto(grande, CAMPO + Vector3(12, 0, 8))
	await por_objeto(objeto("graveto"), CAMPO + Vector3(6, 0, 3))
	await _arrumar(velho, CAMPO + Vector3(12, 0, -8))
	await por(jogador, CAMPO + Vector3(5, 0, 0))
	var redoma := _redoma(CAMPO, 1.0)
	var ordens := {
		"levar": ordem_de_levar("X", "Y"),
		"esperar": _ordem("esperar", {"onde": lugar("Y")}),
		"recado": _de_falar("recado"),
		"ajudar": _ordem("ajudar", {"carga": grande}),
		"pegar_objeto": _ordem("pegar_objeto", {"objeto": objeto("graveto")}),
		"ir_para": _ordem("ir_para", {"onde": lugar("Y")}),
		"varios_passos": _passos([_ordem("ir_para", {"onde": lugar("Y")}), _ordem("esperar", {})]),
	}
	for nome: String in ordens:
		await _arrumar(moca, CAMPO)
		await _acaba("cercada: " + nome, moca, ordens[nome], [])
	# fora da tela, quem segue não desiste: reaparece perto, e nunca dentro de uma parede
	await _arrumar(moca, CAMPO)
	conferir("cercada: fora da tela", not moca.cabeca.pernas.esta_na_tela(moca.global_position))
	moca.cabeca.obedecer(_ordem("seguir", {"lider": jogador}))
	await ate(func() -> bool: return moca.global_position.distance_to(jogador.global_position) < 3.0, 15.0)
	conferir("cercada: seguir, reaparece do lado de fora", moca.global_position.distance_to(jogador.global_position) < 3.0, moca.global_position)
	# por conta própria ninguém pediu nada: continua tentando, calada
	await _arrumar(moca, CAMPO)
	moca.fala.calar()
	var passos := [0]
	var contar := func(_resultado: int) -> void: passos[0] += 1
	moca.cabeca.definir_rotina("passear")
	moca.cabeca.terminou.connect(contar)
	await esperar(60.0)
	moca.cabeca.terminou.disconnect(contar)
	conferir("cercada: passear troca de rumo e não reclama", passos[0] >= 3 and not moca.fala.ativa(), [passos[0], moca.fala.text])
	redoma.free()


# ---------- o que demora e dá certo

func _o_que_so_demora() -> void:
	# sair do fundo do corredor, com a caixa nas mãos: por muito tempo ela se afasta do destino
	var x := lugar("X")
	var y := lugar("Y")
	var caixa := get_first_node_in_group(Carregavel.GRUPO) as Carregavel
	await por_objeto(x, FUNDO + Vector3(0, 0, 2))
	await por_objeto(caixa, x.global_position)
	await por_objeto(y, FUNDO + Vector3(0, 0, -4))
	await _arrumar(moca, FUNDO + Vector3(0, 0, 5))
	await _espera_sem_desistir("caminho comprido, com a caixa", moca, ordem_de_levar("X", "Y"), func() -> bool: return y.contem(caixa.global_position) and caixa.dono == null, 120.0)

	# alguém que anda muito e depois para, com o jogador no caminho dele e sem ninguém nele
	var andando := func(segundos: float) -> void: velho.direcao = Vector3.RIGHT if segundos < 15.0 else Vector3.ZERO
	for onde: Vector3 in [CAMPO + Vector3(5, 0, 0), CAMPO + Vector3(0, 0, 14)]:
		await por(jogador, onde)
		await _arrumar(moca, CAMPO)
		await _arrumar(velho, CAMPO + Vector3(3, 0, 0))
		await _espera_sem_desistir("recado a quem anda por um bom tempo e para, com o jogador em %s" % onde, moca, _de_falar("recado"), velho.cabeca.esta_esperando, 90.0, andando)

	# há caminho no mapa, mas algo o fecha por um tempo
	await _arrumar(moca, CAMPO)
	await _arrumar(velho, CAMPO + Vector3(8, 0, 0))
	var redomas := [_redoma(CAMPO, 0.4)] # justa: sem poder nem se mexer, as Pernas dizem que não há caminho
	await _espera_sem_desistir("recado com o caminho fechado por 15 s", moca, _de_falar("recado"), velho.cabeca.esta_esperando, 60.0, func(segundos: float) -> void:
		if segundos > 15.0 and not redomas.is_empty():
			redomas.pop_back().free())
	for redoma: Node in redomas: # desistiu antes
		redoma.free()

	# esperar em um lugar dura o quanto o dono quiser, mesmo com gente tirando ela dali
	var z := lugar("Z")
	await por(jogador, CAMPO + Vector3(0, 0, 14))
	await por_objeto(z, CAMPO + Vector3(4, 0, 0))
	await _arrumar(moca, CAMPO)
	moca.cabeca.obedecer(_ordem("esperar", {"onde": z}))
	var esperando := moca.cabeca._rotina
	for vez in 12:
		await esperar(12.0)
		moca.global_position += Vector3(1.5, 0, 0).rotated(Vector3.UP, vez)
	await esperar(8.0)
	conferir("esperar em um lugar não acaba, e ela sempre volta", moca.cabeca._rotina == esperando and z.contem(moca.global_position), moca.fala.text)

	# seguir: parado por muito tempo, e andando por muito tempo
	await por(jogador, CAMPO)
	await _arrumar(moca, CAMPO + Vector3(2, 0, 0))
	moca.cabeca.obedecer(_ordem("seguir", {"lider": jogador}))
	var seguindo := moca.cabeca._rotina
	await esperar(90.0)
	conferir("seguir quem fica parado não acaba", moca.cabeca._rotina == seguindo, moca.fala.text)
	_ditas = []
	for i in 80 * 60:
		_rodar_em_circulo(jogador, i / 60.0, false, 9.0)
		_ouvir(moca)
		await physics_frame
	jogador.direcao = Vector3.ZERO
	conferir("seguir quem anda sem parar não acaba, nem reclama", moca.cabeca._rotina == seguindo and _ditas.is_empty(), _ditas)
	conferir("e ela está perto", moca.global_position.distance_to(jogador.global_position) < 5.0, moca.global_position.distance_to(jogador.global_position))


func _demora_com_a_caixa_grande() -> void:
	await por_objeto(grande, CAMPO)
	await _arrumar(moca, CAMPO + Vector3(0, 0, 3))
	moca.cabeca.obedecer(_ordem("ajudar", {"carga": grande}))
	await ate(moca.ocupacao.chegou, 15.0)
	await por(jogador, grande.alca_livre(jogador).to_global(Vector3(0, 0, -0.35)), grande.global_position)
	jogador.pegar_ou_soltar()
	await esperar(120.0)
	conferir("com o jogador segurando parado, quem ajuda não larga", grande.erguida() and moca.ocupacao.ativa(), moca.fala.text)
	jogador.pegar_ou_soltar()
	await esperar(3.0)
	conferir("e fica livre quando ele larga", moca.cabeca._rotina == null, moca.fala.text)


## Três passos, o primeiro por um caminho comprido.
func _passos_que_demoram() -> void:
	var y := lugar("Y")
	var z := lugar("Z")
	await por_objeto(y, FUNDO + Vector3(0, 0, -4))
	await por_objeto(z, CAMPO + Vector3(5, 0, 0))
	await por(jogador, CAMPO + Vector3(0, 0, 14))
	await _arrumar(velho, CAMPO + Vector3(0, 0, -10))
	await _arrumar(moca, FUNDO)
	await _espera_sem_desistir("vários passos: do fundo do corredor, por três lugares", moca, _passos([_ordem("ir_para", {"onde": y}), _ordem("ir_para", {"onde": z}), _ordem("esperar", {"onde": y})]),
			func() -> bool: return moca.cabeca.esta_esperando() and y.contem(moca.global_position), 200.0)


## Guardar e reabrir com a ordem no meio: continua, e termina.
func _reabrir_no_meio() -> void:
	await por_objeto(grande, Vector3(8, 0, 6.5))
	await _arrumar(moca, Vector3(8, 0, 9))
	await _arrumar(velho, Vector3(8, 0, 4))
	velho.cabeca.obedecer(_ordem("ajudar", {"carga": grande}))
	moca.cabeca.obedecer(_ordem("levar_pesada", {"carga": grande, "quem_pediu": jogador, "para": lugar("Z"), "paciencia": 25.0}))
	await ate(grande.erguida, 30.0)
	await esperar(1.0)
	progresso.guardar()
	await abrir()
	_achar()
	conferir("reabrir com a caixa grande no alto: ela continua", grande.erguida())
	await ate(func() -> bool: return not grande.erguida(), 90.0)
	conferir("e chega", lugar("Z").contem(grande.global_position), [grande.global_position, moca.fala.text, velho.fala.text])
	await esperar_caminhos()
	await _arrumar(moca, Vector3(0, 0, 8))
	await _arrumar(velho, Vector3(16, 0, 8))
	moca.cabeca.obedecer(_de_falar("recado"))
	await esperar(3.0)
	progresso.guardar()
	await abrir()
	_achar()
	await ate(velho.cabeca.esta_esperando, 40.0)
	conferir("reabrir com um recado no caminho: ele chega", velho.cabeca.esta_esperando())


# ---------- ferramentas

func _preparar() -> void:
	for item: Node3D in mundo.itens.duplicate():
		if mundo.tipo_de(item).begins_with("pedra"):
			mundo.retirar(item)
			item.free()
	_achar()
	for quem: Humano in [moca, velho]:
		quem.rotina = ""
	teclado(false)
	var fixo := cena.get_node("Cenario/Chao")
	for lado in 4:
		var giro := lado * PI / 2.0
		_parede(CELA + Vector3(0, 1, 3).rotated(Vector3.UP, giro), Vector3(6.4, 2, 0.4), fixo).rotation.y = giro
	_parede(FUNDO + Vector3(0, 1, -1.6), Vector3(5, 2, 0.4), fixo)
	for lado: float in [-2.3, 2.3]:
		_parede(FUNDO + Vector3(lado, 1, COMPRIDO / 2.0 - 1.6), Vector3(0.4, 2, COMPRIDO), fixo)
	var caminhos: Caminhos = get_first_node_in_group(Caminhos.GRUPO)
	caminhos.refazer()
	var inicio := Time.get_ticks_msec()
	while Time.get_ticks_msec() - inicio < 30000 and (moca.cabeca.pernas.tem_caminho(CAMPO, CELA) or not moca.cabeca.pernas.tem_caminho(CAMPO, FUNDO) or not caminhos.sabe_do_grupo()):
		await physics_frame
	conferir("o cercado não tem entrada, e o corredor tem", not moca.cabeca.pernas.tem_caminho(CAMPO, CELA) and moca.cabeca.pernas.tem_caminho(CAMPO, FUNDO))
	await por(jogador, CAMPO + Vector3(0, 0, 14))


func _achar() -> void:
	moca = pessoa(2)
	velho = pessoa(3)
	grande = objeto("caixa_grande") as CargaPesada


## Livre, de mãos vazias e neste lugar.
func _arrumar(quem: Humano, onde: Vector3) -> void:
	quem.cabeca.definir_rotina("")
	quem.parar_tudo()
	await por(quem, onde)


func _acaba(nome: String, quem: Humano, ordem: Rotina, avisos: Array, enquanto := Callable()) -> void:
	quem.fala.calar()
	quem.cabeca.obedecer(ordem)
	await _espera_acabar(nome, quem, ordem, avisos, enquanto)


## A ordem termina sozinha, com um dos avisos. Sem lista, serve qualquer motivo, menos a resposta de quem aceitou.
func _espera_acabar(nome: String, quem: Humano, ordem: Rotina, avisos: Array, enquanto: Callable) -> void:
	var resposta := ordem.resposta()
	_ditas = []
	var segundos := 0.0
	while segundos < DEMORA_MAXIMA and quem.cabeca._rotina != null:
		await physics_frame
		segundos += 1.0 / Engine.physics_ticks_per_second
		_ouvir(quem)
		if enquanto.is_valid():
			enquanto.call(segundos)
	_ouvir(quem)
	var ultima: String = _ditas[-1] if not _ditas.is_empty() else ""
	var disse: bool = ultima != resposta and ultima != "" if avisos.is_empty() else ultima in avisos
	print("MEDIDA %-62s %5.1f s  %s" % [nome, segundos, ultima if quem.cabeca._rotina == null else "NÃO ACABA"])
	conferir(nome, quem.cabeca._rotina == null and disse, [_ditas, quem.global_position])


func _espera_sem_desistir(nome: String, quem: Humano, ordem: Rotina, deu_certo: Callable, segundos: float, enquanto := Callable()) -> void:
	quem.cabeca.obedecer(ordem)
	var passou := 0.0
	while passou < segundos and not deu_certo.call():
		await physics_frame
		passou += 1.0 / Engine.physics_ticks_per_second
		if enquanto.is_valid():
			enquanto.call(passou)
	conferir(nome, deu_certo.call(), [passou, quem.fala.text])


func _ouvir(quem: Humano) -> void:
	if quem.fala.ativa() and (_ditas.is_empty() or _ditas[-1] != quem.fala.text):
		_ditas.append(quem.fala.text)


func _de_falar(nome: String) -> Rotina:
	var ordem := _ordem(nome, {"destinatario": velho})
	if nome == "avisar":
		ordem.aviso = "Acabou a água."
	else:
		ordem.ordem = _ordem("esperar", {})
	if nome == "chamar_ajuda":
		ordem.depois = _ordem("esperar", {})
	return ordem


func _some_depois_de(item: Node3D, quando: float) -> Callable:
	return func(segundos: float) -> void:
		if segundos > quando and item.is_inside_tree():
			mundo.retirar(item)


func _rodar_em_circulo(quem: Humano, segundos: float, correndo: bool, raio := 4.0) -> void:
	quem.correndo = correndo
	quem.direcao = Vector3.FORWARD.rotated(Vector3.UP, segundos * (3.4 if correndo else 1.5) / raio)


## Quatro paredes em volta de um ponto, que o mapa de caminhos não conhece.
func _redoma(centro: Vector3, metade: float) -> Node3D:
	var redoma := Node3D.new()
	cena.add_child(redoma)
	for lado in 4:
		var giro := lado * PI / 2.0
		_parede(centro + Vector3(0, 1, metade).rotated(Vector3.UP, giro), Vector3(metade * 2.0 + 0.2, 2, 0.2), redoma).rotation.y = giro
	return redoma


func _parede(onde: Vector3, tamanho: Vector3, pai: Node) -> StaticBody3D:
	var corpo := StaticBody3D.new()
	var forma := CollisionShape3D.new()
	forma.shape = BoxShape3D.new()
	forma.shape.size = tamanho
	corpo.add_child(forma)
	corpo.position = onde
	pai.add_child(corpo)
	return corpo


func _ordem(nome: String, valores: Dictionary) -> Rotina:
	var rotina := Rotina.criar(nome)
	Tabela.aplicar(valores, rotina)
	return rotina
