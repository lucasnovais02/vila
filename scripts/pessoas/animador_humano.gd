class_name AnimadorHumano
extends Node
## Escolhe e mistura as animações de um Humano. Fala em ações ("andar", "sentado"),
## e a Aparencia diz qual animação do modelo corresponde a cada uma.

const MISTURA := 0.2
const MISTURA_DO_GESTO := 0.18
const MISTURA_DO_CORPO_TODO := 0.12
## O tremor de quem apanhou, durante o hitstop: metros e idas e voltas.
const TREMOR := 0.025
const VAIVENS := 4
## Quantas vezes as pernas podem ir mais rápido que o passo gravado.
const RITMO_DOS_PASSOS := 2.5
## Segundos parado no fim de um movimento mostrado, antes de ele recomeçar.
const PAUSA_DA_MOSTRA := 0.8
## Ações de passos. Ao trocar entre elas, a pessoa continua no mesmo pé.
const PASSOS := ["guarda_frente", "guarda_tras", "guarda_esquerda", "guarda_direita", "andar", "andar_tras", "andar_esquerda", "andar_direita", "andar_agachado", "correr", "carregar_andar"]
## Ações de quem está de pé no lugar. Entre elas e os passos, o pé apoiado fica onde pisou.
const EM_PE := ["parado", "guarda", "agachado", "carregar_parado"]
## Fronteiras, em graus a partir da frente, entre andar para a frente, de lado e de costas: o passo mais perto do rumo.
## O que sobra, até 45°, o Humano acerta girando o corpo. Folga para não ficar trocando na fronteira.
const ATE_A_FRENTE := 45.0
const ATE_O_LADO := 135.0
const FOLGA := 10.0
## O rumo de cada passo, em radianos a partir da frente. A esquerda da pessoa é +X.
const RUMO_DO_PASSO := {"andar": 0.0, "andar_esquerda": PI / 2.0, "andar_direita": -PI / 2.0, "andar_tras": PI}

var acao := ""
## A pessoa olha para um ponto e anda para qualquer lado sem virar o corpo. Quem liga é o Humano.
var encarando := false
var aparencia: Aparencia

var _animacoes: AnimationPlayer
var _no_ar := false
## Um golpe ou um tombo: o corpo todo está ocupado, e andar não troca o movimento.
var _corpo_todo := false
## Como a pessoa fica quando está parada: "agachado", "guarda"... Vazio é em pé, normal.
var _postura := ""
var _gesto: Animation
## Segundos desde o começo do gesto. O _process só fica ligado enquanto ele dura.
var _tempo_do_gesto := 0.0
## Partes do corpo que o gesto atual mexe: número da trilha e como girar a parte.
var _partes: Dictionary[int, ParteDoCorpo] = {}
## Pose que fica até ser solta, como o braço de quem está de mão dada. Vazio se não há.
var _pose := ""
## Movimento que o Modo Editor está mostrando. Vazio se não há.
var _mostrando := ""


## Um pedaço do modelo que gira: um nó solto ou um osso de esqueleto.
class ParteDoCorpo:
	var no: Node3D
	var osso := -1
	## O que faltava girar no quadro anterior.
	var _faltava := Quaternion.IDENTITY

	## Vai sempre pelo mesmo lado. O "slerp" escolhe o caminho mais curto a cada quadro, e com o braço perto de meia-volta ele trocava de lado num salto.
	func misturar(giro: Quaternion, peso: float) -> void:
		var esqueleto := no as Skeleton3D if osso >= 0 else null
		var agora := esqueleto.get_bone_pose_rotation(osso) if esqueleto != null else no.quaternion
		var falta := (agora.inverse() * giro).normalized()
		if falta.dot(_faltava) < 0.0:
			falta = -falta
		_faltava = falta
		var eixo := Vector3(falta.x, falta.y, falta.z)
		if eixo.is_zero_approx():
			return
		var novo := agora * Quaternion(eixo.normalized(), 2.0 * acos(clampf(falta.w, -1.0, 1.0)) * peso)
		if esqueleto != null:
			esqueleto.set_bone_pose_rotation(osso, novo)
		else:
			no.quaternion = novo


func _ready() -> void:
	set_process(false)


## Chamada pelo Humano, quando a aparência dele já está pronta.
func preparar(nova: Aparencia) -> void:
	aparencia = nova
	_animacoes = nova.animacoes
	_mostrando = ""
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


