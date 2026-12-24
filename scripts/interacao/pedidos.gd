class_name Pedidos
## Monta as opções de tudo o que se pode pedir a uma pessoa. Cada pedido vira uma Rotina, e "entregar"
## recebe essa rotina: pode ser a própria pessoa obedecendo ou alguém levando o recado até ela.
## Pedido novo é uma linha em "para_pessoa", e já vale também nos recados. Para servir de passo, outra em "_de_um_passo".

## Metros. Mais longe que isto, a pessoa não sabe do objeto.
const LONGE_DEMAIS := 15.0


static func para_pessoa(quem: Humano, de_quem: Humano, entregar: Callable, com_recado := true) -> Array[Opcao]:
	var opcoes: Array[Opcao] = [
		_varios_passos(quem, de_quem, entregar),
		_seguir(quem, de_quem, entregar),
		_esperar(quem, entregar),
		_esperar_em(quem, entregar),
		_levar(quem, entregar),
		_caixa_grande(quem, de_quem, entregar),
		_na_mao(quem, de_quem, entregar),
	]
	if com_recado:
		opcoes.append(_recado(quem, de_quem, entregar))
	return opcoes


# ---------- vários passos

## O jogador escolhe um passo atrás do outro, nas mesmas rodas de sempre, até "É só isso". Só então a ordem é entregue.
static func _varios_passos(quem: Humano, de_quem: Humano, entregar: Callable) -> Opcao:
	return Opcao.com_roda(Textos.de("pedidos.varios_passos"), _titulo_do_passo(1), _de_um_passo.bind(quem, de_quem, entregar, []))


## "Siga-me" e "Espere aqui" não têm fim, e por isso são sempre o último passo.
static func _de_um_passo(quem: Humano, de_quem: Humano, entregar: Callable, passos: Array) -> Array[Opcao]:
	var entregar_com := func(ultimo: Rotina) -> void: entregar.call(_lista(passos + [ultimo]))
	var opcoes: Array[Opcao] = [
		Opcao.new(Textos.de("pedidos.e_so_isso"), func() -> void: entregar.call(_lista(passos)), Textos.de("pedidos.escolha_o_primeiro") if passos.is_empty() else ""),
		_siga_me(de_quem, entregar_com),
		_espere_aqui(entregar_com),
	]
	var escolhida: Array[Rotina] = []
	var escolher := func(ordem: Rotina) -> void: escolhida.assign([ordem])
	var proximo := func() -> Array[Opcao]: return _de_um_passo(quem, de_quem, entregar, passos + escolhida)
	for opcao: Opcao in [
		_ir_para(quem, escolher),
		_levar(quem, escolher),
		_caixa_grande(quem, de_quem, escolher),
		_na_mao_em_um_passo(quem, de_quem, escolher),
		_recado(quem, de_quem, escolher, true),
	]:
		opcoes.append(_com_proximo(opcao, _titulo_do_passo(passos.size() + 2), proximo))
	return opcoes


## A mesma opção, mas no fim dela abre a roda do próximo passo.
static func _com_proximo(opcao: Opcao, titulo: String, proximo: Callable) -> Opcao:
	if not opcao.proximas.is_valid():
		return Opcao.com_roda(opcao.nome, titulo, func() -> Array[Opcao]:
			opcao.fazer.call()
			return proximo.call(), opcao.impedimento)
	return Opcao.com_roda(opcao.nome, opcao.titulo, func() -> Array[Opcao]:
		var fatias: Array[Opcao] = []
		fatias.assign(opcao.proximas.call().map(_com_proximo.bind(titulo, proximo)))
		return fatias, opcao.impedimento)


static func _titulo_do_passo(numero: int) -> String:
	return Textos.de("pedidos.passo", [numero])


## Um passo só é uma ordem comum.
static func _lista(passos: Array) -> Rotina:
	if passos.size() == 1:
		return passos[0]
	var lista := Rotina.criar("varios_passos")
	lista.passos.assign(passos)
	return lista


