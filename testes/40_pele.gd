extends "res://testes/base.gd"
## Mede a pele dos corpos padrão, e não só os ossos, em todos os movimentos: onde ela dobra, esmaga, estica ou entra no chão.
## Lista os movimentos do pior para o melhor, e as juntas que mais erram. Tarefa 105, passo 1.

## Os corpos medidos, com a cabeça que usam. mulher_p2 é a npc26; mulher_p3, a npc30, com o ombro firme do dar_esqueleto.mjs;
## mulher_p4, a npc31, com ombro_acompanha e pele_no_chao do animar_pecas.mjs. "chao": quantos movimentos põem a pele abaixo do chão;
## os de subir (fora_do_chao, com o pé no degrau abaixo do corpo) e os com no_chao (pular, pousar), em que o jogo levanta a pessoa, podem.
## mulher_p5 e homem_p4, a npc34 e a npc35, com axila do dar_esqueleto.mjs e punho do animar_pecas.mjs.
## homem_p6, a npc37, com torcao_do_braco do animar_pecas.mjs e o pouso leve.
## homem_p7 e homem_p8, a npc38 e a npc39, com o parado próprio (em_pe) e, a segunda, o andar próprio.
## homem_p2, a npc32: o homem padrão, com as mesmas regras da mulher_p4. O "ombro" baixo com o braço para cima é defeito real: tarefa 108.
## Limites: os números de hoje, para nada piorar. Baixar "ruins" e subir "volume" e "ombro" a cada melhoria.
## "ruins" soma todos os movimentos: acrescentar um movimento sobe o número. Antes de subir o limite, conferir que a soma dos antigos não mudou.
const CORPOS := {
	"mulher_p2": {"cabeca": "careca_mulher", "ruins": 766, "volume": 0.04, "ombro": 0.01, "chao": 13},
	"mulher_p3": {"cabeca": "careca_mulher", "ruins": 1018, "volume": 0.04, "ombro": 0.03, "chao": 13},
	"mulher_p4": {"cabeca": "careca_mulher", "ruins": 1123, "volume": 0.02, "ombro": 0.03, "chao": 6},
	"homem_p2": {"cabeca": "homem_p2", "ruins": 883, "volume": 0.01, "ombro": 0.09, "chao": 3},
	"homem_p3": {"cabeca": "careca_homem", "ruins": 2196, "volume": 0.02, "ombro": 0.14, "chao": 4},
	"mulher_p5": {"cabeca": "careca_mulher", "ruins": 1071, "volume": 0.02, "ombro": 0.28, "chao": 6, "cruza": true},
	"homem_p4": {"cabeca": "careca_homem", "ruins": 2787, "volume": 0.02, "ombro": 0.38, "chao": 4},
	"homem_p5": {"cabeca": "careca_homem", "ruins": 2675, "volume": 0.05, "ombro": 0.38, "chao": 4},
	"homem_p6": {"cabeca": "careca_homem", "ruins": 2587, "volume": 0.03, "ombro": 0.38, "chao": 6},
	"homem_p7": {"cabeca": "careca_homem", "ruins": 2610, "volume": 0.03, "ombro": 0.38, "chao": 6},
	"homem_p8": {"cabeca": "careca_homem_2", "ruins": 2610, "volume": 0.03, "ombro": 0.38, "chao": 6, "cruza": true},
}
## Ossos do ombro: a pele deles, no primeiro trecho do braço, é medida contra o osso do braço.
const OMBRO: Array[String] = ["Clavicle", "Ombro", "UpperArm"]
## Movimentos em que o ombro dos corpos sem "braco_cruza" (modelos.json) já se sabe ruim. Ficam fora só do limite do ombro.
const OMBRO_RUIM: Array[String] = ["espada_esquerda"]
const TRECHO_DO_OMBRO := 0.4
## Quadros medidos em cada movimento.
const QUADROS := 12
## Um triângulo com menos que esta parte da área de repouso está esmagado; com mais que a outra, esticado.
const ESMAGADO := 0.3
const ESTICADO := 3.0
## A pele murcha quando chega a menos que esta parte da distância ao osso que tinha em repouso.
const MURCHO := 0.5
## Pele mais perto do osso que isto, em metros, não conta: o miolo da junta.
const MIOLO := 0.01
## Para o chão, um ponto a cada tantos basta.
const AMOSTRA := 3
## Triângulo menor que isto, em m² (1 cm²), não aparece na câmera do jogo e não conta. As dobras do pano da cueca do homem_p2,
## que se desdobram quando a perna sobe, davam milhares de "estica" sem nada visível.
const MENOR_QUE_SE_VE := 0.0001
## Peso mínimo para um osso contar na junta.
const PESO_MINIMO := 0.05
## Metros abaixo do chão que já contam como afundar.
const FUNDO := 0.03
## Ossos da mão: medidos à parte, porque os dedos são pequenos e fecham no punho, e abafariam o resto.
const MAOS: Array[String] = ["Hand", "Fingers", "Thumb", "Pontas"]
## Quantos movimentos a lista mostra.
const MOSTRAR := 20

