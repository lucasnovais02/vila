class_name ListaDoEditor
extends Tree
## A lista à esquerda do Modo Editor, em grupos que abrem e fecham: as pessoas do mapa e o que dá para colocar nele.
## Só mostra e avisa o que foi escolhido. Quem mexe no mapa é o ModoEditor.

## Guarda a função que devolve o tipo a colocar, porque uma pessoa nova só ganha número ao ser colocada.
signal colocar(tipo_de: Callable)
signal achar(quem: Humano)
signal mudar_movimento(quem: Array[Humano], anda: bool)

## Que objetos vão em cada grupo, pelo começo do nome. O que não estiver em nenhum vai para "lista.outros".
const GRUPOS := "res://dados/grupos_de_objetos.json"
const NOME := 0
const ANDA := 1
const LARGURA_DO_ANDA := 52
const FUNDO_DA_CAIXINHA := Color(1.0, 1.0, 1.0, 0.16)

static var _outros := Textos.de("lista.outros")
## Os que estão abertos. Lembra enquanto o jogo estiver aberto.
static var _abertos: Array[String] = [Textos.de("lista.no_mapa"), Textos.de("lista.fora_do_mapa")]

var _montando := false


func _ready() -> void:
	columns = 2
	hide_root = true
	select_mode = Tree.SELECT_ROW
	column_titles_visible = true
	set_column_title(NOME, Textos.de("lista.pessoas_e_objetos"))
	set_column_title(ANDA, Textos.de("lista.anda"))
	set_column_expand(ANDA, false)
	set_column_custom_minimum_width(ANDA, LARGURA_DO_ANDA)
	# Depois do clique: no meio dele, a lista não pode ser refeita.
	item_selected.connect(_escolher, CONNECT_DEFERRED)
	item_edited.connect(_marcar, CONNECT_DEFERRED)
	item_collapsed.connect(_abrir_ou_fechar)


func montar(mundo: Mundo) -> void:
	_montando = true
	var rolagem := get_scroll().y
	clear()
	create_item()
	var no_mapa: Array[Humano] = []
	no_mapa.assign(mundo.itens.filter(func(item: Node3D) -> bool: return item is Humano))
	var grupo := _grupo(Textos.de("lista.no_mapa"), no_mapa.size())
	_caixinha(grupo, no_mapa.any(func(quem: Humano) -> bool: return quem.anda_sozinho()), no_mapa)
	for quem in no_mapa:
		var linha := _linha(grupo, mundo.tipo_de(quem), achar.emit.bind(quem))
		_caixinha(linha, quem.anda_sozinho(), [quem] as Array[Humano])

	var tipos := mundo.itens.map(mundo.tipo_de)
	_por_grupo(Textos.de("lista.fora_do_mapa"), Pessoas.npcs.keys().filter(func(npc: String) -> bool: return not npc in tipos),
			func(npc: String) -> String: return npc)
	_por_grupo(Textos.de("lista.pessoa_nova"), Pessoas.moldes.keys(), func(molde: String) -> String: return Pessoas.nova({"molde": molde}))
	var objetos := _objetos_por_grupo(mundo.tipos_de_objeto())
	for titulo: String in objetos:
		_por_grupo(titulo, objetos[titulo], func(tipo: String) -> String: return tipo)
	_montando = false
	get_tree().process_frame.connect(func() -> void: _rolar_ate(rolagem), CONNECT_ONE_SHOT)


func _objetos_por_grupo(tipos: PackedStringArray) -> Dictionary:
	var grupos := {}
	var comecos := Tabela.ler(GRUPOS)
	for titulo: String in comecos:
		grupos[titulo] = []
	grupos[_outros] = []
	for tipo in tipos:
		var destino := _outros
		for titulo: String in comecos:
			if comecos[titulo].any(func(comeco: String) -> bool: return tipo.begins_with(comeco)):
				destino = titulo
				break
		grupos[destino].append(tipo)
	return grupos


func _por_grupo(titulo: String, nomes: Array, tipo_de: Callable) -> void:
	if nomes.is_empty():
		return
	var grupo := _grupo(titulo, nomes.size())
	for nome: String in nomes:
		_linha(grupo, nome, colocar.emit.bind(tipo_de.bind(nome)))


func _grupo(titulo: String, quantos: int) -> TreeItem:
	var grupo := create_item()
	grupo.set_text(NOME, "%s (%d)" % [titulo, quantos])
	grupo.set_custom_color(NOME, get_theme_color("title_button_color"))
	grupo.set_selectable(ANDA, false)
	grupo.set_expand_right(NOME, true)
	grupo.set_meta("titulo", titulo)
	grupo.collapsed = not titulo in _abertos
	return grupo


func _linha(grupo: TreeItem, nome: String, ao_escolher: Callable) -> TreeItem:
	var linha := create_item(grupo)
	linha.set_text(NOME, nome.replace("_", " ") if not Pessoas.existe(nome) else "%s  %s" % [nome, Pessoas.dados_de(nome).nome])
	linha.set_expand_right(NOME, true)
	linha.set_meta("nome", nome)
	linha.set_meta("ao_escolher", ao_escolher)
	return linha


func _caixinha(linha: TreeItem, marcada: bool, de_quem: Array[Humano]) -> void:
	linha.set_expand_right(NOME, false)
	linha.set_cell_mode(ANDA, TreeItem.CELL_MODE_CHECK)
	linha.set_custom_bg_color(ANDA, FUNDO_DA_CAIXINHA) # desmarcada, ela some no escuro
	linha.set_editable(ANDA, true)
	linha.set_checked(ANDA, marcada)
	linha.set_meta("de_quem", de_quem)


## Clicar no nome de um grupo abre ou fecha, sem precisar acertar a setinha.
func _escolher() -> void:
	var linha := get_selected()
	deselect_all()
	if linha.has_meta("titulo"):
		linha.collapsed = not linha.collapsed
	else:
		(linha.get_meta("ao_escolher") as Callable).call()


func _marcar() -> void:
	var linha := get_edited()
	mudar_movimento.emit(linha.get_meta("de_quem"), linha.is_checked(ANDA))


func _abrir_ou_fechar(grupo: TreeItem) -> void:
	if _montando or not grupo.has_meta("titulo"):
		return
	var titulo: String = grupo.get_meta("titulo")
	_abertos.erase(titulo)
	if not grupo.collapsed:
		_abertos.append(titulo)


func _rolar_ate(altura: float) -> void:
	for barra in get_children(true):
		if barra is VScrollBar:
			barra.value = altura
