extends "res://testes/base.gd"
## A mão nova, da npc43 em diante: o punho fecha sem vão, com o polegar por cima dos dedos, a emenda no pulso não abre, e o pulso fica reto na guarda, na defesa, nos socos e com a arma.

const CORPOS: Array[String] = ["homem_p10", "homem_p12", "homem_p13"]
## Um corpo por pedaço no "rodar.mjs tudo".
const FATIAS := 3
const LUGAR := Vector3(-20, 0, 20)
const SOCOS := ["soco_curto", "direto", "gancho", "gancho_de_baixo", "soco_forte"]
const ARMAS := {"espada": "espada_direita", "graveto": "graveto"}
## Metros entre a ponta dos dedos e a palma, e entre o polegar e os dedos.
const VAO := 0.004
## O mesmo do teste 53, em metros.
const ENCOSTA := 0.04
## Graus além do limite da tabela.
const FOLGA := 1.0
## Até onde a emenda pode estar, a partir da junta do pulso, em metros.
const NO_PULSO := 0.06
## Graus que o dedo mínimo dobra a mais que o indicador, com a mão solta.
const DEDOS_DIFERENTES := 8.0

var _corpo: String
var _quem: Humano
var _esqueleto: Skeleton3D
## Do osso dos dedos até onde o golpe encosta, no melhor quadro, em metros.
var _longe := INF
## O pior ângulo entre a mão e o antebraço desde a última vez, em cada lado.
var _torto := {".L": 0.0, ".R": 0.0}


func testar() -> void:
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"))
	for corpo in da_fatia(CORPOS):
		_corpo = corpo
		await _testar_corpo()


func _testar_corpo() -> void:
	Pessoas.npcs["npc88"] = {"molde": "homem", "pecas": {"cabeca": "careca_homem_2", "corpo": _corpo}, "golpe_no_alvo": true}
	_quem = mundo.criar("npc88", Transform3D(Basis.IDENTITY, LUGAR)) as Humano
	mundo.adicionar(_quem)
	_quem.cabeca.definir_rotina("")
	_esqueleto = _quem.aparencia.find_children("*", "Skeleton3D", true, false)[0]
	_esqueleto.skeleton_updated.connect(_olhar)
	_emenda()
	await _dedos_soltos()
	await _pulso_reto()
	await _punho()
	await _com_arma()
	mundo.retirar(_quem)
	_quem.free()


func _olhar() -> void:
	for lado: String in _torto:
		var pontos: Array = ["Forearm", "Hand", "Fingers"].map(func(osso: String) -> Vector3: return _esqueleto.get_bone_global_pose(_esqueleto.find_bone(osso + lado)).origin)
		_torto[lado] = maxf(_torto[lado], rad_to_deg((pontos[1] - pontos[0]).angle_to(pontos[2] - pontos[1])))


func _punho_no_alvo(golpe: String) -> void:
	var investida := _quem.aparencia.investida()
	if investida != null and investida.encosta != Vector3.INF and _quem.luta.golpeando():
		_longe = minf(_longe, (_esqueleto.global_transform * _esqueleto.get_bone_global_pose(_esqueleto.find_bone(Luta.golpes[golpe].com)).origin).distance_to(investida.encosta))


func _conferir_pulso(nome: String, lado: String, pegada: String) -> void:
	var limite: float = Pegadas.encaixes[_corpo].pulso[pegada]
	print("MEDIDA %-28s pulso%s a %4.1f graus" % [nome, lado, _torto[lado]])
	conferir("%s: o pulso%s fica reto" % [nome, lado], _torto[lado] < limite + FOLGA, _torto[lado])


func _zerar() -> void:
	_torto = {".L": 0.0, ".R": 0.0}