var _esqueleto: Skeleton3D


func testar() -> void:
	for corpo: String in CORPOS:
		await _medir_corpo(corpo, CORPOS[corpo])


func _medir_corpo(corpo: String, limite: Dictionary) -> void:
	var pessoa := Montagem.montar({"corpo": corpo, "cabeca": limite.cabeca})
	mundo.add_child(pessoa)
	await process_frame
	_esqueleto = pessoa.find_children("*", "Skeleton3D", true, false)[0]
	var malhas: Array[Dictionary] = []
	for malha: MeshInstance3D in pessoa.find_children("*", "MeshInstance3D", true, false):
		if malha.skin != null and malha.mesh != null:
			malhas.append(_preparar(malha))
	var tocador := pessoa.animacoes
	var lista: Array[Dictionary] = []
	var juntas := {}
	for animacao in tocador.get_animation_list():
		var pior := {"nome": animacao, "dobra": 0, "esmaga": 0, "estica": 0, "murcha": 0, "maos": 0, "chao": 9.0, "no_chao": "", "osso": "", "quadro": 0.0, "volume": 9.0, "onde": "", "ombro": 9.0}
		tocador.play(animacao, 0.0)
		var duracao := tocador.get_animation(animacao).length
		for q in QUADROS:
			var tempo := duracao * q / float(QUADROS)
			tocador.seek(tempo, true)
			var agora := _medir_tudo(pessoa, malhas)
			if agora.chao < pior.chao:
				pior.chao = agora.chao
				pior.no_chao = agora.no_chao
			pior.maos = maxi(pior.maos, agora.maos)
			pior.ombro = minf(pior.ombro, agora.ombro)
			if agora.volume < pior.volume:
				pior.volume = agora.volume
				pior.onde = agora.onde
			if _nota(agora) > _nota(pior):
				pior.dobra = agora.dobra
				pior.esmaga = agora.esmaga
				pior.estica = agora.estica
				pior.murcha = agora.murcha
				pior.quadro = tempo
				pior.osso = _mais_comum(agora.ossos)
			for osso: String in agora.ossos:
				juntas[osso] = juntas.get(osso, 0) + agora.ossos[osso]
		lista.append(pior)
	lista.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return _nota(a) > _nota(b))
	var total := 0
	for item in lista:
		total += _nota(item)
	var maos := 0
	for item in lista:
		maos += item.maos
	print("MEDIDA ===== %s" % corpo)
	print("MEDIDA pele do corpo, sem as mãos: %d triângulos e pontos ruins no pior quadro de cada movimento, somando os %d movimentos. Nas mãos: %d" % [total, lista.size(), maos])
	for item in lista.slice(0, MOSTRAR):
		print("MEDIDA   %-22s dobra %3d  esmaga %3d  estica %3d  murcha %3d  chão %+.2f m  em %.2f s, mais em %s" % [item.nome, item.dobra, item.esmaga, item.estica, item.murcha, item.chao, item.quadro, item.osso])
	var afundam := lista.filter(func(item: Dictionary) -> bool: return item.chao < -FUNDO)
	print("MEDIDA chão: %d movimentos põem a pele abaixo do chão: %s" % [afundam.size(), ", ".join(afundam.map(func(item: Dictionary) -> String: return "%s %+.2f %s" % [item.nome, item.chao, item.no_chao]))])
	var murchos := lista.duplicate()
	murchos.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.volume < b.volume)
	print("MEDIDA volume: o ponto da pele que mais se aproxima do osso, em parte da distância de repouso. Parada fica perto de 0,8")
	for item in murchos.slice(0, MOSTRAR / 2):
		print("MEDIDA   %-22s %.2f em %s" % [item.nome, item.volume, item.onde])
	var ombros := lista.duplicate()
	ombros.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.ombro < b.ombro)
	print("MEDIDA ombro, no mesmo jeito: %s" % ", ".join(ombros.slice(0, 8).map(func(item: Dictionary) -> String: return "%s %.2f" % [item.nome, item.ombro])))
	var ordem := juntas.keys()
	ordem.sort_custom(func(a: String, b: String) -> bool: return juntas[a] > juntas[b])
	print("MEDIDA juntas que mais erram, somando todos os quadros: %s" % ", ".join(ordem.slice(0, 8).map(func(osso: String) -> String: return "%s %d" % [osso, juntas[osso]])))
	tocador.play(pessoa.animacao("parado"), 0.0)
	tocador.seek(0.0, true)
	var repouso := _medir_tudo(pessoa, malhas)
	conferir("%s: a pele do corpo não piora" % corpo, total <= limite.ruins, total)
	conferir("%s: nenhum ponto da pele chega mais perto do osso que hoje" % corpo, murchos[0].volume >= limite.volume - 0.005, murchos[0].volume)
	conferir("%s: a pele não entra no chão em mais movimentos que hoje" % corpo, afundam.size() <= limite.chao, afundam.size())
	var do_limite: Dictionary = ombros.filter(func(item: Dictionary) -> bool: return limite.get("cruza", false) or item.nome not in OMBRO_RUIM)[0]
	conferir("%s: nem no ombro" % corpo, do_limite.ombro >= limite.ombro - 0.005, "%s %.3f" % [do_limite.nome, do_limite.ombro])
	conferir("%s: parada, a pele não murcha" % corpo, repouso.volume > MURCHO, repouso.volume)
	conferir("%s: parada, o pé está no chão" % corpo, absf(repouso.chao) < FUNDO, repouso.chao)
	pessoa.free()


