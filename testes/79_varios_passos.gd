extends "res://testes/base.gd"
## Uma ordem com vários passos: o morador cumpre um depois do outro, para no que não der e diz qual foi e por quê, e continua do mesmo passo ao reabrir o jogo.

const LUGAR := Vector3(-20, 0, 20)
const LUGAR_DE_Z := LUGAR + Vector3(8, 0, 0)

var _quem: Humano
var _velho: Humano
var _enxada: ObjetoDeMao
var _z: Lugar
## O que ela disse desde a última ordem.
var _ditas: Array[String] = []
## Quantas vezes começou a usar o que tem na mão.
var _usos := 0
var _usava := false


func testar() -> void:
	physics_frame.connect(_vigiar)
	teclado(false)
	for item: Node3D in mundo.itens.duplicate():
		if item.global_position.distance_to(LUGAR) < 16.0 and not item is Humano:
			mundo.retirar(item)
			item.queue_free()
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"))
	Pessoas.npcs["npc80"] = {"molde": "masculino", "pecas": {"cabeca": "careca_homem_2", "corpo": "homem_p9"}}
	_quem = mundo.criar("npc80", Transform3D(Basis.IDENTITY, LUGAR)) as Humano
	mundo.adicionar(_quem)
	_quem.rotina = ""
	_velho = pessoa(3)
	_velho.rotina = ""
	_enxada = mundo.criar("enxada", Transform3D(Basis.IDENTITY, LUGAR)) as ObjetoDeMao
	mundo.adicionar(_enxada)
	_z = lugar("Z")
	conferir("os caminhos ficam prontos", await esperar_caminhos())
	await _pela_roda()
	await _com_o_mouse()
	await _onde_para()
	await _cada_rotina_avisa_se_deu_certo()
	await _recado()
	await _outra_ordem()
	await _reabrir()


func _vigiar() -> void:
	if not is_instance_valid(_quem):
		return
	if _quem.fala.ativa() and (_ditas.is_empty() or _ditas[-1] != _quem.fala.text):
		_ditas.append(_quem.fala.text)
	if _quem.uso.ativo() and not _usava:
		_usos += 1
	_usava = _quem.uso.ativo()


func _arrumar() -> void:
	for quem: Humano in [_quem, _velho, jogador]:
		quem.cabeca.definir_rotina("")
		quem.parar_tudo()
	await por(_velho, LUGAR + Vector3(0, 0, 8))
	await por(jogador, LUGAR + Vector3(-10, 0, 0))
	await por_objeto(_z, LUGAR_DE_Z)
	await por_objeto(_enxada, LUGAR + Vector3(2, 0, 2))
	await por(_quem, LUGAR)
	_quem.fala.calar()
	_ditas = []
	_usos = 0


func _ordem(nome: String, valores := {}) -> Rotina:
	var rotina := Rotina.criar(nome)
	Tabela.aplicar(valores, rotina)
	return rotina


func _lista(passos: Array) -> Rotina:
	var lista := _ordem("varios_passos")
	lista.passos.assign(passos)
	return lista


func _pegar_ir_e_usar() -> Rotina:
	return _lista([_ordem("pegar_objeto", {"objeto": _enxada}), _ordem("ir_para", {"onde": _z}), _ordem("usar_objeto")])


func _escolher(nomes: Array) -> void:
	var opcoes := Pedidos.para_pessoa(_quem, jogador, _quem.cabeca.obedecer)
	for nome: String in nomes:
		var achada: Opcao = opcoes.filter(func(opcao: Opcao) -> bool: return opcao.nome == nome)[0]
		if achada.proximas.is_valid():
			opcoes = achada.proximas.call()
			if opcoes.size() > Roda.LIMITE_DE_OPCOES:
				conferir("a roda de %s cabe na tela" % nome, false, opcoes.size())
		else:
			achada.fazer.call()


func _acabou() -> bool:
	return _quem.cabeca._rotina == null


func _fez_tudo(nome: String) -> void:
	await ate(func() -> bool: return _usos > 0, 60.0)
	conferir(nome + ": usa a enxada em Z", _usos == 1 and _z.contem(_quem.global_position) and _quem.carregador.item == _enxada, [_quem.global_position, _ditas])
	await ate(_acabou, 10.0)
	conferir(nome + ": e acaba, dizendo", _acabou() and _usos == 1 and _ditas[-1] == "Pronto!" and not _quem.cabeca.tem_lista(), [_ditas, _usos])


