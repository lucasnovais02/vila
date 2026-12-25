extends "res://testes/base.gd"
## Quem cai por um instante só, no meio de um passo, aterrissa sem a mão saltar: eram três movimentos misturados.

const CORPOS := ["homem_p13", "mulher_p5", "mulher_p6"]
## Segundos andando e caindo.
const PASSO := [0.07, 0.1]
const QUEDA := [0.03, 0.05, 0.07]
## Metros que a mão anda em um quadro. Uma queda comum chega a 0,2.
const SALTO := 0.26


func testar() -> void:
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"))
	for corpo: String in CORPOS:
		Pessoas.npcs["npc88"] = {"molde": "homem", "pecas": {"cabeca": "careca_homem_2", "corpo": corpo}}
		var quem := mundo.criar("npc88", Transform3D(Basis.IDENTITY, Vector3(-20, 0, 20))) as Humano
		mundo.adicionar(quem)
		quem.cabeca.definir_rotina("")
		quem.set_physics_process(false)
		var esqueleto: Skeleton3D = quem.aparencia.find_children("*", "Skeleton3D", true, false)[0]
		for passo: float in PASSO:
			for queda: float in QUEDA:
				quem.animador.ficar_ja("parado")
				await esperar(0.3)
				quem.animador.ficar("andar_esquerda")
				await esperar(passo)
				quem.animador.cair()
				await esperar(queda)
				quem.animador.fazer("aterrissar")
				var antes := {}
				var pior := 0.0
				for i in 20:
					await process_frame
					for osso: String in ["Hand.L", "Hand.R"]:
						var onde := esqueleto.get_bone_global_pose(esqueleto.find_bone(osso)).origin * esqueleto.global_basis.get_scale().y
						pior = maxf(pior, onde.distance_to(antes.get(osso, onde)))
						antes[osso] = onde
				conferir("%s, %.2f s andando e %.2f caindo: a mão não salta" % [corpo, passo, queda], pior < SALTO, pior)
		quem.set_physics_process(true)
		quem.global_position.y = 2.2 # e de verdade, do ar até o chão: cai, amortece ou pousa
		var passos := {}
		for i in 90:
			await physics_frame
			passos[quem.animador.acao] = true
		conferir("%s: caindo de verdade, amortece, e o pouso não toca por baixo" % corpo, passos.has("aterrissar") and not passos.has("pousar"), passos.keys())
		mundo.retirar(quem)
		quem.free()
