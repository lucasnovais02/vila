@tool
class_name Mundo
extends Node3D
## Monta os objetos e as pessoas do mapa a partir de dados/mundo.json e salva de volta.
## A "planta" de um item é o lugar dele no mapa salvo. Uma caixa empurrada ou uma
## pessoa que andou durante o jogo não muda a planta: só o Modo Editor muda.
## Cada item tem um número fixo, o id, que nunca é reaproveitado.

## Avisa a câmera e o teclado sobre quem é o jogador.
signal jogador_definido(humano: Humano)

const ARQUIVO := "res://dados/mundo.json"
const VERSAO := 2
## Onde ficam as cenas dos objetos. O tipo é o nome do arquivo: salvar "cadeira.tscn"
## nesta pasta já basta para "cadeira" existir no mapa. As pessoas vêm de Pessoas.
const OBJETOS := "res://cenas/objetos/"
## Personagens prontos de outros autores, se a pasta existir. Entram no mapa como um objeto.
const VISITANTES := "res://visitantes/"

var itens: Array[Node3D] = []
## A pessoa marcada com "jogador" no mapa. Pode ser qualquer uma.
var jogador: Node3D

var _proximo_id := 1
var _carregou := false


func _ready() -> void:
	_carregar()


## Cria um item novo, ainda fora do mapa.
func criar(tipo: String, planta: Transform3D) -> Node3D:
	var item := _montar({"id": _proximo_id, "tipo": tipo}, planta)
	_proximo_id += 1
	return item


func adicionar(item: Node3D) -> void:
	add_child(item, true)
	itens.append(item)
	mover(item, planta_de(item))


func retirar(item: Node3D) -> void:
	itens.erase(item)
	remove_child(item)


## Muda o lugar do item no mapa.
func mover(item: Node3D, planta: Transform3D) -> void:
	item.set_meta("planta", planta)
	mostrar_em(item, planta)


## Só mostra o item em outro lugar, sem mudar o mapa. Serve para arrastar.
func mostrar_em(item: Node3D, lugar: Transform3D) -> void:
	item.global_transform = lugar
	if item.has_method("ao_ser_posicionado") and not Engine.is_editor_hint():
		item.call("ao_ser_posicionado")
	item.reset_physics_interpolation()


## Muda quem o teclado controla. Vale na hora e fica no mapa ao salvar.
func definir_jogador(humano: Humano) -> void:
	jogador = humano
	jogador_definido.emit(humano)


## Troca o visual da vila inteira, com o jogo aberto, e lembra para a próxima vez.
func mudar_colecao(colecao: String) -> void:
	Pessoas.mudar_colecao(colecao)
	for item in itens:
		if item is Humano:
			vestir_de_novo(item)


## A tabela mudou: a pessoa aparece como está nela agora.
func vestir_de_novo(quem: Humano) -> void:
	quem.vestir(Pessoas.aparencia_de(tipo_de(quem)))
	quem.aparencia.animacoes.advance(0.0) # com o jogo pausado, ela ficaria de braços abertos


func planta_de(item: Node3D) -> Transform3D:
	return item.get_meta("planta")


func tipo_de(item: Node3D) -> String:
	return item.get_meta("dados").tipo


func id_de(item: Node3D) -> int:
	return item.get_meta("dados").id


## O item com este número, ou null.
func item_de(id: int) -> Node3D:
	for item in itens:
		if id_de(item) == id:
			return item
	return null


## O item a que um nó pertence. Um assento, por exemplo, pertence a um banco.
func item_que_contem(no: Node) -> Node3D:
	while not no in itens:
		no = no.get_parent()
	return no


## Todos os tipos de objeto que podem ser colocados no mapa, em ordem alfabética.
func tipos_de_objeto() -> PackedStringArray:
	var tipos := PackedStringArray()
	for arquivo in ResourceLoader.list_directory(OBJETOS):
		if arquivo.ends_with(".tscn"):
			tipos.append(arquivo.get_basename())
	tipos.sort()
	return tipos


func salvar() -> bool:
	if not _carregou:
		push_error("O mapa não foi lido, então não vou salvar por cima dele.")
		return false
	var linhas := PackedStringArray()
	for item in itens:
		linhas.append("\t" + JSON.stringify(_linha_de(item), "", false))
	return Pessoas.gravar() and Tabela.gravar_texto(ARQUIVO,
			'{"versao": %d, "proximo_id": %d, "objetos": [\n%s\n]}\n' % [VERSAO, _proximo_id, ",\n".join(linhas)])


## Parte dos dados que vieram do arquivo, para não perder nenhuma informação a mais que estava lá.
func _linha_de(item: Node3D) -> Dictionary:
	var linha: Dictionary = item.get_meta("dados").duplicate()
	var planta := planta_de(item)
	linha["x"] = snappedf(planta.origin.x, 0.001)
	linha["y"] = snappedf(planta.origin.y, 0.001)
	linha["z"] = snappedf(planta.origin.z, 0.001)
	linha["giro"] = snappedf(rad_to_deg(planta.basis.get_euler().y), 0.1)
	linha.erase("jogador")
	if item.has_method("dados_do_mapa"):
		linha.merge(item.call("dados_do_mapa"), true)
	if item == jogador:
		linha["jogador"] = true
	return linha


func _carregar() -> void:
	Pessoas.carregar()
	var mapa := Tabela.ler(ARQUIVO)
	if not mapa.get("objetos") is Array or mapa.get("versao") != VERSAO:
		push_error("O mapa %s não está no formato %d" % [ARQUIVO, VERSAO])
		return
	for dados: Dictionary in mapa.objetos:
		var item := _montar(dados, Transform3D(
				Basis(Vector3.UP, deg_to_rad(dados.giro)), Vector3(dados.x, dados.y, dados.z)))
		if item == null:
			return
		adicionar(item)
		if dados.get("jogador", false) and not Engine.is_editor_hint():
			definir_jogador(item)
	# quem acrescenta objetos no fim do arquivo não mexe no proximo_id
	_proximo_id = mapa.objetos.reduce(func(maior: int, dados: Dictionary) -> int: return maxi(maior, dados.id + 1), int(mapa.proximo_id))
	_carregou = true


func _montar(dados: Dictionary, planta: Transform3D) -> Node3D:
	dados.id = int(dados.id) # no arquivo todo número vem com vírgula
	var cena: String = OBJETOS + dados.tipo + ".tscn"
	if not ResourceLoader.exists(cena):
		cena = VISITANTES + dados.tipo + ".tscn"
	var item: Node3D
	if Pessoas.existe(dados.tipo):
		item = Pessoas.criar(dados.tipo)
	elif ResourceLoader.exists(cena):
		item = (load(cena) as PackedScene).instantiate()
	else:
		push_error("O mapa tem um tipo desconhecido: %s" % dados.tipo)
	if item != null:
		# No editor da Godot, só os scripts de ferramenta respondem.
		if item.has_method("dados_do_mapa") and (not Engine.is_editor_hint() or (item.get_script() as Script).is_tool()):
			for coluna: String in item.call("dados_do_mapa"):
				item.set(coluna, dados.get(coluna, item.get(coluna)))
		item.set_meta("dados", dados)
		item.set_meta("planta", planta)
	return item
