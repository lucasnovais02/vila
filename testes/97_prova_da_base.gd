extends "res://testes/base.gd"
## A prova da base: a pessoa mais nova segura cada coisa das tabelas em cada estado do corpo, e se mede em todos os quadros se a mão larga, se o objeto entra no corpo ou no chão, se o joelho vira e se algo dá um salto.
## Objeto novo entra sozinho. Estado novo é uma linha em _estados. Outras pessoas, ou só alguns objetos: node testes/rodar.mjs 97 npc49 npc50 espada
## No fim, estraga de propósito cada coisa que mede, para provar que a medida acusa.

const FATIAS := 4
const LUGAR := Vector3(-20, 0, 20)
const NADA := "nada"
## Os limites. Em metros, menos o do salto, em m/s.
const LIMITES := {"mao": 0.015, "corpo": 0.005, "chao": 0.0, "joelho": 0.03, "salto": 18.0, "pe": 0.06}
## Defeitos que esperam outra tarefa do pendencias.md: [objeto, estado, medida, até quanto]. Saem na grade em letra minúscula. Consertou, tirar daqui.
const SABIDOS := [
	["enxada", "usando", "corpo", 0.1], # 193: na capina por poses, a ponta de trás do cabo passa pelo peito
]
## O que sai na grade quando cada medida falha.
const LETRAS := {"mao": "M", "corpo": "C", "chao": "G", "joelho": "J", "salto": "S", "pe": "P"}
const DIZ := {"mao": "a mão larga", "corpo": "entra no corpo", "chao": "entra no chão", "joelho": "joelho para trás", "salto": "salta", "pe": "o pé entra no chão"}
## Grossura do corpo, em metros: [de que osso, até qual, raio]. Menor que a pele: roçar não conta.
const CORPO := [["Hips", "Neck", 0.09], ["Head", "Head", 0.09], ["Thigh.L", "Shin.L", 0.05], ["Thigh.R", "Shin.R", 0.05], ["Shin.L", "Foot.L", 0.03], ["Shin.R", "Foot.R", 0.03]]
const MEIO_DA_CABECA := 0.12
const PONTOS := 16
const SALTAM: Array[String] = ["Head", "Hand.L", "Hand.R", "Foot.L", "Foot.R"]

var _quem: Humano
var _item: ObjetoDeMao
var _esqueleto: Skeleton3D
var _banco: Node3D
var _pior := {}
var _onde := {}
var _quadros := 0
var _antes := {}
var _olhando := false
## O miolo do objeto, de ponta a ponta.
var _linha: Array[Vector3] = []
## Recebe onde o objeto está e devolve quanto tirá-lo do lugar, para provar que as medidas acusam. Chamada dentro da medida: fora dela, os ossos estão sem os ajustes do braço.
var _estrago := Callable()


func testar() -> void:
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"))
	var do_jogo := Tabela.ler("res://dados_do_jogo/npcs.json")
	Pessoas.npcs.merge(do_jogo)
	var nomes: Array = Array(OS.get_cmdline_user_args()).filter(func(p: String) -> bool: return do_jogo.has(p))
	for nome: String in nomes if not nomes.is_empty() else [do_jogo.keys()[-1]]:
		await _provar(nome)


func _provar(nome: String) -> void:
	_quem = mundo.criar(nome, Transform3D(Basis.IDENTITY, LUGAR)) as Humano
	mundo.adicionar(_quem)
	_quem.cabeca.definir_rotina("")
	_esqueleto = _quem.aparencia.find_children("*", "Skeleton3D", true, false)[0]
	_esqueleto.skeleton_updated.connect(_olhar)
	_banco = mundo.criar("banco", Transform3D(Basis.IDENTITY, LUGAR + Vector3(0, 0, -6)))
	mundo.adicionar(_banco)
	var estados := _estados()
	print("MEDIDA %s: . certo, %s" % [nome, ", ".join(DIZ.keys().map(func(m: String) -> String: return "%s %s" % [LETRAS[m], DIZ[m]]))])
	print("MEDIDA %-10s %s" % ["", " ".join(estados.keys().map(func(e: String) -> String: return e.left(9).rpad(9)))])
	var pedidos := Array(OS.get_cmdline_user_args()).filter(func(p: String) -> bool: return p == NADA or Pegadas.objetos.has(p))
	for tipo: String in da_fatia(pedidos if not pedidos.is_empty() else [NADA] + Pegadas.objetos.keys()):
		await _segurar(tipo)
		var linha := []
		for estado: String in estados:
			await _preparar(tipo)
			await _medir(estados[estado])
			var ruins := LIMITES.keys().filter(func(m: String) -> bool: return _pior[m] > LIMITES[m])
			var novos := ruins.filter(func(m: String) -> bool: return not _sabido(tipo, estado, m))
			linha.append("".join(ruins.map(func(m: String) -> String: return LETRAS[m] if m in novos else LETRAS[m].to_lower())).rpad(9) if not ruins.is_empty() else ".".rpad(9))
			conferir("%s, %s, %s" % [nome, tipo, estado], novos.is_empty() and _quadros > 20,
					", ".join(ruins.map(func(m: String) -> String: return "%s: %.3f %s" % [DIZ[m], _pior[m], _onde.get(m, "")])))
		print("MEDIDA %-10s %s" % [tipo, " ".join(linha)])
	if primeira_fatia():
		await _acusa()
	_esqueleto.skeleton_updated.disconnect(_olhar)
	await _guardar_o_item()
	for item: Node3D in [_quem, _banco]:
		mundo.retirar(item)
		item.queue_free()


