class_name Materiais
## De que é feito cada objeto do mapa. A tabela é dados/materiais.json: material novo, ou objeto novo de um material, é só uma linha.

static var tabela: Dictionary = Tabela.ler("res://dados/materiais.json")
## O material de cada tipo já perguntado.
static var _dos_tipos: Dictionary[String, String] = {}


## O objeto do mapa a que este corpo pertence, ou null, como o chão.
static func item_de(corpo: Node) -> Node3D:
	while corpo != null and not corpo.has_meta("dados"):
		corpo = corpo.get_parent()
	return corpo as Node3D


## O nome do material, ou vazio.
static func de(item: Node3D) -> String:
	if item == null:
		return ""
	var tipo: String = item.get_meta("dados").tipo
	if not _dos_tipos.has(tipo):
		_dos_tipos[tipo] = ""
		for material: String in tabela:
			if tabela[material] is Dictionary and tabela[material].tipos.any(func(comeco: String) -> bool: return tipo.begins_with(comeco)):
				_dos_tipos[tipo] = material
	return _dos_tipos[tipo]


## Se um item afiado fica preso nele.
static func crava(item: Node3D) -> bool:
	var material := de(item)
	return material != "" and tabela[material].crava
