extends "res://testes/base.gd"
## Acha como cada corpo segura cada objeto de mão: onde o cabo fica na palma e quanto cada junta dobra, para encostar sem entrar. rodar.mjs grava o resultado em dados/encaixes.json.
##   node testes/rodar.mjs encaixar so=flor npc43   só este objeto, sem refazer os outros. "so=aberta" é a mão aberta
##   node testes/rodar.mjs encaixar npc34 npc39     os corpos dessas pessoas, com todos os objetos de dados/objetos_de_mao.json
## Corpo novo ou objeto novo: rodar de novo. Sem linha na tabela, valem os números de dados/pegadas.json.

## O cabo é visto em corte, e só o que está a até esta distância do meio dele, em metros: a caneca não é a alça.
const PERTO := 0.03
const CORTES := [-0.02, 0.0, 0.02]
const MANDA := 0.5
## As juntas a mais da mão nova encostam também, e assim ela dá a volta no cabo.
const DOS_DEDOS := ["Hand.R", "Fingers.R", "Pontas.R", "Unhas.R"]
const DO_POLEGAR := ["Thumb.R", "PontaThumb.R"]
const UNHAS := [20, 35, 50, 65]
## O que se tenta: graus de cada junta, e metros da junta do pulso até o cabo.
const DEDOS := [56, 64, 72, 80, 88, 96, 104, 112]
const PONTAS := [50, 60, 70, 80, 90, 100, 110]
const POLEGAR := [0, 10, 20, 30, 40, 50, 60, 70]
## Na mão nova o polegar gira em três eixos: os graus de cada um, e os da ponta dele.
const POLEGAR_NOVO := [[-30, -15, 0, 15, 30], [0, 25], [-40, -25, -10]]
const PONTA_DO_POLEGAR := [0, 25, 50, 75]
## Na pinça, o que se segura fica entre a ponta do polegar e as dos outros dedos, longe da palma. Só elas precisam encostar.
const NA_PINCA := {"dedos": [30, 40, 50, 60, 70, 80], "pontas": [20, 30, 40, 50, 60], "unhas": [10, 25, 40],
	"polegar": [[-30, -15, 0, 15, 30], [0, 25, 50], [-40, -20, 0, 20]], "ponta_do_polegar": [0, 20, 40],
	"meio": [0.07, 0.08, 0.09, 0.1, 0.11, 0.12, 0.13], "palma": [0.02, 0.026, 0.032, 0.038, 0.044, 0.05, 0.056]}
const PONTAS_DOS_DEDOS := ["Pontas.R", "Unhas.R", "Thumb.R", "PontaThumb.R"]
const MEIO := [0.06, 0.066, 0.072, 0.078, 0.084, 0.09, 0.096]
const PALMA := [0.0, 0.004, 0.008, 0.012, 0.016, 0.02, 0.024, 0.028, 0.032]
## Da mão aberta, os graus que se tentam em cada junta: para trás é negativo.
const ABERTOS := [-40, -30, -20, -10, 0, 10]
## A pele cede isto sem aparecer, em metros. O que passa pesa dez vezes mais que um vão. Dez graus longe da pegada comum pesam como um vão de 1 mm, para a mão fechar em volta, e não só apoiar por baixo.
const CEDE := 0.0015
const PESO_DE_ENTRAR := 10.0
const PESO_DO_GRAU := 0.0001

var _pessoa: Aparencia
var _esqueleto: Skeleton3D
var _juntas: Array
## Da mão direita: [o ponto, os ossos, os pesos, a parte].
var _pele: Array[Array] = []


