extends "res://testes/base.gd"
## O ritmo da luta: quanto o golpe demora, em quem ele vai, como quem apanha sai, quanto custa errar, e as regras que se ligam e desligam em dados/combate.json.

const LUGAR := Vector3(-20, 0, 20)
const SEQUENCIA := ["soco_curto", "direto", "gancho", "gancho_de_baixo"]

var _a: Humano
var _b: Humano


func testar() -> void:
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"))
	teclado(false)
	for no_alvo: bool in [false, true]:
		_a = _criar("npc88", no_alvo)
		_b = _criar("npc89", false)
		await _primeiro_soco(no_alvo)
		await _os_quatro(no_alvo)
		_tirar(_a)
		_tirar(_b)
	_a = _criar("npc88", true)
	await _em_quem()
	_b = _criar("npc89", false)
	await _sair_do_balanco()
	await _levantar()
	await _errar()
	await _imune()
	await _sem_fila()
	await _anel()
	await _cortar()
	await _abrir_a_guarda()
	await _para_os_lados()
	await _girar_defendendo()


func _criar(nome: String, no_alvo: bool) -> Humano:
	Pessoas.npcs[nome] = {"molde": "homem", "golpe_no_alvo": no_alvo}
	var quem := mundo.criar(nome, Transform3D(Basis.IDENTITY, LUGAR)) as Humano
	mundo.adicionar(quem)
	quem.cabeca.definir_rotina("")
	quem.cabeca.ligada = false # quem manda é o teste
	return quem


func _tirar(quem: Node3D) -> void:
	mundo.retirar(quem)
	quem.free()


## Os dois frente a frente, em guarda e inteiros.
func _frente_a_frente(longe: float) -> void:
	for quem: Humano in [_a, _b]:
		quem.direcao = Vector3.ZERO
		quem.luta.sair_da_guarda()
		quem.vida.atual = Vida.TOTAL
	await por(_b, LUGAR + Vector3(0, 0, longe), LUGAR)
	await por(_a, LUGAR, _b.global_position)
	_a.luta.alternar_guarda()
	_b.luta.alternar_guarda()
	await esperar(0.5)


func _contar(condicao: Callable, segundos := 9.0) -> float:
	var inicio := Engine.get_physics_frames()
	await ate(condicao, segundos)
	return (Engine.get_physics_frames() - inicio) / 60.0


## 1. Do pedido ao acerto.
func _primeiro_soco(no_alvo: bool) -> void:
	await _frente_a_frente(1.0)
	_a.luta.golpear_em_sequencia()
	var demora: float = await _contar(func() -> bool: return _b.vida.atual < Vida.TOTAL, 2.0)
	print("MEDIDA 1. golpe_no_alvo %s: o primeiro soco acerta em %.2f s" % [no_alvo, demora])
	conferir("o primeiro soco acerta em até 0,3 s", demora <= 0.3, demora)
	await esperar(1.5)


## 3. Os quatro da sequência alcançam: com o outro solto e na parede, de perto e de longe, clicando depressa e devagar.
func _os_quatro(no_alvo: bool) -> void:
	for parede: bool in [false, true]:
		for longe: float in [0.7, 1.4]:
			for devagar: bool in [false, true]:
				await _frente_a_frente(longe)
				var muro := _muro(LUGAR + Vector3(0, 0, longe + 0.55)) if parede else null
				for golpe: String in SEQUENCIA:
					_a.luta.golpear_em_sequencia()
					await ate(func() -> bool: return _a.luta._ultimo == golpe and _a.luta._acertou, 2.0)
					if not devagar:
						_a.luta.golpear_em_sequencia() # já pede o próximo
						await quadros()
						conferir("%s emendando: quem bate também para no acerto" % golpe, _a.aparencia.animacoes.speed_scale == 0.0)
					await esperar(0.3 if devagar else 0.05)

				await esperar(0.3)
				var nome := "alvo %s, parede %s, a %.1f m, %s" % [no_alvo, parede, longe, "devagar" if devagar else "depressa"]
				print("MEDIDA 3. %s: %d de 4" % [nome, Vida.TOTAL - _b.vida.atual])
				conferir("os quatro acertam: %s" % nome, _b.vida.atual == Vida.TOTAL - 4 and _b.tombo.no_chao(), _b.vida.atual)
				if muro != null:
					muro.free()
				await ate(func() -> bool: return not _b.tombo.preso(), 9.0)


