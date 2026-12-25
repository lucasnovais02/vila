extends "res://testes/base.gd"
## Mede a pele dos corpos padrão, e não só os ossos, em todos os movimentos: onde ela dobra, esmaga, estica ou entra no chão.
## Lista os movimentos do pior para o melhor, e as juntas que mais erram. Tarefa 105, passo 1.

## Pedaços que rodam ao mesmo tempo no "rodar.mjs tudo".
const FATIAS := 3

## Os corpos medidos, com a cabeça que usam. mulher_p2 é a npc26; mulher_p3, a npc30, com o ombro firme do dar_esqueleto.mjs;
## mulher_p4, a npc31, com ombro_acompanha e pele_no_chao do animar_pecas.mjs. "chao": quantos movimentos põem a pele abaixo do chão;
## os de subir (fora_do_chao, com o pé no degrau abaixo do corpo) e os com no_chao (pular, pousar), em que o jogo levanta a pessoa, podem.
## mulher_p5 e homem_p4, a npc34 e a npc35, com axila do dar_esqueleto.mjs e punho do animar_pecas.mjs.
## homem_p6, a npc37, com torcao_do_braco do animar_pecas.mjs e o pouso leve.
## homem_p7 e homem_p8, a npc38 e a npc39, com o parado próprio (em_pe) e, a segunda, o andar próprio.
## homem_p19, a npc54, com a coxa_solta do fazer_pecas.mjs. É a que vale para a pele daqui em diante.
## homem_p20, a npc55, é o mesmo corpo com mais movimentos e poses mais fundas: o ombro mais baixo é o do direto, olhado de perto e bom.
## homem_p21, a npc56: a coxa_solta com 0,55 da força, e o agachar mais aberto, que dobra menos a virilha.
## homem_p22, a npc57: o mesmo corpo, com o conjunto armado. Os outros movimentos somam o mesmo; o que sobe são os oito novos.
## O "volume" dela é 0 porque o alto do ombro passou do peito para a clavícula (ombro_ligado), que fica rente à pele: com o braço na vertical, encosta. Medidos do mesmo jeito, os pontos do homem_p18 já davam 0,04.
## homem_p23, a npc59: o mesmo corpo, com o ombro que sobe menos e três passos de carregar, que somam 21.
## mulher_p6, a npc60: o corpo da mulher_p5 com o esqueleto, a mão nova e os movimentos do homem_p23. O décimo terceiro no chão é a cabeca_direita, por 3 cm.
## homem_p24 e mulher_p7, a npc64 e a npc63: o ombro que sobe menos ainda; ela, com a coxa solta também por dentro: cinco triângulos a mais em 107 movimentos.
## homem_p25 e mulher_p8, a npc65 e a npc66: os mesmos, com o ombro que vai junto nos cinco socos, e só eles mudam. O direto dele fica entre o do homem_p22 (0,31) e o do homem_p23; os dela somam 14 pontos. O arremesso com o ombro solto somou 3 pontos nele, e o limite do pescoço, 2.
## homem_p26, a npc67: o homem_p25 mais magro, com o braço e a perna mais compridos ("proporcao"). mulher_p9, a npc68: a mulher_p8 com o mesmo braço e perna.
## homem_p27, a npc69: corpo novo, desenhado magro ("Homem v4" do pedido.md), com o esqueleto, a mão e os movimentos do homem_p25 e a coxa_solta com 0,25 da força, porque a cueca dele desce mais.
## homem_p2, a npc32: o homem padrão, com as mesmas regras da mulher_p4. O "ombro" baixo com o braço para cima é defeito real: tarefa 108.
## Limites: os números de hoje, para nada piorar. Baixar "ruins" e subir "volume" e "ombro" a cada melhoria.
## "ruins" soma todos os movimentos: acrescentar um movimento sobe o número. Antes de subir o limite, conferir que a soma dos antigos não mudou.
const CORPOS := {
	"mulher_p2": {"cabeca": "careca_mulher", "ruins": 766, "volume": 0.04, "ombro": 0.01, "chao": 13},
	"mulher_p3": {"cabeca": "careca_mulher", "ruins": 1018, "volume": 0.04, "ombro": 0.03, "chao": 13},
	"mulher_p4": {"cabeca": "careca_mulher", "ruins": 1204, "volume": 0.02, "ombro": 0.03, "chao": 8},
	"homem_p2": {"cabeca": "homem_p2", "ruins": 883, "volume": 0.01, "ombro": 0.09, "chao": 3},
	"homem_p3": {"cabeca": "careca_homem", "ruins": 2199, "volume": 0.02, "ombro": 0.14, "chao": 4},
	"mulher_p5": {"cabeca": "careca_mulher", "ruins": 1156, "volume": 0.02, "ombro": 0.28, "chao": 8, "cruza": true},
	"homem_p4": {"cabeca": "careca_homem", "ruins": 2787, "volume": 0.02, "ombro": 0.38, "chao": 4},
	"homem_p5": {"cabeca": "careca_homem", "ruins": 2677, "volume": 0.05, "ombro": 0.38, "chao": 4},
	"homem_p6": {"cabeca": "careca_homem", "ruins": 2589, "volume": 0.03, "ombro": 0.38, "chao": 6},
	"homem_p7": {"cabeca": "careca_homem", "ruins": 2612, "volume": 0.03, "ombro": 0.38, "chao": 6},
	"homem_p8": {"cabeca": "careca_homem_2", "ruins": 2612, "volume": 0.03, "ombro": 0.38, "chao": 6, "cruza": true},
	"homem_p12": {"cabeca": "careca_homem_2", "ruins": 2624, "volume": 0.03, "ombro": 0.35, "chao": 8, "cruza": true},
	"homem_p19": {"cabeca": "careca_homem_2", "ruins": 4050, "volume": 0.0, "ombro": 0.35, "chao": 12, "cruza": true},
	"homem_p20": {"cabeca": "careca_homem_2", "ruins": 4940, "volume": 0.0, "ombro": 0.31, "chao": 12, "cruza": true},
	"homem_p21": {"cabeca": "careca_homem_2", "ruins": 4244, "volume": 0.0, "ombro": 0.31, "chao": 12, "cruza": true},
	"homem_p22": {"cabeca": "careca_homem_2", "ruins": 4363, "volume": 0.0, "ombro": 0.31, "chao": 12, "cruza": true},
	"homem_p23": {"cabeca": "careca_homem_2", "ruins": 4384, "volume": 0.0, "ombro": 0.34, "chao": 12, "cruza": true},
	"mulher_p6": {"cabeca": "careca_mulher_2", "ruins": 2343, "volume": 0.09, "ombro": 0.35, "chao": 13, "cruza": true},
	"homem_p24": {"cabeca": "careca_homem_3", "ruins": 4384, "volume": 0.0, "ombro": 0.34, "chao": 12, "cruza": true},
	"mulher_p7": {"cabeca": "careca_mulher_3", "ruins": 2348, "volume": 0.09, "ombro": 0.35, "chao": 13, "cruza": true},
	"homem_p25": {"cabeca": "careca_homem_3", "ruins": 4368, "volume": 0.0, "ombro": 0.32, "chao": 12, "cruza": true},
	"homem_p26": {"cabeca": "careca_homem_3", "ruins": 3446, "volume": 0.0, "ombro": 0.32, "chao": 12, "cruza": true},
	"homem_p27": {"cabeca": "careca_homem_3", "ruins": 3458, "volume": 0.0, "ombro": 0.32, "chao": 12, "cruza": true},
	"mulher_p8": {"cabeca": "careca_mulher_3", "ruins": 2362, "volume": 0.09, "ombro": 0.35, "chao": 13, "cruza": true},
	"mulher_p9": {"cabeca": "careca_mulher_3", "ruins": 2400, "volume": 0.07, "ombro": 0.35, "chao": 13, "cruza": true},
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


## Uma superfície da malha, com o que se mede dela em listas simples: em cada quadro são milhares de pontos, e procurar em dicionário custava a maior parte do tempo.
class Superficie:
	var pontos: PackedVector3Array
	## Os pontos calculados. As influências do ponto usar[n] vão de comeca[n] até comeca[n + 1], em ossos e pesos, sem as de peso zero.
	var usar: PackedInt32Array
	var donos: PackedInt32Array
	var comeca: PackedInt32Array = [0]
	var ossos: PackedInt32Array
	var pesos: PackedFloat32Array
	var volume := Medidos.new()
	var ombro := Medidos.new()
	## Os triângulos de junta: três pontos cada, a área e a direção em repouso, e o osso que mais manda nele.
	var cantos: PackedInt32Array
	var areas: PackedFloat64Array
	var normais: PackedVector3Array
	var mandam: PackedInt32Array


## Pontos medidos contra o osso que vai de "de" até "ate", e a distância em repouso.
class Medidos:
	var pontos: PackedInt32Array
	var de: PackedInt32Array
	var ate: PackedInt32Array
	var raios: PackedFloat64Array
	var donos: PackedInt32Array

	func juntar(ponto: int, osso: int, seguinte: int, raio: float, dono: int) -> void:
		pontos.append(ponto)
		de.append(osso)
		ate.append(seguinte)
		raios.append(raio)
		donos.append(dono)


func testar() -> void:
	for corpo: String in da_fatia(CORPOS.keys()):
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
	var superficies: Array[Superficie] = []
	for s in malha.mesh.get_surface_count():
		var dados := malha.mesh.surface_get_arrays(s)
		var pontos: PackedVector3Array = dados[Mesh.ARRAY_VERTEX]
		var ossos: PackedInt32Array = dados[Mesh.ARRAY_BONES]
		var pesos: PackedFloat32Array = dados[Mesh.ARRAY_WEIGHTS]
		var indices: PackedInt32Array = dados[Mesh.ARRAY_INDEX]
		var por_ponto := ossos.size() / pontos.size()
		var sup := Superficie.new()
		sup.pontos = pontos
		var usar := {}
		var medir_volume := {}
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
				medir_volume[indices[t + k]] = true
				sup.cantos.append(indices[t + k])
			sup.areas.append(normal.length())
			sup.normais.append(normal.normalized())
			sup.mandam.append(dono)
		sup.usar = PackedInt32Array(usar.keys())
		for p in sup.usar:
			sup.donos.append(_dono(ossos, pesos, por_ponto, p))
			for i in range(p * por_ponto, (p + 1) * por_ponto):
				if pesos[i] > 0.0:
					sup.ossos.append(ossos[i])
					sup.pesos.append(pesos[i])
			sup.comeca.append(sup.ossos.size())
		for p: int in medir_volume:
			var dono := _dono(ossos, pesos, por_ponto, p)
			var osso := _osso_da_malha(malha, dono)
			var filho := _filho(osso)
			if filho < 0 or _nome_basico(osso) in MAOS:
				continue
			var em_repouso := _esqueleto.get_bone_global_rest(osso) * malha.skin.get_bind_pose(dono) * pontos[p]
			var raio := _ate_o_osso(em_repouso, _esqueleto.get_bone_global_rest(osso).origin, _esqueleto.get_bone_global_rest(filho).origin)
			if raio > MIOLO:
				sup.volume.juntar(p, osso, filho, raio, dono)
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
				sup.ombro.juntar(p, braco, cotovelo, raio, dono)
		superficies.append(sup)
	var nomes: Array[String] = []
	var ossos_do_esqueleto: Array[int] = []
	for i in malha.skin.get_bind_count():
		var nome := malha.skin.get_bind_name(i)
		var osso := _esqueleto.find_bone(nome) if nome != "" else malha.skin.get_bind_bone(i)
		nomes.append(_esqueleto.get_bone_name(osso))
		ossos_do_esqueleto.append(osso)
	return {"malha": malha, "superficies": superficies, "nomes": nomes, "ossos": ossos_do_esqueleto}


## Soma no "agora" os triângulos ruins desta malha, no quadro atual, e o ponto mais baixo da pele.
## A pele é calculada aqui como a placa de vídeo faz: cada ponto segue os seus ossos, na proporção do peso.
func _medir(pessoa: Node3D, m: Dictionary, agora: Dictionary) -> void:
	var malha: MeshInstance3D = m.malha
	var nomes: Array[String] = m.nomes
	var giros: Array[Transform3D] = []
	for i in m.ossos.size():
		giros.append(_esqueleto.get_bone_global_pose(m.ossos[i]) * malha.skin.get_bind_pose(i))
	var juntas := PackedVector3Array()
	for osso in _esqueleto.get_bone_count():
		juntas.append(_esqueleto.get_bone_global_pose(osso).origin)
	var para_pessoa := pessoa.global_transform.affine_inverse() * _esqueleto.global_transform
	for sup: Superficie in m.superficies:
		var pontos := sup.pontos
		var ossos := sup.ossos
		var pesos := sup.pesos
		var comeca := sup.comeca
		var feita := PackedVector3Array()
		feita.resize(pontos.size())
		var chao: float = agora.chao
		var mais_baixo := -1
		var n := 0
		for p in sup.usar:
			var ponto := pontos[p]
			var soma := Vector3.ZERO
			for i in range(comeca[n], comeca[n + 1]):
				soma += giros[ossos[i]] * ponto * pesos[i]
			feita[p] = soma
			var altura := (para_pessoa * soma).y
			if altura < chao:
				chao = altura
				mais_baixo = n
			n += 1
		if mais_baixo >= 0:
			agora.chao = chao
			agora.no_chao = nomes[sup.donos[mais_baixo]]
		_medir_volume(sup.volume, feita, juntas, nomes, agora)
		_medir_ombro(sup.ombro, feita, juntas, agora)
		_medir_triangulos(sup, feita, giros, nomes, agora)


func _medir_volume(medidos: Medidos, feita: PackedVector3Array, juntas: PackedVector3Array, nomes: Array[String], agora: Dictionary) -> void:
	for i in medidos.pontos.size():
		var repouso := medidos.raios[i]
		var raio := _ate_o_osso(feita[medidos.pontos[i]], juntas[medidos.de[i]], juntas[medidos.ate[i]])
		if raio / repouso < agora.volume:
			agora.volume = raio / repouso
			agora.onde = nomes[medidos.donos[i]]
		if raio < repouso * MURCHO:
			agora.murcha += 1
			_contar(nomes[medidos.donos[i]], agora)


func _medir_ombro(medidos: Medidos, feita: PackedVector3Array, juntas: PackedVector3Array, agora: Dictionary) -> void:
	for i in medidos.pontos.size():
		agora.ombro = minf(agora.ombro, _ate_o_osso(feita[medidos.pontos[i]], juntas[medidos.de[i]], juntas[medidos.ate[i]]) / medidos.raios[i])


func _medir_triangulos(sup: Superficie, feita: PackedVector3Array, giros: Array[Transform3D], nomes: Array[String], agora: Dictionary) -> void:
	var cantos := sup.cantos
	var areas := sup.areas
	var normais := sup.normais
	var mandam := sup.mandam
	for i in areas.size():
		var a := feita[cantos[i * 3]]
		var normal := (feita[cantos[i * 3 + 1]] - a).cross(feita[cantos[i * 3 + 2]] - a)
		var parte := normal.length() / areas[i]
		var ruim := ""
		if parte < ESMAGADO:
			ruim = "esmaga"
		elif parte > ESTICADO:
			ruim = "estica"
		elif normal.dot(giros[mandam[i]].basis * normais[i]) < 0.0:
			ruim = "dobra"
		else:
			continue
		var nome := nomes[mandam[i]]
		if nome.get_basename() in MAOS:
			agora.maos += 1
		else:
			agora[ruim] += 1
			_contar(nome, agora)


func _contar(osso: String, agora: Dictionary) -> void:
	agora.ossos[osso] = agora.ossos.get(osso, 0) + 1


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