func testar() -> void:
	var npcs: Dictionary = Tabela.ler("res://dados_do_jogo/npcs.json")
	var moldes: Dictionary = Tabela.ler("res://dados_do_jogo/moldes.json")
	var pedido := Array(OS.get_cmdline_user_args().slice(1))
	var so: Array = pedido.filter(func(p: String) -> bool: return p.begins_with("so=")).map(func(p: String) -> String: return p.trim_prefix("so="))
	for nome: String in pedido.filter(func(p: String) -> bool: return not p.begins_with("so=")):
		var pecas: Dictionary = moldes[npcs[nome].molde].get("pecas", {}).merged(npcs[nome].get("pecas", {}), true)
		_pessoa = Montagem.montar(pecas)
		root.add_child(_pessoa)
		await quadros()
		_pessoa.animacoes.stop(true)
		_esqueleto = _pessoa.find_children("*", "Skeleton3D", true, false)[0]
		_esqueleto.reset_bone_poses()
		_juntas = Dedos.juntas(_esqueleto, ".R")
		_ler_a_pele()
		var linha: Dictionary = Pegadas.encaixes.get(pecas.corpo, {}).duplicate() # o punho e o pulso são escolhidos à mão
		for tipo: String in Pegadas.objetos.keys().filter(func(t: String) -> bool: return so.is_empty() or t in so):
			linha[tipo] = _procurar(tipo)
			conferir("%s segura %s" % [nome, tipo], linha[tipo].entra < 5.0, linha[tipo])
			print("MEDIDA %s %s %s" % [nome, tipo, linha[tipo]])
			linha[tipo].erase("entra")
			linha[tipo].erase("falta")
		if so.is_empty() or "aberta" in so:
			linha.aberta = _abrir()
			conferir("%s encosta a mão aberta" % nome, linha.aberta.entra < 5.0, linha.aberta)
			print("MEDIDA %s mão aberta %s" % [nome, linha.aberta])
			linha.aberta.erase("entra")
		print("ENCAIXE %s" % JSON.stringify({pecas.corpo: linha}))
		_pessoa.free()


func _ler_a_pele() -> void:
	_pele.clear()
	for malha: MeshInstance3D in _pessoa.find_children("*", "MeshInstance3D", true, false):
		if malha.skin == null or not malha.is_visible_in_tree():
			continue
		for s in malha.mesh.get_surface_count():
			var dados := malha.mesh.surface_get_arrays(s)
			var pontos: PackedVector3Array = dados[Mesh.ARRAY_VERTEX]
			var n: int = dados[Mesh.ARRAY_WEIGHTS].size() / pontos.size()
			for p in pontos.size():
				var presos: Array[Array] = []
				var de_cada := {} # os dedos soltos contam como a fileira deles
				for i in range(p * n, p * n + n):
					var peso: float = dados[Mesh.ARRAY_WEIGHTS][i]
					if peso > 0.0:
						var b: int = dados[Mesh.ARRAY_BONES][i]
						var osso := _esqueleto.find_bone(malha.skin.get_bind_name(b)) if malha.skin.get_bind_name(b) != &"" else malha.skin.get_bind_bone(b)
						presos.append([osso, malha.skin.get_bind_pose(b) * pontos[p], peso])
						var nome := _esqueleto.get_bone_name(osso)
						var fileira := Dedos.fileira_do(nome.get_basename()) + "." + nome.get_extension()
						de_cada[fileira] = de_cada.get(fileira, 0.0) + peso
				for parte: String in de_cada:
					if de_cada[parte] > MANDA and parte in DOS_DEDOS + DO_POLEGAR:
						_pele.append([presos, parte])


## A pele de algumas partes, vista pelo ponto da mão, com as juntas dobradas assim.
func _dobrar(como: Dictionary, quais: Array) -> Array[Array]:
	Dedos.dobrar(_esqueleto, _juntas, Dedos.dobras(_juntas, {"dedos": 0.0, "pontas": 0.0, "polegar": 0.0}.merged(como, true)))
	var de_la := _na_mao().affine_inverse() * _esqueleto.global_transform
	var poses := {}
	var pontos: Array[Array] = []
	for v in _pele:
		if v[1] in quais:
			var lugar := Vector3.ZERO
			for preso: Array in v[0]:
				if not poses.has(preso[0]):
					poses[preso[0]] = de_la * _esqueleto.get_bone_global_pose(preso[0])
				lugar += poses[preso[0]] * (preso[1] as Vector3) * preso[2]
			pontos.append([lugar, v[1]])
	return pontos