func _muro(onde: Vector3) -> StaticBody3D:
	var muro := StaticBody3D.new()
	var forma := CollisionShape3D.new()
	forma.shape = BoxShape3D.new()
	forma.shape.size = Vector3(4, 4, 0.4)
	muro.add_child(forma)
	cena.add_child(muro)
	muro.global_position = onde
	return muro


## 2. O golpe vai para onde a pessoa aponta, e sem apontar fica em quem ela já encarava.
func _em_quem() -> void:
	var bonecos: Dictionary = {}
	for lado: Array in [["frente", Vector3(0, 0, 0.9)], ["esquerda", Vector3(1.25, 0, 0.3)], ["direita", Vector3(-1.25, 0, 0.3)]]:
		bonecos[lado[0]] = _boneco(LUGAR + lado[1])
	for lado: String in ["esquerda", "direita", "frente"]:
		var boneco: Boneco = bonecos[lado]
		_a.luta.sair_da_guarda()
		await por(_a, LUGAR, LUGAR + Vector3.BACK)
		_a.luta.alternar_guarda()
		await esperar(0.4)
		_a.direcao = LUGAR.direction_to(boneco.global_position)
		_a.luta.golpear_em_sequencia()
		await ate(func() -> bool: return _a.luta._acertou, 2.0)
		_a.direcao = Vector3.ZERO
		await quadros()
		var apanhou := bonecos.keys().filter(func(nome: String) -> bool: return bonecos[nome].vida.atual < Vida.TOTAL)
		print("MEDIDA 2. apontando para %s, acerta %s" % [lado, apanhou])
		conferir("apontando para %s, acerta esse" % lado, apanhou == [lado], apanhou)
		await esperar(Boneco.DESCANSO + 0.5)
	for lado: String in bonecos:
		_tirar(bonecos[lado])
	# outro chega mais perto, e ela continua no primeiro
	_a.luta.sair_da_guarda()
	var primeiro := _boneco(LUGAR + Vector3(0.5, 0, 1.2))
	await por(_a, LUGAR, primeiro.global_position)
	_a.luta.alternar_guarda()
	await esperar(0.4)
	var outro := _boneco(LUGAR + Vector3(-0.6, 0, 0.6))
	await esperar(0.4)
	conferir("quando outro chega mais perto, continua encarando o primeiro", _a.luta.encarando() == primeiro)
	_a.luta.golpear_em_sequencia()
	await ate(func() -> bool: return _a.luta._acertou, 2.0)
	await quadros()
	print("MEDIDA 2. com outro mais perto: o primeiro levou %d, e o outro, %d" % [Vida.TOTAL - primeiro.vida.atual, Vida.TOTAL - outro.vida.atual])
	conferir("e é nele que o golpe vai", primeiro.vida.atual < Vida.TOTAL and outro.vida.atual == Vida.TOTAL)
	_tirar(primeiro)
	await quadros()
	conferir("sem ele, passa ao outro", _a.luta.encarando() == outro)
	_tirar(outro)
	await quadros()
	conferir("e sem ninguém, a nenhum", _a.luta.encarando() == null)


func _boneco(onde: Vector3) -> Boneco:
	var boneco := mundo.criar("boneco_de_treino", Transform3D(Basis.IDENTITY, onde)) as Boneco
	mundo.adicionar(boneco)
	return boneco