## Chamada a cada passo da física, com a velocidade em m/s. "para" é o rumo visto pela pessoa, e só importa em guarda.
func mover(rapidez: float, carregando: bool, para := Vector3.BACK) -> void:
	if carregando and _partes.size() > 1:
		_interromper_gesto() # as mãos estão ocupadas
	if _no_ar or _corpo_todo:
		return
	if rapidez <= 0.15:
		if acao != "pousar" or not _animacoes.is_playing() or _postura != "":
			_tocar("carregar_parado" if carregando else _postura if _postura != "" else "parado")
	elif carregando:
		_dar_passos("carregar_andar", rapidez / aparencia.passo_carregando)
	elif _postura == "guarda":
		var passo := passo_em_guarda(para)
		_dar_passos(passo, rapidez / aparencia.passos_por_rumo.get(passo, aparencia.passo_andando))
	elif encarando:
		var passo := passo_por_rumo(para)
		_dar_passos(passo, rapidez / aparencia.passos_por_rumo.get(passo, aparencia.passo_andando))
	elif _postura == "agachado":
		_dar_passos("andar_agachado", rapidez / aparencia.passo_agachado)
	elif rapidez > _limite_para_correr():
		_dar_passos("correr", rapidez / aparencia.passo_correndo)
	else:
		_dar_passos("andar", rapidez / aparencia.passo_andando)


func mudar_postura(nova: String) -> void:
	_postura = nova
	if not acao in PASSOS: # parada, a pessoa só seria vista daqui a pouco. Andando, parar por um quadro dava um salto
		mover(0.0, false)


## Um movimento do corpo todo, do começo, ou de "desde", de 0 a 1. Devolve quanto ele dura, ou zero se o modelo não o sabe. Vale até "terminar".
func fazer(nome: String, ritmo := 1.0, ao_contrario := false, desde := 0.0) -> float:
	_no_ar = false
	_corpo_todo = true
	if not aparencia.sabe(nome):
		return 0.0
	if _pose == "":
		_interromper_gesto()
	acao = ""
	_tocar(nome, ritmo, MISTURA_DO_CORPO_TODO)
	if ao_contrario:
		_animacoes.play(_animacoes.current_animation, MISTURA_DO_CORPO_TODO, -1.0, true)
	else:
		_animacoes.seek(desde * _animacoes.current_animation_length)
	return _animacoes.current_animation_length / ritmo


## O corpo inteiro para por um instante, para o golpe ter peso. Quem apanhou também treme, de lado a lado.
func travar(segundos: float, tremendo := false) -> void:
	var ritmo := _animacoes.speed_scale
	if ritmo == 0.0:
		return
	_animacoes.speed_scale = 0.0
	if tremendo:
		var tremor := aparencia.create_tween()
		for vez in VAIVENS:
			tremor.tween_property(aparencia, "position:x", TREMOR * (1.0 if vez % 2 == 0 else -1.0), segundos / (VAIVENS + 1))
		tremor.tween_property(aparencia, "position:x", 0.0, segundos / (VAIVENS + 1))
	await get_tree().create_timer(segundos, false).timeout
	if _animacoes.speed_scale == 0.0: # se mudou, outro movimento já começou
		_animacoes.speed_scale = ritmo


## Em que segundo o movimento de agora está. Se já acabou, no fim: a Godot diria zero, e quem anda por ele voltaria tudo de uma vez.
func instante() -> float:
	return _animacoes.current_animation_position if _animacoes.is_playing() else _animacoes.get_animation(_animacoes.assigned_animation).length


func terminar() -> void:
	_corpo_todo = false
	mover(0.0, false)


## Como em "terminar", mas ela já sai andando ou correndo a esta rapidez. "fases" diz, para cada passo, em que ponto dele o pé está, de 0 a 1.
func terminar_andando(rapidez: float, fases: Dictionary) -> void:
	_corpo_todo = false
	mover(rapidez, false)
	if fases.has(acao) and _animacoes.is_playing():
		_animacoes.seek(fases[acao] * _animacoes.current_animation_length)


## Caindo de um lugar alto. Acaba em "pousar" ou em outro movimento do corpo todo.
func cair() -> void:
	_no_ar = true
	_tocar("cair", 1.0, 0.25)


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
		_interromper_gesto()


