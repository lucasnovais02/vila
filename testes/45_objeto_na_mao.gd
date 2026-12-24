extends "res://testes/base.gd"
## O que se leva em uma mão só: pegar do chão, andar, correr, pular, usar, lutar e largar. Com o jogador e com um morador.

## Metros entre o meio do cabo e o meio da mão fechada.
const NA_MAO := 0.012
## Metros entre a mão esquerda e o segundo cabo.
const NA_OUTRA := 0.03
const CORPOS := {"npc80": ["feminino", "mulher_p5"], "npc81": ["masculino", "homem_p6"]}

var _quem: Humano
var _esqueleto: Skeleton3D
var _maos: Dictionary[String, Transform3D] = {}
## O pior de cada medida enquanto se olha.
var _solto := 0.0
## Negativo enquanto a outra mão não segura nada.
var _solta_a_outra := -1.0
var _mais_baixo := 0.0
var _na_cabeca := 0.0
var _olhou := 0


func testar() -> void:
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"))
	await esperar_caminhos()
	for nome: String in CORPOS:
		Pessoas.npcs[nome] = {"molde": CORPOS[nome][0], "pecas": {"cabeca": CORPOS[nome][1], "corpo": CORPOS[nome][1]}}
		_quem = mundo.criar(nome, Transform3D(Basis.IDENTITY, Vector3(-12, 0, -20))) as Humano
		mundo.adicionar(_quem)
		_quem.cabeca.definir_rotina("")
		_esqueleto = _quem.aparencia.find_children("*", "Skeleton3D", true, false)[0]
		_esqueleto.skeleton_updated.connect(_guardar_maos)
		process_frame.connect(_olhar)
		for tipo: String in Pegadas.objetos:
			if tipo == "balde": # só quem pega_firme o leva em uma mão: teste 96
				continue
			await _um_objeto(nome, tipo)
		process_frame.disconnect(_olhar)
		_esqueleto.skeleton_updated.disconnect(_guardar_maos)
	await _lutar()
	await _do_jogador()
	await _do_morador()
	await _sem_dedos()


func _novo(tipo: String, onde: Vector3) -> ObjetoDeMao:
	var item := mundo.criar(tipo, Transform3D(Basis.IDENTITY, onde + Vector3.UP * 0.05)) as ObjetoDeMao
	mundo.adicionar(item)
	return item


func _fora(item: Node3D) -> void:
	mundo.retirar(item)
	item.free()


# ---------- medir em todos os quadros

## Onde cada mão ficou, vista pelo esqueleto, depois de tudo que mexe nela.
func _guardar_maos() -> void:
	for lado: String in Braco.LADOS:
		_maos[lado] = _esqueleto.get_bone_global_pose(_esqueleto.find_bone("Hand" + lado))


## Só no fim do quadro o objeto já foi para onde a mão está.
func _olhar() -> void:
	var item := _quem.carregador.item as ObjetoDeMao
	if item == null or _maos.is_empty() or item._movimento.is_running():
		return
	_olhou += 1
	_solto = maxf(_solto, _longe_da_mao(".R", item.global_transform * item.cabo.transform, item))
	if item.segundo_cabo != null and _quem.aparencia._empunhadura != null and _quem.aparencia._empunhadura._peso_da_esquerda >= 1.0:
		_solta_a_outra = maxf(_solta_a_outra, _longe_da_mao(".L", item.global_transform * item.segundo_cabo.transform, item))
	var caixa := (item.get_node("Forma") as CollisionShape3D)
	var metade: Vector3 = (caixa.shape as BoxShape3D).size / 2.0
	var cabeca := _esqueleto.global_transform * _esqueleto.get_bone_global_pose(_esqueleto.find_bone("Head")) * Vector3.ZERO + Vector3.UP * 0.12
	for passo in 21:
		var ponto := caixa.global_transform * Vector3(0, lerpf(-metade.y, metade.y, passo / 20.0), 0)
		_mais_baixo = minf(_mais_baixo, ponto.y - _quem.global_position.y)
		_na_cabeca = maxf(_na_cabeca, 0.09 - ponto.distance_to(cabeca))


## Do meio da mão fechada até o eixo do cabo.
func _longe_da_mao(lado: String, cabo: Transform3D, item: ObjetoDeMao) -> float:
	var mao := _esqueleto.global_transform * _maos[lado]
	var solta := Braco.direcoes_soltas(_esqueleto, lado)
	var osso := _esqueleto.get_bone_global_rest(_esqueleto.find_bone("Hand" + lado)).basis.orthonormalized().inverse()
	var giro := mao.basis.orthonormalized() * osso
	var ate := item.ate_o_cabo(_quem.aparencia)
	var meio: Vector3 = mao.origin + giro * (solta.dedos * (Braco.ATE_O_MEIO + ate.z) + solta.palma * (Braco.ATE_A_PALMA + ate.x))
	var daqui := cabo.affine_inverse() * meio
	return Vector2(daqui.x, daqui.z).length()


func _zerar() -> void:
	_solto = 0.0
	_solta_a_outra = -1.0
	_mais_baixo = 9.0
	_na_cabeca = 0.0
	_olhou = 0


