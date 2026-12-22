extends "res://testes/base.gd"
## Casas e cenário de fora: ninguém atravessa, e os NPCs dão a volta.

const ONDE := Vector3(-16, 0, -22)

var moca: Humano


func testar() -> void:
	moca = pessoa(2)
	moca.cabeca.definir_rotina("")
	teclado(false)
	conferir("as peças aparecem na lista do editor", ["casinha_lowpoly", "casinha_voxel", "arvore_carvalho"].all(
			func(tipo: String) -> bool: return tipo in mundo.tipos_de_objeto()))

	await _dar_a_volta("casinha_lowpoly")
	await _dar_a_volta("casinha_voxel")
	await _dar_a_volta("arvore_carvalho")

	var pavimento := cena.get_node("Cenario/Chao/raiz/praca") as MeshInstance3D
	for rumo: Vector3 in [Medidas.NORTE, Medidas.LESTE]:
		conferir("há estrada da praça até a beirada", range(5, 45, 5).all(func(metros: int) -> bool:
				return not Formas.toque(pavimento, rumo * metros + Vector3.UP, Vector3.DOWN).is_empty()), rumo)

	# a copa da árvore não barra ninguém
	var arvore := await _colocar("arvore_carvalho_grande")
	await por(jogador, ONDE + Vector3(1.4, 0, 3))
	await andar(jogador, Vector3.FORWARD, 4.0)
	conferir("passa embaixo da copa", jogador.global_position.z < ONDE.z - 2.0, jogador.global_position)
	await _tirar(arvore)


func _dar_a_volta(tipo: String) -> void:
	var peca := await _colocar(tipo)
	await por(jogador, ONDE + Vector3(0, 0, 5))
	await andar(jogador, Vector3.FORWARD, 5.0)
	conferir("%s: não atravessa" % tipo, jogador.global_position.z > ONDE.z, jogador.global_position)
	await por(jogador, Vector3(0, 0, 8))
	await por(moca, ONDE + Vector3(0, 0, 5))
	moca.cabeca.ir_ate(ONDE + Vector3(0, 0, -5))
	var resultado: Cabeca.Resultado = await moca.cabeca.terminou
	conferir("%s: o NPC dá a volta" % tipo, resultado == Cabeca.Resultado.FEZ and moca.global_position.distance_to(ONDE + Vector3(0, 0, -5)) < 0.6, moca.global_position)
	await _tirar(peca)


func _colocar(tipo: String) -> Node3D:
	var peca := mundo.criar(tipo, Transform3D(Basis.IDENTITY, ONDE))
	mundo.adicionar(peca)
	await _refazer()
	return peca


func _tirar(peca: Node3D) -> void:
	mundo.retirar(peca)
	peca.queue_free()
	await quadros()


## O cálculo roda em segundo plano e no tempo real.
func _refazer() -> void:
	var caminhos := get_first_node_in_group(Caminhos.GRUPO) as Caminhos
	var antes := caminhos.navigation_mesh
	caminhos.refazer()
	while caminhos.navigation_mesh == antes:
		OS.delay_msec(5)
		await physics_frame
	await esperar(0.2)
