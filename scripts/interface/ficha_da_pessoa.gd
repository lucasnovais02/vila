class_name FichaDaPessoa
extends PanelContainer
## Mostra tudo o que está acoplado a uma pessoa: peças, cores, medidas, movimentos e o resto da linha dela nas tabelas.
## As peças se trocam aqui, em uma lista, e clicar em um movimento faz a pessoa mostrá-lo. A ficha só avisa, e quem faz é o ModoEditor. O resto ela só mostra. Coluna nova em npcs.json ou moldes.json aparece sozinha.

signal trocar_peca(quem: Humano, parte: String, modelo: String)
signal mostrar_movimento(quem: Humano, acao: String)

## As classes de movimentos, na ordem em que aparecem. Quem faz um movimento novo põe ele aqui.
const MOVIMENTOS := "res://dados/movimentos.json"
const SO_PARA_VER := " (só para ver)"

const NENHUMA := "nenhuma"
const NOME := 0
const VALOR := 1
const DISTANCIA_DO_MOUSE := Vector2(24.0, -40.0)
const MARGEM := 8.0
## Com a interface grande, a tela pode ser mais baixa que isto, e a ficha encolhe.
const ALTURA := 500.0

var _quem: Humano
var _npc := ""
var _classes: Dictionary = Tabela.ler(MOVIMENTOS)

@onready var _titulo: Label = %Nome
@onready var _linhas: Tree = %Linhas


func _ready() -> void:
	hide()
	%Fechar.pressed.connect(hide)
	# Depois da escolha: no meio dela, a ficha não pode ser refeita.
	_linhas.item_edited.connect(_escolher_peca, CONNECT_DEFERRED)
	_linhas.item_selected.connect(_escolher_movimento)
	_linhas.set_column_expand_ratio(NOME, 2)
	_linhas.set_column_expand_ratio(VALOR, 3)


func abrir(quem: Humano, npc: String, mouse: Vector2) -> void:
	_quem = quem
	_npc = npc
	atualizar()
	show()
	custom_minimum_size.y = minf(ALTURA, get_viewport_rect().size.y - MARGEM * 2.0)
	reset_size()
	var livre := get_viewport_rect().size - size - Vector2.ONE * MARGEM
	position = (mouse + DISTANCIA_DO_MOUSE).clamp(Vector2.ONE * MARGEM, livre.max(Vector2.ONE * MARGEM))


func atualizar() -> void:
	var dados := Pessoas.dados_de(_npc)
	var proprios: Dictionary = Pessoas.npcs[_npc]
	_titulo.text = "%s  %s" % [_npc, dados.nome]
	var rolagem := _linhas.get_scroll().y
	_linhas.clear()
	_linhas.create_item()

	if dados.has("pecas"):
		_das_pecas(dados, proprios)
	var geral := _grupo("GERAL")
	for coluna: String in dados:
		if not dados[coluna] is Dictionary and coluna != "nome":
			_linha(geral, coluna, _texto(dados[coluna]), proprios.has(coluna))
	_dos_movimentos()
	_rolar_ate.call_deferred(rolagem)


## Trocar uma peça refaz a ficha, e ela fica onde estava.
func _rolar_ate(rolagem: float) -> void:
	for filho in _linhas.get_children(true):
		if filho is VScrollBar:
			filho.value = rolagem


## Uma classe por grupo, só com o que esta pessoa sabe fazer.
func _dos_movimentos() -> void:
	var origem: Dictionary = _quem.aparencia.movimentos
	var geral := _grupo("MOVIMENTOS: CLICAR MOSTRA")
	_linha(geral, "conjunto", origem.get("conjunto", "o do próprio modelo"))
	for classe: String in _classes:
		var grupo: TreeItem = null
		for acao: String in _classes[classe].movimentos:
			if not _quem.aparencia.sabe(acao):
				continue
			if grupo == null:
				grupo = _grupo(classe if _classes[classe].no_jogo else classe + SO_PARA_VER)
			var linha := _linha(grupo, _classes[classe].movimentos[acao], origem.get(acao, "nosso"))
			linha.set_metadata(VALOR, acao)
			linha.set_tooltip_text(NOME, "Clicar para ver")


