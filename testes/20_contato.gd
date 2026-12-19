extends "res://testes/base.gd"
## Ninguém atravessa o que usa: mãos na caixa pequena e na grande, e quadril no banco.
## Vale para os modelos de fora, que têm ossos. Os contatos são acertados ao converter, por animar_de_fora.mjs.

const PASTA := "res://cenas/aparencias/vault/"


func testar() -> void:
	teclado(false)
	for arquivo in ResourceLoader.list_directory(PASTA):
		await _conferir_modelo(arquivo.get_basename(), (load(PASTA + arquivo) as PackedScene).instantiate())
	for arquivo in ResourceLoader.list_directory("res://vila_modelos/pessoas/"):
		if arquivo.ends_with(".glb"):
			var corpo := arquivo.get_basename()
			await _conferir_modelo("peças, corpo " + corpo, Montagem.montar({"cabeca": "cargo_pants_girl", "corpo": corpo}))


func _conferir_modelo(nome: String, aparencia: Node) -> void:
	var quem := (load(Pessoas.CORPO) as PackedScene).instantiate() as Humano
	aparencia.name = "Aparencia"
	quem.add_child(aparencia)
	mundo.add_child(quem)
	await por(quem, Vector3(-12, 0, -20))

	var caixa := mundo.criar("caixa", Transform3D(Basis.IDENTITY, Vector3(-12, 0, -19.4)))
	mundo.adicionar(caixa)
	quem.carregador.pegar(caixa)
	await esperar(0.8)
	var esquerda := caixa.to_local(_osso(quem, "Hand.L"))
	var direita := caixa.to_local(_osso(quem, "Hand.R"))
	conferir("%s: as mãos ficam nos lados da caixa" % nome, _no_lado(esquerda.x) and _no_lado(-direita.x), [esquerda, direita])
	conferir("%s: a caixa não entra no corpo" % nome, quem.to_local(caixa.global_position).z > 0.3)
	quem.direcao = Vector3.BACK
	await esperar(0.9)
	esquerda = caixa.to_local(_osso(quem, "Hand.L"))
	conferir("%s: e continuam ao andar" % nome, _no_lado(esquerda.x), esquerda)
	quem.direcao = Vector3.ZERO
	quem.carregador.soltar()
	mundo.retirar(caixa)
	caixa.free()

	var grande := objeto("caixa_grande") as CargaPesada
	var alca := grande.get_node("Sul") as Alca
	quem.ocupacao.ocupar(alca)
	await esperar(1.0)
	var mao := grande.to_local(_osso(quem, "Hand.L"))
	conferir("%s: empurra a caixa grande, e não o ar" % nome, mao.y < 0.72 and mao.z > 0.5 and mao.z < 0.66, mao)
	quem.ocupacao.soltar_e_afastar()

	var assento := objeto("banco").get_node("Assento1") as Assento
	quem.ocupacao.ocupar(assento)
	await esperar(1.0)
	var quadril := assento.to_local(_osso(quem, "Hips"))
	conferir("%s: senta no assento, sem atravessar o encosto" % nome, quadril.z > 0.05 and quadril.z < 0.2 and quadril.y > 0.48 and quadril.y < 0.62, quadril)
	quem.ocupacao.soltar()
	quem.free()


func _osso(quem: Humano, nome: String) -> Vector3:
	var esqueleto := quem.aparencia.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	return esqueleto.global_transform * esqueleto.get_bone_global_pose(esqueleto.find_bone(nome)).origin


## A caixa tem 0,165 de cada lado do meio.
func _no_lado(x: float) -> bool:
	return x > 0.16 and x < 0.27
