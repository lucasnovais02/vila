extends "res://testes/base.gd"
## Dá ordens ao acaso a várias pessoas ao mesmo tempo e vigia se algo fica travado ou impossível.
## Os defeitos moram nas combinações que ninguém pensou em testar. Cada semente é uma bagunça diferente.

## Pedaços que rodam ao mesmo tempo no "rodar.mjs tudo".
const FATIAS := 2
## Poucas, para a suíte continuar rápida. Depois de mexer em rotinas, vale trocar por outras e rodar só este teste.
const SEMENTES := [1, 32]
const MINUTOS := 6.0
## Nenhuma ordem com fim demora mais que isto, em segundos.
const DEMORA := 200.0
## Quem está cercado pula para sair, e de cima de uma caixa o pulo passa da altura. Preso é quem fica lá por mais que isto, em segundos.
const PRESO_NO_ALTO := 2
const SEM_FIM := ["esperar", "seguir", "passear", "ajudar"]

var _gente: Array[Humano] = []
## Pessoa → [rotina, há quantos segundos, descrição].
var _fazendo := {}
var _erros := {}
## Pessoa → há quantos segundos seguidos está no alto.
var _no_alto := {}


func testar() -> void:
	for semente: int in da_fatia(SEMENTES):
		seed(semente)
		_erros = {}
		_fazendo = {}
		_no_alto = {}
		await _preparar()
		var ordens := 0
		for segundo in int(MINUTOS * 60.0):
			for quem: Humano in _gente:
				if randf() < 0.035:
					_mandar(quem)
					ordens += 1
			if randf() < 0.05:
				_mexer_no_jogador()
			await esperar(1.0)
			_vigiar()
		conferir("bagunça %d, com %d ordens" % [semente, ordens], _erros.is_empty(), _erros.keys())


func _preparar() -> void:
	DirAccess.remove_absolute(Progresso.ARQUIVO)
	await abrir()
	await esperar_caminhos()
	for i in 4:
		var novo := mundo.criar(Pessoas.nova({"molde": "moca"}), Transform3D(Basis.IDENTITY, Vector3(-4 + i * 2.5, 0, 9)))
		mundo.adicionar(novo)
	_gente.assign(mundo.itens.filter(func(item: Node3D) -> bool: return item is Humano and item != jogador))
	for quem: Humano in _gente:
		quem.rotina = "passear"
		quem.cabeca.liberar()


func _mandar(quem: Humano) -> void:
	var opcoes := Pedidos.para_pessoa(quem, jogador, quem.cabeca.obedecer)
	var caminho := []
	while true:
		var validas := opcoes.filter(func(opcao: Opcao) -> bool: return opcao.impedimento == "")
		if validas.is_empty():
			return
		var escolhida: Opcao = validas.pick_random()
		caminho.append(escolhida.nome)
		if not escolhida.proximas.is_valid():
			escolhida.fazer.call()
			_fazendo[quem] = [quem.cabeca._rotina, 0, " > ".join(caminho)]
			return
		opcoes = escolhida.proximas.call()


func _mexer_no_jogador() -> void:
	jogador.ocupacao.soltar_e_afastar()
	var lugar_novo := Vector3(randf_range(-14, 14), 0.05, randf_range(-14, 14))
	if jogador.cabe_em(lugar_novo):
		jogador.global_position = lugar_novo
		jogador.ao_ser_posicionado()


func _vigiar() -> void:
	for quem: Humano in _gente:
		var rotina := quem.cabeca._rotina
		var antes: Array = _fazendo.get(quem, [null, 0, ""])
		_fazendo[quem] = [rotina, antes[1] + 1 if rotina == antes[0] else 0, antes[2]]
		var tipo: String = rotina.get_script().resource_path.get_file().get_basename() if rotina != null else "nada"
		_errado(rotina == null, "alguém ficou sem rotina")
		_errado(not tipo in SEM_FIM and _fazendo[quem][1] > DEMORA, "não termina: %s (%s)" % [tipo, antes[2]])
		_errado(tipo == "ajudar" and not quem.ocupacao.ativa() and _fazendo[quem][1] > 90, "ajudar sem nunca chegar (%s)" % antes[2])
		_no_alto[quem] = _no_alto.get(quem, 0) + 1 if absf(quem.global_position.y) > 0.9 else 0
		_errado(_no_alto[quem] > PRESO_NO_ALTO, "fora do chão: %s em %s" % [tipo, quem.global_position.snappedf(0.1)])
		var item := quem.carregador.item
		_errado(item != null and item.dono != quem, "carrega algo que é de outro")
		_errado(item != null and quem.ocupacao.posto is Alca, "segura a caixa grande com outra nas mãos")
		_errado(quem.ocupacao.posto != null and quem.ocupacao.posto.ocupante != quem, "posto com outro ocupante")
		_errado(tipo == "passear" and quem.ocupacao.posto is Alca, "passeando e preso na caixa grande")
		_errado(tipo == "passear" and item != null and _fazendo[quem][1] > 20, "passeando com uma caixa esquecida nas mãos")
	for no in get_nodes_in_group(Interagivel.GRUPO):
		var posto := no as Posto
		_errado(posto != null and posto.ocupante != null and posto.ocupante.ocupacao.posto != posto, "posto preso por quem já saiu")
		var dono_da_reserva: Humano = no._reservado_por
		_errado(dono_da_reserva != null and dono_da_reserva.cabeca._alvo != no, "reserva esquecida em %s" % no.name)
	for item in mundo.itens:
		if item is Carregavel or item is CargaPesada:
			_errado(item.global_position.y < -0.5, "%s caiu do mundo" % mundo.tipo_de(item))
			_errado(item is Carregavel and item.dono != null and item.freeze == false, "objeto nas mãos e solto ao mesmo tempo")


func _errado(aconteceu: bool, o_que: String) -> void:
	if aconteceu:
		_erros[o_que] = true
