extends "res://testes/base.gd"
## Quem derruba e quem é derrubado se olham, do tombo até ficar em pé. E, correndo de mão dada, quem é levado vai atrás, com os braços quase esticados e sem torcer.

const LUGAR := Vector3(-20, 0, 20)
## Até quantos graus o rosto pode errar a cabeça do outro, na média de cada fase.
const OLHA := 20.0
## Entre as palmas, em metros. É o mesmo do teste 52.
const JUNTAS := 0.03
const PARES := [["npc44", "npc40"], ["npc44", "npc34"], ["npc34", "npc44"]]

var _a: Humano
var _b: Humano
## A cabeça de cada um: onde está e para onde o rosto aponta, no mundo.
var _cabecas := {}
var _erros := {}
## De mão dada: por pessoa, o ombro, o cotovelo, o pulso e a palma, e o quadro em que foram medidos.
var _bracos := {}
var _lado := 1.0
var _medidas := {}


func testar() -> void:
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"))
	Pessoas.npcs.merge(Tabela.ler("res://dados_do_jogo/npcs.json"))
	teclado(false)
	esvaziar(LUGAR, jogador)
	await _olhares()
	await _correr()


func _criar(npc: String, onde: Vector3) -> Humano:
	var quem := mundo.criar(npc, Transform3D(Basis.IDENTITY, onde)) as Humano
	mundo.adicionar(quem)
	quem.cabeca.definir_rotina("")
	var esqueleto := quem.aparencia.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	esqueleto.skeleton_updated.connect(_ver.bind(quem, esqueleto))
	return quem


func _tirar(quem: Humano) -> void:
	_cabecas.erase(quem)
	_bracos.erase(quem)
	mundo.retirar(quem)
	quem.queue_free()


# ---------- o olhar

func _olhares() -> void:
	_a = _criar("npc44", LUGAR)
	_b = _criar("npc40", LUGAR + Vector3(0, 0, 0.9))
	await esperar(1.0)
	await _derrubar("de frente", "chute", false, false)
	await _derrubar("os dois em guarda", "soco_forte", true, false)
	await _derrubar("pelas costas", "chute", false, true)
	var boneco := mundo.criar("boneco_de_treino", Transform3D(Basis.IDENTITY, LUGAR + Vector3(-1.5, 0, -0.5)))
	mundo.adicionar(boneco)
	await _derrubar("com um boneco de treino ao lado", "chute", false, false)
	mundo.retirar(boneco)
	boneco.queue_free()

	await por(_a, LUGAR, LUGAR + Vector3.BACK)
	await por(_b, LUGAR + Vector3(0, 0, 0.9), LUGAR)
	_b.vida.atual = 1
	_a.luta.golpear("chute")
	await esperar(2.5)
	conferir("quem morre não olha", _b.vida.morta() and _b.atencao.ponto == null, _b.atencao.ponto)
	await esperar(2.5)
	conferir("e quem matou não fica olhando para sempre", _a.atencao.ponto == null or (_a.atencao.ponto as Vector3).y > 1.0, _a.atencao.ponto)
	_tirar(_a)
	_tirar(_b)


func _derrubar(nome: String, golpe: String, os_dois: bool, pelas_costas: bool) -> void:
	for quem: Humano in [_a, _b]:
		quem.vida.atual = 10
		if quem.luta.em_guarda != (quem == _a or os_dois):
			quem.luta.alternar_guarda()
	await por(_a, LUGAR, LUGAR + Vector3.BACK)
	await por(_b, LUGAR + Vector3(0, 0, 0.9), LUGAR + Vector3.BACK * (3.0 if pelas_costas else 0.0))
	_a.luta.golpear(golpe)
	await ate(_b.tombo.no_chao, 2.0)
	conferir("%s: derruba" % nome, _b.tombo.no_chao())
	_erros.clear()
	await ate(func() -> bool: return not _b.tombo.no_chao(), 8.0)
	await esperar(2.0)
	for quem: String in ["quem derrubou", "quem caiu"]:
		for fase: String in ["caindo", "levantando", "em pé"]:
			var lista: Array = _erros.get([quem, fase], [0.0])
			var media: float = lista.reduce(func(soma: float, x: float) -> float: return soma + x) / lista.size()
			var certos := lista.filter(func(x: float) -> bool: return x < OLHA).size() * 100 / lista.size()
			print("MEDIDA %-32s %-14s %-10s erro médio %3.0f graus, pior %3.0f, olhando em %3d%% de %d quadros" % [nome, quem, fase, media, lista.max(), certos, lista.size()])
			if quem == "quem derrubou" or not pelas_costas: # de costas, ninguém torce o pescoço: só depois de se virar
				conferir("%s: %s olha, %s" % [nome, quem, fase], media < OLHA or fase == "caindo", media)