func _pela_roda() -> void:
	await _arrumar()
	_escolher(["Vários passos...", "Na mão...", "Pegue...", "Enxada", "Vá até...", "Z", "Na mão...", "Use"])
	conferir("escolhendo os passos, ela ainda não faz nada", _acabou() and _ditas.is_empty(), _ditas)
	_escolher(["Vários passos...", "Na mão...", "Pegue...", "Enxada", "Vá até...", "Z", "Na mão...", "Use", "É só isso"])
	conferir("no fim, ela responde", _quem.fala.text == "Certo, são 3 passos.", _quem.fala.text)
	await _fez_tudo("três passos")
	await _arrumar()
	_escolher(["Vários passos...", "Vá até...", "Z", "É só isso"])
	conferir("um passo só é uma ordem comum", _quem.fala.text == "Vou até Z." and not _quem.cabeca.tem_lista(), _quem.fala.text)
	await _arrumar()
	_escolher(["Vários passos...", "Vá até...", "Z", "Espere aqui"])
	await ate(_quem.cabeca.esta_esperando, 30.0)
	conferir("\"Espere aqui\" é o último passo, e ela fica lá", _quem.cabeca.esta_esperando() and _z.contem(_quem.global_position), _quem.global_position)
	await _arrumar()
	_escolher(["Vários passos...", "Na mão...", "Pegue...", "Enxada", "Na mão...", "Arremesse...", "Z", "Siga-me"])
	await ate(func() -> bool: return _quem.cabeca.esta_seguindo(jogador), 40.0)
	conferir("pega, joga em Z e segue o jogador", _quem.cabeca.esta_seguindo(jogador) and _z.contem(_enxada.global_position), [_enxada.global_position, _ditas])

	await _arrumar()
	_quem.cabeca.obedecer(_ordem("ir_para", {"onde": _z}))
	await ate(func() -> bool: return _quem.cabeca.pernas.esta_andando(), 5.0)
	await ate(func() -> bool: return _quem.global_position.distance_to(_z.global_position) < 1.0, 20.0)
	var vaga: Vector3 = _quem.cabeca.get("_destino")
	for quadro in 60 * 12: # quase no ponto, de um lado para o outro, sem nunca pisar nele: acontecia às vezes
		if _acabou():
			break
		_quem.global_position = Vector3(vaga.x + (0.3 if quadro / 50 % 2 == 0 else -0.3), _quem.global_position.y, vaga.z)
		await physics_frame
	conferir("quem rodeia a vaga sem pisar nela dá por chegado", _acabou() and _z.contem(_quem.global_position), [_quem.global_position, _ditas])

	for vez in 4:
		await _arrumar()
		_quem.cabeca.obedecer(_lista([_ordem("pegar_objeto", {"objeto": _enxada}), _ordem("arremessar", {"alvo": _z}), _ordem("ir_para", {"onde": _z}), _ordem("pegar_objeto", {"objeto": _enxada})]))
		await ate(_acabou, 60.0)
		conferir("joga em Z, vai até lá e pega de volta, vez %d" % vez, _acabou() and _quem.carregador.item == _enxada, _ditas)


## Com as teclas e o mouse, do jeito do jogador.
func _com_o_mouse() -> void:
	await _arrumar()
	var roda: Roda = controle.get_node("%Roda")
	await por(jogador, LUGAR + Vector3(0.9, 0, 0), LUGAR)
	teclado(true)
	await segurar(KEY_F)
	await esperar(0.4)
	await mirar_na_roda("Vários passos...")
	await soltar(KEY_F)
	conferir("abre a roda do primeiro passo, ainda sem poder acabar", roda.aberta and roda._titulo == "Passo 1: fazer o quê?" and roda._opcoes[0].impedimento != "", roda._titulo)
	for nome: String in ["Vá até...", "Z"]:
		await mirar_na_roda(nome)
		await teclar(KEY_F)
	conferir("depois do primeiro, abre a do segundo", roda.aberta and roda._titulo == "Passo 2: fazer o quê?" and roda._opcoes[0].impedimento == "", roda._titulo)
	await teclar(KEY_ESCAPE)
	conferir("Esc desiste de tudo", not roda.aberta and _acabou())
	teclado(false)


