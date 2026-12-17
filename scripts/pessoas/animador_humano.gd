class_name AnimadorHumano
extends Node
## Escolhe e mistura as animações de um Humano. Fala em ações ("andar", "sentado"),
## e a Aparencia diz qual animação do modelo corresponde a cada uma.

const MISTURA := 0.2
const MISTURA_DO_ACENO := 0.18
## Ações de passos. Ao trocar entre elas, a pessoa continua no mesmo pé.
const PASSOS := ["andar", "correr", "carregar_andar"]

@export var aparencia: Aparencia

var acao := ""

var _no_ar := false
var _aceno: Animation
## Segundos desde o começo do aceno. O _process só fica ligado enquanto ele dura.
var _tempo_do_aceno := 0.0
## Partes do corpo que o aceno mexe: número da trilha e como girar a parte.
var _partes_do_aceno: Dictionary[int, ParteDoCorpo] = {}

@onready var _animacoes: AnimationPlayer = aparencia.animacoes


## Um pedaço do modelo que gira: um nó solto ou um osso de esqueleto.
class ParteDoCorpo:
	var no: Node3D
	var osso := -1

	func misturar(giro: Quaternion, peso: float) -> void:
		if osso < 0:
			no.quaternion = no.quaternion.slerp(giro, peso)
		else:
			var esqueleto := no as Skeleton3D
			esqueleto.set_bone_pose_rotation(osso, esqueleto.get_bone_pose_rotation(osso).slerp(giro, peso))


func _ready() -> void:
	set_process(false)
	# Para o aceno entrar por cima da animação do corpo, depois que ela foi aplicada.
	process_priority = _animacoes.process_priority + 1
	var nome := aparencia.animacao("acenar")
	if nome != "":
		_aceno = _animacoes.get_animation(nome)
		_achar_partes_do_aceno()


func _process(delta: float) -> void:
	_tempo_do_aceno += delta
	var falta := _aceno.length - _tempo_do_aceno
	if falta <= 0.0:
		set_process(false)
		return
	var peso := smoothstep(0.0, 1.0, minf(_tempo_do_aceno, falta) / MISTURA_DO_ACENO)
	for trilha in _partes_do_aceno:
		_partes_do_aceno[trilha].misturar(_aceno.rotation_track_interpolate(trilha, _tempo_do_aceno), peso)


## Chamada a cada passo da física, com a velocidade em m/s.
func mover(rapidez: float, carregando: bool) -> void:
	if carregando:
		set_process(false)
	if _no_ar:
		return
	if rapidez <= 0.15:
		if acao != "pousar" or not _animacoes.is_playing():
			_tocar("carregar_parado" if carregando else "parado")
	elif carregando:
		_tocar("carregar_andar", rapidez / aparencia.passo_carregando)
	elif rapidez > _limite_para_correr():
		_tocar("correr", rapidez / aparencia.passo_correndo)
	else:
		_tocar("andar", rapidez / aparencia.passo_andando)


## Recebe quanto tempo o pulo dura no ar, para a animação acabar junto.
func pular(duracao: float) -> void:
	_no_ar = true
	_tocar("pular", 1.0, 0.08)
	if _animacoes.is_playing():
		_animacoes.speed_scale = _animacoes.current_animation_length / duracao


func pousar() -> void:
	_no_ar = false
	_tocar("pousar", 1.0, 0.06)


func sentar() -> void:
	_tocar("sentado", 1.0, 0.3)


func levantar() -> void:
	_tocar("parado", 1.0, 0.3)


func acenar() -> void:
	if _aceno != null and not is_processing():
		_tempo_do_aceno = 0.0
		set_process(true)


func _tocar(nova: String, ritmo := 1.0, mistura := MISTURA) -> void:
	_animacoes.speed_scale = maxf(ritmo, 0.4)
	if acao == nova:
		return
	var mesmo_pe := acao in PASSOS and nova in PASSOS and _animacoes.is_playing()
	var fase := _animacoes.current_animation_position / _animacoes.current_animation_length if mesmo_pe else 0.0
	acao = nova
	var nome := aparencia.animacao(nova)
	if nome == "":
		return
	_animacoes.play(nome, mistura)
	if mesmo_pe:
		_animacoes.seek(fase * _animacoes.current_animation_length)


## Um pouco menor para quem já corre, para a animação não ficar trocando no limite.
func _limite_para_correr() -> float:
	var meio := (aparencia.passo_andando + aparencia.passo_correndo) * 0.5
	return meio - 0.3 if acao == "correr" else meio


func _achar_partes_do_aceno() -> void:
	var raiz := _animacoes.get_node(_animacoes.root_node)
	for trilha in _aceno.get_track_count():
		if _aceno.track_get_type(trilha) != Animation.TYPE_ROTATION_3D:
			continue
		var caminho := _aceno.track_get_path(trilha)
		var parte := ParteDoCorpo.new()
		parte.no = raiz.get_node_or_null(NodePath(caminho.get_concatenated_names())) as Node3D
		if parte.no == null:
			continue
		var nome := String(parte.no.name)
		if caminho.get_subname_count() > 0 and parte.no is Skeleton3D:
			nome = caminho.get_subname(0)
			parte.osso = (parte.no as Skeleton3D).find_bone(nome)
		if nome in aparencia.partes_do_aceno:
			_partes_do_aceno[trilha] = parte
