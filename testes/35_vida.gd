extends "res://testes/base.gd"
## A vida de teste: dez golpes matam, o morto fica no chão e não responde, e o 5 revive todos, jogando ou no Modo Editor.

var _a: Humano
var _b: Humano


func testar() -> void:
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"))
	_a = _criar(Vector3(14, 0, 14))
	_b = _criar(Vector3(14, 0, 14.8))
	mundo.definir_jogador(_a)
	await por(_a, Vector3(14, 0, 14))
	_a.luta.alternar_guarda()
	conferir("sem ferida, a vida não aparece", not _b.vida.visible)
	var golpes := 0
	while not _b.vida.morta() and golpes < 20:
		await por(_a, Vector3(14, 0, 14), Vector3(14, 0, 15))
		await por(_b, Vector3(14, 0, 14.8), Vector3(14, 0, 14))
		_a.luta.golpear("soco_curto")
		golpes += 1
		await esperar(0.6)
		if golpes == 1:
			conferir("o golpe tira vida, e ela aparece", _b.vida.atual == Vida.TOTAL - 1 and _b.vida.visible, _b.vida.text)
			conferir("e empurra para longe", _b.global_position.distance_to(_a.global_position) > 0.88, _b.global_position.distance_to(_a.global_position))
	conferir("morre com dez golpes", golpes == 10, golpes)
	await esperar(8.0)
	conferir("e não levanta", _b.tombo.no_chao() and _b.aparencia.ponto_cabeca.global_position.y < 0.6, _b.aparencia.ponto_cabeca.global_position.y)
	_b.cabeca.obedecer(Rotina.criar("esperar"))
	conferir("morto não obedece nem conversa", not _b.cabeca.esta_esperando() and not (_b.get_node("Conversa") as Interagivel).aceita(_a))
	teclado(false)
	await por(_a, Vector3(14, 0, 13))
	await andar(_a, Vector3.BACK, 2.5)
	conferir("ninguém esbarra onde ele estava", _a.global_position.z > 15.5, _a.global_position.z)
	teclado(true)

	var guardado := _b.guardar()
	conferir("a morte fica no progresso", guardado.vida == 0)
	await teclar(KEY_5)
	await esperar(4.0)
	conferir("5 revive, com a vida cheia", not _b.vida.morta() and not _b.tombo.preso() and animacao(_b) == "parado" and not _b.vida.visible, animacao(_b))
	_b.religar(guardado, mundo)
	await esperar(0.5)
	conferir("e volta morto do progresso", _b.vida.morta() and _b.tombo.no_chao())
	await teclar(KEY_F1)
	await teclar(KEY_5)
	await quadros(3)
	conferir("no Modo Editor, 5 revive na hora", not _b.vida.morta() and not _b.tombo.preso() and _b.aparencia.ponto_cabeca.global_position.y > 1.3, _b.aparencia.ponto_cabeca.global_position.y)
	await teclar(KEY_F1)
	await _sequencia()


## Clicar pouco antes de o soco acabar emenda o próximo, que espera o primeiro.
func _sequencia() -> void:
	await por(_a, Vector3(14, 0, 14), Vector3(14, 0, 15))
	await por(_b, Vector3(14, 0, 14.7), Vector3(14, 0, 14))
	if not _a.luta.em_guarda:
		_a.luta.alternar_guarda()
	await por(_b, Vector3(14, 0, 15.3), Vector3(14, 0, 14))
	_a.luta.golpear("soco_curto")
	await esperar(0.2)
	_a.luta.golpear("direto")
	conferir("o segundo golpe espera o primeiro", _a.animador.acao == "soco_curto", _a.animador.acao)
	await esperar(0.35)
	conferir("quem golpeia dá um passo até o alvo", _b.vida.atual < Vida.TOTAL, _b.global_position.distance_to(_a.global_position))
	conferir("e sai logo depois dele", _a.animador.acao == "direto", _a.animador.acao)


func _criar(onde: Vector3) -> Humano:
	var npc := "npc%d" % (80 + Pessoas.npcs.size())
	Pessoas.npcs[npc] = {"molde": "feminino", "pecas": {"cabeca": "mulher_p2", "corpo": "mulher_p2"}}
	var quem := mundo.criar(npc, Transform3D(Basis.IDENTITY, onde)) as Humano
	mundo.adicionar(quem)
	return quem
