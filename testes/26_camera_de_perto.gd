extends "res://testes/base.gd"
## A câmera: segurar o botão direito gira a normal, e F4 liga a terceira pessoa, no jogo e no Modo Editor.


func testar() -> void:
	await _girar_a_normal()
	var angulo := camera.global_basis
	var zoom := camera.size
	await teclar(KEY_F1)
	var quem := pessoa(3)
	editor._selecionar(quem)
	await teclar(KEY_F4)
	await quadros(4)
	conferir("F4 liga a terceira pessoa", camera.terceira_pessoa and camera.projection == Camera3D.PROJECTION_PERSPECTIVE)
	conferir("perto de quem está selecionado", camera.global_position.distance_to(quem.global_position) < 5.0, camera.global_position)
	var antes := camera.global_position
	await _arrastar_a_roda(Vector2(200, 0))
	conferir("arrastar com a roda do mouse gira em volta da pessoa", camera.global_position.distance_to(antes) > 1.0
			and absf(camera.global_position.distance_to(camera._foco) - antes.distance_to(camera._foco)) < 0.2, [antes, camera.global_position, camera._olhar])
	await _arrastar_a_roda(Vector2(0, -2000))
	conferir("olhando de baixo, não entra no chão", camera.global_position.y > 0.1, camera.global_position.y)
	await _arrastar_a_roda(Vector2(0, 100))

	await teclar(KEY_F1)
	await esperar(2.0)
	conferir("continua ligada no jogo, e segue o jogador", camera.terceira_pessoa and camera._foco.distance_to(jogador.global_position) < 1.5)
	var frente := -camera.global_basis.z.slide(Vector3.UP).normalized()
	var de := jogador.global_position
	segurar(KEY_W)
	await esperar(0.8)
	soltar(KEY_W)
	var andou := jogador.global_position - de
	conferir("W anda para onde a câmera olha", andou.length() > 0.5 and andou.normalized().dot(frente) > 0.9, andou)

	await teclar(KEY_F4)
	await quadros(4)
	conferir("F4 de novo, fora do Modo Editor, volta ao normal, com o mesmo ângulo e zoom", not camera.terceira_pessoa and camera.global_basis.is_equal_approx(angulo)
			and is_equal_approx(camera.size, zoom), camera.size)


## A câmera normal gira em volta de quem segue, e as teclas andam em relação à tela. Na guarda, o botão direito é da defesa.
func _girar_a_normal() -> void:
	var antes := camera.global_basis
	var foco := camera._foco
	await _arrastar_a_roda(Vector2(300, 0), MOUSE_BUTTON_RIGHT)
	conferir("segurar o botão direito e arrastar gira a câmera", not camera.global_basis.is_equal_approx(antes) and camera._foco.distance_to(foco) < 0.1, camera._giro)
	var direita := camera.global_basis.x.slide(Vector3.UP).normalized()
	var de := jogador.global_position
	segurar(KEY_D)
	await esperar(0.6)
	soltar(KEY_D)
	var andou := (jogador.global_position - de).normalized()
	conferir("e D anda para a direita da tela girada", andou.dot(direita) > 0.9, andou)
	var giro := camera._giro
	jogador.luta.em_guarda = true # o boneco de cubos não sabe lutar, mas a guarda é o que importa aqui
	await _arrastar_a_roda(Vector2(300, 0), MOUSE_BUTTON_RIGHT)
	conferir("em guarda, o botão direito defende e não gira", is_equal_approx(camera._giro, giro))
	jogador.luta.em_guarda = false
	await _arrastar_a_roda(Vector2(-300, 0), MOUSE_BUTTON_RIGHT)
	conferir("e volta", camera.global_basis.is_equal_approx(antes), camera._giro)


func _arrastar_a_roda(quanto: Vector2, botao := MOUSE_BUTTON_MIDDLE) -> void:
	var meio := Vector2(root.size) / 2.0
	await botao_do_mouse(meio, true, botao)
	var evento := InputEventMouseMotion.new()
	evento.position = meio
	evento.screen_relative = quanto
	evento.button_mask = MOUSE_BUTTON_MASK_MIDDLE if botao == MOUSE_BUTTON_MIDDLE else MOUSE_BUTTON_MASK_RIGHT
	Input.parse_input_event(evento)
	await quadros(3)
	await botao_do_mouse(meio + quanto, false, botao)
	await quadros()