## 4. Quem apanha e segura a defesa escapa do terceiro soco. Golpe maior prende mais.
func _sair_do_balanco() -> void:
	await _frente_a_frente(1.0)
	for vez in 600:
		if vez % 6 == 0 and not SEQUENCIA[3] in [_a.luta._ultimo, _a.luta._seguinte]:
			_a.luta.golpear_em_sequencia()
		if _b.vida.atual < Vida.TOTAL:
			_b.luta.defender(true)
		await physics_frame
		if _a.luta._ultimo == SEQUENCIA[3] and _a.luta._acertou:
			break
	print("MEDIDA 4. defendendo desde o primeiro soco, leva %d de 4" % (Vida.TOTAL - _b.vida.atual))
	conferir("quem apanha defende do terceiro soco em diante", _b.vida.atual == Vida.TOTAL - 2 and _b.luta.defendendo, _b.vida.atual)
	var presa := {}
	for golpe: String in ["soco_curto", "direto", "gancho"]:
		await esperar(1.0)
		await _frente_a_frente(1.0)
		_b.luta.apanhar(_a, Luta.golpes[golpe])
		presa[golpe] = await _contar(func() -> bool:
			_b.luta.defender(true)
			return _b.luta.defendendo)
		print("MEDIDA 4. %s: presa por %.2f s" % [golpe, presa[golpe]])
	conferir("o gancho prende mais que o soco curto", presa.gancho > presa.soco_curto + 0.1, presa)
	await esperar(1.0)
	await _frente_a_frente(1.0)
	for quando: float in [0.1, 0.25]:
		_b.luta.apanhar(_a, Luta.golpes.soco_curto)
		await esperar(quando)
		_b.luta.esquivar()
		await esperar(0.4 - quando)
		conferir("esquiva pedida %.2f s depois de apanhar: %s" % [quando, "cedo demais, não conta" if quando < 0.2 else "sai quando o balanço solta"], _b.manobra.preso() == (quando > 0.2))
		await esperar(1.2)
	var inclina := {}
	for golpe: String in ["soco_curto", "gancho"]:
		var boneco := _boneco(LUGAR + Vector3(3, 0, 0))
		boneco.apanhar(_a, Luta.golpes[golpe])
		await esperar(0.1)
		inclina[golpe] = rad_to_deg(boneco._corpo.basis.y.angle_to(Vector3.UP))
		_tirar(boneco)
	print("MEDIDA 4. o boneco deita: ", inclina)
	conferir("o boneco também balança mais com o gancho", inclina.gancho > inclina.soco_curto + 2.0, inclina)


## 5. Do golpe que derruba até poder andar, e o instante em que ninguém acerta quem acabou de ficar em pé.
func _levantar() -> void:
	for de_brucos: bool in [false, true]:
		await _frente_a_frente(1.0)
		_b.luta.sair_da_guarda()
		_b.tombo.derrubar(de_brucos)
		_b.direcao = Vector3.RIGHT
		var demora: float = await _contar(func() -> bool: return rapidez(_b) > 0.1)
		_b.direcao = Vector3.ZERO
		_b.luta.apanhar(_a, Luta.golpes.soco_curto)
		var na_hora := _b.vida.atual
		await esperar(0.6)
		_b.luta.apanhar(_a, Luta.golpes.soco_curto)
		print("MEDIDA 5. de bruços %s: anda %.2f s depois de cair. Um golpe na hora tira %d" % [de_brucos, demora, Vida.TOTAL - na_hora])
		conferir("de bruços %s: volta em uns 3 s" % de_brucos, demora < 3.2, demora)
		conferir("de bruços %s: em pé, tem um instante de folga, e depois volta a apanhar" % de_brucos, na_hora == Vida.TOTAL and _b.vida.atual == Vida.TOTAL - 1, [na_hora, _b.vida.atual])
		await esperar(1.5)


## 6. Quem erra demora mais para se livrar do golpe que quem acerta. O hitstop não conta.
func _errar() -> void:
	for golpe: String in ["soco_curto", "soco_forte"]:
		var solta := {}
		for longe: float in [1.0, 6.0]:
			await _frente_a_frente(longe)
			_a.luta.golpear(golpe)
			await ate(func() -> bool: return _a.luta._acertou, 2.0)
			_a.direcao = Vector3.RIGHT
			solta[longe] = await _contar(func() -> bool: return not _a.luta.golpeando())
			_a.direcao = Vector3.ZERO
			await ate(func() -> bool: return not _b.tombo.preso(), 9.0)
		var a_mais: float = solta[6.0] - (solta[1.0] - Luta.golpes[golpe].parada)
		print("MEDIDA 6. %s: solta em %.2f s se acerta e em %.2f s se erra: %.2f s a mais, fora o hitstop" % [golpe, solta[1.0], solta[6.0], a_mais])
		conferir("%s: errar custa mais que acertar" % golpe, absf(a_mais - 0.15) < 0.04, a_mais)


