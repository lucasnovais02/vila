class_name Visitante
extends CharacterBody3D
## Um personagem pronto de outro autor, com o corpo e as animações dele, para comparar com as nossas pessoas.
## É de propósito o mínimo: toca a animação do autor como veio e anda o que ela anda, pela raiz dela. Não usa nada de Humano, e nada aqui conserta pé, mão, braço ou olhar.
## Os números são os do controle do catprisbrey. Tudo dos visitantes mora nesta pasta: ver "Visitantes", em _Docs/estrutura.md.

const TABELA := "res://visitantes/visitantes.json"
## Só o Observador, na tecla 8, procura por este nome.
const GRUPO := "visitantes"
## Por onde anda a animação, no esqueleto padrão da Godot.
const RAIZ := "%GeneralSkeleton:Root"
## Quanto vira para onde se aperta, e quanto a velocidade muda, em m/s, a cada quadro da física.
const GIRO := 0.15
const ACELERA := 0.5
const ACELERA_NO_AR := 0.1
const IMPULSO := 4.5
const MISTURA := 0.2
## Segundos sem chão até a animação virar queda. Menos que isto é um degrau.
const DEGRAU := 0.1
const ALTURA_DO_NOME := 2.05
## A tecla que passa, um a um, os movimentos que não têm tecla própria.
const TECLA_DA_VITRINE := "acenar"
const VITRINE := "vitrine"

## Ação → animação do autor. A que ele não tem não está na tabela, e não acontece.
var _acoes: Dictionary
## Segundos entre apertar e sair do chão.
var _preparo: float
## De onde vem o rumo das teclas. Null se ninguém joga com ele.
var _camera: CameraIsometrica
var _animacoes: AnimationPlayer
var _esqueleto: Skeleton3D
## Animação → m/s, de quem anda sem sair do lugar.
var _velocidades: Dictionary
## A ação que toca uma vez até o fim, como um golpe. Vazio se não há.
var _unica := ""
var _no_ar_ha := 0.0
## A rapidez com que saiu do chão.
var _embalo := 0.0
## O próximo da vitrine.
var _mostra := 0
var _nome: Rotulo
var _gravidade: float = ProjectSettings.get_setting("physics/3d/default_gravity")


func _ready() -> void:
	var tabela := Tabela.ler(TABELA)
	var eu: Dictionary = tabela.visitantes[tipo()]
	var autor: Dictionary = tabela.autores[eu.autor].merged(eu)
	_acoes = autor.acoes
	_preparo = autor.preparo_do_pulo
	_velocidades = autor.get("velocidades", {})
	_esqueleto = $Modelo.find_children("*", "Skeleton3D", true, false)[0]
	_preparar_animacoes(autor)
	for nome: String in eu.get("esconder", []):
		(find_child(nome) as Node3D).hide()
	_nome = apresentar(self, eu.nome)


func tipo() -> String:
	return scene_file_path.get_file().get_basename()


## O que todo visitante tem, venha com que código vier: o grupo, a luz da noite e o nome em cima da cabeça.
static func apresentar(quem: Node3D, nome: String) -> Rotulo:
	quem.add_to_group(GRUPO)
	for malha: MeshInstance3D in quem.find_children("*", "MeshInstance3D", true, false):
		malha.set_layer_mask_value(Aparencia.CAMADA_DAS_PESSOAS, true)
	var rotulo := Rotulo.new()
	rotulo.text = "%s\n%s" % [quem.scene_file_path.get_file().get_basename(), nome]
	rotulo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	rotulo.position.y = ALTURA_DO_NOME
	quem.add_child(rotulo)
	return rotulo


## Passa a obedecer às teclas.
func assumir(camera: CameraIsometrica) -> void:
	_camera = camera


func largar() -> void:
	_camera = null


