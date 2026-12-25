extends "res://testes/base.gd"
## O que a npc63 e a npc64 consertaram, dos relatos do dono de 24/12/2026: o alto do ombro sem calo na guarda, a coxa sem degrau no chute,
## e o andar sem dobrar demais o joelho que apoia, com cada pé numa linha só. "antes" é o corpo de onde vieram, que o teste tem de reprovar.
## E o que a npc65 e a npc66 devolveram: o ombro que vai junto com o soco, sem levar o calo para a guarda, de onde o soco sai e para onde volta.

const OMBRO := {"homem_p24": "homem_p22", "mulher_p7": "mulher_p6", "homem_p25": "homem_p22", "mulher_p8": "mulher_p6", "homem_p26": "homem_p22", "homem_p27": "homem_p22", "mulher_p9": "mulher_p6"}
const COXA := {"mulher_p7": "mulher_p6", "mulher_p8": "mulher_p6", "mulher_p9": "mulher_p6"}
const PASSO := {"homem_p24": "homem_p23", "homem_p25": "homem_p23", "homem_p26": "homem_p23", "homem_p27": "homem_p23"}
const SOCO := {"homem_p25": "homem_p24", "mulher_p8": "mulher_p7", "homem_p26": "homem_p24", "homem_p27": "homem_p24", "mulher_p9": "mulher_p7"}
const SOCOS: Array[String] = ["soco_curto", "direto", "gancho", "gancho_de_baixo", "soco_forte"]
const NO_SOCO := 27.0 # graus acima do repouso a que o ombro de quem bate chega, no soco em que ele menos sobe
const NO_ARREMESSO := 25.0 # o mesmo, de quem joga algo
const PESCOCO := 31.0 # graus que a cabeça vira em cima do pescoço, em qualquer golpe
const NO_CHUTE := 0.28 # segundos: o instante da foto do dono
const CLAVICULA := 10.0 # graus acima do repouso, com o braço da guarda
const DEGRAU := 0.023 # metros que a pele de dentro da coxa salta de um anel de pontos ao seguinte
const ANEIS := [[0.12, 0.16], [0.18, 0.22]] # metros ao longo da coxa, contados da junta
const DA_PERNA: Array[String] = ["Hips", "Joelho", "Shin", "Spine", "Thigh", "Virilha"]
const JOELHO := 31.0 # graus, no meio do apoio
const DE_LADO := 0.02 # metros que o pé anda para o lado enquanto apoia
const NO_CHAO := 0.03


func testar() -> void:
	for corpo: String in OMBRO:
		var valores := [await _com(corpo, _clavicula), await _com(OMBRO[corpo], _clavicula)]
		conferir("%s: na guarda o ombro quase não sobe" % corpo, valores[0] < CLAVICULA and valores[1] > CLAVICULA, valores)
		valores = [await _com(corpo, _nas_pontas_do_soco), await _com(OMBRO[corpo], _nas_pontas_do_soco)]
		conferir("%s: o soco sai da guarda e volta a ela sem erguer o ombro" % corpo, valores[0] < CLAVICULA and valores[1] > CLAVICULA, valores)
	for corpo: String in SOCO:
		var valores := [await _com(corpo, _no_soco), await _com(SOCO[corpo], _no_soco)]
		conferir("%s: o ombro vai junto em todos os socos" % corpo, valores[0] > NO_SOCO and valores[1] < NO_SOCO, valores)
		valores = [await _com(corpo, _no_arremesso), await _com(SOCO[corpo], _no_arremesso)]
		conferir("%s: e com quem joga algo" % corpo, valores[0] > NO_ARREMESSO and valores[1] < NO_ARREMESSO, valores)
		valores = [await _com(corpo, _pescoco), await _com(SOCO[corpo], _pescoco)]
		conferir("%s: a cabeça não vira mais do que o pescoço deixa" % corpo, valores[0] < PESCOCO and valores[1] > PESCOCO, valores)
	for corpo: String in COXA:
		var valores := [await _com(corpo, _degrau), await _com(COXA[corpo], _degrau)]
		conferir("%s: no chute a coxa entra na virilha sem degrau" % corpo, valores[0] < DEGRAU and valores[1] > DEGRAU, valores)
	for corpo: String in PASSO:
		var valores := [await _com(corpo, _joelho), await _com(PASSO[corpo], _joelho)]
		conferir("%s: a perna que apoia fica firme" % corpo, valores[0] < JOELHO and valores[1] > JOELHO, valores)
		valores = [await _com(corpo, _de_lado), await _com(PASSO[corpo], _de_lado)]
		conferir("%s: o pé que apoia não anda para o lado" % corpo, valores[0] < DE_LADO and valores[1] > DE_LADO, valores)


