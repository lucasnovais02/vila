extends "res://testes/base.gd"
## O corpo da npc45: herda a mão do anterior sem copiar a tabela, e os defeitos que o dono viu não voltam. Relatos de 23/12/2026:
## dente no pescoço com a cabeça virada, pontas embaixo do braço no bloqueio, manchas marrons na axila e na coxa, e a perna torta ao levantar.

const CORPO := "homem_p12"
const DE_QUEM_HERDA := "homem_p10"
const LUGAR := Vector3(-20, 0, 20)
## Os giros da cabeça em relação ao pescoço, em graus: de lado e para o ombro. O do relato era 38.
const VIRADAS: Array[Vector2] = [Vector2(40, 0), Vector2(-40, 0), Vector2(25, 15), Vector2(-25, -15)]
const NA_GOLA := 0.03
## Metros que a gola pode passar da pele da cabeça, ou ficar longe da borda dela.
const DEGRAU := 0.002
## Metros que a pele do braço pode se afastar do osso, a mais que em repouso. Era de 0,035 a 0,037.
const PONTA := 0.028
## A luz da pele que fica escondida, em partes da luz da pele. Era 0,71 na axila e 0,75 na coxa.
const ESCURO := 0.78
## Em metros, com ele parado em pé: [do meio até onde vai de lado, daqui, até aqui].
const ESCONDIDOS := {"axila": [0.1, 0.19, 1.12, 1.3], "coxa": [0.0, 0.09, 0.62, 0.8]}
const NO_CHAO := 0.02
## Graus entre a ponta do pé e o joelho.
const PE_VIRADO := 17.0

var _pessoa: Aparencia
var _esqueleto: Skeleton3D


func testar() -> void:
	_heranca()
	await _no_bloqueio()
	_pessoa = Montagem.montar({"cabeca": "careca_homem_2", "corpo": CORPO})
	mundo.add_child(_pessoa)
	_pessoa.global_position = Vector3.ZERO
	_esqueleto = _pessoa.find_children("*", "Skeleton3D", true, false)[0]
	_pessoa.animacoes.stop(true)
	_manchas()
	for virada in VIRADAS:
		_pescoco(virada)
	_levantar()


func _heranca() -> void:
	conferir("a pegada vem do corpo anterior", Pegadas.encaixes[CORPO] == Pegadas.encaixes[DE_QUEM_HERDA])
	conferir("a pose também", Aparencia.POSES_DAS_MAOS[CORPO].arma_em_guarda == Aparencia.POSES_DAS_MAOS[DE_QUEM_HERDA].arma_em_guarda)
	conferir("e o que ele muda vale", Aparencia.POSES_DAS_MAOS[CORPO].bloquear != Aparencia.POSES_DAS_MAOS[DE_QUEM_HERDA].bloquear)


func _no_bloqueio() -> void:
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"))
	Pessoas.npcs["npc88"] = {"molde": "homem", "pecas": {"cabeca": "careca_homem_2", "corpo": CORPO}, "golpe_no_alvo": true}
	var quem := mundo.criar("npc88", Transform3D(Basis.IDENTITY, LUGAR)) as Humano
	mundo.adicionar(quem)
	quem.cabeca.definir_rotina("")
	await por(quem, LUGAR, LUGAR + Vector3(0, 0, 9))
	_pessoa = quem.aparencia
	_esqueleto = _pessoa.find_children("*", "Skeleton3D", true, false)[0]
	# parada, de vez em quando ela olha para um lado sorteado, e de lado um olho some por conta da cabeça, e não da mão
	quem.atencao.set_physics_process(false)
	_pessoa.olhar_para(null)
	quem.luta.alternar_guarda()
	await esperar(0.5)
	quem.luta.defender(true)
	for vez in 3:
		await esperar(0.7)
		await _esqueleto.skeleton_updated
		var corpo := _malha("corpo")
		var pele := _posta(corpo)
		var tapados := _olhos_tapados(corpo, pele)
		conferir("bloqueio, vez %d: de frente, os dois olhos aparecem" % vez, tapados == 0, tapados)
		for lado: String in Braco.LADOS:
			var longe := _longe_do_braco(corpo, pele, lado)
			conferir("bloqueio, vez %d: sem pontas embaixo do braço%s" % [vez, lado], longe < PONTA, longe)
	await esperar(0.1) # sai do aviso do esqueleto antes de apagá-lo
	mundo.retirar(quem)
	quem.free()


