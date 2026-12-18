class_name AnimadorHumano
extends Node
## Escolhe e mistura as animações de um Humano. Fala em ações ("andar", "sentado"),
## e a Aparencia diz qual animação do modelo corresponde a cada uma.

const MISTURA := 0.2
const MISTURA_DO_GESTO := 0.18
## Ações de passos. Ao trocar entre elas, a pessoa continua no mesmo pé.
const PASSOS := ["andar", "correr", "carregar_andar"]

var acao := ""
var aparencia: Aparencia

var _animacoes: AnimationPlayer
var _no_ar := false
var _gesto: Animation
## Segundos desde o começo do gesto. O _process só fica ligado enquanto ele dura.
var _tempo_do_gesto := 0.0
## Partes do corpo que o gesto atual mexe: número da trilha e como girar a parte.
var _partes: Dictionary[int, ParteDoCorpo] = {}
## Pose que fica até ser solta, como o braço de quem está de mão dada. Vazio se não há.
var _pose := ""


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


## Chamada pelo Humano, quando a aparência dele já está pronta.
func preparar(nova: Aparencia) -> void:
	aparencia = nova
	_animacoes = nova.animacoes
	set_process(false) # um gesto no meio era do modelo antigo
	var pose := _pose
	_pose = ""
	var atual := acao
	acao = ""
	if atual != "":
		_tocar(atual, 1.0, 0.0)
	if pose != "":
		manter(pose)
	# Para o gesto entrar por cima da animação do corpo, depois que ela foi aplicada.
	process_priority = _animacoes.process_priority + 1


func _process(delta: float) -> void:
	_tempo_do_gesto += delta
	if _pose != "": # a pose para no meio e fica
		_tempo_do_gesto = minf(_tempo_do_gesto, _gesto.length * 0.5)
	var falta := _gesto.length - _tempo_do_gesto
	if falta <= 0.0:
		set_process(false)
		return
	var peso := smoothstep(0.0, 1.0, minf(_tempo_do_gesto, falta) / MISTURA_DO_GESTO)
	for trilha in _partes:
		_partes[trilha].misturar(_gesto.rotation_track_interpolate(trilha, _tempo_do_gesto), peso)


## Chamada a cada passo da física, com a velocidade em m/s.
func mover(rapidez: float, carregando: bool) -> void:
	if carregando and _partes.size() > 1:
		set_process(false) # as mãos ocupadas interrompem o gesto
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


## Mostra a ação de um posto, como "sentado". A rapidez, em m/s, só importa nas de andar.
func ficar(nova: String, rapidez := 0.0) -> void:
	var ritmo := rapidez / aparencia.passo_carregando if nova == "carregar_andar" else 1.0
	_tocar(nova, ritmo, 0.3)


func gesticular(nome: String) -> void:
	if not is_processing():
		_comecar_gesto(nome)


## Faz a pose e a mantém, por cima do que o corpo estiver fazendo, até "soltar_pose".
func manter(nome: String) -> void:
	if _comecar_gesto(nome):
		_pose = nome


## A pose sai suave, como o fim de um gesto.
func soltar_pose() -> void:
	if _pose != "":
		_pose = ""
		_tempo_do_gesto = maxf(_tempo_do_gesto, _gesto.length - MISTURA_DO_GESTO)


func _comecar_gesto(nome: String) -> bool:
	var animacao := aparencia.animacao(nome)
	if animacao == "":
		return false
	_pose = ""
	_gesto = _animacoes.get_animation(animacao)
	_partes = _partes_do_gesto(aparencia.gestos.get(nome, []))
	_tempo_do_gesto = 0.0
	set_process(true)
	return true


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


func _partes_do_gesto(nomes: Array) -> Dictionary[int, ParteDoCorpo]:
	var partes: Dictionary[int, ParteDoCorpo] = {}
	var raiz := _animacoes.get_node(_animacoes.root_node)
	for trilha in _gesto.get_track_count():
		if _gesto.track_get_type(trilha) != Animation.TYPE_ROTATION_3D:
			continue
		var caminho := _gesto.track_get_path(trilha)
		var parte := ParteDoCorpo.new()
		parte.no = raiz.get_node_or_null(NodePath(caminho.get_concatenated_names())) as Node3D
		if parte.no == null:
			continue
		var nome := String(parte.no.name)
		if caminho.get_subname_count() > 0 and parte.no is Skeleton3D:
			nome = caminho.get_subname(0)
			parte.osso = (parte.no as Skeleton3D).find_bone(nome)
		if nome in nomes:
			partes[trilha] = parte
	return partes