## 7. A esquiva só livra no começo, e acaba logo para quem se defende.
func _imune() -> void:
	for quando: float in [0.2, 0.5]:
		await _frente_a_frente(1.0)
		_b.manobra.esquivar()
		await esperar(quando)
		_b.luta.apanhar(_a, Luta.golpes.soco_curto)
		print("MEDIDA 7. golpe aos %.1f s da esquiva tira %d" % [quando, Vida.TOTAL - _b.vida.atual])
		conferir("aos %.1f s da esquiva, o golpe %s" % [quando, "passa" if quando < 0.4 else "acerta"], _b.vida.atual == Vida.TOTAL - (0 if quando < 0.4 else 1), _b.vida.atual)
		await esperar(1.5)
	await _frente_a_frente(1.0)
	_b.manobra.esquivar()
	var demora: float = await _contar(func() -> bool:
		_b.luta.defender(true)
		return _b.luta.defendendo)
	print("MEDIDA 7. da esquiva à defesa: %.2f s" % demora)
	conferir("a defesa sai da esquiva em uns 0,45 s", demora < 0.5, demora)
	_b.luta.defender(false)
	await _frente_a_frente(1.0)
	_b.manobra.esquivar()
	await esperar(0.35)
	_b.luta.golpear("direto")
	await esperar(0.15)
	conferir("o golpe pedido no fim dela sai assim que ela solta", _b.luta.golpeando() and not _b.manobra.preso())
	await esperar(1.5)


## 8. O anel fica em volta de quem vai apanhar, só em guarda.
func _anel() -> void:
	var anel: Anel = controle.find_children("*", "Anel", true, false)[0]
	mundo.definir_jogador(_a)
	await _frente_a_frente(1.2)
	teclado(true)
	await quadros(3)
	conferir("em guarda, o anel está nos pés de quem ela encara", anel.visible and anel.global_position.distance_to(_b.global_position) < 0.1, anel.global_position)
	_a.luta.sair_da_guarda()
	await quadros(3)
	conferir("fora da guarda, não há anel", not anel.visible)
	teclado(false)


## Liga e desliga cada regra de dados/combate.json.
func _com_a_regra(regra: String, fazer: Callable) -> void:
	for vale: bool in [true, false]:
		Luta.regras[regra] = vale
		await fazer.call(vale)
	Luta.regras[regra] = true


## 9a. Defender ou esquivar corta o soco comum antes do acerto. O golpe forte não tem volta.
func _cortar() -> void:
	await _com_a_regra("defesa_corta_o_soco", func(vale: bool) -> void:
		for golpe: String in ["direto", "soco_forte"]:
			for pedido: String in ["defender", "esquivar"]:
				await _frente_a_frente(1.0)
				_a.luta.golpear(golpe)
				await esperar(0.1)
				if pedido == "defender":
					_a.luta.defender(true)
				else:
					_a.luta.esquivar()
				await esperar(0.05)
				var cortou := not _a.luta.golpeando()
				await esperar(1.0)
				var feriu := _b.vida.atual < Vida.TOTAL
				print("MEDIDA 9a. regra %s, %s no começo de %s: corta %s, fere %s" % [vale, pedido, golpe, cortou, feriu])
				var deve := vale and golpe == "direto"
				conferir("regra %s: %s %s %s antes do acerto" % [vale, pedido, "corta" if deve else "não corta", golpe], cortou == deve and feriu != deve, [cortou, feriu])
				_a.luta.defender(false)
				await ate(func() -> bool: return not _b.tombo.preso(), 9.0))
	# quem já estava com o botão apertado e golpeia não perde o golpe
	await _frente_a_frente(1.0)
	_a.luta.defender(true)
	_a.luta.golpear("direto")
	for i in 30:
		_a.luta.defender(true, true)
		await physics_frame
	conferir("com a defesa já apertada, o golpe sai inteiro", _b.vida.atual == Vida.TOTAL - 1, _b.vida.atual)
	_a.luta.defender(false)
	await esperar(1.0)


## 9b. O golpe forte abre a guarda, sem ferir. O comum, não.
func _abrir_a_guarda() -> void:
	await _com_a_regra("forte_abre_a_guarda", func(vale: bool) -> void:
		for golpe: String in ["gancho", "soco_forte", "chute"]:
			await _frente_a_frente(1.0)
			_b.luta.defender(true)
			_a.luta.golpear(golpe)
			await ate(func() -> bool: return _a.luta._acertou, 2.0)
			await quadros(3)
			var abriu := not _b.luta.defendendo
			var demora: float = await _contar(func() -> bool:
				_b.luta.defender(true, true)
				return _b.luta.defendendo)
			print("MEDIDA 9b. regra %s, %s em quem defende: abre a guarda %s por %.2f s, tira %d" % [vale, golpe, abriu, demora, Vida.TOTAL - _b.vida.atual])
			conferir("regra %s: %s %s a guarda, sem ferir nem derrubar" % [vale, golpe, "abre" if vale and golpe != "gancho" else "não abre"], abriu == (vale and golpe != "gancho") and _b.vida.atual == Vida.TOTAL and not _b.tombo.no_chao(), [abriu, _b.vida.atual])
			await esperar(1.0))


