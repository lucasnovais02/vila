extends "res://testes/base.gd"
## Quem recebe um recado só obedece quando ouve: o mensageiro precisa chegar e falar. E quem já está em cima do tapete não diz que não consegue chegar nele.

const LUGAR := Vector3(-20, 0, 20)
const PERTO_DE_OUVIR := 2.0

var _mensageira: Humano
var _ouvinte: Humano
var _graveto: ObjetoDeMao


func testar() -> void:
	teclado(false)
	_mensageira = pessoa(2)
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"))
	Pessoas.npcs["npc83"] = {"molde": "masculino", "pecas": {"cabeca": "careca_homem_2", "corpo": "homem_p9"}} # o graveto cabe em uma mão só
	for item: Node3D in mundo.itens.duplicate():
		if item.global_position.distance_to(LUGAR) < 16.0 and not item is Humano:
			mundo.retirar(item)
			item.queue_free()
	_ouvinte = mundo.criar("npc83", Transform3D(Basis.IDENTITY, LUGAR + Vector3(8, 0, 0))) as Humano
	mundo.adicionar(_ouvinte)
	for quem: Humano in [_mensageira, _ouvinte]:
		quem.rotina = ""
	_graveto = mundo.criar("graveto", Transform3D(Basis.IDENTITY, LUGAR)) as ObjetoDeMao
	mundo.adicionar(_graveto)
	conferir("os caminhos ficam prontos", await esperar_caminhos())
	await _largue()
	await _pode_ir()
	await _pare_de_seguir()
	await _reabrir()
	await _tapete_ocupado()


func _arrumar() -> void:
	for quem: Humano in [_mensageira, _ouvinte]:
		quem.cabeca.definir_rotina("")
		quem.parar_tudo()
		quem.fala.calar()
	await por(jogador, LUGAR + Vector3(-3, 0, 0))
	await por(_mensageira, LUGAR)
	await por(_ouvinte, LUGAR + Vector3(8, 0, 0))


func _escolher(quem: Humano, nomes: Array) -> void:
	var opcoes := Pedidos.para_pessoa(quem, jogador, quem.cabeca.obedecer)
	for nome: String in nomes:
		var achada: Opcao = opcoes.filter(func(opcao: Opcao) -> bool: return opcao.nome == nome)[0]
		if achada.proximas.is_valid():
			opcoes = achada.proximas.call()
		else:
			achada.fazer.call()


## Manda o recado e confere: a ordem não vale enquanto a mensageira anda, e vale depois que ela fala.
func _avisar(nome: String, caminho: Array, obedeceu: Callable) -> void:
	_escolher(_mensageira, ["Dê um recado...", _ouvinte.nome] + caminho)
	await esperar(1.0)
	conferir(nome + ": não vale antes de o recado chegar", not obedeceu.call())
	await ate(obedeceu, 30.0)
	conferir(nome + ": vale quando ele ouve", obedeceu.call() and _mensageira.global_position.distance_to(_ouvinte.global_position) < PERTO_DE_OUVIR,
			[_ouvinte.fala.text, _mensageira.fala.text])


func _largue() -> void:
	var largou := func() -> bool: return _ouvinte.carregador.item == null
	await _arrumar()
	_ouvinte.carregador.pegar(_graveto, true)
	_ouvinte.cabeca.obedecer(Rotina.criar("esperar"))
	await _avisar("largue", ["Na mão...", "Largue"], largou)
	conferir("largue: e continua esperando", _ouvinte.cabeca.esta_esperando())
	# o que mudou no caminho
	await _arrumar()
	_ouvinte.carregador.pegar(_graveto, true)
	_escolher(_mensageira, ["Dê um recado...", _ouvinte.nome, "Na mão...", "Largue"])
	_ouvinte.carregador.soltar()
	_ouvinte.cabeca.obedecer(Rotina.criar("esperar"))
	await ate(func() -> bool: return _ouvinte.fala.text == "Não tenho nada na mão.", 30.0)
	conferir("largue: já tinha largado, e diz", _ouvinte.fala.text == "Não tenho nada na mão." and _ouvinte.cabeca.esta_esperando(), _ouvinte.fala.text)


func _pode_ir() -> void:
	await _arrumar()
	_ouvinte.cabeca.obedecer(Rotina.criar("esperar"))
	await _avisar("pode ir", ["Pode ir"], func() -> bool: return not _ouvinte.cabeca.esta_esperando())
	# recebeu outra ordem enquanto o recado vinha: ela não se perde
	await _arrumar()
	_ouvinte.cabeca.obedecer(Rotina.criar("esperar"))
	_escolher(_mensageira, ["Dê um recado...", _ouvinte.nome, "Pode ir"])
	mandar_seguir(_ouvinte)
	await ate(func() -> bool: return _ouvinte.fala.text == "Não estou esperando.", 30.0)
	conferir("pode ir: já fazia outra coisa, e continua nela", _ouvinte.fala.text == "Não estou esperando." and _ouvinte.cabeca.esta_seguindo(jogador), _ouvinte.fala.text)


func _pare_de_seguir() -> void:
	await _arrumar()
	await por(jogador, LUGAR + Vector3(9.5, 0, 0))
	mandar_seguir(_ouvinte)
	await _avisar("pare de me seguir", ["Pare de me seguir"], func() -> bool: return not _ouvinte.cabeca.esta_seguindo(jogador))
	# de perto, dito pelo próprio jogador, continua na hora
	mandar_seguir(_ouvinte)
	_escolher(_ouvinte, ["Pare de me seguir"])
	conferir("dito pelo jogador, vale na hora", not _ouvinte.cabeca.esta_seguindo(jogador))


## O recado guardado no progresso volta igual.
func _reabrir() -> void:
	await _arrumar()
	mandar_seguir(_ouvinte)
	_escolher(_mensageira, ["Dê um recado...", _ouvinte.nome, "Pare de me seguir"])
	var volta := Rotina.de_guardada(JSON.parse_string(JSON.stringify(_mensageira.cabeca.guardar(mundo))), mundo)
	conferir("o recado sobrevive ao progresso", volta != null and volta.ordem.pedido() == "Pare de seguir %s." % jogador.nome and volta.ordem.lider == jogador)


## Alguém que não sai do lugar parou na vaga dela, no meio do tapete.
func _tapete_ocupado() -> void:
	await _arrumar()
	var tapete := lugar("Z")
	await por_objeto(tapete, LUGAR + Vector3(8, 0, -8))
	var ditas: Array[String] = []
	var ordem := Rotina.criar("esperar")
	ordem.onde = tapete
	_ouvinte.cabeca.obedecer(ordem)
	await esperar(1.0)
	await por(jogador, tapete.global_position)
	for i in 90:
		await esperar(0.5)
		if _ouvinte.fala.ativa() and not _ouvinte.fala.text in ditas:
			ditas.append(_ouvinte.fala.text)
	conferir("tapete com a vaga ocupada: fica ao lado, sem dizer que não chega",
			ditas[-1] == "Cheguei em Z." and tapete.contem(_ouvinte.global_position) and _ouvinte.cabeca.esta_esperando(), [ditas, _ouvinte.global_position - tapete.global_position])
