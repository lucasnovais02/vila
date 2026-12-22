extends "res://testes/base.gd"
## A tecla 9 guarda o que está estranho: os últimos segundos de quem está perto, com a pose final, e a frase do dono.


func testar() -> void:
	var relato := cena.get_node("Relato") as Relato
	var observador := cena.get_node("Observador") as Observador
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"))
	Pessoas.npcs["npc90"] = {"molde": "feminino", "pecas": {"cabeca": "mulher_p2", "corpo": "mulher_p2"}}
	jogador = mundo.criar("npc90", Transform3D(Basis.IDENTITY, Vector3(-14, 0, 8)))
	mundo.adicionar(jogador)
	mundo.definir_jogador(jogador)
	await esperar(1.0)
	jogador.luta.alternar_guarda()
	await esperar(Gravador.SEGUNDOS)
	await segurar(KEY_D)
	await esperar(0.5)
	await soltar(KEY_D)
	await esperar(0.2)
	await _tecla(KEY_9)
	conferir("9 abre a caixa e o jogo espera", relato.visible and paused)
	var antes := jogador
	await _tecla(KEY_8)
	await _tecla(KEY_F2)
	conferir("escrevendo, as teclas do Observador não agem", mundo.jogador == antes and Engine.time_scale == 1.0)
	relato.get_node("%Frase").text = "  o braço entra no peito "
	await _tecla(KEY_ENTER)
	conferir("Enter guarda e o jogo continua", not relato.visible and not paused and observador.is_processing_input())
	var pastas := DirAccess.get_directories_at(Relato.PASTA)
	conferir("há um relato só", pastas.size() == 1, pastas)
	var dados: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(Relato.PASTA.path_join(pastas[0]).path_join("relato.json")))
	conferir("com a frase", dados.frase == "o braço entra no peito", dados.frase)
	conferir("e quem estava no centro", int(dados.centro) == mundo.id_de(jogador))
	conferir("com os últimos segundos, e só eles", dados.momentos.size() == int(Gravador.SEGUNDOS * Gravador.POR_SEGUNDO), dados.momentos.size())
	var ele: Dictionary = dados.momentos[-1].pessoas[str(mundo.id_de(jogador))]
	conferir("ele estava em guarda, no lugar certo", ele.guarda and Gravador.lugar(ele.onde).origin.distance_to(jogador.global_position) < 0.05, ele.acao)
	var andou: Array = dados.comandos.filter(func(c: Array) -> bool: return "andar_direita" in c[1])
	conferir("com as teclas apertadas, uma vez só", andou.size() == 1 and dados.comandos[-1][1].is_empty(), dados.comandos)
	conferir("e quanto tempo ficaram apertadas", absf(dados.comandos[-1][0] - andou[0][0] - 0.5) < 0.1)
	conferir("com a pose de cada osso", ele.ossos.size() == _ossos(jogador) and ele.ossos.size() > 0, ele.ossos.size())

	await _tecla(KEY_9)
	await _tecla(KEY_ESCAPE)
	conferir("Esc desiste, sem guardar nem abrir o menu", not relato.visible and not paused and not menu.visible and DirAccess.get_directories_at(Relato.PASTA).size() == 1)
	await _tecla(KEY_F3)
	await _tecla(KEY_9)
	await _tecla(KEY_ESCAPE)
	conferir("congelado, continua congelado depois", paused and observador.congelado)


func _ossos(quem: Humano) -> int:
	var esqueletos := quem.aparencia.find_children("*", "Skeleton3D", true, false)
	return 0 if esqueletos.is_empty() else (esqueletos[0] as Skeleton3D).get_bone_count()


## Com o tempo parado não há passo da física para esperar.
func _tecla(tecla: Key) -> void:
	await segurar(tecla)
	await soltar(tecla)