## Quantos pontos dos olhos têm pele do corpo na frente, para quem o olha de frente.
func _olhos_tapados(corpo: MeshInstance3D, pele: PackedVector3Array) -> int:
	var cabeca := _malha("cabeca")
	var dados := cabeca.mesh.surface_get_arrays(0)
	var do_rosto := _posta(cabeca)
	var indices: PackedInt32Array = corpo.mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX]
	var vistos := 0
	var tapados := 0
	for p in do_rosto.size():
		if (dados[Mesh.ARRAY_TEX_UV2] as PackedVector2Array)[p].length() > 1.0:
			continue
		vistos += 1
		var olho := do_rosto[p]
		for t in range(0, indices.size(), 3):
			var a := pele[indices[t]]
			var b := pele[indices[t + 1]]
			var c := pele[indices[t + 2]]
			if maxf(a.z, maxf(b.z, c.z)) > olho.z and Geometry2D.point_is_inside_triangle(Vector2(olho.x, olho.y), Vector2(a.x, a.y), Vector2(b.x, b.y), Vector2(c.x, c.y)):
				tapados += 1
				break
	conferir("achou os olhos", vistos > 20, vistos)
	return tapados


## Quanto o ponto do braço que mais se afasta do osso se afastou, em metros.
func _longe_do_braco(corpo: MeshInstance3D, pele: PackedVector3Array, lado: String) -> float:
	var dados := corpo.mesh.surface_get_arrays(0)
	var pontos: PackedVector3Array = dados[Mesh.ARRAY_VERTEX]
	var ombro := _esqueleto.find_bone("UpperArm" + lado)
	var cotovelo := _esqueleto.find_bone("Forearm" + lado)
	var antes := [_esqueleto.get_bone_global_rest(ombro).origin, _esqueleto.get_bone_global_rest(cotovelo).origin]
	var para := _pessoa.global_transform.affine_inverse() * _esqueleto.global_transform
	var agora := [para * _esqueleto.get_bone_global_pose(ombro).origin, para * _esqueleto.get_bone_global_pose(cotovelo).origin]
	var n := (dados[Mesh.ARRAY_WEIGHTS] as PackedFloat32Array).size() / pontos.size()
	var pior := 0.0
	for p in pontos.size():
		var do_braco := 0.0
		for i in range(p * n, p * n + n):
			if corpo.skin.get_bind_name(dados[Mesh.ARRAY_BONES][i]) in ["UpperArm" + lado, "Ombro" + lado, "Cotovelo" + lado]:
				do_braco += dados[Mesh.ARRAY_WEIGHTS][i]
		var parte: float = (pontos[p] - antes[0]).dot(antes[1] - antes[0]) / (antes[1] - antes[0]).length_squared()
		if do_braco > 0.3 and parte > 0.1 and parte < 1.0:
			pior = maxf(pior, _ate_a_reta(pele[p], agora) - _ate_a_reta(pontos[p], antes))
	return pior


func _ate_a_reta(p: Vector3, reta: Array) -> float:
	return (p - (reta[0] as Vector3)).slide((reta[1] - reta[0]).normalized()).length()