func _ver(quem: Humano, esqueleto: Skeleton3D) -> void:
	if not quem.is_inside_tree():
		return
	var osso := esqueleto.find_bone("Head")
	var girou := esqueleto.global_basis * esqueleto.get_bone_global_pose(osso).basis * esqueleto.get_bone_global_rest(osso).basis.inverse() * esqueleto.global_basis.inverse()
	_cabecas[quem] = [esqueleto.global_transform * esqueleto.get_bone_global_pose(osso).origin, (girou * quem.aparencia.global_basis.z).normalized()]
	_ver_o_braco(quem, esqueleto)
	if quem != _b or not _cabecas.has(_a) or not is_instance_valid(_b):
		return
	var fase := "em pé" if not _b.tombo.no_chao() else "caindo" if _b.tombo._passos.size() > 0 else "levantando"
	for par: Array in [["quem derrubou", _a, _b], ["quem caiu", _b, _a]]:
		var rumo: Vector3 = _cabecas[par[2]][0] - _cabecas[par[1]][0]
		_erros.get_or_add([par[0], fase], []).append(rad_to_deg((_cabecas[par[1]][1] as Vector3).angle_to(rumo)))


# ---------- correr de mão dada

func _correr() -> void:
	for par: Array in PARES:
		for lado: float in [1.0, -1.0] if par == PARES[0] else [1.0]:
			_lado = lado
			_a = _criar(par[0], LUGAR)
			_b = _criar(par[1], LUGAR + Vector3(lado * 0.5, 0, -0.6))
			await por(_a, LUGAR, LUGAR + Vector3(0, 0, 5))
			await por(_b, LUGAR + Vector3(lado * 0.5, 0, -0.6), LUGAR + Vector3(lado * 0.5, 0, 5))
			_b.get_node("Mao").interagir(_a)
			await esperar(0.6)
			var nome := "%s leva %s, %s" % [par[0], par[1], "esquerda" if lado > 0.0 else "direita"]
			await _trecho(nome, "andando", [Vector3.BACK], false, 2.0, false)
			await _trecho(nome, "correndo reto", [Vector3.BACK], true, 1.4, true)
			await _trecho(nome, "curva para dentro", [Vector3.RIGHT * lado], true, 1.2, true)
			await _trecho(nome, "curva para fora", [Vector3.BACK], true, 1.2, true)
			await _trecho(nome, "meia volta", [Vector3.FORWARD], true, 1.4, true)
			await _trecho(nome, "ziguezague", [Vector3.LEFT, Vector3.FORWARD, Vector3.LEFT, Vector3.FORWARD], true, 1.6, true)
			await _trecho(nome, "andando de novo", [Vector3.FORWARD], false, 2.0, false)
			conferir("%s: a mão não se solta" % nome, _a.carregador.de_mao_dada() == _b)
			_a.direcao = Vector3.ZERO
			_a.carregador.soltar_mao()
			await esperar(0.2)
			_tirar(_a)
			_tirar(_b)


func _trecho(nome: String, qual: String, rumos: Array, correndo: bool, segundos: float, esticado: bool) -> void:
	_medidas.clear()
	_a.correndo = correndo
	for rumo: Vector3 in rumos:
		_a.direcao = rumo
		await esperar(segundos / rumos.size())
	var m := _medidas
	if _a.carregador.de_mao_dada() == null:
		conferir("%s, %s: a mão não se solta" % [nome, qual], false, m.get("longe", [0.0])[-1])
		return
	print("MEDIDA %-34s %-18s longe %s m, corda %s, palmas %s cm, cotovelo de quem leva %s e de quem vai %s, giro do braço %s e %s, da mão %s e %s, mão ao corpo %s e %s cm" % [nome, qual, _faixa("longe", 1, true), _faixa("corda", 1, true), _faixa("palmas", 100),
			_faixa("cotovelo0"), _faixa("cotovelo1"), _faixa("braco0"), _faixa("braco1"), _faixa("mao0"), _faixa("mao1"), _faixa("corpo0", 100), _faixa("corpo1", 100)])
	conferir("%s, %s: as mãos se encontram" % [nome, qual], m.palmas.max() < JUNTAS, m.palmas.max())
	if esticado and qual != "meia volta":
		# depois de chegar ao lugar, e fora um quadro em cada dez: na curva o braço passa por outras posições
		var fim := func(chave: String, parte: float) -> float:
			var lista: Array = m[chave].slice(m[chave].size() / 2)
			lista.sort()
			return lista[int((lista.size() - 1) * parte)]
		conferir("%s, %s: ninguém fica colado" % [nome, qual], fim.call("longe", 0.1) > 0.75, fim.call("longe", 0.1))
		for i in 2:
			conferir("%s, %s: o braço de quem %s vai quase esticado" % [nome, qual, "leva" if i == 0 else "vai"], fim.call("cotovelo%d" % i, 0.1) > 135.0, fim.call("cotovelo%d" % i, 0.1))
			conferir("%s, %s: e sem torcer" % [nome, qual], fim.call("braco%d" % i, 0.9) < 60.0 and fim.call("mao%d" % i, 0.9) < 60.0, [fim.call("braco%d" % i, 0.9), fim.call("mao%d" % i, 0.9)])