func _na_mao() -> Transform3D:
	var ponto := _pessoa.ponto_da_mao()
	return _esqueleto.global_transform * _esqueleto.get_bone_global_pose(_esqueleto.find_bone("Hand.R")) * ponto.transform


func _procurar(tipo: String) -> Dictionary:
	var objeto := (load("res://cenas/objetos/%s.tscn" % tipo) as PackedScene).instantiate() as ObjetoDeMao
	root.add_child(objeto)
	var comum: Dictionary = Pegadas.objetos[tipo]
	var corte := _cortar(objeto)
	objeto.free()
	# do ponto da mão para o cabo, sem o lugar dele
	var deitado := Basis(Vector3.RIGHT, deg_to_rad(comum.inclina)).inverse()
	# o polegar não depende dos outros dedos: o melhor dele para cada lugar do cabo
	var do_polegar := {}
	var tenta := NA_PINCA if comum.get("so_as_pontas", false) else {"dedos": DEDOS, "pontas": PONTAS, "unhas": UNHAS, "polegar": POLEGAR_NOVO, "ponta_do_polegar": PONTA_DO_POLEGAR, "meio": MEIO, "palma": PALMA}
	for polegar in _polegares(tenta):
		var pele := _dobrar(polegar, DO_POLEGAR)
		for meio: float in tenta.meio:
			for palma: float in tenta.palma:
				var nota := _dar_nota(pele, corte, deitado, _centro(palma, meio, comum), comum)
				nota.nota += PESO_DO_GRAU * _graus_a_mais(polegar, comum.polegar)
				var onde := Vector2(palma, meio)
				if nota.nota < do_polegar.get(onde, {"nota": INF}).nota:
					do_polegar[onde] = nota.merged({"como": polegar})
	var melhor := {"nota": INF}
	for dedos: float in tenta.dedos:
		for pontas: float in tenta.pontas:
			for unhas: Dictionary in _unhas(tenta.unhas):
				var como := {"dedos": dedos, "pontas": pontas}.merged(unhas)
				var pele := _dobrar(como, DOS_DEDOS)
				for onde: Vector2 in do_polegar:
					var nota := _dar_nota(pele, corte, deitado, _centro(onde.x, onde.y, comum), comum)
					var com: Dictionary = do_polegar[onde]
					nota.nota += com.nota + PESO_DO_GRAU * (absf(dedos - comum.dedos) + absf(pontas - comum.pontas))
					if nota.nota < melhor.nota:
						melhor = {"nota": nota.nota, "palma": snappedf(onde.x, 0.001), "meio": snappedf(onde.y, 0.001),
								"entra": snappedf(maxf(nota.entra, com.entra) * 1000.0, 0.1), "falta": snappedf(maxf(nota.falta, com.falta) * 1000.0, 0.1)}.merged(como).merged(com.como)
	melhor.erase("nota")
	return melhor


func _unhas(graus_delas: Array) -> Array:
	return graus_delas.map(func(graus: float) -> Dictionary: return {"unhas": graus}) if _esqueleto.find_bone("Unhas.R") >= 0 else [{}]


## As posições do polegar que se tentam.
func _polegares(tenta: Dictionary) -> Array[Dictionary]:
	var todos: Array[Dictionary] = []
	if _esqueleto.find_bone("PontaThumb.R") < 0:
		for polegar: float in POLEGAR:
			todos.append({"polegar": polegar})
		return todos
	for x: float in tenta.polegar[0]:
		for y: float in tenta.polegar[1]:
			for z: float in tenta.polegar[2]:
				for ponta: float in tenta.ponta_do_polegar:
					todos.append({"polegar": [x, y, z], "ponta_do_polegar": ponta})
	return todos


