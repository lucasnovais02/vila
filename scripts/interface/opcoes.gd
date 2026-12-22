class_name Opcoes
## As escolhas do jogador que não são do progresso: a tela, o tamanho da interface e as teclas.
## Ficam em um arquivo próprio, na pasta do usuário, e por isso o Recomeçar não as apaga.

const ARQUIVO := "user://opcoes.json"
## Vezes o tamanho normal.
const TAMANHOS: Array[float] = [0.8, 1.0, 1.25, 1.5]

static var tela_cheia := false
static var tamanho := 1.0
## Só as teclas trocadas: comando e {"tecla": código} ou {"botao": número}.
static var teclas := {}


## Lê o arquivo e aplica. Sem arquivo, ou com ele estragado, vale o de fábrica.
static func carregar(janela: Window) -> void:
	var leitor := JSON.new()
	var lido: Variant = null
	if FileAccess.file_exists(ARQUIVO) and leitor.parse(FileAccess.get_file_as_string(ARQUIVO)) == OK:
		lido = leitor.data
	var dados: Dictionary = lido if lido is Dictionary else {}
	tela_cheia = dados.get("tela_cheia") is bool and dados.tela_cheia
	tamanho = dados.tamanho if dados.get("tamanho") is float and dados.tamanho in TAMANHOS else 1.0
	teclas = {}
	Teclas.de_fabrica()
	var guardadas: Dictionary = dados.teclas if dados.get("teclas") is Dictionary else {}
	for comando: String in guardadas:
		var evento := _evento_de(guardadas[comando])
		if evento != null and InputMap.has_action(comando):
			teclas[comando] = guardadas[comando]
			Teclas.por(comando, evento)
	aplicar_na_janela(janela)


static func gravar() -> bool:
	return Tabela.gravar_texto(ARQUIVO, JSON.stringify({"tela_cheia": tela_cheia, "tamanho": tamanho, "teclas": teclas}, "\t"))


## Dentro da Godot o jogo é um pedaço da janela dela, e não tem tela cheia.
static func pode_tela_cheia() -> bool:
	return not Engine.is_embedded_in_editor()


static func aplicar_na_janela(janela: Window) -> void:
	janela.content_scale_factor = tamanho
	if not pode_tela_cheia():
		return
	if tela_cheia:
		janela.mode = Window.MODE_FULLSCREEN
	elif janela.mode == Window.MODE_FULLSCREEN: # senão, uma janela maximizada encolheria
		janela.mode = Window.MODE_WINDOWED


static func trocar_tecla(comando: String, evento: InputEvent) -> void:
	teclas[comando] = {"botao": evento.button_index} if evento is InputEventMouseButton else {"tecla": evento.physical_keycode}
	Teclas.por(comando, _evento_de(teclas[comando]))


static func teclas_de_fabrica() -> void:
	teclas = {}
	Teclas.de_fabrica()


## Um evento limpo, sem o Ctrl ou o Shift que estivesse apertado na hora. Null se o que foi guardado não serve.
static func _evento_de(guardado: Variant) -> InputEvent:
	if not guardado is Dictionary:
		return null
	if guardado.get("botao") is float or guardado.get("botao") is int:
		var botao := InputEventMouseButton.new()
		botao.button_index = int(guardado.botao)
		return botao
	if guardado.get("tecla") is float or guardado.get("tecla") is int:
		var tecla := InputEventKey.new()
		tecla.physical_keycode = int(guardado.tecla)
		return tecla
	return null