func _onde_para() -> void:
	await _arrumar()
	_quem.cabeca.obedecer(_lista([_ordem("ir_para", {"onde": _z}), _ordem("usar_objeto"), _ordem("esperar")]))
	await ate(_acabou, 40.0)
	conferir("sem nada para usar, para no passo 2 e diz por quê", _acabou() and _ditas[-1] == "Parei no passo 2 de 3. Não tenho nada na mão.", _ditas)
	conferir("e esquece os outros passos", not _quem.cabeca.tem_lista() and not _quem.cabeca.esta_esperando())
	await _arrumar()
	_quem.cabeca.obedecer(_pegar_ir_e_usar())
	await esperar(0.5)
	jogador.carregador.pegar(_enxada, true)
	await ate(_acabou, 20.0)
	conferir("se outro pega antes, para no passo 1", _ditas[-1] == "Parei no passo 1 de 3. Já pegaram a enxada.", _ditas)
	await _arrumar()
	_quem.cabeca.obedecer(_pegar_ir_e_usar())
	await ate(func() -> bool: return _quem.carregador.item == _enxada, 20.0)
	mundo.retirar(_z)
	await ate(_acabou, 20.0)
	conferir("se o lugar some, para no passo 2", _ditas[-1] == "Parei no passo 2 de 3. O lugar não existe mais.", _ditas)
	mundo.adicionar(_z)
	await _arrumar()
	_quem.cabeca.obedecer(_ordem("ir_para", {"onde": _z}))
	mundo.retirar(_z)
	await ate(_acabou, 20.0)
	conferir("uma ordem comum não fala de passo", _ditas[-1] == "O lugar não existe mais.", _ditas)
	mundo.adicionar(_z)


## As rotinas que já existiam, no primeiro passo: o segundo só começa se o primeiro deu certo.
func _cada_rotina_avisa_se_deu_certo() -> void:
	var x := lugar("X")
	var caixa := mundo.criar("caixa", Transform3D(Basis.IDENTITY, LUGAR)) as Carregavel
	mundo.adicionar(caixa)
	await por_objeto(x, LUGAR + Vector3(0, 0, -5))
	for cheio: bool in [true, false]:
		await _arrumar()
		await por_objeto(caixa, x.global_position if cheio else LUGAR + Vector3(12, 0, 12))
		_quem.cabeca.obedecer(_lista([ordem_de_levar("X", "Z"), _ordem("esperar")]))
		await ate(func() -> bool: return _acabou() or _quem.cabeca.esta_esperando(), 60.0)
		if cheio:
			conferir("levar caixas: deu certo, e segue", _quem.cabeca.esta_esperando() and _z.contem(caixa.global_position), _ditas)
		else:
			conferir("levar caixas: não havia nenhuma, e para", _ditas[-1] == "Parei no passo 1 de 2. Não há caixas em X.", _ditas)
	mundo.retirar(caixa)
	caixa.queue_free()
	await _arrumar()
	_quem.cabeca.obedecer(_lista([_ordem("pegar_objeto", {"objeto": _enxada}), _ordem("largar_objeto"), _ordem("esperar")]))
	await ate(_quem.cabeca.esta_esperando, 30.0)
	conferir("pegar e largar: segue, de mãos vazias", _quem.cabeca.esta_esperando() and _quem.carregador.item == null and _enxada.dono == null, _ditas)
	await _arrumar()
	_quem.cabeca.obedecer(_lista([_ordem("recado", {"destinatario": _velho, "ordem": _ordem("esperar")}), _ordem("ir_para", {"onde": _z})]))
	await ate(_acabou, 60.0)
	conferir("recado: dá, e segue", _velho.cabeca.esta_esperando() and _z.contem(_quem.global_position), _ditas)
	# a caixa grande
	var grande := mundo.criar("caixa_grande", Transform3D(Basis.IDENTITY, LUGAR + Vector3(0, 0, 4))) as CargaPesada
	mundo.adicionar(grande)
	await _arrumar()
	await por_objeto(grande, LUGAR + Vector3(0, 0, 4))
	_quem.cabeca.obedecer(_lista([_ordem("tentar_erguer", {"carga": grande, "quem_pediu": jogador}), _ordem("ir_para", {"onde": _z})]))
	await ate(_acabou, 60.0)
	conferir("caixa grande sem ajuda: conta a quem pediu em que passo parou, e não segue", _ditas[-1] == "Parei no passo 1 de 2. Não consigo mover aquela caixa sem ajuda." and not _z.contem(_quem.global_position), _ditas)
	await _arrumar()
	await por_objeto(grande, LUGAR + Vector3(0, 0, 4))
	await refazer_caminhos()
	var levar := _ordem("levar_pesada", {"carga": grande, "quem_pediu": jogador, "para": _z, "paciencia": 25.0})
	_quem.cabeca.obedecer(_lista([_ordem("chamar_ajuda", {"destinatario": _velho, "ordem": _ordem("ajudar", {"carga": grande}), "depois": levar}), _ordem("esperar")]))
	await ate(grande.erguida, 40.0)
	var guardada: Dictionary = _quem.cabeca.guardar(mundo)
	conferir("chamar ajuda: no meio, guarda a parte que falta do passo", guardada.dados.passos.size() == 2 and guardada.dados.passos[0].rotina == "levar_pesada", guardada)
	await ate(func() -> bool: return _acabou() or _quem.cabeca.esta_esperando(), 90.0)
	conferir("chamar ajuda e levar: deu certo, e segue", _quem.cabeca.esta_esperando() and _z.contem(grande.global_position), _ditas)
	mundo.retirar(grande)
	grande.queue_free()