func _com(corpo: String, medir: Callable) -> float:
	var pessoa := Montagem.montar({"cabeca": "careca_mulher_3" if corpo.begins_with("mulher") else "careca_homem_3", "corpo": corpo})
	mundo.add_child(pessoa)
	await process_frame
	var valor: float = medir.call(pessoa, pessoa.find_children("*", "Skeleton3D", true, false)[0])
	pessoa.free()
	return valor


func _posar(pessoa: Aparencia, movimento: String, instante: float) -> void:
	pessoa.animacoes.play(pessoa.animacao(movimento), 0.0)
	pessoa.animacoes.seek(instante, true)


func _acima(para: Vector3) -> float:
	return rad_to_deg(asin(clampf(para.normalized().y, -1.0, 1.0)))


func _clavicula(pessoa: Aparencia, esqueleto: Skeleton3D) -> float:
	return _sobe(pessoa, esqueleto, "guarda", range(20).map(func(i: int) -> float: return i / 20.0))


func _nas_pontas_do_soco(pessoa: Aparencia, esqueleto: Skeleton3D) -> float:
	return SOCOS.map(func(soco: String) -> float: return _sobe(pessoa, esqueleto, soco, [0.0, 0.999])).max()


func _no_soco(pessoa: Aparencia, esqueleto: Skeleton3D) -> float:
	return SOCOS.map(func(soco: String) -> float: return _sobe(pessoa, esqueleto, soco, range(40).map(func(i: int) -> float: return i / 40.0))).min()


func _no_arremesso(pessoa: Aparencia, esqueleto: Skeleton3D) -> float:
	return _sobe(pessoa, esqueleto, "arremessar", range(40).map(func(i: int) -> float: return i / 40.0))


func _pescoco(pessoa: Aparencia, esqueleto: Skeleton3D) -> float:
	var pior := 0.0
	var virou := func(nome: String) -> Basis:
		var osso := esqueleto.find_bone(nome)
		return (esqueleto.get_bone_global_pose(osso).basis * esqueleto.get_bone_global_rest(osso).basis.inverse()).orthonormalized()
	for golpe: String in SOCOS + (["chute", "arremessar"] as Array[String]):
		for i in 40:
			_posar(pessoa, golpe, pessoa.duracao(golpe) * i / 40.0)
			var frente: Vector3 = (virou.call("Neck") as Basis).inverse() * (virou.call("Head") as Basis).z
			pior = maxf(pior, absf(rad_to_deg(atan2(frente.x, frente.z))))
	return pior


## Até quantos graus acima do repouso, contados do peito, o ombro que mais sobe chega nesses instantes do movimento, de 0 a 1.
func _sobe(pessoa: Aparencia, esqueleto: Skeleton3D, movimento: String, instantes: Array) -> float:
	var pior := -INF
	var peito := esqueleto.find_bone("Chest")
	for instante: float in instantes:
		_posar(pessoa, movimento, pessoa.duracao(movimento) * instante)
		var gira := (esqueleto.get_bone_global_pose(peito).basis * esqueleto.get_bone_global_rest(peito).basis.inverse()).orthonormalized().inverse()
		for lado: String in Braco.LADOS:
			var pontas := [esqueleto.find_bone("Clavicle" + lado), esqueleto.find_bone("UpperArm" + lado)]
			var agora := gira * (esqueleto.get_bone_global_pose(pontas[1]).origin - esqueleto.get_bone_global_pose(pontas[0]).origin)
			var repouso := esqueleto.get_bone_global_rest(pontas[1]).origin - esqueleto.get_bone_global_rest(pontas[0]).origin
			pior = maxf(pior, _acima(agora) - _acima(repouso))
	return pior