func _nota(item: Dictionary) -> int:
	return item.dobra + item.esmaga + item.estica + item.murcha


func _mais_comum(contagem: Dictionary) -> String:
	var melhor := ""
	for osso: String in contagem:
		if melhor == "" or contagem[osso] > contagem[melhor]:
			melhor = osso
	return melhor


func _medir_tudo(pessoa: Node3D, malhas: Array[Dictionary]) -> Dictionary:
	var agora := {"dobra": 0, "esmaga": 0, "estica": 0, "murcha": 0, "maos": 0, "chao": 9.0, "no_chao": "", "ossos": {}, "volume": 9.0, "onde": "", "ombro": 9.0}
	for m in malhas:
		_medir(pessoa, m, agora)
	return agora


## Guarda, de cada triângulo de junta, a área e a direção em repouso e o osso que mais manda nele,
## e os pontos que precisam ser calculados: os das juntas e um a cada AMOSTRA, para o chão.
func _preparar(malha: MeshInstance3D) -> Dictionary:
	var triangulos: Array[Dictionary] = []
	var superficies: Array[Dictionary] = []
	for s in malha.mesh.get_surface_count():
		var dados := malha.mesh.surface_get_arrays(s)
		var pontos: PackedVector3Array = dados[Mesh.ARRAY_VERTEX]
		var ossos: PackedInt32Array = dados[Mesh.ARRAY_BONES]
		var pesos: PackedFloat32Array = dados[Mesh.ARRAY_WEIGHTS]
		var indices: PackedInt32Array = dados[Mesh.ARRAY_INDEX]
		var por_ponto := ossos.size() / pontos.size()
		var usar := {}
		for p in range(0, pontos.size(), AMOSTRA):
			usar[p] = true
		for t in range(0, indices.size(), 3):
			var soma := {}
			for k in 3:
				var p := indices[t + k]
				for i in por_ponto:
					var peso := pesos[p * por_ponto + i]
					if peso > PESO_MINIMO:
						soma[ossos[p * por_ponto + i]] = soma.get(ossos[p * por_ponto + i], 0.0) + peso
			if soma.size() < 2:
				continue # preso a um osso só: anda inteiro, não deforma
			var dono: int = soma.keys()[0]
			for o: int in soma:
				if soma[o] > soma[dono]:
					dono = o
			var a := pontos[indices[t]]
			var normal := (pontos[indices[t + 1]] - a).cross(pontos[indices[t + 2]] - a)
			if normal.length() < 2.0 * MENOR_QUE_SE_VE:
				continue
			for k in 3:
				usar[indices[t + k]] = true
			triangulos.append({"s": s, "a": indices[t], "b": indices[t + 1], "c": indices[t + 2], "area": normal.length(), "normal": normal.normalized(), "dono": dono})
		var medir_volume := {}
		for t: Dictionary in triangulos:
			if t.s == s:
				for k: String in ["a", "b", "c"]:
					medir_volume[t[k]] = true
		var volume: Array[Dictionary] = []
		for p: int in medir_volume:
			var dono := _dono(ossos, pesos, por_ponto, p)
			var osso := _osso_da_malha(malha, dono)
			var filho := _filho(osso)
			if filho < 0 or _nome_basico(osso) in MAOS:
				continue
			var em_repouso := _esqueleto.get_bone_global_rest(osso) * malha.skin.get_bind_pose(dono) * pontos[p]
			var raio := _ate_o_osso(em_repouso, _esqueleto.get_bone_global_rest(osso).origin, _esqueleto.get_bone_global_rest(filho).origin)
			if raio > MIOLO:
				volume.append({"p": p, "osso": osso, "filho": filho, "raio": raio, "dono": dono})
		var ombro: Array[Dictionary] = []
		for p: int in medir_volume:
			var dono := _dono(ossos, pesos, por_ponto, p)
			var osso := _osso_da_malha(malha, dono)
			if not _nome_basico(osso) in OMBRO:
				continue
			var lado := _esqueleto.get_bone_name(osso).get_extension()
			var braco := _esqueleto.find_bone("UpperArm." + lado)
			var cotovelo := _esqueleto.find_bone("Forearm." + lado)
			var a := _esqueleto.get_bone_global_rest(braco).origin
			var b := _esqueleto.get_bone_global_rest(cotovelo).origin
			var em_repouso := _esqueleto.get_bone_global_rest(osso) * malha.skin.get_bind_pose(dono) * pontos[p]
			var raio := _ate_o_osso(em_repouso, a, b)
			if (em_repouso - a).dot(b - a) / (b - a).length_squared() < TRECHO_DO_OMBRO and raio > MIOLO:
				ombro.append({"p": p, "braco": braco, "cotovelo": cotovelo, "raio": raio})
		superficies.append({"pontos": pontos, "ossos": ossos, "pesos": pesos, "por_ponto": por_ponto, "usar": PackedInt32Array(usar.keys()), "volume": volume, "ombro": ombro})
	var nomes: Array[String] = []
	var ossos_do_esqueleto: Array[int] = []
	for i in malha.skin.get_bind_count():
		var nome := malha.skin.get_bind_name(i)
		var osso := _esqueleto.find_bone(nome) if nome != "" else malha.skin.get_bind_bone(i)
		nomes.append(_esqueleto.get_bone_name(osso))
		ossos_do_esqueleto.append(osso)
	return {"malha": malha, "triangulos": triangulos, "superficies": superficies, "nomes": nomes, "ossos": ossos_do_esqueleto}


