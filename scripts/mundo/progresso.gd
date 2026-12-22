class_name Progresso
extends Node
## Guarda o que mudou durante o jogo e continua de onde parou. Fica fora do projeto, na pasta do usuário.
## O mapa diz onde cada coisa começa, e o progresso diz onde ela está agora.
##
## Toda peça que muda durante o jogo tem duas funções: "guardar", que devolve os dados dela, e
## "restaurar", que os recebe de volta. Objeto novo com as duas já entra no progresso sozinho.
## Quem depende de outro item, como a pessoa que carrega uma caixa, refaz a ligação em "religar",
## que só é chamada quando tudo já está no lugar.
##
## Nada se perde: o progresso de um objeto que saiu do mapa é guardado de volta, as 3 últimas gravações
## ficam como cópia, e um arquivo que não dá para ler, ou de uma versão mais nova, é posto de lado, nunca sobrescrito.
## Para mudar o formato: somar 1 em VERSAO, escrever a função "_da_versao_N" que leva um progresso da versão N
## para a N + 1, e guardar um progresso da versão N em testes/dados/, que o teste 10 abre. Nunca apagar um passo.

const ARQUIVO := "user://progresso.json"
const VERSAO := 1
const COPIAS := 3

@export var mundo: Mundo
@export var relogio: Relogio

## O que era de itens que não estão mais no mapa. Volta para o arquivo a cada gravação.
var _sobras := {}


func _ready() -> void:
	_restaurar()
	$Tempo.timeout.connect(guardar) # de tempos em tempos, para o caso de o jogo fechar de repente


func _notification(aviso: int) -> void:
	if aviso == NOTIFICATION_WM_CLOSE_REQUEST:
		guardar()


func guardar() -> bool:
	var itens := _sobras.duplicate()
	for item in mundo.itens:
		if item.has_method("guardar"):
			itens[str(mundo.id_de(item))] = {"planta": _texto_da_planta(item), "estado": item.call("guardar")}
	_guardar_copias()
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
	var dados: Variant = leitor.data if leitor.parse(FileAccess.get_file_as_string(ARQUIVO)) == OK else null
	if not dados is Dictionary or not _atualizar(dados):
		var de_lado := "user://progresso_nao_lido_%d.json" % int(Time.get_unix_time_from_system())
		DirAccess.rename_absolute(ARQUIVO, de_lado)
		push_warning("O progresso salvo não pôde ser lido, então o jogo começa do início. Ele ficou guardado em %s." % de_lado)
		return
	relogio.restaurar(dados.relogio)
	var itens: Dictionary = dados.itens
	var voltaram: Array[Node3D] = []
	for id: String in itens:
		var item := mundo.item_de(int(id))
		# Se o item mudou de lugar no mapa depois, vale o mapa.
		if item == null:
			_sobras[id] = itens[id]
		elif item.has_method("restaurar") and _texto_da_planta(item) == itens[id].planta:
			item.call("restaurar", itens[id].estado, mundo)
			voltaram.append(item)
	for item in voltaram:
		if item.has_method("religar"):
			item.call("religar", itens[str(mundo.id_de(item))].estado, mundo)


## Leva um progresso de versão antiga até a atual, um passo de cada vez. Falso se não der: versão mais nova, ou passo que falta.
func _atualizar(dados: Dictionary) -> bool:
	if not dados.get("versao") is float or dados.versao > VERSAO:
		return false
	while dados.versao < VERSAO:
		var passo := "_da_versao_%d" % dados.versao
		if not has_method(passo):
			return false
		call(passo, dados)
		dados.versao += 1
	return true


## A gravação de antes vira a cópia 1, a 1 vira a 2, e assim por diante.
func _guardar_copias() -> void:
	if not FileAccess.file_exists(ARQUIVO):
		return
	for n in range(COPIAS, 1, -1):
		if FileAccess.file_exists("%s.%d" % [ARQUIVO, n - 1]):
			DirAccess.copy_absolute("%s.%d" % [ARQUIVO, n - 1], "%s.%d" % [ARQUIVO, n])
	DirAccess.copy_absolute(ARQUIVO, ARQUIVO + ".1")


func _texto_da_planta(item: Node3D) -> String:
	var planta := mundo.planta_de(item)
	return "%.2f %.2f %.0f" % [planta.origin.x, planta.origin.z, rad_to_deg(planta.basis.get_euler().y)]
