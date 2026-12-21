extends "res://testes/base.gd"
## Os corpos sem roupa: perto do joelho, a pele segue só a perna. Se ainda seguir o quadril, a coxa amassa ao dobrar.

const CORPOS: Array[String] = ["homem_base", "mulher_base", "mulher_detalhada", "mulher_facetada", "mulher_meshy", "mulher_meshy_2", "mulher_p2", "mulher_rodin", "mulher_sombra"]
## Metros acima do joelho em que o quadril já não pode mandar. Mais para cima, a coxa se solta dele aos poucos. Com o defeito, aqui havia 0,4.
const PERTO := 0.04
## Daqui para baixo, o quadril não puxa nada que se veja. Malha de triângulos grandes passa um pouco mais.
const MANDA := 0.1


func testar() -> void:
	for nome in CORPOS:
		var pessoa := Montagem.montar({"cabeca": nome, "corpo": nome})
		mundo.add_child(pessoa)
		var malha := pessoa.find_child("corpo", true, false) as MeshInstance3D
		var esqueleto := malha.get_parent() as Skeleton3D
		var joelho := esqueleto.get_bone_global_rest(esqueleto.find_bone("Shin.L")).origin.y
		var dados := malha.mesh.surface_get_arrays(0)
		var pontos: PackedVector3Array = dados[Mesh.ARRAY_VERTEX]
		var ossos: PackedInt32Array = dados[Mesh.ARRAY_BONES]
		var pesos: PackedFloat32Array = dados[Mesh.ARRAY_WEIGHTS]
		var maior := 0.0
		for i in pontos.size():
			if absf(pontos[i].x) > 0.2 or pontos[i].y > joelho + PERTO:
				continue
			for k in range(i * 4, i * 4 + 4):
				if malha.skin.get_bind_name(ossos[k]) == "Hips":
					maior = maxf(maior, pesos[k])
		conferir("%s: do joelho para baixo, nada segue o quadril" % nome, maior < MANDA, maior)
		pessoa.free()
