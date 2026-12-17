@tool
class_name Mundo
extends Node3D
## Monta os objetos e personagens do mapa a partir de dados/mundo.json e salva de volta.
## A "planta" de um objeto é o lugar dele no mapa salvo. Uma caixa empurrada ou um
## personagem que andou durante o jogo não muda a planta: só o Modo Editor muda.

## Avisa a câmera e o teclado sobre quem é o jogador.
signal jogador_definido(humano: Humano)

const ARQUIVO := "res://dados/mundo.json"
## Onde ficam as cenas do que pode existir no mapa. O tipo é o nome do arquivo:
## salvar "cadeira.tscn" em uma destas pastas já basta para "cadeira" existir no mapa.
const PASTAS := ["res://cenas/personagens/", "res://cenas/objetos/"]

var itens: Array[Node3D] = []
## A pessoa marcada com "jogador" no mapa. Pode ser qualquer uma.
var jogador: Node3D

var _carregou := false


func _ready() -> void:
	_carregar()


## Cria um objeto, ainda fora do mapa.
func criar(tipo: String, planta: Transform3D) -> Node3D:
	var cena := load(_cena_de(tipo)) as PackedScene
	var item := cena.instantiate() as Node3D
	item.set_meta("tipo", tipo)
	item.set_meta("planta", planta)
	return item


func adicionar(item: Node3D) -> void:
	add_child(item, true)
	itens.append(item)
	mover(item, planta_de(item))


func retirar(item: Node3D) -> void:
	itens.erase(item)
	remove_child(item)


## Muda o lugar do objeto no mapa.
func mover(item: Node3D, planta: Transform3D) -> void:
	item.set_meta("planta", planta)
	mostrar_em(item, planta)


## Só mostra o objeto em outro lugar, sem mudar o mapa. Serve para arrastar.
func mostrar_em(item: Node3D, lugar: Transform3D) -> void:
	item.global_transform = lugar
	if item.has_method("ao_ser_posicionado") and not Engine.is_editor_hint():
		item.call("ao_ser_posicionado")
	item.reset_physics_interpolation()


## Muda quem o teclado controla. Vale na hora e fica no mapa ao salvar.
func definir_jogador(humano: Humano) -> void:
	jogador = humano
	jogador_definido.emit(humano)


func planta_de(item: Node3D) -> Transform3D:
	return item.get_meta("planta")


func tipo_de(item: Node3D) -> String:
	return item.get_meta("tipo")


func salvar() -> bool:
	if not _carregou:
		push_error("O mapa não foi lido, então não vou salvar por cima dele.")
		return false
	var linhas := PackedStringArray()
	for item in itens:
		var planta := planta_de(item)
		var dados := {
			"tipo": tipo_de(item),
			"x": snappedf(planta.origin.x, 0.001),
			"y": snappedf(planta.origin.y, 0.001),
			"z": snappedf(planta.origin.z, 0.001),
			"giro": snappedf(rad_to_deg(planta.basis.get_euler().y), 0.1),
		}
		if item == jogador:
			dados["jogador"] = true
		linhas.append("\t" + JSON.stringify(dados, "", false))
	var arquivo := FileAccess.open(ARQUIVO, FileAccess.WRITE)
	if arquivo == null:
		push_error("Não consegui salvar o mapa: %s" % error_string(FileAccess.get_open_error()))
		return false
	# Um objeto por linha, para o Git mostrar só o que mudou.
	return arquivo.store_string('{"versao": 1, "objetos": [\n' + ",\n".join(linhas) + "\n]}\n")


func _carregar() -> void:
	var mapa := load(ARQUIVO) as JSON
	if mapa == null or not mapa.data is Dictionary or not mapa.data.get("objetos") is Array:
		push_error("Não consegui ler o mapa em %s" % ARQUIVO)
		return
	for dados: Dictionary in mapa.data.objetos:
		var lugar := Vector3(dados.x, dados.y, dados.z)
		var planta := Transform3D(Basis(Vector3.UP, deg_to_rad(dados.giro)), lugar)
		if _cena_de(dados.tipo) == "":
			push_error("O mapa tem um objeto desconhecido: %s" % dados.tipo)
			return
		var item := criar(dados.tipo, planta)
		adicionar(item)
		if dados.get("jogador", false) and not Engine.is_editor_hint():
			definir_jogador(item)
	_carregou = true


func _cena_de(tipo: String) -> String:
	for pasta: String in PASTAS:
		var caminho := pasta + tipo + ".tscn"
		if ResourceLoader.exists(caminho):
			return caminho
	return ""