## Soma no "agora" os triângulos ruins desta malha, no quadro atual, e o ponto mais baixo da pele.
## A pele é calculada aqui como a placa de vídeo faz: cada ponto segue os seus ossos, na proporção do peso.
func _medir(pessoa: Node3D, m: Dictionary, agora: Dictionary) -> void:
	var malha: MeshInstance3D = m.malha
	var giros: Array[Transform3D] = []
	for i in m.ossos.size():
		giros.append(_esqueleto.get_bone_global_pose(m.ossos[i]) * malha.skin.get_bind_pose(i))
	var para_pessoa := pessoa.global_transform.affine_inverse() * _esqueleto.global_transform
	var feitas: Array[PackedVector3Array] = []
	for sup: Dictionary in m.superficies:
		var pontos: PackedVector3Array = sup.pontos
		var ossos: PackedInt32Array = sup.ossos
		var pesos: PackedFloat32Array = sup.pesos
		var por_ponto: int = sup.por_ponto
		var feita := PackedVector3Array()
		feita.resize(pontos.size())
		for p: int in sup.usar:
			var soma := Vector3.ZERO
			for i in por_ponto:
				var peso := pesos[p * por_ponto + i]
				if peso > 0.0:
					soma += giros[ossos[p * por_ponto + i]] * pontos[p] * peso
			feita[p] = soma
			var altura := (para_pessoa * soma).y
			if altura < agora.chao:
				agora.chao = altura
				agora.no_chao = m.nomes[_dono(ossos, pesos, por_ponto, p)]
		feitas.append(feita)
	for s in m.superficies.size():
		for v: Dictionary in m.superficies[s].volume:
			var raio := _ate_o_osso(feitas[s][v.p], _esqueleto.get_bone_global_pose(v.osso).origin, _esqueleto.get_bone_global_pose(v.filho).origin)
			if raio / v.raio < agora.volume:
				agora.volume = raio / v.raio
				agora.onde = m.nomes[v.dono]
			if raio < v.raio * MURCHO:
				agora.murcha += 1
				var nome: String = m.nomes[v.dono]
				agora.ossos[nome] = agora.ossos.get(nome, 0) + 1
	for s in m.superficies.size():
		for v: Dictionary in m.superficies[s].ombro:
			var raio := _ate_o_osso(feitas[s][v.p], _esqueleto.get_bone_global_pose(v.braco).origin, _esqueleto.get_bone_global_pose(v.cotovelo).origin)
			agora.ombro = minf(agora.ombro, raio / v.raio)
	for tri: Dictionary in m.triangulos:
		var feita := feitas[tri.s]
		var a := feita[tri.a]
		var normal := (feita[tri.b] - a).cross(feita[tri.c] - a)
		var parte: float = normal.length() / tri.area
		var esperada: Vector3 = (giros[tri.dono].basis * tri.normal).normalized()
		var ruim := ""
		if parte < ESMAGADO:
			ruim = "esmaga"
		elif parte > ESTICADO:
			ruim = "estica"
		elif normal.normalized().dot(esperada) < 0.0:
			ruim = "dobra"
		if ruim != "":
			var nome: String = m.nomes[tri.dono]
			if nome.get_basename() in MAOS:
				agora.maos += 1
			else:
				agora[ruim] += 1
				agora.ossos[nome] = agora.ossos.get(nome, 0) + 1