func _sabido(tipo: String, estado: String, medida: String) -> bool:
	return SABIDOS.any(func(s: Array) -> bool: return s.slice(0, 3) == [tipo, estado, medida] and _pior[medida] < s[3])


## Cada estado do corpo, e as entradas e saídas dele: os defeitos moram na passagem.
func _estados() -> Dictionary:
	return {
		"parada": func() -> void: await esperar(0.8),
		"andando": func() -> void:
			await andar(_quem, Vector3.BACK, 1.3)
			await esperar(0.8),
		"correndo": func() -> void:
			await andar(_quem, Vector3.BACK, 1.3, true)
			await esperar(0.9),
		"curvas": func() -> void:
			for rumo: Vector3 in [Vector3.BACK, Vector3.RIGHT, Vector3.LEFT, Vector3.FORWARD]:
				await andar(_quem, rumo, 0.5, rumo.z != 0.0)
			await esperar(0.6),
		"virando": func() -> void:
			for graus: float in [90.0, -175.0]:
				_quem.passo.fixar_giro(_quem.rotation.y + deg_to_rad(graus))
				await esperar(1.2),
		"de_lado": func() -> void:
			_quem.encarar(_quem.global_position + Vector3.BACK * 50.0)
			for rumo: Vector3 in [Vector3.RIGHT, Vector3.FORWARD, Vector3.LEFT]:
				await andar(_quem, rumo, 0.7)
			_quem.parar_de_encarar()
			await esperar(0.4),
		"agachada": func() -> void:
			_quem.agachar()
			await esperar(0.9)
			await andar(_quem, Vector3.BACK, 0.9)
			_quem.em_pe()
			await esperar(1.1),
		"sentada": func() -> void:
			_quem.ocupacao.ocupar(_banco.find_children("*", "Assento", true, false)[0])
			await esperar(2.0)
			_quem.ocupacao.deixar()
			await esperar(1.6),
		"pulo": func() -> void:
			_quem.pular()
			await esperar(1.4),
		"pulo_and": func() -> void:
			_quem.direcao = Vector3.BACK
			await esperar(0.7)
			_quem.pular()
			await esperar(1.3)
			_quem.direcao = Vector3.ZERO
			await esperar(0.6),
		"pulo_corr": func() -> void:
			_quem.direcao = Vector3.BACK
			_quem.correndo = true
			await esperar(0.8)
			_quem.pular()
			await esperar(1.3)
			_quem.direcao = Vector3.ZERO
			_quem.correndo = false
			await esperar(0.8),
		"guarda": func() -> void:
			_quem.luta.alternar_guarda()
			await esperar(0.7)
			await andar(_quem, Vector3.BACK, 0.6)
			_quem.luta.sair_da_guarda()
			await esperar(0.6),
		"gesto": func() -> void:
			_quem.gesticular("acenar")
			await esperar(1.6),
		"usando": func() -> void:
			if _item != null:
				_quem.uso.usar()
			await ate(func() -> bool: return not _quem.uso.ativo(), 6.0)
			await esperar(0.7),
	}


# ---------- pôr no lugar

func _segurar(tipo: String) -> void:
	await _guardar_o_item()
	if tipo == NADA:
		return
	_item = mundo.criar(tipo, Transform3D(Basis.IDENTITY, LUGAR)) as ObjetoDeMao
	mundo.adicionar(_item)
	_linha = miolo(_item)


func _guardar_o_item() -> void:
	if _item == null:
		return
	_quem.carregador.soltar()
	await esperar(0.2)
	mundo.retirar(_item)
	_item.queue_free()
	_item = null


## De volta ao começo, livre e com o objeto na mão, mesmo que o estado de antes o tenha derrubado.
func _preparar(_tipo: String) -> void:
	_quem.luta.sair_da_guarda()
	_quem.parar_de_encarar()
	await por(_quem, LUGAR if _quem.global_position.distance_to(LUGAR) > 0.5 else _quem.global_position, LUGAR + Vector3.BACK * 50.0)
	if _item != null and _quem.carregador.item != _item:
		_quem.carregador.pegar(_item, true)
	await esperar(0.6)