# ---------- cada pedido

static func _seguir(quem: Humano, de_quem: Humano, entregar: Callable) -> Opcao:
	if quem.cabeca.esta_seguindo(de_quem):
		return _dispensar(Textos.de("pedidos.pare_de_me_seguir"), {"lider": de_quem}, entregar)
	return _siga_me(de_quem, entregar)


static func _siga_me(de_quem: Humano, entregar: Callable) -> Opcao:
	return Opcao.new(Textos.de("pedidos.siga_me"), func() -> void: entregar.call(_rotina("seguir", {"lider": de_quem})))


static func _esperar(quem: Humano, entregar: Callable) -> Opcao:
	if quem.cabeca.esta_esperando():
		return _dispensar(Textos.de("pedidos.pode_ir"), {}, entregar)
	return _espere_aqui(entregar)


static func _dispensar(nome: String, dados: Dictionary, entregar: Callable) -> Opcao:
	return Opcao.new(nome, func() -> void: entregar.call(_rotina("dispensar", dados)))


static func _espere_aqui(entregar: Callable) -> Opcao:
	return Opcao.new(Textos.de("pedidos.espere_aqui"), func() -> void: entregar.call(_rotina("esperar", {})))


static func _esperar_em(quem: Humano, entregar: Callable) -> Opcao:
	return _com_lugares(Textos.de("pedidos.espere_em"), Textos.de("pedidos.esperar_onde"), quem, [], func(onde: Lugar) -> Opcao:
		return Opcao.new(onde.nome, func() -> void: entregar.call(_rotina("esperar", {"onde": onde}))))


static func _ir_para(quem: Humano, entregar: Callable) -> Opcao:
	return _com_lugares(Textos.de("pedidos.va_ate"), Textos.de("pedidos.ir_ate_onde"), quem, [], func(onde: Lugar) -> Opcao:
		return Opcao.new(onde.nome, func() -> void: entregar.call(_rotina("ir_para", {"onde": onde}))))


static func _levar(quem: Humano, entregar: Callable) -> Opcao:
	return _com_lugares(Textos.de("pedidos.leve_caixas"), Textos.de("pedidos.levar_de_onde"), quem, [], func(de: Lugar) -> Opcao:
		return _com_lugares(de.nome, Textos.de("pedidos.de_para_onde", [de.nome]), quem, [de], func(para: Lugar) -> Opcao:
			return Opcao.new(para.nome, func() -> void: entregar.call(_rotina("levar", {"de": de, "para": para})))))


static func _caixa_grande(quem: Humano, de_quem: Humano, entregar: Callable) -> Opcao:
	var cargas := _mais_perto(quem, CargaPesada.GRUPO, [])
	if cargas.is_empty():
		return Opcao.new(Textos.de("pedidos.caixa_grande"), Callable(), Textos.de("pedidos.nada_pesado"))
	var dados := {"carga": cargas[0], "quem_pediu": de_quem}
	return Opcao.com_roda(Textos.de("pedidos.caixa_grande"), Textos.de("pedidos.fazer_o_que"), func() -> Array[Opcao]:
		return [
			Opcao.new(Textos.de("pedidos.pegue"), func() -> void: entregar.call(_rotina("tentar_erguer", dados))),
			Opcao.new(Textos.de("pedidos.ajude_a_erguer"), func() -> void: entregar.call(_rotina("ajudar", {"carga": cargas[0]}))),
			_com_lugares(Textos.de("pedidos.leve_para"), Textos.de("pedidos.levar_para_onde"), quem, [], func(para: Lugar) -> Opcao:
				return Opcao.new(para.nome, func() -> void:
					entregar.call(_rotina("levar_pesada", dados.merged({"para": para}))))),
			_levar_com_alguem(quem, de_quem, entregar, dados),
		])