func _escolher_movimento() -> void:
	var linha := _linhas.get_selected()
	if linha != null and linha.get_metadata(VALOR) is String:
		mostrar_movimento.emit(_quem, linha.get_metadata(VALOR))


## Mostra também o que a pessoa poderia mudar e não mudou.
func _das_pecas(dados: Dictionary, proprios: Dictionary) -> void:
	var pecas := _grupo("PEÇAS")
	var cores := _grupo("CORES")
	var ditas: Dictionary = dados.get("cores", {})
	var careca := Montagem.medidas_de(dados.pecas.cabeca).has("careca")
	for parte: String in Montagem.partes:
		if careca or not Montagem.partes[parte].get("so_em_careca", false):
			_linha_de_peca(pecas, parte, dados.pecas.get(parte, ""), proprios.get("pecas", {}).has(parte))
	for nome: String in _cores_que_mudam(dados.pecas):
		var linha := _linha(cores, nome, ditas.get(nome, "a do modelo"), proprios.get("cores", {}).has(nome))
		if ditas.has(nome):
			linha.set_custom_bg_color(VALOR, Color(ditas[nome]))
			linha.set_custom_color(VALOR, Color.WHITE if Color(ditas[nome]).get_luminance() < 0.5 else Color.BLACK)
	var medidas := _grupo("MEDIDAS")
	var limites: Dictionary = Montagem.medidas_de(dados.pecas.corpo).limites
	for nome: String in limites:
		var normal := 1.0 if nome == "altura" else 0.0
		_linha(medidas, nome, "%s   (%s a %s)" % [dados.get("medidas", {}).get(nome, normal), limites[nome][0], limites[nome][1]],
				proprios.get("medidas", {}).has(nome))


func _cores_que_mudam(pecas: Dictionary) -> Array[String]:
	var nomes: Array[String] = ["cabelo"]
	for parte: String in pecas:
		if not parte in ["cabeca", "cabelo"] and pecas[parte] != "": # dela, só o cabelo
			for tecido: String in Montagem.medidas_de(pecas[parte]).tecidos:
				if not tecido in nomes:
					nomes.append(tecido)
	return nomes


## O valor é uma lista de escolher.
func _linha_de_peca(grupo: TreeItem, parte: String, modelo: String, propria: bool) -> void:
	var opcoes := Montagem.opcoes(parte)
	if not Montagem.partes[parte].get("obrigatoria", false):
		opcoes.insert(0, NENHUMA)
	var linha := _linha(grupo, parte, "", propria)
	linha.set_metadata(NOME, parte)
	linha.set_cell_mode(VALOR, TreeItem.CELL_MODE_RANGE)
	linha.set_text(VALOR, ",".join(opcoes))
	linha.set_tooltip_text(VALOR, "Clicar para trocar")
	linha.set_range(VALOR, opcoes.find(modelo if modelo != "" else NENHUMA))
	linha.set_editable(VALOR, true)


func _escolher_peca() -> void:
	var linha := _linhas.get_edited()
	if linha == null:
		return
	var modelo := linha.get_text(VALOR).split(",")[int(linha.get_range(VALOR))]
	trocar_peca.emit(_quem, linha.get_metadata(NOME), "" if modelo == NENHUMA else modelo)


func _grupo(titulo: String) -> TreeItem:
	var grupo := _linhas.create_item()
	grupo.set_text(NOME, titulo)
	grupo.set_custom_color(NOME, get_theme_color("font_color", "Titulo"))
	return grupo


## O que é só desta pessoa aparece claro. O que vem do molde, ou do modelo, aparece apagado.
func _linha(grupo: TreeItem, nome: String, valor: String, propria := false) -> TreeItem:
	var linha := _linhas.create_item(grupo)
	linha.set_text(NOME, nome.replace("_", " "))
	linha.set_text(VALOR, valor)
	linha.set_tooltip_text(VALOR, valor)
	if not propria:
		linha.set_custom_color(NOME, get_theme_color("font_disabled_color", "Button"))
		linha.set_custom_color(VALOR, get_theme_color("font_disabled_color", "Button"))
	return linha


func _texto(valor: Variant) -> String:
	if valor is Array:
		return " / ".join(valor)
	return str(valor) if str(valor) != "" else "nenhuma: fica parado"
