class_name Progresso
extends Node
## Guarda o que mudou durante o jogo e continua de onde parou. Fica fora do projeto, na pasta do usuário.
## O mapa diz onde cada coisa começa, e o progresso diz onde ela está agora.
##
## Toda peça que muda durante o jogo tem duas funções: "guardar", que devolve os dados dela, e
## "restaurar", que os recebe de volta. Objeto novo com as duas já entra no progresso sozinho.
## Quem depende de outro item, como a pessoa que carrega uma caixa, refaz a ligação em "religar",
## que só é chamada quando tudo já está no lugar.

const ARQUIVO := "user://progresso.json"
const VERSAO := 1

@export var mundo: Mundo
@export var relogio: Relogio


func _ready() -> void:
	_restaurar()
	$Tempo.timeout.connect(guardar) # de tempos em tempos, para o caso de o jogo fechar de repente


func _notification(aviso: int) -> void:
	if aviso == NOTIFICATION_WM_CLOSE_REQUEST:
		guardar()


func guardar() -> bool:
	var itens := {}
	for item in mundo.itens:
		if item.has_method("guardar"):
			itens[str(mundo.id_de(item))] = {"planta": _texto_da_planta(item), "estado": item.call("guardar")}
	return Tabela.gravar_texto(ARQUIVO, JSON.stringify(
			{"versao": VERSAO, "relogio": relogio.guardar(), "itens": itens}, "\t"))


## Esquece tudo e começa de novo, com o mapa como está salvo.
func recomecar() -> void:
	if FileAccess.file_exists(ARQUIVO):
		DirAccess.remove_absolute(ARQUIVO)
	get_tree().paused = false
	get_tree().reload_current_scene()


func _restaurar() -> void:
	if not FileAccess.file_exists(ARQUIVO):
		return
	var leitor := JSON.new()
	if leitor.parse(FileAccess.get_file_as_string(ARQUIVO)) != OK or not leitor.data is Dictionary \
			or leitor.data.get("versao") != VERSAO:
		push_warning("O progresso salvo não pôde ser lido, então o jogo começa do início.")
		return
	relogio.restaurar(leitor.data.relogio)
	var itens: Dictionary = leitor.data.itens
	var voltaram: Array[Node3D] = []
	for id: String in itens:
		var item := mundo.item_de(int(id))
		# Se o item mudou de lugar no mapa depois, vale o mapa.
		if item != null and item.has_method("restaurar") and _texto_da_planta(item) == itens[id].planta:
			item.call("restaurar", itens[id].estado, mundo)
			voltaram.append(item)
	for item in voltaram:
		if item.has_method("religar"):
			item.call("religar", itens[str(mundo.id_de(item))].estado, mundo)


func _texto_da_planta(item: Node3D) -> String:
	var planta := mundo.planta_de(item)
	return "%.2f %.2f %.0f" % [planta.origin.x, planta.origin.z, rad_to_deg(planta.basis.get_euler().y)]
