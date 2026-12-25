extends "res://testes/base.gd"
## Os olhos da npc61 e da npc62 (cabeça com "iris"): vão antes da cabeça, não passam do limite, voltam ao centro e, parados, dão pulinhos. As cabeças de antes não mudam.

const DE_ANTES := "npc60"
const VIVOS: Array[String] = ["npc61", "npc62"]
const LUGAR := Vector3(-20, 0, 20)


func testar() -> void:
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"), true)
	Pessoas.npcs.merge(Tabela.ler("res://dados_do_jogo/npcs.json"), true)
	var antiga := _criar(DE_ANTES, 0)
	var vivas: Array = VIVOS.map(func(npc: String) -> Humano: return _criar(npc, VIVOS.find(npc) + 1))
	await esperar(0.5)
	conferir("%s não move a íris" % DE_ANTES, not antiga.aparencia.com_iris)
	for i in VIVOS.size():
		await _conferir_olhos(VIVOS[i], vivas[i])


## Longe, para uma não chamar a atenção da outra
func _criar(npc: String, vez: int) -> Humano:
	var quem := mundo.criar(npc, Transform3D(Basis.IDENTITY, LUGAR + Vector3.RIGHT * 8.0 * vez)) as Humano
	mundo.adicionar(quem)
	quem.cabeca.definir_rotina("")
	return quem


func _conferir_olhos(npc: String, quem: Humano) -> void:
	var t: Dictionary = Expressao.tabela.olhos
	conferir("%s move a íris" % npc, quem.aparencia.com_iris)
	conferir("%s: a malha tem a marca da íris nos dois olhos" % npc, _olhos_marcados(quem) == 2, _olhos_marcados(quem))
	quem.atencao.set_physics_process(false)
	quem.aparencia.olhar_para(null, false, false, false) # podia já estar olhando para o lado
	await esperar(1.5)
	# alguém aparece à esquerda, ao alcance do pescoço
	quem.aparencia.olhar_para(quem.global_position + Vector3(2.0, 1.55, 2.0), false, false, false)
	await esperar(0.1)
	conferir("%s: os olhos chegam antes da cabeça" % npc, _onde(quem).x > t.lado * 0.9 and quem.aparencia._olhar.giro.x < 0.4, [_onde(quem), quem.aparencia._olhar.giro])
	await esperar(2.0)
	conferir("%s: a cabeça chega, e os olhos voltam ao meio" % npc, absf(_onde(quem).x) <= t.pulinho[0] + 0.03 and quem.aparencia._olhar.giro.x > 0.7, [_onde(quem), quem.aparencia._olhar.giro])
	quem.aparencia.olhar_para(null, false, false, false)
	await esperar(2.0)
	var trocas := 0
	var maior := Vector2.ZERO
	var antes := _onde(quem)
	for i in 1800: # o intervalo é sorteado
		await physics_frame
		var agora := _onde(quem)
		if agora.distance_to(antes) > 0.01:
			trocas += 1
		antes = agora
		maior = maior.max(agora.abs())
	conferir("%s: parada, os olhos dão pulinhos" % npc, trocas >= 3, trocas)
	conferir("%s: os pulinhos são pequenos" % npc, maior.x <= t.pulinho[0] + 0.01 and maior.y <= t.pulinho[1] + 0.01, maior)
	quem.atencao.set_physics_process(true)


func _onde(quem: Humano) -> Vector2:
	var valor: Variant = _malha(quem).get_instance_shader_parameter("olhar")
	return Vector2.ZERO if valor == null else valor


func _olhos_marcados(quem: Humano) -> int:
	var pontos := _malha(quem).mesh.surface_get_arrays(0)
	var marcas: PackedFloat32Array = pontos[Mesh.ARRAY_CUSTOM0]
	var de_cada := marcas.size() / (pontos[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	var lados := {}
	for i in range(0, marcas.size(), de_cada):
		if is_equal_approx(marcas[i], -1.0):
			lados[signf(marcas[i + 3])] = true
	return lados.size()


func _malha(quem: Humano) -> MeshInstance3D:
	return quem.aparencia.find_child("cabeca", true, false) as MeshInstance3D