## Quanto esta posição pesa: longe da pegada comum, ou, na mão nova, longe do repouso.
func _graus_a_mais(como: Dictionary, comum: float) -> float:
	if como.polegar is Array:
		return como.polegar.reduce(func(soma: float, v: float) -> float: return soma + absf(v), 0.0) / 2.0
	return absf(como.polegar - comum)


## A mão aberta contra uma face reta, como a da caixa: cada parte abre até encostar, e a palma fica onde a parte mais saliente toca.
func _abrir() -> Dictionary:
	var melhor := {"nota": INF}
	for dedos: float in ABERTOS:
		for pontas: float in ABERTOS:
			for polegar: float in ABERTOS:
				var perto := {}
				for v in _dobrar({"dedos": dedos, "pontas": pontas, "polegar": polegar}, DOS_DEDOS + DO_POLEGAR):
					perto[v[1]] = maxf(perto.get(v[1], -INF), (v[0] as Vector3).x) # +X sai da palma
				var face: float = perto.values().max()
				var vaos: float = perto.values().reduce(func(soma: float, x: float) -> float: return soma + face - x, 0.0)
				var nota := vaos + PESO_DO_GRAU * (absf(dedos) + absf(pontas) + absf(polegar))
				if nota < melhor.nota:
					melhor = {"nota": nota, "dedos": dedos, "pontas": pontas, "polegar": polegar, "palma": snappedf(Braco.ATE_A_PALMA + face - CEDE, 0.001), "entra": CEDE * 1000.0}
	melhor.erase("nota")
	return melhor


func _centro(palma: float, meio: float, comum: Dictionary) -> Vector3:
	return Vector3(comum.meia_grossura + palma - Braco.ATE_A_PALMA, 0, meio - Braco.ATE_O_MEIO)


## O contorno do cabo, visto pela ponta: os cantos, em volta do meio dele.
func _cortar(objeto: ObjetoDeMao) -> PackedVector2Array:
	var pontos := PackedVector2Array()
	for malha: MeshInstance3D in objeto.find_children("*", "MeshInstance3D", true, false):
		var do_cabo := objeto.cabo.global_transform.affine_inverse() * malha.global_transform
		var faces := malha.mesh.get_faces()
		for f in range(0, faces.size(), 3):
			for k in 3:
				var a := do_cabo * faces[f + k]
				var b := do_cabo * faces[f + (k + 1) % 3]
				for y: float in CORTES:
					if (a.y - y) * (b.y - y) < 0.0:
						var c := a.lerp(b, (y - a.y) / (b.y - a.y))
						if Vector2(c.x, c.z).length() < PERTO:
							pontos.append(Vector2(c.x, c.z))
	return Geometry2D.convex_hull(pontos)


func _dar_nota(pele: Array[Array], corte: PackedVector2Array, deitado: Basis, centro: Vector3, comum: Dictionary) -> Dictionary:
	var entra := 0.0
	var faltas := {}
	for v in pele:
		var p: Vector3 = deitado * ((v[0] as Vector3) - centro)
		var longe := _ate_o_corte(Vector2(p.x, p.z), corte)
		entra = maxf(entra, -longe)
		if not comum.get("so_as_pontas", false) or v[1] in PONTAS_DOS_DEDOS:
			faltas[v[1]] = minf(faltas.get(v[1], INF), maxf(longe, 0.0))
	var falta: float = faltas.values().max()
	return {"nota": PESO_DE_ENTRAR * maxf(0.0, entra - CEDE) + faltas.values().reduce(func(soma: float, f: float) -> float: return soma + f, 0.0), "entra": entra, "falta": falta}


## Negativa do lado de dentro.
func _ate_o_corte(p: Vector2, corte: PackedVector2Array) -> float:
	var fora := -INF
	for i in corte.size() - 1:
		var aresta := corte[i + 1] - corte[i]
		fora = maxf(fora, (p - corte[i]).dot(Vector2(aresta.y, -aresta.x).normalized()))
	return fora
