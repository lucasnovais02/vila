extends "res://testes/base.gd"
## Do toque ao corpo: quanto demora para a pessoa reagir a cada comando, e o que interrompe o quê. O dono sentia uma fila escondida de ações.

const LUGAR := Vector3(14, 0, 14)
## Segundos que um toque de gente dura, do apertar ao soltar.
const TOQUE := 0.1

var _quem: Humano


func testar() -> void:
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"))
	Pessoas.npcs["npc90"] = {"molde": "homem"}
	_quem = mundo.criar("npc90", Transform3D(Basis.IDENTITY, LUGAR)) as Humano
	mundo.adicionar(_quem)
	mundo.definir_jogador(_quem)
	await _medir_golpes()
	await _medir_toques()
	await _largar_o_golpe()
	await _pedidos()
	await _segurar()
	await _fora_da_luta()


func _medir_golpes() -> void:
	await por(_quem, LUGAR)
	_quem.luta.alternar_guarda()
	for nome: String in ["soco_curto", "direto", "gancho", "gancho_de_baixo", "soco_forte", "chute"]:
		await esperar(1.5)
		_quem.luta.golpear(nome)
		print("MEDIDA %-16s acerta em %.2f s, acaba em %.2f s" % [nome, _quem.luta._acerta, _quem.luta._falta])
	await esperar(2.0)
	_quem.luta.sair_da_guarda()


## Quantos segundos do apertar até o movimento mudar. A tecla é solta depois de um toque comum.
func _atraso(apertar: Callable, soltar_isto: Callable, reagiu: Callable) -> float:
	await esperar(1.2)
	apertar.call()
	var inicio := Engine.get_physics_frames()
	var solto := false
	while Engine.get_physics_frames() - inicio < 120:
		await physics_frame
		var ha := float(Engine.get_physics_frames() - inicio) / Engine.physics_ticks_per_second
		if not solto and ha >= TOQUE:
			solto = true
			soltar_isto.call()
		if reagiu.call():
			if not solto:
				await esperar(TOQUE)
				soltar_isto.call()
			return ha
	return INF


func _tecla(tecla: Key, apertada: bool) -> void:
	var evento := InputEventKey.new()
	evento.keycode = tecla
	evento.physical_keycode = tecla
	evento.pressed = apertada
	Input.parse_input_event(evento)


func _botao(botao: MouseButton, apertado: bool) -> void:
	var evento := InputEventMouseButton.new()
	evento.button_index = botao
	evento.pressed = apertado
	evento.position = Vector2(800, 450)
	Input.parse_input_event(evento)


func _toque(nome: String, tecla: Variant, do_mouse: bool, acao: String) -> void:
	var usar := _botao if do_mouse else _tecla
	var demora := await _atraso(usar.bind(tecla, true), usar.bind(tecla, false), func() -> bool: return _quem.animador.acao == acao or acao == "defendendo" and _quem.luta.defendendo)
	print("MEDIDA %-16s reage em %.2f s" % [nome, demora])
	conferir("%s: reage em até 0,1 s" % nome, demora <= 0.1, demora)


func _medir_toques() -> void:
	await por(_quem, LUGAR)
	await _toque("andar", KEY_D, false, "andar")
	await _toque("pular", KEY_SPACE, false, "pular")
	await _toque("agachar", KEY_C, false, "agachado")
	await _toque("levantar", KEY_C, false, "parado")
	await _toque("entrar em guarda", KEY_Q, false, "guarda")
	await _toque("soco", MOUSE_BUTTON_LEFT, true, "soco_curto")
	await _toque("chute", KEY_SPACE, false, "chute")
	await esperar(1.0)
	await _toque("defender", MOUSE_BUTTON_RIGHT, true, "defendendo")
	await _toque("esquivar", KEY_SHIFT, false, "esquivar")
	await esperar(1.0)
	await _toque("sair da guarda", KEY_Q, false, "parado")