func _conferir_medidas(nome: String, chao := -0.02) -> void:
	conferir("%s: o cabo não sai da mão" % nome, _olhou > 20 and _solto < NA_MAO, [_solto, _olhou])
	conferir("%s: não entra no chão" % nome, _mais_baixo > chao, _mais_baixo)
	conferir("%s: não entra na cabeça" % nome, _na_cabeca <= 0.0, _na_cabeca)


# ---------- os casos

func _um_objeto(nome: String, tipo: String) -> void:
	var qual := "%s, %s" % [nome, tipo]
	await por(_quem, Vector3(-12, 0, -20), Vector3(-12, 0, 0))
	var item := _novo(tipo, Vector3(-12, 0, -19.4))
	await esperar(0.5)
	conferir("%s: pega" % qual, _quem.carregador.pegar(item))
	await esperar(1.6)
	conferir("%s: está na mão, e não é carga" % qual, _quem.carregador.na_mao() == item and not _quem.carregador.esta_carregando() and animacao(_quem) == _quem.aparencia.animacao("parado"), animacao(_quem))
	conferir("%s: a mão fechou" % qual, _quem.aparencia._dedos.fechada(".R") > 0.99)
	conferir("%s: não mudou de tamanho" % qual, item.global_basis.get_scale().is_equal_approx(Vector3.ONE), item.global_basis.get_scale())
	_zerar()
	await esperar(0.5)
	await andar(_quem, Vector3.BACK, 1.5)
	_conferir_medidas(qual + " andando")
	_zerar()
	_quem.direcao = Vector3.BACK
	_quem.correndo = true
	await esperar(1.5)
	conferir("%s: corre com ele" % qual, rapidez(_quem) > 3.0, rapidez(_quem))
	_quem.pular()
	await esperar(0.2)
	conferir("%s: pula com ele" % qual, not _quem.is_on_floor())
	await esperar(1.0)
	_quem.direcao = Vector3.ZERO
	_quem.correndo = false
	await esperar(0.8)
	_conferir_medidas(qual + " correndo")
	_zerar()
	var onde := _quem.global_position
	conferir("%s: usa" % qual, _quem.uso.usar())
	await esperar(0.5)
	conferir("%s: usando, está ativo" % qual, _quem.uso.ativo())
	if item.dados().usar.has("poses") and not item.dados().usar.get("parada", false):
		conferir("%s: e dá para andar usando" % qual, not _quem.uso.preso())
	await ate(func() -> bool: return not _quem.uso.ativo(), 8.0)
	conferir("%s: acaba de usar, no mesmo lugar" % qual, not _quem.uso.ativo() and _quem.global_position.distance_to(onde) < 0.05)
	_conferir_medidas(qual + " usando", -0.06)
	conferir("%s: a outra mão segura o segundo cabo" % qual, (_solta_a_outra >= 0.0) == (item.segundo_cabo != null) and _solta_a_outra < NA_OUTRA, _solta_a_outra)
	await esperar(0.5)
	if tipo == "caneca":
		conferir("%s: o que há na caneca não vira" % qual, item.global_basis.y.y > 0.95, item.global_basis.y)
	_quem.pegar_ou_soltar()
	await esperar(1.2)
	conferir("%s: larga, e cai perto" % qual, _quem.carregador.item == null and item.dono == null and item.global_position.distance_to(_quem.global_position) < 1.5 and absf(item.global_position.y) < 0.15, item.global_position - _quem.global_position)
	conferir("%s: a mão e o braço voltam ao movimento" % qual, not _quem.aparencia._dedos.active and (_quem.aparencia._empunhadura == null or not _quem.aparencia._empunhadura.active))
	_fora(item)


func _lutar() -> void:
	var outro := mundo.criar("npc80", Transform3D(Basis.IDENTITY, Vector3(-12, 0, -18.7))) as Humano
	mundo.adicionar(outro)
	outro.cabeca.definir_rotina("")
	await por(_quem, Vector3(-12, 0, -20), Vector3(-12, 0, 0))
	var espada := _novo("espada", Vector3(-11, 0, -20))
	_quem.carregador.pegar(espada, true)
	await esperar(0.5)
	_quem.luta.alternar_guarda()
	await esperar(0.5)
	conferir("em guarda com a espada, a ponta fica para cima", _quem.luta.em_guarda and (espada.global_basis * espada.cabo.basis.y).y > 0.7, espada.global_basis * espada.cabo.basis.y)
	conferir("e a outra mão fecha em punho", _quem.aparencia._dedos.fechada(".L") > 0.99)
	var antes := outro.vida.atual
	_quem.luta.golpear_em_sequencia()
	await ate(func() -> bool: return outro.vida.atual < antes, 1.5)
	conferir("a espada acerta e dói mais que um soco", outro.vida.atual == antes - Luta.golpes.espada_direita.dano, outro.vida.atual)
	_quem.luta.golpear_em_sequencia()
	await ate(func() -> bool: return _quem.luta._ultimo == "espada_esquerda", 1.5)
	conferir("o toque seguinte é o próximo golpe", _quem.luta._ultimo == "espada_esquerda", _quem.luta._ultimo)
	await esperar(1.5)
	_quem.luta.sair_da_guarda()
	_quem.tombo.derrubar()
	await esperar(0.3)
	conferir("quem cai larga a espada", _quem.carregador.item == null)
	await ate(func() -> bool: return not _quem.tombo.preso(), 8.0)
	var caneca := _novo("caneca", Vector3(-11, 0, -20))
	_quem.carregador.pegar(caneca, true)
	_quem.luta.alternar_guarda()
	conferir("com a caneca não se luta", not _quem.luta.em_guarda)
	_quem.carregador.soltar()
	_fora(caneca)
	_fora(espada)
	_fora(outro)


