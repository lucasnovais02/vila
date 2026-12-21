extends "res://testes/base.gd"
## Ao andar, correr e ficar parado, a cabeça olha para a frente e quase não balança, em todos os corpos.

const CORPOS: Array[String] = ["cargo_pants_girl", "guild_tailor", "homem_base", "mulher_p2", "mulher_sombra"]
const MOVIMENTOS: Array[String] = ["andar", "carregar_andar", "correr", "parado"]
## Graus.
const PARA_CIMA := 6.0
const BALANCO := 9.0


func testar() -> void:
	for nome in CORPOS:
		var pessoa := Montagem.montar({"cabeca": nome, "corpo": nome})
		mundo.add_child(pessoa)
		var esqueleto := pessoa.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
		var osso := esqueleto.find_bone("Head")
		var solta := esqueleto.get_bone_global_rest(osso).basis.inverse()
		var tocador := pessoa.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
		for movimento in MOVIMENTOS:
			var animacao := pessoa.animacao(movimento)
			tocador.play(animacao, 0.0)
			var alto := -90.0
			var baixo := 90.0
			for q in 20:
				tocador.seek(tocador.get_animation(animacao).length * q / 20.0, true)
				var frente := (esqueleto.get_bone_global_pose(osso).basis * solta) * Vector3.BACK
				var graus := rad_to_deg(asin(clampf(frente.y, -1.0, 1.0)))
				alto = maxf(alto, graus)
				baixo = minf(baixo, graus)
			var certo := alto < PARA_CIMA and alto - baixo < (BALANCO if movimento != "parado" else BALANCO * 2.0)
			conferir("%s, %s: olha para a frente" % [nome, movimento], certo, [baixo, alto])
		pessoa.free()