## Depois do acerto, o que a pessoa pede vale logo. Antes dele, só defender e esquivar cortam, e só o golpe comum. Aqui ela golpeia o ar, e errar custa um pouco mais.
func _largar_o_golpe() -> void:
	await teclar(KEY_Q)
	for golpe: String in ["soco_curto", "direto", "gancho", "soco_forte", "chute"]:
		var solta: float = Luta.golpes[golpe].get("solta", Luta.SOLTA) + Luta.regras.erro + 0.06
		for pedido: String in ["andar", "defender", "esquivar"]:
			await por(_quem, LUGAR)
			_quem.luta.golpear(golpe)
			var falta_acertar := _quem.luta._acerta
			await esperar(falta_acertar / 2.0)
			_pedir(pedido, true)
			await esperar(falta_acertar / 2.0 - 0.05)
			if pedido != "andar" and not Luta.golpes[golpe].get("forte", false):
				conferir("%s no meio de %s: corta o golpe na hora" % [pedido, golpe], _fez(pedido) and not _quem.luta.golpeando())
				_pedir(pedido, false)
				await esperar(1.0)
				continue
			conferir("%s no meio de %s: não corta o golpe antes do acerto" % [pedido, golpe], _quem.luta.golpeando() and _quem.luta._acerta > 0.0, _quem.luta._acerta)
			await ate(func() -> bool: return _quem.luta._acerta <= 0.0, 1.0)
			var inicio := Engine.get_physics_frames()
			if pedido == "esquivar": # um toque só, na janela do fim: antes dela, não conta
				_pedir(pedido, false)
				await esperar(solta - 0.15)
				conferir("esquiva pedida cedo no meio de %s não fica guardada" % golpe, _quem.luta._seguinte == "")
				_pedir(pedido, true)
			await ate(_fez.bind(pedido), 2.0)
			var demora := float(Engine.get_physics_frames() - inicio) / Engine.physics_ticks_per_second
			conferir("%s depois de %s: vale em %.2f s" % [pedido, golpe, solta], demora <= solta, demora)
			_pedir(pedido, false)
			await esperar(1.0)


func _pedir(pedido: String, sim: bool) -> void:
	match pedido:
		"andar":
			_tecla(KEY_D, sim)
		"defender":
			_botao(MOUSE_BUTTON_RIGHT, sim)
		"esquivar":
			_tecla(KEY_SHIFT, sim)


func _fez(pedido: String) -> bool:
	match pedido:
		"andar":
			return rapidez(_quem) > 0.2 and not _quem.luta.ocupada()
		"defender":
			return _quem.luta.defendendo
	return _quem.manobra.preso()


func _pedidos() -> void:
	await por(_quem, LUGAR)
	_quem.luta.golpear("chute")
	_quem.luta.golpear("direto")
	await esperar(1.6)
	conferir("um pedido velho não sai depois", _quem.luta._ultimo == "chute", _quem.luta._ultimo)
	_quem.luta.golpear("soco_curto")
	await esperar(0.2)
	_quem.luta.golpear("direto")
	await esperar(0.05)
	_quem.luta.esquivar()
	await esperar(0.6)
	conferir("o pedido mais novo apaga o anterior", _quem.luta._ultimo == "soco_curto" and animacao(_quem) == "esquivar", [_quem.luta._ultimo, animacao(_quem)])
	await esperar(1.0)
	_botao(MOUSE_BUTTON_RIGHT, true)
	await esperar(0.3)
	_botao(MOUSE_BUTTON_LEFT, true)
	await esperar(0.05)
	_botao(MOUSE_BUTTON_LEFT, false)
	conferir("defendendo, o soco sai", _quem.luta.golpeando() and not _quem.luta.defendendo)
	await esperar(0.8)
	conferir("e, com o botão ainda apertado, a defesa volta", _quem.luta.defendendo)
	_botao(MOUSE_BUTTON_RIGHT, false)
	await esperar(0.3)


func _segurar() -> void:
	await por(_quem, LUGAR)
	_botao(MOUSE_BUTTON_LEFT, true)
	await esperar(0.1)
	conferir("apertar já começa o soco", _quem.animador.acao == "soco_curto", _quem.animador.acao)
	await esperar(0.25)
	conferir("continuar segurando vira o soco forte", _quem.animador.acao == "soco_forte", _quem.animador.acao)
	_botao(MOUSE_BUTTON_LEFT, false)
	await esperar(2.0)
	conferir("e sai um golpe só", not _quem.luta.golpeando() and _quem.luta._ultimo == "soco_forte")


## Fora da luta: com a tecla de andar já apertada, quanto cada ação prende a pessoa.
func _fora_da_luta() -> void:
	_quem.luta.sair_da_guarda()
	var caixa := objeto("caixa") as Carregavel
	var acoes := {
		"gesticular": func() -> void: _quem.gesticular("acenar"),
		"pular": func() -> void: _quem.pular(),
		"rolar": func() -> void: _quem.manobra.rolar(),
		"pegar a caixa": func() -> void: _quem.carregador.pegar(caixa),
		"largar a caixa": func() -> void: _quem.carregador.soltar(),
	}
	for nome: String in acoes:
		await por(_quem, LUGAR)
		if nome == "pegar a caixa":
			await por_objeto(caixa, LUGAR + Vector3(0, 0, 0.7))
		acoes[nome].call()
		await quadros(2)
		_tecla(KEY_D, true)
		var inicio := Engine.get_physics_frames()
		await ate(func() -> bool: return rapidez(_quem) > 0.5, 4.0)
		print("MEDIDA depois de %-15s anda em %.2f s" % [nome, float(Engine.get_physics_frames() - inicio) / Engine.physics_ticks_per_second])
		_tecla(KEY_D, false)
		await esperar(1.5)