## Sem o arquivo de animações na tabela, elas vêm dentro do modelo.
func _preparar_animacoes(autor: Dictionary) -> void:
	if autor.has("animacoes"):
		_animacoes = AnimationPlayer.new()
		$Modelo.add_child(_animacoes)
		_animacoes.add_animation_library("", load(autor.animacoes))
	else:
		_animacoes = $Modelo.find_child("AnimationPlayer", true, false)
		for acao: String in ["parado", "andar", "correr", "no_ar"]:
			_animacoes.get_animation(_acoes[acao]).loop_mode = Animation.LOOP_LINEAR
	if _velocidades.is_empty():
		_animacoes.root_motion_track = NodePath(autor.get("raiz", RAIZ))
	_animacoes.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_PHYSICS
	_animacoes.playback_default_blend_time = MISTURA
	_animacoes.animation_finished.connect(func(_nome: StringName) -> void: _unica = "")
	_animacoes.play(_acoes.parado)


func _unhandled_input(evento: InputEvent) -> void:
	if _camera == null or _unica not in ["", VITRINE] or not is_on_floor() or evento.is_echo():
		return
	if _acoes.has(VITRINE) and evento.is_action_pressed(TECLA_DA_VITRINE):
		_mostrar_o_proximo()
	for tecla: String in _acoes.teclas:
		if evento.is_action_pressed(tecla):
			_unica = tecla
			if tecla == "pular":
				_pular()
			else:
				_animacoes.play(_acoes.teclas[tecla])


func _pular() -> void:
	var andando: Dictionary = _acoes.get("pular_andando", {}) if _camera.direcao_das_teclas() != Vector3.ZERO else {}
	_animacoes.play(andando.get("animacao", _acoes.teclas.pular))
	await get_tree().create_timer(andando.get("preparo", _preparo), false, true).timeout
	velocity.y = IMPULSO


func _mostrar_o_proximo() -> void:
	var lista: Array = _acoes[VITRINE]
	_unica = VITRINE
	_animacoes.play(lista[_mostra])
	_nome.text = "%s\n%d de %d: %s" % [tipo(), _mostra + 1, lista.size(), lista[_mostra]]
	_mostra = (_mostra + 1) % lista.size()


## Parado, andar e correr, ou os da tecla que se segura, como agachar.
func _modo() -> Dictionary:
	for tecla: String in _acoes.get("modos", {}):
		if _camera != null and Input.is_action_pressed(tecla):
			return _acoes.modos[tecla]
	return _acoes


func _physics_process(delta: float) -> void:
	var rumo := _camera.direcao_das_teclas() if _camera != null else Vector3.ZERO
	if rumo != Vector3.ZERO and _unica in ["", "pular"]:
		quaternion = quaternion.slerp(Quaternion(Vector3.UP, atan2(rumo.x, rumo.z)), GIRO)
	velocity.y -= _gravidade * delta
	if is_on_floor():
		_no_chao(rumo, delta)
	else:
		_no_ar(rumo, delta)
	move_and_slide()


func _no_chao(rumo: Vector3, delta: float) -> void:
	if _no_ar_ha > DEGRAU:
		_unica = ""
		if rumo == Vector3.ZERO and _acoes.has("pousar"):
			_unica = "pousar"
			_animacoes.play(_acoes.pousar)
	_no_ar_ha = 0.0
	if _unica in ["pousar", VITRINE] and rumo != Vector3.ZERO:
		_unica = ""
	if _unica == "":
		var modo := _modo()
		_animacoes.play(modo.parado if rumo == Vector3.ZERO else modo.correr if Input.is_action_pressed("correr") else modo.andar)
	if _unica != "pular": # quem prepara o pulo correndo não freia
		_acelerar(_passo(delta), ACELERA)
	_embalo = Vector2(velocity.x, velocity.z).length()


## Quanto a animação anda agora, em m/s.
func _passo(delta: float) -> Vector3:
	if not _velocidades.is_empty():
		return global_basis.z * _velocidades.get(_animacoes.current_animation, 0.0)
	return _esqueleto.global_basis * _animacoes.get_root_motion_position() / delta


func _no_ar(rumo: Vector3, delta: float) -> void:
	_no_ar_ha += delta
	_acelerar(rumo * _embalo, ACELERA_NO_AR)
	if _no_ar_ha > DEGRAU and _unica != "pular":
		_unica = ""
		_animacoes.play(_acoes.no_ar)


func _acelerar(ate: Vector3, quanto: float) -> void:
	velocity.x = move_toward(velocity.x, ate.x, quanto)
	velocity.z = move_toward(velocity.z, ate.z, quanto)