## Sai pelo mesmo tanto que já tinha entrado, sem salto.
func _interromper_gesto() -> void:
	if is_processing():
		_tempo_do_gesto = maxf(_tempo_do_gesto, _gesto.length - minf(_tempo_do_gesto, MISTURA_DO_GESTO))


## Para ver um movimento, mesmo com o jogo parado e mesmo que nada no jogo o use ainda. Repete até "parar_de_mostrar".
func mostrar(nome: String) -> void:
	_mostrando = aparencia.animacao(nome)
	if _mostrando == "":
		return
	_animacoes.process_mode = Node.PROCESS_MODE_ALWAYS
	_animacoes.speed_scale = 1.0
	_animacoes.play(aparencia.animacao("parado"), 0.0) # um gesto só mexe uma parte: o resto do corpo fica em pé
	_animacoes.advance(0.0)
	_animacoes.play(_mostrando, 0.0)
	if not _animacoes.animation_finished.is_connected(_mostrar_de_novo):
		_animacoes.animation_finished.connect(_mostrar_de_novo)


func parar_de_mostrar() -> void:
	if _mostrando == "":
		return
	_mostrando = ""
	_animacoes.animation_finished.disconnect(_mostrar_de_novo)
	_animacoes.process_mode = Node.PROCESS_MODE_INHERIT
	ficar_ja(acao if acao != "" else "parado")


## Sem mistura, e mesmo com o jogo parado.
func ficar_ja(nova: String) -> void:
	acao = ""
	_tocar(nova, 1.0, 0.0)
	_animacoes.advance(0.0)


func _mostrar_de_novo(nome: StringName) -> void:
	await get_tree().create_timer(PAUSA_DA_MOSTRA).timeout
	if _mostrando == nome and not _animacoes.is_playing():
		_animacoes.play(nome)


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


## A esquerda da pessoa é +X.
func passo_em_guarda(para: Vector3) -> String:
	if absf(para.z) >= absf(para.x):
		return "guarda_frente" if para.z >= 0.0 else "guarda_tras"
	return "guarda_esquerda" if para.x > 0.0 else "guarda_direita"


## Como em passo_em_guarda, mas com fronteiras em ângulo e folga para o passo atual. A esquerda da pessoa é +X.
func passo_por_rumo(para: Vector3) -> String:
	var angulo := rad_to_deg(atan2(para.x, para.z))
	var frente := ATE_A_FRENTE + (FOLGA if acao == "andar" else -FOLGA if acao in ["andar_esquerda", "andar_direita"] else 0.0)
	var lado := ATE_O_LADO + (FOLGA if acao in ["andar_esquerda", "andar_direita"] else -FOLGA if acao == "andar_tras" else 0.0)
	if absf(angulo) <= frente:
		return "andar"
	if absf(angulo) >= lado:
		return "andar_tras"
	return "andar_esquerda" if angulo > 0.0 else "andar_direita"


## Quem ainda está freando, como quem corria e entrou em guarda, não dá os passos lentos em disparada.
func _dar_passos(nova: String, ritmo: float) -> void:
	_tocar(nova, minf(ritmo, RITMO_DOS_PASSOS))


func _tocar(nova: String, ritmo := 1.0, mistura := MISTURA) -> void:
	_animacoes.speed_scale = maxf(ritmo, 0.4)
	if acao == nova:
		return
	var mesmo_pe := acao in PASSOS and nova in PASSOS and _animacoes.is_playing()
	var fase := _animacoes.current_animation_position / _animacoes.current_animation_length if mesmo_pe else 0.0
	var de_pe := (_de_pe(acao) or aparencia.investindo()) and _de_pe(nova) and mistura > 0.0
	acao = nova
	var nome := aparencia.animacao(nova)
	if nome == "":
		return
	if de_pe:
		aparencia.firmar_os_pes(mistura * maxf(_animacoes.speed_scale, 1.0) / _animacoes.speed_scale, nova in PASSOS)
	else:
		aparencia.soltar_os_pes()
	_animacoes.play(nome, mistura * maxf(_animacoes.speed_scale, 1.0)) # a Godot conta a mistura no ritmo da animação, e com as pernas rápidas ela virava um salto
	if mesmo_pe:
		_animacoes.seek(fase * _animacoes.current_animation_length)


func _de_pe(qual: String) -> bool:
	return qual in PASSOS or qual in EM_PE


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