func _medir(fazer: Callable) -> void:
	_pior = {}
	_onde = {}
	for medida: String in LIMITES:
		_pior[medida] = -INF
	_quadros = 0
	_antes.clear()
	_olhando = true
	await fazer.call()
	_olhando = false


# ---------- medir

func _ver(medida: String, quanto: float, onde: String) -> void:
	if quanto > _pior[medida]:
		_pior[medida] = quanto
		_onde[medida] = "(%s, quadro %d, %s)" % [onde, _quadros, _quem.animador.acao]


func _osso(nome: String) -> Transform3D:
	return _esqueleto.global_transform * _esqueleto.get_bone_global_pose(_esqueleto.find_bone(nome))


func _olhar() -> void:
	if not _olhando:
		return
	_quadros += 1
	var frente := frente_do_quadril(_esqueleto)
	for lado: String in Braco.LADOS:
		_ver("joelho", joelho_ao_contrario(_osso("Thigh" + lado).origin, _osso("Shin" + lado).origin, _osso("Foot" + lado).origin, frente), lado)
		_ver("pe", _quem.global_position.y - _osso("Toe" + lado).origin.y, lado)
	var corpo := _quem.global_transform
	for osso in SALTAM if not _quem.uso.do_corpo_todo() else []: # um golpe é rápido mesmo
		var agora := corpo.affine_inverse() * _osso(osso).origin
		if _antes.has(osso):
			_ver("salto", agora.distance_to(_antes[osso]) * Engine.physics_ticks_per_second, osso)
		_antes[osso] = agora
	if _item != null and _quem.carregador.na_mao() == _item:
		_o_objeto()


## Onde o objeto está nesta pose: o nó preso ao osso só chega lá depois.
func _o_objeto() -> void:
	var ali := _osso("Hand.R") * _quem.aparencia.ponto_da_mao().transform * _item.transform
	if _estrago.is_valid():
		ali.origin += _estrago.call(ali)
	_na_mao(".R", ali * _item.cabo.transform)
	if _quem.aparencia._empunhadura._peso_da_esquerda == 1.0:
		_na_mao(".L", ali * _item.segundo_cabo.transform)
	for i in PONTOS + 1:
		var ponto := ali * _linha[0].lerp(_linha[1], i / float(PONTOS))
		_ver("chao", _quem.global_position.y - ponto.y, "ponto %d" % i)
		for parte: Array in CORPO:
			var de := _osso(parte[0]).origin
			var ate_la := _osso(parte[1]).origin
			if parte[0] == "Head":
				de += Vector3.UP * MEIO_DA_CABECA
				ate_la = de + Vector3.UP * 0.01
			_ver("corpo", parte[2] - ponto.distance_to(Geometry3D.get_closest_point_to_segment(ponto, de, ate_la)), parte[0])


func _na_mao(lado: String, cabo: Transform3D) -> void:
	var mao := _osso("Hand" + lado)
	var solta := Braco.direcoes_soltas(_esqueleto, lado)
	var giro := mao.basis.orthonormalized() * _esqueleto.get_bone_global_rest(_esqueleto.find_bone("Hand" + lado)).basis.orthonormalized().inverse()
	var ate_la := _item.ate_o_cabo(_quem.aparencia)
	var daqui: Vector3 = cabo.affine_inverse() * (mao.origin + giro * (solta.dedos * (Braco.ATE_O_MEIO + ate_la.z) + solta.palma * (Braco.ATE_A_PALMA + ate_la.x)))
	_ver("mao", Vector2(daqui.x, daqui.z).length(), lado)


# ---------- a prova da prova

func _acusa() -> void:
	await _segurar("graveto")
	for medida: String in ["mao", "chao", "corpo"]:
		await _preparar("graveto")
		_estrago = {
			"mao": func(_ali: Transform3D) -> Vector3: return Vector3(0.04, 0, 0.04),
			"chao": func(_ali: Transform3D) -> Vector3: return Vector3.DOWN * 1.2,
			"corpo": func(ali: Transform3D) -> Vector3: return _osso("Spine").origin - ali * _linha[0].lerp(_linha[1], 0.5),
		}[medida]
		await _medir(func() -> void: await esperar(0.4))
		_estrago = Callable()
		conferir("a prova acusa quando %s" % DIZ[medida], _pior[medida] > LIMITES[medida], _pior)
	await _preparar("graveto")
	await _medir(func() -> void:
		await esperar(0.2)
		_quem.animador.ficar_ja("agachado")
		await esperar(0.2))
	conferir("a prova acusa quando algo salta", _pior.salto > LIMITES.salto, _pior)
	var coxa := Vector3(0, 1, 0)
	conferir("a prova acusa o joelho para trás", joelho_ao_contrario(coxa, Vector3(0, 0.5, -0.1), Vector3.ZERO, Vector3.BACK) > LIMITES.joelho)
