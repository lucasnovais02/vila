extends "res://testes/base.gd"
## Roda dentro de um jogo novo, feito por novo_jogo/criar.mjs, e prova que a base funciona sem o Vila.
## Uso: node testes/rodar.mjs novo_jogo


func testar() -> void:
	conferir("só o que é do jogo novo está no mapa", mundo.itens.map(mundo.tipo_de) == ["npc01", "npc02", "caixa", "lugar"])
	conferir("e só as pessoas dele existem", Pessoas.npcs.size() == 2)
	var outro := pessoa(2)
	await segurar(KEY_D)
	await esperar(1.0)
	conferir("o jogador anda com o teclado", animacao(jogador) == "andar" and jogador.global_position.x > 0.5, jogador.global_position)
	await soltar(KEY_D)
	await por(jogador, Vector3(0, 0, 1.2), objeto("caixa").global_position)
	await teclar(KEY_E)
	await esperar(1.5)
	conferir("pega a caixa", jogador.carregador.item == objeto("caixa"))
	await teclar(KEY_E)
	await esperar(1.0)
	conferir("e solta", jogador.carregador.item == null)
	conferir("os caminhos ficam prontos", await esperar_caminhos())
	await por(jogador, Vector3(-9, 0, -9))
	outro.cabeca.obedecer(_levar_caixa())
	await ate(func() -> bool: return lugar("X").contem(objeto("caixa").global_position) and outro.carregador.item == null, 40.0)
	conferir("o morador obedece e leva a caixa", lugar("X").contem(objeto("caixa").global_position), objeto("caixa").global_position)
	await por(jogador, outro.global_position + Vector3(0, 0, 0.9), outro.global_position)
	var antes := outro.vida.atual
	jogador.luta.alternar_guarda()
	await esperar(0.4)
	jogador.luta.golpear_em_sequencia()
	await ate(func() -> bool: return outro.vida.atual < antes, 2.0)
	conferir("luta", outro.vida.atual < antes)
	jogador.luta.sair_da_guarda()
	await teclar(KEY_F1)
	conferir("o Modo Editor abre", editor.ativo)
	conferir("e salva o mapa", mundo.salvar())
	await teclar(KEY_F1)
	await teclar(KEY_ESCAPE)
	conferir("o menu abre", menu.visible and paused)
	await teclar(KEY_ESCAPE)
	var onde := outro.global_position
	progresso.guardar()
	await abrir()
	conferir("fechar e abrir volta de onde parou", pessoa(2).global_position.distance_to(onde) < 0.3, pessoa(2).global_position)
	change_scene_to_file(TelaInicial.CENA)
	await quadros(3)
	var tela := current_scene as TelaInicial
	conferir("a tela inicial é a primeira, com o nome deste jogo", ProjectSettings.get_setting("application/run/main_scene") == TelaInicial.CENA and tela.get_node("%Nome").text == "Vila testes")
	conferir("e mostra o jogo guardado", tela._botao_de_entrar(1).text.contains("Dia 1"), tela._botao_de_entrar(1).text)


## A caixa vai de um lugar criado em volta dela até o X.
func _levar_caixa() -> Rotina:
	var de := mundo.criar("lugar", Transform3D(Basis.IDENTITY, objeto("caixa").global_position.slide(Vector3.UP)))
	mundo.adicionar(de)
	return ordem_de_levar((de as Lugar).nome, "X")