func _pulso_reto() -> void:
	var alvo := mundo.criar("npc88", Transform3D(Basis.IDENTITY, LUGAR + Vector3(0, 0, 3))) as Humano
	mundo.adicionar(alvo)
	alvo.cabeca.definir_rotina("")
	for golpe: String in SOCOS:
		await por(alvo, LUGAR + Vector3(0, 0, Luta.golpes[golpe].distancia + 0.1), LUGAR)
		await por(_quem, LUGAR, alvo.global_position)
		alvo.vida.atual = Vida.TOTAL
		if not _quem.luta.em_guarda:
			_quem.luta.alternar_guarda()
		await esperar(0.5)
		_zerar()
		_longe = INF
		var olha := _punho_no_alvo.bind(golpe)
		_esqueleto.skeleton_updated.connect(olha)
		_quem.luta.golpear(golpe)
		await esperar(1.5)
		_esqueleto.skeleton_updated.disconnect(olha)
		conferir("%s: o punho encosta no alvo" % golpe, _longe < ENCOSTA, _longe)
		conferir("%s: acerta" % golpe, alvo.vida.atual < Vida.TOTAL)
		for lado: String in Braco.LADOS:
			_conferir_pulso(golpe, lado, "punho")
		await ate(func() -> bool: return not alvo.tombo.preso(), 9.0)
	mundo.retirar(alvo)
	alvo.free()
	_quem.luta.defender(true)
	await esperar(0.5)
	_zerar()
	await esperar(0.3)
	for lado: String in Braco.LADOS:
		_conferir_pulso("defendendo", lado, "punho")
	_quem.luta.defender(false)
	await esperar(0.5)


func _com_arma() -> void:
	for tipo: String in ARMAS:
		if _quem.luta.em_guarda:
			_quem.luta.alternar_guarda()
		await por(_quem, LUGAR, LUGAR + Vector3(0, 0, 3))
		var arma := mundo.criar(tipo, Transform3D(Basis.IDENTITY, LUGAR + Vector3.RIGHT)) as ObjetoDeMao
		mundo.adicionar(arma)
		_quem.carregador.pegar(arma, true)
		await esperar(0.5)
		_quem.luta.alternar_guarda()
		await esperar(0.8)
		_zerar()
		await andar(_quem, Vector3.BACK, 1.0)
		_conferir_pulso(tipo + " em guarda", ".R", tipo)
		_conferir_pulso(tipo + " em guarda", ".L", "punho")
		var ponta := arma.global_basis * arma.cabo.basis.y
		conferir("%s: a ponta vai para cima e para a frente" % tipo, ponta.y > 0.5 and ponta.dot(_quem.global_basis.z) > 0.3, ponta)
		_zerar()
		_quem.luta.golpear(ARMAS[tipo])
		await esperar(1.5)
		_conferir_pulso(ARMAS[tipo], ".R", tipo)
		_quem.carregador.soltar()
		mundo.retirar(arma)
		arma.free()


## Com a mão solta, o dedo mínimo dobra mais que o indicador, e as pontas se abrem. Só no corpo que tem três ossos em cada dedo.
func _dedos_soltos() -> void:
	if _esqueleto.find_bone("Indicador1.L") < 0:
		return
	await _esqueleto.skeleton_updated
	for lado: String in Braco.LADOS:
		var dobra: Array = Dedos.SOLTOS.map(func(dedo: String) -> float: return ["1", "2", "3"].map(_dobra_do_osso.bind(dedo, lado)).reduce(func(soma: float, graus: float) -> float: return soma + graus))
		print("MEDIDA solta%s: a dobra de cada dedo, em graus: %s" % [lado, dobra.map(func(graus: float) -> int: return roundi(graus))])
		conferir("mão solta%s: o mínimo dobra mais que o indicador" % lado, dobra[3] > dobra[0] + DEDOS_DIFERENTES, dobra)


func _dobra_do_osso(qual: String, dedo: String, lado: String) -> float:
	var osso := _esqueleto.find_bone(dedo + qual + lado)
	return rad_to_deg(_esqueleto.get_bone_pose_rotation(osso).angle_to(_esqueleto.get_bone_rest(osso).basis.get_rotation_quaternion()))


