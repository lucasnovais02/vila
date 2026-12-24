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
## Há três jogos separados, um por vaga. O mapa e as pessoas são os mesmos nos três.
## A vaga 1 usa o nome de arquivo de quando só havia um jogo, e por isso o progresso antigo é ela.
##
## Nada se perde: o progresso de um objeto que saiu do mapa é guardado de volta, as 3 últimas gravações
## ficam como cópia, e um arquivo que não dá para ler, ou de uma versão mais nova, é posto de lado com as cópias dele, nunca sobrescrito.
## Para mudar o formato: somar 1 em VERSAO, escrever a função estática "_da_versao_N" que leva um progresso da versão N
## para a N + 1, e guardar um progresso da versão N em testes/dados/, que o teste 10 abre. Nunca apagar um passo.

const ARQUIVO := "user://progresso.json"
const VERSAO := 1
const COPIAS := 3
const VAGAS := 3
## O número da vaga aberta por último, para a tela inicial.
const ULTIMA_VAGA := "user://progresso_ultima_vaga.txt"

## A vaga em que se joga. O jogo abre direto na última, e a tela inicial troca.
static var vaga := ultima_vaga()

@export var mundo: Mundo
@export var relogio: Relogio

## O que era de itens que não estão mais no mapa. Volta para o arquivo a cada gravação.
var _sobras := {}


func _ready() -> void:
	_restaurar()
	Tabela.gravar_texto(ULTIMA_VAGA, str(vaga))
	$Tempo.timeout.connect(guardar) # de tempos em tempos, para o caso de o jogo fechar de repente


## A vaga 1 é o ARQUIVO, e as outras têm o número no nome: progresso_2.json.
static func arquivo_da(qual: int) -> String:
	return ARQUIVO if qual == 1 else ARQUIVO.replace(".json", "_%d.json" % qual)


static func tem_jogo(qual: int) -> bool:
	return FileAccess.file_exists(arquivo_da(qual))


static func ultima_vaga() -> int:
	var lida := FileAccess.get_file_as_string(ULTIMA_VAGA).to_int() if FileAccess.file_exists(ULTIMA_VAGA) else 1
	return lida if lida >= 1 and lida <= VAGAS else 1


## O progresso de uma vaga, já na versão atual, sem mudar o arquivo. Vazio se não der para ler.
static func ler(qual: int) -> Dictionary:
	var leitor := JSON.new()
	if leitor.parse(FileAccess.get_file_as_string(arquivo_da(qual))) != OK or not leitor.data is Dictionary:
		return {}
	var dados: Dictionary = leitor.data
	if not _atualizar(dados) or not dados.get("itens") is Dictionary or not dados.get("relogio") is Dictionary:
		return {}
	return dados if dados.relogio.get("dia") is float and dados.relogio.get("hora") is float else {}


## Esvazia uma vaga. O jogo e as cópias dele ficam de lado, na mesma pasta.
static func apagar(qual: int) -> void:
	_por_de_lado(arquivo_da(qual), "apagado")


func _notification(aviso: int) -> void:
	if aviso == NOTIFICATION_WM_CLOSE_REQUEST:
		guardar()


func guardar() -> bool:
	var itens := _sobras.duplicate()
	for item in mundo.itens:
		if item.has_method("guardar"):
			itens[str(mundo.id_de(item))] = {"planta": _texto_da_planta(item), "estado": item.call("guardar")}
	_guardar_copias()
	return Tabela.gravar_texto(arquivo_da(vaga), JSON.stringify(
			{"versao": VERSAO, "relogio": relogio.guardar(), "itens": itens}, "\t"))


## Esquece tudo desta vaga e começa de novo, com o mapa como está salvo.
func recomecar() -> void:
	if tem_jogo(vaga):
		DirAccess.remove_absolute(arquivo_da(vaga))
	get_tree().paused = false
	get_tree().reload_current_scene()


func _restaurar() -> void:
	if not tem_jogo(vaga):
		return
	var dados := ler(vaga)
	if dados.is_empty():
		var de_lado := _por_de_lado(arquivo_da(vaga), "nao_lido")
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


## Muda o nome do arquivo para "progresso_<motivo>_<hora>.json", sem passar por cima de outro, e o das cópias dele também. Devolve o nome novo.
static func _por_de_lado(arquivo: String, motivo: String) -> String:
	var hora := int(Time.get_unix_time_from_system())
	var de_lado := ""
	while de_lado == "" or FileAccess.file_exists(de_lado):
		de_lado = arquivo.replace(".json", "_%s_%d.json" % [motivo, hora])
		hora += 1
	DirAccess.rename_absolute(arquivo, de_lado)
	for n in range(1, COPIAS + 1):
		if FileAccess.file_exists("%s.%d" % [arquivo, n]):
			DirAccess.rename_absolute("%s.%d" % [arquivo, n], "%s.%d" % [de_lado, n])
	return de_lado


## Leva um progresso de versão antiga até a atual, um passo de cada vez. Falso se não der: versão mais nova, ou passo que falta.
static func _atualizar(dados: Dictionary) -> bool:
	if not dados.get("versao") is float or dados.versao > VERSAO:
		return false
	var passos: GDScript = Progresso
	while dados.versao < VERSAO:
		var passo := "_da_versao_%d" % dados.versao
		if not passos.has_method(passo):
			return false
		passos.call(passo, dados)
		dados.versao += 1
	return true


## A gravação de antes vira a cópia 1, a 1 vira a 2, e assim por diante.
func _guardar_copias() -> void:
	var arquivo := arquivo_da(vaga)
	if not tem_jogo(vaga):
		return
	for n in range(COPIAS, 1, -1):
		if FileAccess.file_exists("%s.%d" % [arquivo, n - 1]):
			DirAccess.copy_absolute("%s.%d" % [arquivo, n - 1], "%s.%d" % [arquivo, n])
	DirAccess.copy_absolute(arquivo, arquivo + ".1")


func _texto_da_planta(item: Node3D) -> String:
	var planta := mundo.planta_de(item)
	return "%.2f %.2f %.0f" % [planta.origin.x, planta.origin.z, rad_to_deg(planta.basis.get_euler().y)]