## A sombra pintada onde um membro encosta no corpo.
func _manchas() -> void:
	var imagem := Image.load_from_file(ProjectSettings.globalize_path("res://vila_modelos/pessoas/%s_%s.png" % [CORPO, CORPO]))
	var dados := _malha("corpo").mesh.surface_get_arrays(0)
	var pontos: PackedVector3Array = dados[Mesh.ARRAY_VERTEX]
	var da_pele := Color8(247, 206, 178).get_luminance()
	for nome: String in ESCONDIDOS:
		var onde: Array = ESCONDIDOS[nome]
		var luzes: Array[float] = []
		for p in pontos.size():
			var x := absf(pontos[p].x)
			if x > onde[0] and x < onde[1] and pontos[p].y > onde[2] and pontos[p].y < onde[3]:
				var uv: Vector2 = dados[Mesh.ARRAY_TEX_UV][p]
				luzes.append(imagem.get_pixelv(Vector2i(uv * Vector2(imagem.get_size())).clamp(Vector2i.ZERO, imagem.get_size() - Vector2i.ONE)).get_luminance() / da_pele)
		luzes.sort()
		var escura := luzes[luzes.size() / 20]
		conferir("%s: sem mancha marrom" % nome, escura > ESCURO, escura)


## Com a cabeça virada, a ponta do corpo que entra nela não sai pela pele, e a borda da cabeça não faz degrau.
func _pescoco(virada: Vector2) -> void:
	_esqueleto.reset_bone_poses()
	var osso := _esqueleto.find_bone("Head")
	Braco.por_giro(_esqueleto, osso, Quaternion.from_euler(Vector3(0, deg_to_rad(virada.x), deg_to_rad(virada.y))) * _esqueleto.get_bone_global_pose(osso).basis.get_rotation_quaternion())
	var corte := _esqueleto.get_bone_global_rest(osso).origin
	var corpo := _malha("corpo")
	var cabeca := _malha("cabeca")
	var soltos: PackedVector3Array = corpo.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var do_corpo := _perto_do_corte(corpo, corte)
	var da_cabeca := _perto_do_corte(cabeca, corte)
	var pele := _posta(corpo)
	var sai := 0.0
	for p in soltos.size():
		if soltos[p].y > corte.y + 0.003 and soltos[p].distance_to(corte) < 0.1:
			sai = maxf(sai, _mais_perto(pele[p], da_cabeca).fora)
	conferir("cabeça a %s: a gola não sai pelo pescoço" % virada, sai < DEGRAU, sai)
	var rostos: PackedVector3Array = cabeca.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var meio := cabeca.skin.get_bind_pose(range(cabeca.skin.get_bind_count()).filter(func(b: int) -> bool: return cabeca.skin.get_bind_name(b) == &"Head")[0]).affine_inverse().origin
	var da_borda := _posta(cabeca)
	var degrau := 0.0
	for p in rostos.size():
		if absf(rostos[p].y - meio.y) < 0.0008 and rostos[p].distance_to(meio) < 0.1:
			degrau = maxf(degrau, _mais_perto(da_borda[p], do_corpo).longe)
	conferir("cabeça a %s: sem degrau na emenda" % virada, degrau < DEGRAU, degrau)


## Os triângulos da pele, já na pose, em volta do corte.
func _perto_do_corte(malha: MeshInstance3D, corte: Vector3) -> Array:
	var pele := _posta(malha)
	var indices: PackedInt32Array = malha.mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX]
	var achados := []
	for t in range(0, indices.size(), 3):
		var a := pele[indices[t]]
		if a.distance_to(corte) < 0.1 + NA_GOLA:
			achados.append([a, pele[indices[t + 1]], pele[indices[t + 2]]])
	return achados


## A distância até o triângulo mais perto, e quanto o ponto está para fora dele.
func _mais_perto(p: Vector3, triangulos: Array) -> Dictionary:
	var longe := INF
	var fora := 0.0
	for t: Array in triangulos:
		var normal: Vector3 = ((t[2] - t[0]) as Vector3).cross(t[1] - t[0]).normalized() # na Godot, a frente do triângulo é no sentido do relógio
		var no_plano: Vector3 = p - normal * (p - t[0]).dot(normal)
		var u := Geometry3D.get_triangle_barycentric_coords(no_plano, t[0], t[1], t[2])
		if minf(u.x, minf(u.y, u.z)) < 0.0:
			no_plano = Geometry3D.get_closest_point_to_segment(p, t[0], t[1])
			for reta: Array in [[t[1], t[2]], [t[2], t[0]]]:
				var outro: Vector3 = Geometry3D.get_closest_point_to_segment(p, reta[0], reta[1])
				no_plano = outro if p.distance_to(outro) < p.distance_to(no_plano) else no_plano
		if p.distance_to(no_plano) < longe:
			longe = p.distance_to(no_plano)
			fora = (p - no_plano).dot(normal)
	return {"longe": longe, "fora": fora}