func _punho() -> void:
	await _esqueleto.skeleton_updated
	for lado: String in Braco.LADOS:
		var pele := _pele(lado)
		var ate_a_palma := _vao(pele["Unhas"], pele["Hand"] + pele["Thumb"])
		var ate_os_dedos := _vao(pele["PontaThumb"], pele["Fingers"] + pele["Pontas"])
		print("MEDIDA punho%s: dedos a %.1f mm da palma, polegar a %.1f mm dos dedos" % [lado, ate_a_palma * 1000.0, ate_os_dedos * 1000.0])
		# a face do punho é o que o golpe leva à pele de quem apanha: ver Investida
		var nos := _esqueleto.get_bone_global_pose(_esqueleto.find_bone("Fingers" + lado)).origin
		var rumo := (nos - _esqueleto.get_bone_global_pose(_esqueleto.find_bone("Hand" + lado)).origin).normalized()
		var face: float = (pele["Fingers"] + pele["Pontas"]).map(func(p: Vector3) -> float: return (p - nos).dot(rumo)).max()
		print("MEDIDA punho%s: face a %.1f mm dos nós" % [lado, face * 1000.0])
		conferir("punho%s: a face está onde a tabela diz" % lado, absf(face - Pegadas.encaixes[_corpo].punho.face) < VAO, face)
		conferir("punho%s: os dedos encostam na palma" % lado, ate_a_palma < VAO, ate_a_palma)
		conferir("punho%s: o polegar deita sobre os dedos" % lado, ate_os_dedos < VAO, ate_os_dedos)


func _vao(de: Array, ate_eles: Array) -> float:
	var menor := INF
	for a: Vector3 in de:
		for b: Vector3 in ate_eles:
			menor = minf(menor, a.distance_to(b))
	return menor


## Os pontos da pele desta mão, na pose de agora, pelo osso que manda em cada um.
func _pele(lado: String) -> Dictionary:
	var achados := {}
	for malha: MeshInstance3D in _malhas():
		for s in malha.mesh.get_surface_count():
			var dados := malha.mesh.surface_get_arrays(s)
			var pontos: PackedVector3Array = dados[Mesh.ARRAY_VERTEX]
			var pesos: PackedFloat32Array = dados[Mesh.ARRAY_WEIGHTS]
			var n := pesos.size() / pontos.size()
			for p in pontos.size():
				var lugar := Vector3.ZERO
				var manda := ""
				for i in range(p * n, p * n + n):
					var preso: int = dados[Mesh.ARRAY_BONES][i]
					var osso := _esqueleto.find_bone(malha.skin.get_bind_name(preso)) if malha.skin.get_bind_name(preso) != &"" else malha.skin.get_bind_bone(preso)
					lugar += _esqueleto.get_bone_global_pose(osso) * malha.skin.get_bind_pose(preso) * pontos[p] * pesos[i]
					if pesos[i] > 0.5:
						manda = _esqueleto.get_bone_name(osso)
				if manda.ends_with(lado):
					achados.get_or_add(Dedos.fileira_do(manda.trim_suffix(lado)), []).append(lugar)
	return achados


func _malhas() -> Array:
	return _quem.aparencia.find_children("*", "MeshInstance3D", true, false).filter(func(malha: MeshInstance3D) -> bool: return malha.skin != null and malha.is_visible_in_tree())


## Perto do pulso, cada aresta tem um triângulo de cada lado: nenhum buraco entre o braço e a mão.
func _emenda() -> void:
	for lado: String in Braco.LADOS:
		var osso := _esqueleto.find_bone("Hand" + lado)
		var perto := 0
		var abertas := {}
		for malha: MeshInstance3D in _malhas():
			var presa := range(malha.skin.get_bind_count()).filter(func(b: int) -> bool: return malha.skin.get_bind_name(b) == _esqueleto.get_bone_name(osso) or malha.skin.get_bind_bone(b) == osso)
			if presa.is_empty():
				continue
			var pulso: Vector3 = malha.skin.get_bind_pose(presa[0]).affine_inverse().origin
			var faces: PackedVector3Array = malha.mesh.get_faces()
			for f in range(0, faces.size(), 3):
				for k in 3:
					var a := faces[f + k]
					var b := faces[f + (k + 1) % 3]
					if a.distance_to(pulso) < NO_PULSO and b.distance_to(pulso) < NO_PULSO:
						var ida := [a.snappedf(0.0001), b.snappedf(0.0001)]
						if ida[0] != ida[1]:
							perto += 1
							ida.sort()
							abertas[ida] = abertas.get(ida, 0) + 1
		var soltas := abertas.values().filter(func(vezes: int) -> bool: return vezes == 1).size()
		conferir("a emenda do pulso%s não tem buraco" % lado, perto > 100 and soltas == 0, [perto, soltas])
