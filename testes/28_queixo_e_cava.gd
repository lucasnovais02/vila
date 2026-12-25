extends "res://testes/base.gd"
## A cabeça e o corpo se encontram sem degrau no pescoço. O queixo segue a cabeça inteiro, o corpo sem roupa não tem furo na nuca, e a cava da blusa sem manga fica no tronco quando o braço sobe.

const CABECAS: Array[String] = ["careca_homem", "careca_homem_2", "careca_homem_3", "careca_mulher", "careca_mulher_2", "careca_mulher_3", "cargo_pants_girl", "mulher_facetada", "mulher_p2", "rosto_mulher", "sunny_tail_girl"]
const CORPO := "mulher_sombra"
const SEM_ROUPA: Array[String] = ["homem_base", "homem_p3", "homem_p4", "homem_p5", "homem_p6", "homem_p7", "homem_p8", "homem_p12", "mulher_base", "mulher_detalhada", "mulher_facetada", "mulher_meshy", "mulher_meshy_2", "mulher_p2", "mulher_rodin", "mulher_sombra"]
## O cabelo dela passa pelo corte, e aqui não dá para separar do pescoço.
const DE_CABELO_NA_NUCA := "sunny_tail_girl"
const DE_REGATA := "cargo_pants_girl"
## Metros do meio do pescoço para a frente: daí em diante já é queixo.
const FRENTE_DO_PESCOCO := 0.08
## Metros que o queixo pode ficar atrás da ponta do nariz. O aperto do pescoço já puxou o do homem para 8 cm.
const QUEIXO_ATRAS := 0.06
## O contorno do corte, do encaixe.json (ou "pescoco", do modelo), e quanto cada lado pode se afastar dele. Com 4% já aparecia uma linha.
const ANEL := Vector2(0.036, 0.044)
const DEGRAU := 0.03


func testar() -> void:
	for nome in CABECAS:
		var cabeca := _malha({"cabeca": nome, "corpo": CORPO}, "cabeca")
		var meio := _lugar_do_osso(cabeca.skin, "Head")
		var dados := cabeca.mesh.surface_get_arrays(0)
		var pontos: PackedVector3Array = dados[Mesh.ARRAY_VERTEX]
		var menor := 1.0
		var nariz := -9.0
		var queixo := -9.0
		for i in pontos.size():
			var p := pontos[i] - meio
			if absf(p.x) < 0.012 and p.y > 0.0:
				if p.y > 0.05 and p.y < 0.12:
					nariz = maxf(nariz, p.z)
				elif p.y < 0.03:
					queixo = maxf(queixo, p.z)
			if p.z > FRENTE_DO_PESCOCO and absf(p.x) < 0.05 and p.y > 0.0 and p.y < 0.05:
				menor = minf(menor, _peso(cabeca, dados, i, "Head"))
		conferir("%s: o queixo segue a cabeça inteiro" % nome, menor > 0.95, menor)
		if nome.begins_with("careca"):
			conferir("%s: o queixo não recua" % nome, nariz - queixo < QUEIXO_ATRAS, nariz - queixo)
		cabeca.owner.free()
	for nome in CABECAS:
		if nome != DE_CABELO_NA_NUCA:
			_conferir_emenda(nome, "cabeca")
	for nome in SEM_ROUPA:
		_conferir_emenda(nome, "corpo")
		var nu := _malha({"cabeca": nome, "corpo": nome}, "corpo")
		var furo := _beirada_solta(nu)
		conferir("%s: a nuca não tem furo" % nome, furo < 0.005, furo)
		nu.owner.free()
	var npcs := Tabela.ler("res://dados_do_jogo/npcs.json")
	for npc: String in npcs:
		var pecas: Dictionary = npcs[npc].get("pecas", {})
		if pecas.has("cabeca") and pecas.has("corpo"):
			var medidas := [pecas.cabeca, pecas.corpo].map(func(n: String) -> Array: return Montagem.medidas_de(n).get("pescoco", []))
			conferir("%s: a cabeça e o corpo têm o mesmo pescoço" % npc, medidas[0] == medidas[1], medidas)
	var corpo := _malha({"cabeca": DE_REGATA, "corpo": DE_REGATA}, "corpo")
	var da_regata := corpo.mesh.surface_get_arrays(0)
	var cores: PackedColorArray = da_regata[Mesh.ARRAY_COLOR]
	var maior := 0.0
	for i in cores.size():
		if cores[i].g > 0.5:
			maior = maxf(maior, _peso(corpo, da_regata, i, "UpperArm.L") + _peso(corpo, da_regata, i, "UpperArm.R"))
	conferir("a regata não segue o braço", maior < 0.2, maior)
	corpo.owner.free()


