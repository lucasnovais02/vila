extends "res://testes/base.gd"
## Roupa de vestir: uma peça a mais, que serve em corpos diferentes e esconde só a pele que cobre.

const CALCA := "calca_larga"


func testar() -> void:
	teclado(false)
	for corpo: String in ["mulher_base", "homem_base"]:
		var nua := _criar(corpo, {})
		var vestida := _criar(corpo, {"calca": CALCA}, {"calca": "#7a5a3a"}, {"peso": 0.8})
		await quadros()
		var calca := _malha(vestida, "calca")
		conferir("%s: a calça entra, no esqueleto do corpo" % corpo, calca != null and calca.get_node(calca.skeleton) == calca.get_parent())
		conferir("%s: a pele coberta some, só em quem está de calça" % corpo, _coberto(vestida) > 0 and _coberto(nua) == 0, _coberto(vestida))
		conferir("%s: o peito continua à mostra" % corpo, _coberto(vestida) & (1 << 6) == 0)
		conferir("%s: a calça muda de cor e engorda junto" % corpo, calca.get_instance_shader_parameter("cor_2").w == 1.0
				and is_equal_approx(calca.get_blend_shape_value(calca.find_blend_shape_by_name("peso")), 0.8))
		conferir("%s: as alturas da calça e do corpo combinam" % corpo, absf(calca.get_aabb().position.y - _malha(nua, "corpo").get_aabb().position.y) < 0.04,
				[calca.get_aabb().position.y, _malha(nua, "corpo").get_aabb().position.y])
		nua.free()
		vestida.free()


	# os pés de outro modelo são uma peça do corpo. Dentro de um sapato, somem
	var descalca := _criar("mulher_sombra", {"pes": "pes_rodin"})
	var calcada := _criar("mulher_sombra", {"pes": "pes_rodin", "calca": CALCA})
	await quadros()
	conferir("os pés trocados entram, e os do corpo somem", _malha(descalca, "pes") != null and _coberto(descalca) == 1 << 30, _coberto(descalca))
	conferir("a borda dos pés encosta no corte do corpo", absf(_malha(descalca, "pes").get_aabb().end.y - 0.175) < 0.01, _malha(descalca, "pes").get_aabb().end.y)
	conferir("com calça e sapato, não há pés", _malha(calcada, "pes") == null and _malha(calcada, "calca") != null)
	descalca.free()
	calcada.free()

	# quem tem os olhos marcados pisca, cada um no seu tempo
	var a := Montagem.montar({"cabeca": "rosto_mulher", "corpo": "mulher_sombra"})
	var b := Montagem.montar({"cabeca": "rosto_mulher", "corpo": "mulher_sombra"})
	conferir("duas pessoas não piscam juntas", _pisca(a) > 0.0 and _pisca(b) > 0.0 and _pisca(a) != _pisca(b), [_pisca(a), _pisca(b)])
	a.free()
	b.free()


func _pisca(pessoa: Aparencia) -> float:
	return _malha(pessoa, "cabeca").get_instance_shader_parameter("pisca")


func _criar(corpo: String, roupas: Dictionary, cores := {}, medidas := {}) -> Aparencia:
	var pessoa := Montagem.montar({"cabeca": corpo, "corpo": corpo}.merged(roupas), cores, medidas)
	mundo.add_child(pessoa)
	return pessoa


func _malha(pessoa: Aparencia, nome: String) -> MeshInstance3D:
	return pessoa.find_child(nome, true, false) as MeshInstance3D


func _coberto(pessoa: Aparencia) -> int:
	return _malha(pessoa, "corpo").get_instance_shader_parameter("coberto")