## Quanto a pele da face de dentro da coxa erguida sai do lugar num anel de pontos, menos o quanto sai no anel seguinte.
func _degrau(pessoa: Aparencia, esqueleto: Skeleton3D) -> float:
	_posar(pessoa, "chute", NO_CHUTE)
	var coxa := esqueleto.find_bone("Thigh.L")
	var junta := esqueleto.get_bone_global_rest(coxa).origin
	var eixo := (esqueleto.get_bone_global_rest(esqueleto.find_bone("Shin.L")).origin - junta).normalized()
	var desfaz := (esqueleto.get_bone_global_pose(coxa) * esqueleto.get_bone_global_rest(coxa).affine_inverse()).affine_inverse()
	var soma := [0.0, 0.0]
	var pontos := [0, 0]
	for malha: MeshInstance3D in pessoa.find_children("corpo", "MeshInstance3D", true, false):
		var partes := malha.mesh.surface_get_arrays(0)
		var onde: PackedVector3Array = partes[Mesh.ARRAY_VERTEX]
		var ossos: PackedInt32Array = partes[Mesh.ARRAY_BONES]
		var pesos: PackedFloat32Array = partes[Mesh.ARRAY_WEIGHTS]
		var por_ponto := ossos.size() / onde.size()
		for i in onde.size():
			var d := onde[i] - junta
			var ao_longo := d.dot(eixo)
			if d.x > -0.04 or absf(d.z) > 0.06:
				continue
			for anel in 2:
				if ao_longo < ANEIS[anel][0] or ao_longo > ANEIS[anel][1]:
					continue
				var agora := Vector3.ZERO
				var da_perna := true # com o braço comprido, a mão caída fica ao lado da coxa
				for k in por_ponto:
					var preso := ossos[i * por_ponto + k]
					var osso := malha.skin.get_bind_bone(preso)
					if osso < 0:
						osso = esqueleto.find_bone(malha.skin.get_bind_name(preso))
					da_perna = da_perna and (pesos[i * por_ponto + k] == 0.0 or esqueleto.get_bone_name(osso).get_slice(".", 0) in DA_PERNA)
					agora += esqueleto.get_bone_global_pose(osso) * malha.skin.get_bind_pose(preso) * onde[i] * pesos[i * por_ponto + k]
				if not da_perna:
					continue
				soma[anel] += (desfaz * agora).distance_to(onde[i])
				pontos[anel] += 1
	return soma[0] / maxi(pontos[0], 1) - soma[1] / maxi(pontos[1], 1) if pontos[0] and pontos[1] else INF


## Os instantes do andar em que o pé está no chão, em cada perna: [joelho em graus, lugar do pé para o lado em metros].
func _apoios(pessoa: Aparencia, esqueleto: Skeleton3D) -> Array:
	var todos := []
	for lado: String in Braco.LADOS:
		var quadros := []
		var mais_baixo := INF
		for i in 40:
			_posar(pessoa, "andar", pessoa.duracao("andar") * i / 40.0)
			var onde := func(osso: String) -> Vector3: return esqueleto.get_bone_global_pose(esqueleto.find_bone(osso + lado)).origin
			var pe: Vector3 = onde.call("Foot")
			mais_baixo = minf(mais_baixo, pe.y)
			quadros.append([pe.y, rad_to_deg((onde.call("Shin") - onde.call("Thigh")).angle_to(pe - onde.call("Shin"))), pe.x, pe.z])
		todos.append(quadros.filter(func(q: Array) -> bool: return q[0] < mais_baixo + NO_CHAO and absf(q[3]) < 0.25))
	return todos


func _joelho(pessoa: Aparencia, esqueleto: Skeleton3D) -> float:
	return _apoios(pessoa, esqueleto).map(func(quadros: Array) -> float: return quadros.map(func(q: Array) -> float: return q[1]).max()).max()


func _de_lado(pessoa: Aparencia, esqueleto: Skeleton3D) -> float:
	return _apoios(pessoa, esqueleto).map(func(quadros: Array) -> float:
		var lugares := quadros.map(func(q: Array) -> float: return q[2])
		return lugares.max() - lugares.min()).max()