## 9c. A esquiva vai para onde a pessoa quer ir. Sem a regra, sempre para trás. O LUGAR é um rebaixo de 5 cm no chão, que já segurou a esquiva.
func _para_os_lados() -> void:
	const RUMOS := {"para trás": Vector3.FORWARD, "para a esquerda": Vector3.RIGHT, "para a direita": Vector3.LEFT, "para a frente": Vector3.BACK}
	await _com_a_regra("esquiva_para_os_lados", func(vale: bool) -> void:
		for nome: String in RUMOS:
			await _frente_a_frente(2.6)
			_a.direcao = RUMOS[nome]
			_a.luta.esquivar()
			_a.direcao = Vector3.ZERO
			var demora: float = await _contar(func() -> bool: return not _a.manobra.preso(), 3.0)
			var andou := _a.global_position - LUGAR
			await esperar(0.5)
			var olha := _a.global_basis.z.dot(_a.global_position.direction_to(_b.global_position))
			print("MEDIDA 9c. regra %s, %s: anda %.2f m em %.2f s, e volta a encarar (%.2f)" % [vale, nome, andou.length(), demora, olha])
			conferir("regra %s: esquiva %s" % [vale, nome], andou.normalized().dot(RUMOS[nome] if vale else Vector3.FORWARD) > 0.95 and andou.length() > 1.2 and olha > 0.9, [andou, olha]))


## Relatado pelo dono: dois toques rápidos davam dois chutes, como numa fila. Um golpe por clique, e cada clique no seu tempo.
func _sem_fila() -> void:
	mundo.definir_jogador(_a)
	for entre: float in [0.1, 0.2, 0.3, 0.5, 0.7, 1.8]:
		await _frente_a_frente(6.0)
		teclado(true)
		var chutes: Array = await _golpes_de(2, entre, func(apertar: bool) -> void: _tecla(KEY_SPACE, apertar))
		var certo := 2 if entre > 1.5 else 1
		print("MEDIDA fila: dois toques de chute a %.1f s um do outro dão %d" % [entre, chutes.size()])
		conferir("dois toques a %.1f s: %d chute(s)" % [entre, certo], chutes.size() == certo, chutes)
	for longe: float in [1.0, 6.0]:
		await _frente_a_frente(longe)
		teclado(true)
		var socos: Array = await _golpes_de(8, 0.1, _botao)
		var depois := socos.filter(func(quando: float) -> bool: return quando > 0.7).size()
		print("MEDIDA fila: oito cliques a cada 0,1 s, a %.0f m: %d socos, e %d depois do último clique" % [longe, socos.size(), depois])
		conferir("martelar a %.0f m não deixa golpes na fila" % longe, depois <= 1 and socos.size() <= 4, socos)
	for entre: float in [0.36, 0.42, 0.5, 0.6]:
		await _frente_a_frente(1.0)
		teclado(true)
		var socos: Array = await _golpes_de(4, entre, _botao)
		print("MEDIDA fila: quatro cliques a cada %.2f s emendam %d socos, até %s" % [entre, socos.size(), _a.luta._ultimo])
		conferir("clicando a cada %.2f s, saem os quatro socos" % entre, socos.size() == 4 and _a.luta._ultimo == SEQUENCIA[3], socos)
	await _frente_a_frente(6.0)
	_a.luta.golpear("chute")
	await esperar(0.6)
	_a.luta.golpear_em_sequencia()
	_a.luta.esquivar()
	await esperar(0.9)
	conferir("soco ou esquiva pedidos no meio do chute não saem depois", _a.luta._ultimo == "chute" and not _a.manobra.preso(), _a.luta._ultimo)
	await esperar(1.0)
	_a.luta.sair_da_guarda()
	await _dois_toques_fora_da_luta()
	teclado(false)