func _dono(ossos: PackedInt32Array, pesos: PackedFloat32Array, por_ponto: int, p: int) -> int:
	var melhor := 0
	for i in por_ponto:
		if pesos[p * por_ponto + i] > pesos[p * por_ponto + melhor]:
			melhor = i
	return ossos[p * por_ponto + melhor]


func _osso_da_malha(malha: MeshInstance3D, bind: int) -> int:
	var nome := malha.skin.get_bind_name(bind)
	return _esqueleto.find_bone(nome) if nome != "" else malha.skin.get_bind_bone(bind)


func _nome_basico(osso: int) -> String:
	return _esqueleto.get_bone_name(osso).get_basename()


## O filho mais longe: o osso seguinte do membro, e não um osso de ajuda.
func _filho(osso: int) -> int:
	var melhor := -1
	var longe := 0.0
	for filho in _esqueleto.get_bone_children(osso):
		var d := _esqueleto.get_bone_rest(filho).origin.length()
		if d > longe:
			longe = d
			melhor = filho
	return melhor


## Distância do ponto ao segmento do osso.
func _ate_o_osso(ponto: Vector3, de: Vector3, ate: Vector3) -> float:
	var eixo := ate - de
	var t := clampf((ponto - de).dot(eixo) / maxf(eixo.length_squared(), 1e-9), 0.0, 1.0)
	return ponto.distance_to(de + eixo * t)