## O menor, o do meio e o maior.
func _faixa(chave: String, vezes := 1.0, em_metros := false) -> String:
	var lista: Array = _medidas[chave].duplicate()
	lista.sort()
	var tres: Array = [lista[0], lista[lista.size() / 2], lista[-1]]
	return "/".join(tres.map(func(x: float) -> String: return "%.2f" % x if em_metros else "%.0f" % (x * vezes)))


func _ver_o_braco(quem: Humano, esqueleto: Skeleton3D) -> void:
	if quem != _a and quem != _b or quem.carregador.de_mao_dada() == null:
		return
	var lado := ".L" if (_lado > 0.0) == (quem == _a) else ".R"
	var solta := Braco.direcoes_soltas(esqueleto, lado)
	var mao := esqueleto.find_bone("Hand" + lado)
	var virou := (esqueleto.global_basis * esqueleto.get_bone_global_pose(mao).basis * esqueleto.get_bone_global_rest(mao).basis.inverse()).orthonormalized()
	var onde := {}
	for osso: String in ["UpperArm", "Forearm", "Hand", "Chest"]:
		onde[osso] = esqueleto.global_transform * esqueleto.get_bone_global_pose(esqueleto.find_bone(osso + ("" if osso == "Chest" else lado))).origin
	onde.palma = onde.Hand + virou * (solta.palma * quem.aparencia.grossura_da_mao() + solta.dedos * Braco.ATE_O_MEIO)
	onde.quadro = Engine.get_process_frames()
	onde.cotovelo = rad_to_deg((onde.UpperArm - onde.Forearm as Vector3).angle_to(onde.Hand - onde.Forearm))
	onde.braco = _torcao(esqueleto, "Chest", "UpperArm" + lado, "Forearm" + lado)
	onde.mao = _torcao(esqueleto, "UpperArm" + lado, "Hand" + lado, "Fingers" + lado)
	_bracos[quem] = onde
	if _bracos.has(_a) and _bracos.has(_b) and _bracos[_a].quadro == _bracos[_b].quadro:
		_guardar("longe", (_a.global_position - _b.global_position).slide(Vector3.UP).length())
		_guardar("corda", (_bracos[_a].UpperArm as Vector3).distance_to(_bracos[_b].UpperArm) / (Aperto.alcance(_a) + Aperto.alcance(_b)))
		_guardar("palmas", (_bracos[_a].palma as Vector3).distance_to(_bracos[_b].palma))
		for i in 2:
			var dele: Dictionary = _bracos[[_a, _b][i]]
			_guardar("cotovelo%d" % i, dele.cotovelo)
			_guardar("braco%d" % i, dele.braco)
			_guardar("mao%d" % i, dele.mao)
			_guardar("corpo%d" % i, (dele.palma - dele.Chest as Vector3).slide(Vector3.UP).length())


func _guardar(chave: String, valor: float) -> void:
	_medidas.get_or_add(chave, []).append(valor)


## Quantos graus o osso gira em torno dele mesmo, visto pelo outro, em relação ao repouso.
static func _torcao(esqueleto: Skeleton3D, base: String, osso: String, ponta: String) -> float:
	var giro := func(qual: String) -> Basis:
		var i := esqueleto.find_bone(qual)
		return esqueleto.get_bone_global_pose(i).basis.orthonormalized() * esqueleto.get_bone_global_rest(i).basis.orthonormalized().inverse()
	var visto := ((giro.call(base) as Basis).inverse() * (giro.call(osso) as Basis)).get_rotation_quaternion()
	var eixo := (esqueleto.get_bone_global_rest(esqueleto.find_bone(ponta)).origin - esqueleto.get_bone_global_rest(esqueleto.find_bone(osso)).origin).normalized()
	return absf(rad_to_deg(wrapf(2.0 * atan2(Vector3(visto.x, visto.y, visto.z).dot(eixo), visto.w), -PI, PI)))