## Aperta tantas vezes, e devolve em que segundo cada golpe começou. O relógio de cada golpe volta a zero quando ele começa.
func _golpes_de(vezes: int, entre: float, apertar: Callable) -> Array:
	var comecos: Array[float] = []
	var antes := INF
	var de_quanto := roundi(entre * 60)
	for q in de_quanto * vezes + 180:
		if q % de_quanto == 0 and q / de_quanto < vezes:
			apertar.call(true)
		elif q % de_quanto == 3:
			apertar.call(false)
		await physics_frame
		var ha := _a.luta._ha if _a.luta.golpeando() else INF
		if ha < antes:
			comecos.append(q / 60.0)
		antes = ha
	teclado(false)
	return comecos


## Pular, rolar e passar pela cerca: o segundo toque, no meio do primeiro, não vale.
func _dois_toques_fora_da_luta() -> void:
	for caso: Array in [["pular", KEY_SPACE], ["rolar", KEY_C]]:
		await por(_a, LUGAR, LUGAR + Vector3.BACK)
		teclado(true)
		if caso[0] == "rolar":
			_tecla(KEY_SHIFT, true)
			_tecla(KEY_D, true)
			await esperar(0.8)
		var vezes := 0
		var antes := false
		for q in 200:
			if q in [0, 12]:
				_tecla(caso[1], true)
			elif q in [3, 15]:
				_tecla(caso[1], false)
			if q == 20:
				_tecla(KEY_SHIFT, false)
				_tecla(KEY_D, false)
			await physics_frame
			var faz: bool = _a.manobra.preso() if caso[0] == "rolar" else not _a.is_on_floor()
			vezes += int(faz and not antes)
			antes = faz
		print("MEDIDA fila: dois toques de %s: %d vez(es), e acaba agachada %s" % [caso[0], vezes, _a.agachado])
		conferir("dois toques de %s fazem uma vez, e nada sobra" % caso[0], vezes == 1 and not _a.agachado, [vezes, _a.agachado])
		_a.em_pe()


func _tecla(tecla: Key, apertada: bool) -> void:
	var evento := InputEventKey.new()
	evento.keycode = tecla
	evento.physical_keycode = tecla
	evento.pressed = apertada
	Input.parse_input_event(evento)


func _botao(apertado: bool, qual := MOUSE_BUTTON_LEFT) -> void:
	var evento := InputEventMouseButton.new()
	evento.button_index = qual
	evento.pressed = apertado
	evento.position = Vector2(800, 450)
	Input.parse_input_event(evento)


## Relatado pelo dono: em terceira pessoa, bloqueando, o mouse não girava a câmera, e o giro podia ficar preso.
func _girar_defendendo() -> void:
	mundo.definir_jogador(_a)
	for perto: bool in [true, false]:
		if perto != camera.terceira_pessoa:
			camera.trocar_de_modo()
		var qual := "terceira pessoa" if perto else "câmera de cima"
		await _frente_a_frente(1.2)
		teclado(true)
		_botao(true, MOUSE_BUTTON_RIGHT)
		await quadros(3)
		var girou := await _arrastar()
		conferir("%s: defendendo, o mouse %s a câmera, e a defesa fica" % [qual, "gira" if perto else "não gira"], (girou > 5.0) == perto and _a.luta.defendendo, [girou, _a.luta.defendendo])
		_botao(false, MOUSE_BUTTON_RIGHT)
		await quadros(3)
		girou = await _arrastar()
		conferir("%s: soltando, abaixa a defesa e a câmera para" % qual, is_zero_approx(girou) and not _a.luta.defendendo and not camera._girando, girou)
		# o botão já apertado ao entrar, e depois ao sair da guarda
		for entrando: bool in [true, false]:
			if entrando == _a.luta.em_guarda:
				_a.luta.alternar_guarda()
			_botao(true, MOUSE_BUTTON_RIGHT)
			await quadros(3)
			await teclar(KEY_Q)
			await quadros(3)
			_botao(false, MOUSE_BUTTON_RIGHT)
			await quadros(3)
			girou = await _arrastar()
			conferir("%s: %s guarda com o botão apertado, nada fica preso" % [qual, "entrando na" if entrando else "saindo da"], is_zero_approx(girou) and not camera._girando and not _a.luta.defendendo, [girou, camera._girando])
		teclado(false)


## Mexe o mouse e diz quantos graus a câmera girou.
func _arrastar() -> float:
	var antes := camera._giro + camera._olhar.y
	var evento := InputEventMouseMotion.new()
	evento.position = Vector2(800, 450)
	evento.screen_relative = Vector2(100, 0)
	Input.parse_input_event(evento)
	await quadros(3)
	return absf(camera._giro + camera._olhar.y - antes)