## Um morador leva a lista a outro.
func _recado() -> void:
	await _arrumar()
	_velho.cabeca.obedecer(_ordem("recado", {"destinatario": _quem, "ordem": _pegar_ir_e_usar()}))
	await ate(func() -> bool: return _velho.fala.text.contains("Depois"), 30.0)
	conferir("o recado diz os passos", _velho.fala.text.ends_with("Pegue a enxada. Depois: Vá até Z. Depois: Use o que tem na mão."), _velho.fala.text)
	await _fez_tudo("por recado")
	await _arrumar()
	_escolher(["Vários passos...", "Dê um recado...", _velho.nome, "Espere em...", "Z", "Vá até...", "Z", "É só isso"])
	await ate(_velho.cabeca.esta_esperando, 30.0)
	conferir("e um recado também é um passo", _velho.cabeca.esta_esperando(), _ditas)


func _outra_ordem() -> void:
	await _arrumar()
	_quem.cabeca.obedecer(_pegar_ir_e_usar())
	await esperar(1.0)
	_quem.cabeca.obedecer(_ordem("esperar"))
	await esperar(8.0)
	conferir("outra ordem apaga a lista", _quem.cabeca.esta_esperando() and not _quem.cabeca.tem_lista() and _quem.carregador.item == null)
	await _arrumar()
	_quem.cabeca.obedecer(_pegar_ir_e_usar())
	await esperar(1.0)
	_quem.get_node("Mao").interagir(jogador)
	conferir("puxada pela mão, também", not _quem.cabeca.tem_lista())
	jogador.carregador.soltar_mao()
	await esperar(0.5)
	conferir("e solta, não reclama de passo nenhum", _acabou() and not _ditas.any(func(dita: String) -> bool: return dita.begins_with("Parei")), _ditas)


## Fecha o jogo em cada um dos passos e abre de novo.
func _reabrir() -> void:
	await _arrumar()
	conferir("o mapa e as pessoas de teste são salvos", Tabela.gravar(Pessoas.MOLDES, Pessoas.moldes) and Pessoas.gravar() and mundo.salvar())
	var no_passo := {
		"pegar": func() -> bool: return _quem.global_position.distance_to(LUGAR) > 0.8,
		"ir": func() -> bool: return _quem.carregador.item == _enxada and _quem.global_position.x > LUGAR.x + 4.0,
		"usar": func() -> bool: return _usos == 1,
	}
	for passo: String in no_passo:
		await _arrumar()
		_quem.cabeca.obedecer(_pegar_ir_e_usar())
		await ate(no_passo[passo], 40.0)
		var feitos: int = _quem.cabeca._lista.feitos
		conferir("%s: está no passo certo ao fechar" % passo, feitos == no_passo.keys().find(passo), feitos)
		progresso.guardar()
		await _abrir_de_novo()
		if passo == "usar":
			await ate(_acabou, 20.0)
			conferir("usar: o que já usou, não usa de novo, e acaba", _acabou() and _usos == 0 and _ditas.has("Pronto!"), [_usos, _ditas])
		else:
			await ate(_quem.cabeca.tem_lista, 2.0)
			conferir("%s: volta no mesmo passo" % passo, _quem.cabeca.tem_lista() and _quem.cabeca._lista.feitos == feitos, _quem.cabeca._rotina)
			await _fez_tudo(passo + ", depois de reabrir")
	# um progresso de antes das listas, com a rotina de usar sem dados
	await _arrumar()
	_quem.carregador.pegar(_enxada, true)
	_quem.cabeca.restaurar({"rotina": "usar_objeto", "dados": {}}, mundo)
	await ate(func() -> bool: return _usos == 1, 5.0)
	conferir("o progresso antigo de quem ia usar algo ainda abre", _usos == 1)


func _abrir_de_novo() -> void:
	var id := mundo.id_de(_quem)
	var id_da_enxada := mundo.id_de(_enxada)
	_ditas = []
	_usos = 0
	_usava = false
	await abrir()
	teclado(false)
	_quem = mundo.item_de(id)
	_quem.rotina = ""
	_enxada = mundo.item_de(id_da_enxada)
	_velho = pessoa(3)
	_velho.rotina = ""
	_z = lugar("Z")
	await esperar_caminhos()