## Sentado no chão, no meio do movimento, o quadril e as mãos encostam, e o pé da perna dobrada aponta para onde o joelho aponta.
func _levantar() -> void:
	_esqueleto.reset_bone_poses()
	_pessoa.animacoes.play(_pessoa.animacao("levantar"), 0.0)
	var corpo := _malha("corpo")
	for instante: float in [1.2, 1.4, 1.6]:
		_pessoa.animacoes.seek(instante, true)
		var pele := _posta(corpo)
		var alturas := {"Hips": INF, "Hand.L": INF, "Hand.R": INF}
		var dados := corpo.mesh.surface_get_arrays(0)
		var n := (dados[Mesh.ARRAY_WEIGHTS] as PackedFloat32Array).size() / pele.size()
		for p in pele.size():
			for i in range(p * n, p * n + n):
				if dados[Mesh.ARRAY_WEIGHTS][i] > 0.5:
					var osso: String = corpo.skin.get_bind_name(dados[Mesh.ARRAY_BONES][i])
					osso = Dedos.fileira_do(osso.get_basename()) + osso.right(2) if "." in osso else osso
					for parte: String in alturas:
						if osso == parte or parte != "Hips" and osso.ends_with(parte.right(2)) and osso.get_basename() in ["Fingers", "Pontas", "Unhas", "Thumb", "PontaThumb"]:
							alturas[parte] = minf(alturas[parte], pele[p].y)
		for parte: String in alturas:
			conferir("levantar, %.1f s: %s no chão" % [instante, parte], absf(alturas[parte]) < NO_CHAO, alturas[parte])
		var lugares: Array = ["Thigh.R", "Shin.R", "Foot.R", "Toe.R"].map(func(osso: String) -> Vector3: return _esqueleto.global_transform * _esqueleto.get_bone_global_pose(_esqueleto.find_bone(osso)).origin)
		var virado := rad_to_deg(((lugares[1] - lugares[0]) as Vector3).slide(Vector3.UP).angle_to(((lugares[3] - lugares[2]) as Vector3).slide(Vector3.UP)))
		conferir("levantar, %.1f s: o pé aponta com o joelho" % instante, virado < PE_VIRADO, virado)
		var cai: float = absf(lugares[1].x - (lugares[0].x + lugares[2].x) / 2.0)
		conferir("levantar, %.1f s: o joelho não cai para o lado" % instante, cai < 0.12, cai)


func _malha(nome: String) -> MeshInstance3D:
	return _pessoa.find_children(nome, "MeshInstance3D", true, false)[0]


## Os pontos da malha na pose de agora, vistos pela pessoa.
func _posta(malha: MeshInstance3D) -> PackedVector3Array:
	var dados := malha.mesh.surface_get_arrays(0)
	var pontos: PackedVector3Array = dados[Mesh.ARRAY_VERTEX]
	var pesos: PackedFloat32Array = dados[Mesh.ARRAY_WEIGHTS]
	var ossos: PackedInt32Array = dados[Mesh.ARRAY_BONES]
	var n := pesos.size() / pontos.size()
	var da_pessoa := _pessoa.global_transform.affine_inverse() * _esqueleto.global_transform
	var leva: Array[Transform3D] = []
	for b in malha.skin.get_bind_count():
		leva.append(da_pessoa * _esqueleto.get_bone_global_pose(_esqueleto.find_bone(malha.skin.get_bind_name(b))) * malha.skin.get_bind_pose(b))
	var postos := PackedVector3Array()
	for p in pontos.size():
		var lugar := Vector3.ZERO
		for i in range(p * n, p * n + n):
			if pesos[i] > 0.0:
				lugar += leva[ossos[i]] * pontos[p] * pesos[i]
		postos.append(lugar)
	return postos
