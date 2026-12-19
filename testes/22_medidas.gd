extends "res://testes/base.gd"
## Peso, altura e as outras medidas do corpo: números na tabela, com limites por tipo, sem malha nova.

const CORPO := "fazendeiro"


func testar() -> void:
	teclado(false)
	var limites: Dictionary = Montagem.medidas_de(CORPO).limites
	for modelo in ResourceLoader.list_directory("res://vila_modelos/pessoas/"):
		if not modelo.ends_with(".glb"):
			continue
		var quem := _criar(modelo.get_basename(), {})
		for medida: String in Montagem.medidas_de(modelo.get_basename()).limites:
			if medida != "altura" and _corpo(quem).find_blend_shape_by_name(medida) < 0:
				conferir("%s sabe mudar %s" % [modelo, medida], false)
		quem.free()
	conferir("todo modelo tem todas as medidas do seu tipo", true)

	var comum := _criar(CORPO, {})
	var gordo := _criar(CORPO, {"peso": 0.8, "barriga": 9.0})
	conferir("cada um com as suas", is_equal_approx(_valor(gordo, "peso"), 0.8) and _valor(comum, "peso") == 0.0)
	conferir("o tipo de corpo põe o limite", is_equal_approx(_valor(gordo, "barriga"), limites.barriga[1]), _valor(gordo, "barriga"))
	conferir("usando a mesma malha", _corpo(gordo).mesh == _corpo(comum).mesh)

	# quem muda de altura continua pisando no chão e segurando uma caixa do mesmo tamanho
	var alto := _criar(CORPO, {"altura": 1.08})
	await por(alto, Vector3(-12, 0, -20))
	await por(comum, Vector3(-15, 0, -20))
	conferir("mais alto, com os pés no chão", _osso(alto, "Head").y - _osso(comum, "Head").y > 0.08 and _osso(alto, "Toe.L").y < 0.1,
			[_osso(alto, "Head").y, _osso(comum, "Head").y])
	var caixa := mundo.criar("caixa", Transform3D(Basis.IDENTITY, Vector3(-12, 0, -19.4)))
	mundo.adicionar(caixa)
	alto.carregador.pegar(caixa)
	await esperar(0.6)
	conferir("a caixa não cresce com ele", caixa.global_basis.get_scale().is_equal_approx(Vector3.ONE), caixa.global_basis.get_scale())
	alto.carregador.soltar()
	await esperar(0.3)

	await por(gordo, Vector3(-9, 0, -20))
	var livre := comum.aparencia.ponto_carga.position.z
	conferir("a barriga afasta a caixa do corpo", gordo.aparencia.ponto_carga.position.z > livre + 0.08)

	# a tabela pode misturar o tipo com o que é de cada um
	Pessoas.moldes["gordinho"] = {"aparencia": "rapaz", "medidas": {"peso": 0.5}, "pecas": {"cabeca": CORPO, "corpo": CORPO}}
	Pessoas.npcs["npc90"] = {"molde": "gordinho"}
	var pela_tabela := Pessoas.criar("npc90") as Humano
	mundo.add_child(pela_tabela)
	conferir("um molde pode dizer as medidas", is_equal_approx(_valor(pela_tabela, "peso"), 0.5))
	for quem: Humano in [comum, gordo, alto, pela_tabela]:
		quem.free()


func _criar(modelo: String, medidas: Dictionary) -> Humano:
	var quem := (load(Pessoas.CORPO) as PackedScene).instantiate() as Humano
	var aparencia := Montagem.montar({"cabeca": modelo, "corpo": modelo}, {}, medidas)
	aparencia.name = "Aparencia"
	quem.add_child(aparencia)
	mundo.add_child(quem)
	return quem


func _corpo(quem: Humano) -> MeshInstance3D:
	return quem.aparencia.find_child("corpo", true, false) as MeshInstance3D


func _valor(quem: Humano, medida: String) -> float:
	return _corpo(quem).get_blend_shape_value(_corpo(quem).find_blend_shape_by_name(medida))


func _osso(quem: Humano, nome: String) -> Vector3:
	var esqueleto := quem.aparencia.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	return esqueleto.global_transform * esqueleto.get_bone_global_pose(esqueleto.find_bone(nome)).origin