## Pelo teclado e pelo mouse, como o dono faz.
func _do_jogador() -> void:
	mundo.definir_jogador(_quem)
	await por(_quem, Vector3(-12, 0, -20), Vector3(-12, 0, 0))
	var graveto := _novo("graveto", Vector3(-12, 0, -19.4))
	await esperar(0.5)
	await teclar(KEY_E)
	await esperar(1.6)
	conferir("E pega o graveto", _quem.carregador.item == graveto)
	await teclar(KEY_F)
	await esperar(0.2)
	conferir("F, sem nada perto, usa o graveto", _quem.uso.ativo())
	await ate(func() -> bool: return not _quem.uso.ativo(), 4.0)
	await botao_do_mouse(Vector2(400, 300), true)
	await botao_do_mouse(Vector2(400, 300), false)
	conferir("o botão esquerdo também", _quem.uso.ativo())
	await ate(func() -> bool: return not _quem.uso.ativo(), 4.0)
	# progresso
	var id := mundo.id_de(graveto)
	conferir("o progresso guarda quem está com o graveto", int(_quem.guardar().carrega) == id)
	_quem.carregador.soltar()
	_quem.religar({"carrega": id}, mundo)
	conferir("e devolve à mão", _quem.carregador.na_mao() == graveto)
	var nova := Montagem.montar({"cabeca": "mulher_p5", "corpo": "mulher_p5"})
	nova.name = "Aparencia"
	_quem.vestir(nova)
	await esperar(0.3)
	conferir("trocar de aparência não tira da mão", nova.is_ancestor_of(graveto) and nova._dedos.fechada(".R") > 0.99)
	await teclar(KEY_E)
	await esperar(0.5)
	conferir("E larga", _quem.carregador.item == null)
	_fora(graveto)


## O morador faz o mesmo a pedido.
func _do_morador() -> void:
	mundo.definir_jogador(pessoa(1))
	var graveto := _novo("graveto", Vector3(-14, 0, -16))
	var outro := _novo("caneca", Vector3(-15, 0, -16)) # com dois por perto, a lista precisa pôr em ordem
	await por(_quem, Vector3(-12, 0, -20))
	var pedir := func(nomes: Array) -> void:
		var opcoes := Pedidos.para_pessoa(_quem, pessoa(1), _quem.cabeca.obedecer)
		for nome: String in nomes:
			var achada: Opcao = opcoes.filter(func(o: Opcao) -> bool: return o.nome == nome)[0]
			if achada.proximas.is_valid():
				opcoes = achada.proximas.call()
			else:
				achada.fazer.call()
	pedir.call(["Pegue...", "Graveto"])
	await ate(func() -> bool: return _quem.carregador.item == graveto, 20.0)
	await esperar(2.0)
	conferir("a pedido, o morador vai buscar o graveto e fica com ele", _quem.carregador.item == graveto, _quem.fala.text)
	mandar_seguir(_quem)
	await por(pessoa(1), _quem.global_position + Vector3(6, 0, 0))
	await esperar(4.0)
	conferir("anda por aí com ele", _quem.carregador.item == graveto and _quem.global_position.distance_to(pessoa(1).global_position) < 3.5)
	pedir.call(["Na mão...", "Use"])
	await ate(_quem.uso.ativo, 3.0)
	conferir("usa a pedido", _quem.uso.ativo())
	await esperar(3.0)
	pedir.call(["Na mão...", "Largue"])
	await esperar(0.5)
	conferir("e larga a pedido", _quem.carregador.item == null and graveto.dono == null)
	_quem.carregador.pegar(graveto, true)
	_quem.cabeca.obedecer(ordem_de_levar("X", "Y"))
	await ate(_quem.carregador.esta_carregando, 40.0)
	conferir("mandado levar caixas, larga o graveto antes", _quem.carregador.tipo_nas_maos() == "caixa" and graveto.dono == null, _quem.fala.text)
	_quem.cabeca.liberar()
	_fora(outro)
	_fora(graveto)


## Os bonecos em voxel não têm dedos: levam nos braços, como uma caixa.
func _sem_dedos() -> void:
	var boneco := pessoa(1)
	var graveto := _novo("graveto", boneco.global_position)
	boneco.carregador.pegar(graveto, true)
	conferir("sem dedos, leva nos braços", boneco.carregador.esta_carregando() and boneco.carregador.na_mao() == null)
	boneco.carregador.soltar()
	_fora(graveto)