## O pior ponto do contorno no corte. 1 é a medida certa.
func _conferir_emenda(nome: String, peca: String) -> void:
	var malha := _malha({"cabeca": nome, "corpo": nome if peca == "corpo" else CORPO}, peca)
	var meio := _lugar_do_osso(malha.skin, "Head")
	var medida: Array = Montagem.medidas_de(nome).get("pescoco", [ANEL.x, ANEL.y])
	var anel := Vector2(medida[0], medida[1])
	var pior := 0.0
	var achou := 0
	for p: Vector3 in malha.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		p -= meio
		var raio := (Vector2(p.x, p.z) / anel).length()
		if absf(p.y) < 0.001 and raio > 0.8 and raio < 1.3:
			achou += 1
			pior = maxf(pior, absf(raio - 1.0))
	conferir("%s: sem degrau no pescoço, lado %s" % [nome, peca], (achou > 5 or peca == "corpo") and pior < DEGRAU, [achou, pior])
	malha.owner.free()


func _malha(pecas: Dictionary, peca: String) -> MeshInstance3D:
	var pessoa := Montagem.montar(pecas)
	mundo.add_child(pessoa)
	var malha := pessoa.find_child(peca, true, false) as MeshInstance3D
	malha.owner = pessoa
	return malha


## Quantos metros de beirada só têm triângulo de um lado, em volta do pescoço e abaixo do corte dele.
func _beirada_solta(malha: MeshInstance3D) -> float:
	var dados := malha.mesh.surface_get_arrays(0)
	var pontos: PackedVector3Array = dados[Mesh.ARRAY_VERTEX]
	var cantos: PackedInt32Array = dados[Mesh.ARRAY_INDEX]
	var corte := _lugar_do_osso(malha.skin, "Head")
	var lados := {}
	for i in cantos.size():
		var a := pontos[cantos[i]]
		var b := pontos[cantos[i + 1 if i % 3 < 2 else i - 2]]
		lados[[a.snappedf(0.001), b.snappedf(0.001)]] = a.distance_to(b)
	var soma := 0.0
	for lado: Array in lados:
		var meio: Vector3 = (lado[0] + lado[1]) * 0.5 - corte
		if lado[0] != lado[1] and Vector2(meio.x, meio.z).length() < 0.12 and meio.y > -0.1 and meio.y < -0.003 and not lados.has([lado[1], lado[0]]):
			soma += lados[lado]
	return soma


## Onde o osso ficava no modelo de que a peça saiu.
func _lugar_do_osso(pele: Skin, osso: String) -> Vector3:
	for i in pele.get_bind_count():
		if pele.get_bind_name(i) == osso:
			return pele.get_bind_pose(i).affine_inverse().origin
	return Vector3.ZERO


func _peso(malha: MeshInstance3D, dados: Array, ponto: int, osso: String) -> float:
	var ossos: PackedInt32Array = dados[Mesh.ARRAY_BONES]
	var pesos: PackedFloat32Array = dados[Mesh.ARRAY_WEIGHTS]
	var soma := 0.0
	for k in range(ponto * 4, ponto * 4 + 4):
		if malha.skin.get_bind_name(ossos[k]) == osso:
			soma += pesos[k]
	return soma