## De mãos vazias, pega o que há por perto. Com algo na mão, usa, joga ou larga.
static func _na_mao(quem: Humano, de_quem: Humano, entregar: Callable) -> Opcao:
	if quem.carregador.na_mao() == null:
		return _pegar(quem, entregar)
	return Opcao.com_roda(Textos.de("pedidos.na_mao"), Textos.de("pedidos.fazer_o_que"), func() -> Array[Opcao]:
		return [_usar(entregar), _arremessar(quem, de_quem, entregar), _largar(entregar)])


## Aqui aparece tudo: o que ela vai ter na mão depende dos passos de antes.
static func _na_mao_em_um_passo(quem: Humano, de_quem: Humano, entregar: Callable) -> Opcao:
	return Opcao.com_roda(Textos.de("pedidos.na_mao"), Textos.de("pedidos.fazer_o_que"), func() -> Array[Opcao]:
		return [
			_pegar(quem, entregar),
			_usar(entregar),
			_arremessar(quem, de_quem, entregar),
			_largar(entregar),
		])


static func _pegar(quem: Humano, entregar: Callable) -> Opcao:
	var perto := _mais_perto(quem, ObjetoDeMao.GRUPO_DE_MAO, []).filter(func(item: ObjetoDeMao) -> bool:
		return item.dono == null and (quem.aparencia.pega_firme or not item is Balde) and item.global_position.distance_to(quem.global_position) < LONGE_DEMAIS)
	return _com_nos(Textos.de("pedidos.pegue_algo"), Textos.de("pedidos.pegar_o_que"), perto, Textos.de("pedidos.nada_por_perto"), func(item: ObjetoDeMao) -> Opcao:
		return Opcao.new(item.nome, func() -> void: entregar.call(_rotina("pegar_objeto", {"objeto": item}))))


static func _usar(entregar: Callable) -> Opcao:
	return Opcao.new(Textos.de("pedidos.use"), func() -> void: entregar.call(_rotina("usar_objeto", {})))


static func _largar(entregar: Callable) -> Opcao:
	return Opcao.new(Textos.de("pedidos.largue"), func() -> void: entregar.call(_rotina("largar_objeto", {})))


## Em quem pede, no boneco de treino mais perto ou em um lugar.
static func _arremessar(quem: Humano, de_quem: Humano, entregar: Callable) -> Opcao:
	var fatia := func(nome: String, alvo: Node3D) -> Opcao:
		return Opcao.new(nome, func() -> void: entregar.call(_rotina("arremessar", {"alvo": alvo})))
	return Opcao.com_roda(Textos.de("pedidos.arremesse"), Textos.de("pedidos.jogar_onde"), func() -> Array[Opcao]:
		var gente := quem.get_tree().get_nodes_in_group(Humano.GRUPO)
		var bonecos := _mais_perto(quem, Luta.ALVOS, gente)
		var opcoes: Array[Opcao] = [
			fatia.call(Textos.de("pedidos.em_mim"), de_quem),
			Opcao.new(Textos.de("pedidos.no_boneco"), Callable(), Textos.de("pedidos.sem_boneco")) if bonecos.is_empty() else fatia.call(Textos.de("pedidos.no_boneco"), bonecos[0]),
		]
		var lugares := _mais_perto(quem, Lugar.GRUPO, []).slice(0, Roda.LIMITE_DE_OPCOES - opcoes.size())
		lugares.sort_custom(_pelo_nome)
		for onde: Lugar in lugares:
			opcoes.append(fatia.call(onde.nome, onde))
		return opcoes)


