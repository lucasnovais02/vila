extends "res://testes/base.gd"
## Chapéu: pegar, pôr, tirar, passar para outra pessoa, e continuar com ele depois de fechar o jogo.

var chapeu: Chapeu


func testar() -> void:
	for quem: Humano in [pessoa(2), pessoa(3)]:
		quem.cabeca.definir_rotina("")
	chapeu = mundo.criar("chapeu_aba_larga", Transform3D(Basis.IDENTITY, Vector3(-12, 0.1, -7.3)))
	mundo.adicionar(chapeu)
	await por(jogador, Vector3(-12, 0, -8), chapeu.global_position)

	await teclar(KEY_E)
	await esperar(0.4)
	conferir("E pega o chapéu", jogador.carregador.item == chapeu)
	await teclar(KEY_R)
	await esperar(0.4)
	conferir("R põe na cabeça, e as mãos ficam livres", _na_cabeca(jogador) and not jogador.carregador.esta_carregando(), chapeu.global_position)
	teclado(false)
	await andar(jogador, Vector3.RIGHT, 1.5)
	conferir("acompanha a cabeça", _na_cabeca(jogador), chapeu.global_position)
	teclado(true)

	mundo.mudar_colecao("prontas")
	await esperar(0.3)
	conferir("trocar o visual não perde o chapéu", _na_cabeca(jogador), chapeu.global_position)
	mundo.mudar_colecao("vanilla")

	progresso.guardar()
	var id := mundo.id_de(chapeu)
	conferir("fica guardado no progresso", int(jogador.guardar().chapeu) == id)
	jogador.carregador.pegar(objeto("caixa"))
	await teclar(KEY_R)
	conferir("com uma caixa nas mãos, não tira", jogador.vestuario.chapeu == chapeu)
	jogador.carregador.soltar()
	await esperar(0.3)
	await teclar(KEY_F1)
	conferir("abrir o Modo Editor não derruba", jogador.vestuario.chapeu == chapeu)
	await teclar(KEY_F1)

	await teclar(KEY_R)
	await esperar(0.4)
	conferir("R de novo traz para a mão", jogador.carregador.item == chapeu and jogador.vestuario.chapeu == null)
	await teclar(KEY_E)
	await esperar(1.0)
	conferir("E larga no chão, do tamanho certo", chapeu.dono == null and chapeu.global_position.y < 0.2 and chapeu.scale.is_equal_approx(Vector3.ONE), [chapeu.global_position, chapeu.scale])
	conferir("outra pessoa pode usar", pessoa(2).vestuario.vestir(chapeu))
	await esperar(0.4)
	conferir("e serve na cabeça dela", _na_cabeca(pessoa(2)), chapeu.global_position)

	# quem começa o jogo de chapéu, e fechar e abrir
	chapeu.usado_por = mundo.id_de(pessoa(2))
	conferir("o mapa guarda quem começa usando", int(mundo._linha_de(chapeu).usado_por) == chapeu.usado_por)
	mundo.salvar()
	DirAccess.remove_absolute(Progresso.ARQUIVO)
	await abrir()
	chapeu = mundo.item_de(id) as Chapeu
	conferir("ao abrir pela primeira vez, ela já está de chapéu", pessoa(2).vestuario.chapeu == chapeu)
	pessoa(2).cabeca.definir_rotina("")
	await por(pessoa(2), Vector3(-12, 0, -8))
	pessoa(2).vestuario.trocar_chapeu()
	pessoa(2).carregador.soltar()
	await esperar(0.8)
	jogador.vestuario.vestir(chapeu)
	await esperar(0.3)
	progresso.guardar()
	await abrir()
	chapeu = mundo.item_de(id) as Chapeu
	conferir("ao reabrir, vale quem estava usando", jogador.vestuario.chapeu == chapeu and pessoa(2).vestuario.chapeu == null)


func _na_cabeca(quem: Humano) -> bool:
	var altura := chapeu.global_position.y - quem.global_position.y
	return quem.vestuario.chapeu == chapeu and altura > 1.4 and altura < 1.85 \
			and (chapeu.global_position - quem.global_position).slide(Vector3.UP).length() < 0.25
