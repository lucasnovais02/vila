class_name ProgressoDaPessoa
## O que se guarda de uma pessoa ao salvar o jogo, e como ela volta. "restaurar" põe no lugar, e "religar", depois de todos existirem, refaz os laços.


static func guardar(quem: Humano) -> Dictionary:
	var mundo := quem.get_parent() as Mundo
	return {
		"lugar": Posicao.para_lista(quem.global_transform),
		"cabeca": quem.cabeca.guardar(mundo),
		"chapeu": mundo.id_de(quem.vestuario.chapeu) if quem.vestuario.chapeu != null else 0,
		"carrega": mundo.id_de(quem.carregador.item) if quem.carregador.item != null else 0,
		"fala": quem.fala.guardar(),
		"posto": quem.ocupacao.guardar(mundo),
		"vida": quem.vida.atual,
	}


static func restaurar(quem: Humano, estado: Dictionary, mundo: Mundo) -> void:
	mundo.mostrar_em(quem, Posicao.de_lista(estado.lugar))
	quem.fala.restaurar(int(estado.get("fala", 0)))


static func religar(quem: Humano, estado: Dictionary, mundo: Mundo) -> void:
	var item := mundo.item_de(int(estado.get("carrega", 0))) as Carregavel
	if item != null:
		quem.carregador.pegar(item, true)
	var chapeu := mundo.item_de(int(estado.get("chapeu", 0))) as Chapeu
	if chapeu != null:
		quem.vestuario.vestir(chapeu)
	quem.ocupacao.restaurar(estado.get("posto", []), mundo)
	quem.cabeca.restaurar(estado.get("cabeca", {}), mundo)
	quem.vida.atual = int(estado.get("vida", Vida.TOTAL))
	if quem.vida.morta():
		quem.morrer()