## "Chame fulano e levem os dois": quem recebe a ordem busca ajuda e depois guia.
static func _levar_com_alguem(quem: Humano, de_quem: Humano, entregar: Callable, dados: Dictionary) -> Opcao:
	return _com_pessoas(Textos.de("pedidos.chame_e_leve"), Textos.de("pedidos.chamar_quem"), quem, [quem, de_quem], func(outro: Humano) -> Opcao:
		return _com_lugares(outro.nome, Textos.de("pedidos.levar_para_onde"), quem, [], func(para: Lugar) -> Opcao:
			return Opcao.new(para.nome, func() -> void:
				entregar.call(_rotina("chamar_ajuda", {
					"destinatario": outro,
					"ordem": _rotina("ajudar", {"carga": dados.carga}),
					"depois": _rotina("levar_pesada", dados.merged({"para": para, "paciencia": Paciencia.segundos_de("segurando_por_quem_chamou")})),
				})))))


## Como passo, as opções não dependem do que a outra pessoa faz agora: quando chegar a vez, ela pode estar em outra coisa.
static func _recado(quem: Humano, de_quem: Humano, entregar: Callable, como_passo := false) -> Opcao:
	return _com_pessoas(Textos.de("pedidos.recado"), Textos.de("pedidos.para_quem"), quem, [quem, de_quem], func(outro: Humano) -> Opcao:
		var mandar := func(ordem: Rotina) -> void:
			entregar.call(_rotina("recado", {"destinatario": outro, "ordem": ordem}))
		return Opcao.com_roda(outro.nome, Textos.de("pedidos.dizer_o_que"), _recado_como_passo.bind(outro, de_quem, mandar) if como_passo else para_pessoa.bind(outro, de_quem, mandar, false)))


static func _recado_como_passo(quem: Humano, de_quem: Humano, entregar: Callable) -> Array[Opcao]:
	return [
		_siga_me(de_quem, entregar),
		_espere_aqui(entregar),
		_esperar_em(quem, entregar),
		_levar(quem, entregar),
		_caixa_grande(quem, de_quem, entregar),
		_na_mao_em_um_passo(quem, de_quem, entregar),
	]


# ---------- ferramentas


static func _rotina(nome: String, valores: Dictionary) -> Rotina:
	var rotina := Rotina.criar(nome)
	Tabela.aplicar(valores, rotina)
	return rotina


## Uma opção que abre outra roda, com uma fatia por lugar do mapa, em ordem alfabética.
static func _com_lugares(nome: String, titulo: String, quem: Humano, menos: Array, fatia: Callable) -> Opcao:
	return _com_nos(nome, titulo, _mais_perto(quem, Lugar.GRUPO, menos), Textos.de("pedidos.falta_lugar"), fatia)


static func _com_pessoas(nome: String, titulo: String, quem: Humano, menos: Array, fatia: Callable) -> Opcao:
	return _com_nos(nome, titulo, _mais_perto(quem, Humano.GRUPO, menos), Textos.de("pedidos.sem_ninguem"), fatia)


static func _com_nos(nome: String, titulo: String, nos: Array, se_vazio: String, fatia: Callable) -> Opcao:
	nos.sort_custom(_pelo_nome)
	var fatias := func() -> Array[Opcao]:
		var opcoes: Array[Opcao] = []
		opcoes.assign(nos.map(fatia))
		return opcoes
	return Opcao.com_roda(nome, titulo, fatias, se_vazio if nos.is_empty() else "")


static func _pelo_nome(a: Node3D, b: Node3D) -> bool:
	return a.nome < b.nome


## Só cabem 8 por roda, então entram os mais próximos da pessoa.
static func _mais_perto(quem: Humano, grupo: String, menos: Array) -> Array:
	var distancia := func(no: Node3D) -> float: return no.global_position.distance_squared_to(quem.global_position)
	var escolhidos := quem.get_tree().get_nodes_in_group(grupo).filter(func(no: Node3D) -> bool: return not no in menos)
	escolhidos.sort_custom(func(a: Node3D, b: Node3D) -> bool: return distancia.call(a) < distancia.call(b))
	return escolhidos.slice(0, Roda.LIMITE_DE_OPCOES)
