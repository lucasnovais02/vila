extends "res://testes/base.gd"
## Todo movimento está classificado em dados/movimentos.json, e os do corpo padrão funcionam: ninguém afunda no chão nem fica de costas.

const PADRAO := "mulher_p2"
## Movimentos que só um corpo tem, por enquanto.
const SO_DE := {"arremessar": "homem_p9", "subir_muro": "homem_p11", "subir_muro_espelhado": "homem_p11"}
const PESSOAS := "res://vila_modelos/pessoas/"
## Metros que um pé, mão ou cabeça pode ficar abaixo do chão.
const FUNDO := 0.12
const PONTAS: Array[String] = ["Head", "Hand.L", "Hand.R", "Toe.L", "Toe.R"]
## Os que levam o corpo, em metros: para a frente e para cima. O movimento é feito no lugar, e quem anda é a pessoa, pelo caminho gravado.
const LEVAM := {"pular_cerca": [3.2, 0.0], "rolar": [3.5, 0.0], "esquivar": [-2.0, 0.0], "subir_parede": [0.5, 1.5], "subir_na_beirada": [0.3, 2.1], "topo_da_escada": [1.2, 1.4], "subir_muro": [0.0, 1.0], "subir_muro_espelhado": [0.0, 1.0]}


func testar() -> void:
	var classes := Tabela.ler("res://dados/movimentos.json")
	var classificados: Array[String] = []
	for classe: String in classes:
		for acao: String in classes[classe].movimentos:
			conferir("%s está em uma classe só" % acao, not acao in classificados)
			classificados.append(acao)
	for arquivo in ResourceLoader.list_directory(PESSOAS):
		if arquivo.ends_with(".glb"):
			var modelo := (load(PESSOAS + arquivo) as PackedScene).instantiate()
			var tocador := modelo.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
			var fora := Array(tocador.get_animation_list()).filter(func(nome: String) -> bool: return not nome in classificados)
			conferir("%s: todos os movimentos têm classe" % arquivo, fora.is_empty(), fora)
			modelo.free()
	_conferir_corpo(PADRAO, classificados.filter(func(acao: String) -> bool: return not SO_DE.has(acao)))
	for acao: String in SO_DE:
		_conferir_corpo(SO_DE[acao], [acao])


func _conferir_corpo(corpo: String, acoes: Array) -> void:
	var pessoa := Montagem.montar({"cabeca": PADRAO, "corpo": corpo})
	mundo.add_child(pessoa)
	var esqueleto := pessoa.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	for acao: String in acoes:
		conferir("%s existe" % acao, pessoa.sabe(acao))
		if not pessoa.sabe(acao):
			continue
		var baixo := 9.0
		var quadril: Array[Vector3] = []
		pessoa.animacoes.play(acao, 0.0)
		for q in 21:
			pessoa.animacoes.seek(pessoa.animacoes.get_animation(acao).length * minf(q / 20.0, 0.999), true)
			for ponta in PONTAS:
				baixo = minf(baixo, _osso(pessoa, esqueleto, ponta).y)
			quadril.append(_osso(pessoa, esqueleto, "Hips"))
		conferir("%s: não afunda no chão" % acao, baixo > -FUNDO or LEVAM.has(acao), baixo) # ao subir, o chão fica para trás
		if LEVAM.has(acao):
			var foi := pessoa.caminho(acao, 1.0)
			conferir("%s: leva o corpo para onde deve" % acao, absf(foi.x - LEVAM[acao][0]) < 0.6 and absf(foi.y - LEVAM[acao][1]) < 0.3, foi)
			conferir("%s: e é feito no lugar" % acao, absf(quadril[-1].z - quadril[0].z) < 0.05, quadril[-1] - quadril[0])
	if "subir_escada" in acoes:
		pessoa.animacoes.play("subir_escada", 0.0)
		pessoa.animacoes.seek(0.1, true)
		conferir("sobe a escada de frente para ela", _osso(pessoa, esqueleto, "Hand.L").z > _osso(pessoa, esqueleto, "Head").z + 0.1)
	pessoa.free()


func _osso(pessoa: Node3D, esqueleto: Skeleton3D, nome: String) -> Vector3:
	return pessoa.to_local(esqueleto.global_transform * esqueleto.get_bone_global_pose(esqueleto.find_bone(nome)).origin)
