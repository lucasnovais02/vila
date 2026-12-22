class_name Pedidos
## Monta as opções de tudo o que se pode pedir a uma pessoa. Cada pedido vira uma Rotina, e "entregar"
## recebe essa rotina: pode ser a própria pessoa obedecendo ou alguém levando o recado até ela.
## Pedido novo é uma linha em "para_pessoa", e já vale também nos recados.

## Segundos que a pessoa espera por quem ela mesma chamou.
const PACIENCIA_COM_AJUDA := 25.0
## Metros. Mais longe que isto, a pessoa não sabe do objeto.
const LONGE_DEMAIS := 15.0


static func para_pessoa(quem: Humano, de_quem: Humano, entregar: Callable, com_recado := true) -> Array[Opcao]:
	var opcoes: Array[Opcao] = [
		_seguir(quem, de_quem, entregar),
		_esperar(quem, entregar),
		_esperar_em(quem, entregar),
		_levar(quem, entregar),
		_caixa_grande(quem, de_quem, entregar),
		_na_mao(quem, entregar),
	]
	if com_recado:
		opcoes.append(_recado(quem, de_quem, entregar))
	return opcoes


static func _seguir(quem: Humano, de_quem: Humano, entregar: Callable) -> Opcao:
	if quem.cabeca.esta_seguindo(de_quem):
		return Opcao.new("Pare de me seguir", quem.cabeca.liberar)
	return Opcao.new("Siga-me", func() -> void: entregar.call(_rotina("seguir", {"lider": de_quem})))


static func _esperar(quem: Humano, entregar: Callable) -> Opcao:
	if quem.cabeca.esta_esperando():
		return Opcao.new("Pode ir", quem.cabeca.liberar)
	return Opcao.new("Espere aqui", func() -> void: entregar.call(_rotina("esperar", {})))


static func _esperar_em(quem: Humano, entregar: Callable) -> Opcao:
	return _com_lugares("Espere em...", "Esperar onde?", quem, [], func(onde: Lugar) -> Opcao:
		return Opcao.new(onde.nome, func() -> void: entregar.call(_rotina("esperar", {"onde": onde}))))


static func _levar(quem: Humano, entregar: Callable) -> Opcao:
	return _com_lugares("Leve caixas...", "Levar de onde?", quem, [], func(de: Lugar) -> Opcao:
		return _com_lugares(de.nome, "De %s para onde?" % de.nome, quem, [de], func(para: Lugar) -> Opcao:
			return Opcao.new(para.nome, func() -> void: entregar.call(_rotina("levar", {"de": de, "para": para})))))


static func _caixa_grande(quem: Humano, de_quem: Humano, entregar: Callable) -> Opcao:
	var cargas := _mais_perto(quem, CargaPesada.GRUPO, [])
	if cargas.is_empty():
		return Opcao.new("Caixa grande...", Callable(), "Não há nada pesado")
	var dados := {"carga": cargas[0], "quem_pediu": de_quem}
	return Opcao.com_roda("Caixa grande...", "Fazer o quê?", func() -> Array[Opcao]:
		return [
			Opcao.new("Pegue", func() -> void: entregar.call(_rotina("tentar_erguer", dados))),
			Opcao.new("Ajude a erguer", func() -> void: entregar.call(_rotina("ajudar", {"carga": cargas[0]}))),
			_com_lugares("Leve para...", "Levar para onde?", quem, [], func(para: Lugar) -> Opcao:
				return Opcao.new(para.nome, func() -> void:
					entregar.call(_rotina("levar_pesada", dados.merged({"para": para}))))),
			_levar_com_alguem(quem, de_quem, entregar, dados),
		])


## De mãos vazias, pega o que há por perto. Com algo na mão, usa ou larga.
static func _na_mao(quem: Humano, entregar: Callable) -> Opcao:
	var objeto := quem.carregador.na_mao()
	if objeto != null:
		return Opcao.com_roda("Na mão...", "Fazer o quê?", func() -> Array[Opcao]:
			return [
				Opcao.new("Use", func() -> void: entregar.call(_rotina("usar_objeto", {}))),
				Opcao.new("Largue", quem.carregador.soltar),
			])
	var perto := _mais_perto(quem, ObjetoDeMao.GRUPO_DE_MAO, []).filter(func(item: ObjetoDeMao) -> bool:
		return item.dono == null and item.global_position.distance_to(quem.global_position) < LONGE_DEMAIS)
	return _com_nos("Pegue...", "Pegar o quê?", perto, "Não há nada por perto", func(item: ObjetoDeMao) -> Opcao:
		return Opcao.new(item.nome, func() -> void: entregar.call(_rotina("pegar_objeto", {"objeto": item}))))


## "Chame fulano e levem os dois": quem recebe a ordem busca ajuda e depois guia.
static func _levar_com_alguem(quem: Humano, de_quem: Humano, entregar: Callable, dados: Dictionary) -> Opcao:
	return _com_pessoas("Chame alguém e leve...", "Chamar quem?", quem, [quem, de_quem], func(outro: Humano) -> Opcao:
		return _com_lugares(outro.nome, "Levar para onde?", quem, [], func(para: Lugar) -> Opcao:
			return Opcao.new(para.nome, func() -> void:
				entregar.call(_rotina("chamar_ajuda", {
					"destinatario": outro,
					"ordem": _rotina("ajudar", {"carga": dados.carga}),
					"depois": _rotina("levar_pesada", dados.merged({"para": para, "paciencia": PACIENCIA_COM_AJUDA})),
				})))))


static func _recado(quem: Humano, de_quem: Humano, entregar: Callable) -> Opcao:
	return _com_pessoas("Dê um recado...", "Para quem?", quem, [quem, de_quem], func(outro: Humano) -> Opcao:
		var mandar := func(ordem: Rotina) -> void:
			entregar.call(_rotina("recado", {"destinatario": outro, "ordem": ordem}))
		return Opcao.com_roda(outro.nome, "Dizer o quê?", Pedidos.para_pessoa.bind(outro, de_quem, mandar, false)))


static func _rotina(nome: String, valores: Dictionary) -> Rotina:
	var rotina := Rotina.criar(nome)
	Tabela.aplicar(valores, rotina)
	return rotina


## Uma opção que abre outra roda, com uma fatia por lugar do mapa, em ordem alfabética.
static func _com_lugares(nome: String, titulo: String, quem: Humano, menos: Array, fatia: Callable) -> Opcao:
	return _com_nos(nome, titulo, _mais_perto(quem, Lugar.GRUPO, menos), "Falta lugar no mapa", fatia)


static func _com_pessoas(nome: String, titulo: String, quem: Humano, menos: Array, fatia: Callable) -> Opcao:
	return _com_nos(nome, titulo, _mais_perto(quem, Humano.GRUPO, menos), "Não há mais ninguém", fatia)


static func _com_nos(nome: String, titulo: String, nos: Array, se_vazio: String, fatia: Callable) -> Opcao:
	nos.sort_custom(func(a: Node3D, b: Node3D) -> bool: return a.nome < b.nome)
	var fatias := func() -> Array[Opcao]:
		var opcoes: Array[Opcao] = []
		opcoes.assign(nos.map(fatia))
		return opcoes
	return Opcao.com_roda(nome, titulo, fatias, se_vazio if nos.is_empty() else "")


## Só cabem 8 por roda, então entram os mais próximos da pessoa.
static func _mais_perto(quem: Humano, grupo: String, menos: Array) -> Array:
	var distancia := func(no: Node3D) -> float: return no.global_position.distance_squared_to(quem.global_position)
	var escolhidos := quem.get_tree().get_nodes_in_group(grupo).filter(func(no: Node3D) -> bool: return not no in menos)
	escolhidos.sort_custom(func(a: Node3D, b: Node3D) -> bool: return distancia.call(a) < distancia.call(b))
	return escolhidos.slice(0, Roda.LIMITE_DE_OPCOES)
