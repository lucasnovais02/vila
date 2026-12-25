class_name AnimadorHumano
extends Node
## Escolhe e mistura as animações de um Humano. Fala em ações ("andar", "sentado"),
## e a Aparencia diz qual animação do modelo corresponde a cada uma.

## Segundos misturando um movimento com o de antes. Os que têm um tempo só seu o dizem na tabela, em "entra".
const MISTURA := 0.2
const MISTURA_DO_GESTO := 0.18
const MISTURA_DO_CORPO_TODO := 0.12
const MISTURA_DO_POSTO := 0.3
## O tremor de quem apanhou, durante o hitstop: metros e idas e voltas.
const TREMOR := 0.025
const VAIVENS := 4
## Quantas vezes as pernas podem ir mais rápido que o passo gravado.
const RITMO_DOS_PASSOS := 2.5
## Segundos parado no fim de um movimento mostrado, antes de ele recomeçar.
const PAUSA_DA_MOSTRA := 0.8
## Fronteiras, em graus a partir da frente, entre andar para a frente, de lado e de costas: o passo mais perto do rumo.
## O que sobra, até 45°, o Humano acerta girando o corpo. Folga para não ficar trocando na fronteira.
const ATE_A_FRENTE := 45.0
const ATE_O_LADO := 135.0
const FOLGA := 10.0
## Os ossos que andam. Quem mira andando usa o resto no movimento da mira.
const QUADRIL := "Hips"
const PERNAS := ["Root", "Hips", "Thigh", "Shin", "Foot", "Toe", "Virilha", "Joelho"]
## Quanto tempo alguém fica parado antes de trocar o peso de perna ou se mexer, em segundos: de, até.
const PARADA_ENTRE := Vector2(9.0, 22.0)
## Mais devagar que isto, em m/s, a pessoa está parada.
const PARADA := 0.15

var acao := ""
## Está virando no lugar, pelos passos gravados. Quem liga é a Virada.
var virando := false
## A pessoa olha para um ponto e anda para qualquer lado sem virar o corpo. Quem liga é o Humano.
var encarando := false
## Nada pede as mãos nem a atenção dela: parada, pode se mexer de vez em quando. Quem diz é o Humano.
var pode_variar := false
## O que este modelo sabe fazer enquanto está parado, e depois de quantos passos da física.
var _variacoes := []
var _varia_depois := int(PARADA_ENTRE.x * Engine.physics_ticks_per_second)
## Em que passo da física o movimento de agora começou.
var _comecou := 0
## Começar a andar e parar.
var arranque := Arranque.new(self)
var aparencia: Aparencia

var _animacoes: AnimationPlayer
var _no_ar := false
## Um golpe ou um tombo: o corpo todo está ocupado, e andar não troca o movimento.
var _corpo_todo := false
## Como a pessoa fica quando está parada: "agachado", "guarda"... Vazio é em pé, normal.
var _postura := ""
var _gesto: Animation
var _nome_do_gesto := ""
## Segundos desde o começo do gesto. O _process só fica ligado enquanto ele dura.
var _tempo_do_gesto := 0.0
## Partes do corpo que o gesto atual mexe: número da trilha e como girar a parte.
var _partes: Dictionary[int, ParteDoCorpo] = {}
## Pose que fica até ser solta, como o braço de quem está de mão dada. Vazio se não há.
var _pose := ""
## O tronco e os braços de quem mira andando, por cima das pernas que andam. Vazio se não há.
var _mira := ""
var _da_mira: Dictionary[int, ParteDoCorpo] = {}
## Em que segundo do movimento da mira o tronco está, até onde vai, em que ritmo, e quanto ele manda, de 0 a 1.
var _mira_em := 0.0
var _mira_ate := 0.0
var _mira_ritmo := 1.0
var _mira_peso := 0.0
var _mira_sai := false
## Movimento que o Modo Editor está mostrando. Vazio se não há.
var _mostrando := ""


## Um pedaço do modelo que gira: um nó solto ou um osso de esqueleto.
class ParteDoCorpo:
	var no: Node3D
	var osso := -1
	## O que faltava girar no quadro anterior.
	var _faltava := Quaternion.IDENTITY

	## O giro deste osso para o tronco ficar virado como no movimento de onde "giro" vem, mesmo com o quadril em outra pose e o corpo virado para o rumo do passo.
	func sobre_o_quadril(giro: Quaternion, quadril: Quaternion, corpo: Node3D) -> Quaternion:
		var esqueleto := no as Skeleton3D
		var no_corpo := (corpo.global_basis.orthonormalized().inverse() * esqueleto.global_basis.orthonormalized()).get_rotation_quaternion()
		var desvira := no_corpo.inverse() * corpo.quaternion.inverse() * no_corpo
		var pai := esqueleto.get_bone_parent(osso)
		var agora := esqueleto.get_bone_global_pose(pai).basis.get_rotation_quaternion()
		var acima := agora * esqueleto.get_bone_pose_rotation(pai).inverse()
		return agora.inverse() * desvira * acima * quadril * giro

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
	_variacoes = Movimentos.variacoes("parado").filter(nova.sabe)
	_mostrando = ""
	set_process(false) # um gesto no meio era do modelo antigo
	_gesto = null
	_mira = ""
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
	if _mira != "":
		_por_a_mira(delta)
	if _gesto != null:
		_por_o_gesto(delta)
	if _mira == "" and _gesto == null:
		set_process(false)


func _por_o_gesto(delta: float) -> void:
	_tempo_do_gesto += delta
	if _pose != "": # a pose para no meio e fica
		_tempo_do_gesto = minf(_tempo_do_gesto, _gesto.length * 0.5)
	var falta := _gesto.length - _tempo_do_gesto
	if falta <= 0.0:
		_gesto = null
		return
	var peso := smoothstep(0.0, 1.0, minf(_tempo_do_gesto, falta) / MISTURA_DO_GESTO)
	for trilha in _partes:
		_partes[trilha].misturar(_gesto.rotation_track_interpolate(trilha, _tempo_do_gesto), peso)


## Chamada a cada passo da física, com a velocidade em m/s. "para" é o rumo visto pela pessoa, e só importa em guarda.
func mover(rapidez: float, carregando: bool, para := Vector3.BACK) -> void:
	if carregando and _gesto != null and _partes.size() > 1:
		_interromper_gesto() # as mãos estão ocupadas
	if _no_ar or _corpo_todo:
		return
	if _postura == Luta.DEFESA:
		rapidez = 0.0 # o golpe empurra quem se defende, mas ela não dá passos
	if not carregando and not encarando and _postura == "" and arranque.seguir(rapidez):
		return
	if rapidez <= PARADA:
		var como := _postura if _postura != "" else "parado"
		if Movimentos.acaba_em(acao) != como or not tocando() or carregando and Movimentos.sai_de(acao) != "" and not virando:
			_parar("carregar_parado" if carregando else como)
	elif carregando:
		_dar_passos("carregar_andar", rapidez / aparencia.passo_carregando)
	elif _postura == "guarda":
		var passo := passo_em_guarda(para)
		_dar_passos(passo, rapidez / aparencia.passo_medido(passo))
	elif encarando:
		var passo := passo_por_rumo(para)
		if _postura == "agachado" and aparencia.sabe("andar_agachado_tras"):
			passo = passo.replace("andar", "andar_agachado")
		_dar_passos(passo, rapidez / aparencia.passo_medido(passo, aparencia.passo_agachado if passo == "andar_agachado" else aparencia.passo_andando))
	elif _postura == "agachado":
		_dar_passos("andar_agachado", rapidez / aparencia.passo_agachado)
	elif rapidez > _limite_para_correr():
		_dar_passos("correr", rapidez / aparencia.passo_correndo)
	else:
		_dar_passos("andar", rapidez / aparencia.passo_andando)


## Para no que se pede, pelo movimento curto entre os dois, se o modelo o sabe. Já parada, de vez em quando se mexe.
func _parar(nova: String) -> void:
	var passagem := Movimentos.passagem(acao, nova)
	if acao == "parado" and acao == nova and pode_variar and gesto() == "" and not _variacoes.is_empty() and Engine.get_physics_frames() > _comecou + _varia_depois:
		_varia_depois = int(randf_range(PARADA_ENTRE.x, PARADA_ENTRE.y) * Engine.physics_ticks_per_second)
		passagem = _variacoes.pick_random()
	if passagem != "" and aparencia.sabe(passagem):
		comecar_passagem(passagem)
	else:
		_tocar(nova)


## Um movimento curto de quem está de pé, como virar no lugar. Ao acabar, "mover" toca aquele em que ele acaba.
func comecar_passagem(nome: String) -> void:
	aparencia.usar_a_pose()
	_tocar(nome, Movimentos.ritmo(nome))


func largar_passagem() -> void:
	_tocar(Movimentos.acaba_em(acao))


## Em pé e parada, com ou sem carga, mesmo que se mexendo no lugar: dali se começa a andar.
func parada() -> bool:
	return acao in ["parado", "carregar_parado"] or Movimentos.sai_de(acao) == "parado" and Movimentos.acaba_em(acao) == "parado"


func mudar_postura(nova: String) -> void:
	_postura = nova
	if not Movimentos.e_passo(acao) and not arranque.ativo(): # parada, a pessoa só seria vista daqui a pouco. Andando, parar por um quadro dava um salto
		mover(0.0, false)


## Em que ponto do passo o pé está, de 0 a 1.
func fase() -> float:
	if arranque.ativo():
		return arranque.fase(acao, instante())
	return _animacoes.current_animation_position / _animacoes.current_animation_length if tocando() else 0.0


## O movimento de antes ainda aparece misturado a este.
func misturando() -> bool:
	return Engine.get_physics_frames() - _comecou < MISTURA * Engine.physics_ticks_per_second


func tocando() -> bool:
	return _animacoes.is_playing()


## Um movimento de quem está de pé, a partir deste ponto dele, de 0 a 1.
func tocar_desde(nome: String, ritmo: float, desde: float) -> void:
	aparencia.usar_a_pose()
	_tocar(nome, ritmo)
	_animacoes.seek(desde * aparencia.duracao(nome))


## Um movimento do corpo todo, do começo, ou de "desde", de 0 a 1. Devolve quanto ele dura, ou zero se o modelo não o sabe. Vale até "terminar".
func fazer(nome: String, ritmo := 1.0, ao_contrario := false, desde := 0.0) -> float:
	_no_ar = false
	_corpo_todo = true
	if not aparencia.sabe(nome):
		return 0.0
	if _pose == "":
		_interromper_gesto()
	var mistura := MISTURA if acao == "cair" and misturando() else MISTURA_DO_CORPO_TODO # caiu por um instante só: a mão ainda vinha do passo, e saltava
	acao = ""
	_tocar(nome, ritmo, mistura)
	if ao_contrario:
		_animacoes.play(_animacoes.current_animation, MISTURA_DO_CORPO_TODO, -1.0, true)
	else:
		_animacoes.seek(desde * _animacoes.current_animation_length)
	return _animacoes.current_animation_length / ritmo


## O tronco e os braços fazem este movimento até "ate", de 0 a 1, e ficam. As pernas continuam livres para andar.
func mirar(nome: String, ritmo: float, ate: float) -> void:
	aparencia.usar_a_pose()
	if _pose == "":
		_interromper_gesto()
	_mira = nome
	var movimento := _animacoes.get_animation(aparencia.animacao(nome))
	_da_mira = _partes_do_movimento(movimento, func(parte: String) -> bool: return not parte.get_slice(".", 0) in PERNAS)
	_mira_em = 0.0
	_mira_ate = ate * movimento.length
	_mira_ritmo = ritmo
	_mira_peso = 0.0
	_mira_sai = false
	set_process(true)


## Da pose da mira, o corpo todo segue o movimento até o fim.
func jogar_da_mira() -> void:
	var nome := _mira
	fazer(nome, _mira_ritmo, false, _mira_em / _animacoes.get_animation(aparencia.animacao(nome)).length)
	_mira_sai = true


## O tronco volta aos poucos ao que as pernas fazem.
func soltar_mira() -> void:
	_mira_sai = true


## O movimento do corpo todo fica parado neste ponto, como o de quem mira, até soltar.
func segurar(sim: bool) -> void:
	if not _corpo_todo or sim != _animacoes.is_playing(): # tocar de novo o que já toca acaba com a mistura, e o pé saltava
		return
	if sim:
		_animacoes.pause()
	else:
		_animacoes.play()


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
	_tocar("cair")


## Recebe quanto tempo o pulo dura no ar, para o pé do movimento tocar o chão junto. "nome" é o "pular" ou um dos de quem anda: ver Pulo.
func pular(duracao: float, nome := "pular") -> void:
	_no_ar = true
	acao = "" # um pulo logo depois do outro recomeça
	_tocar(nome)
	if _animacoes.is_playing():
		_animacoes.seek(0.0) # o mesmo movimento, ainda acabando, não recomeçava sozinho, e o corpo parava no ar
		_animacoes.speed_scale = _animacoes.current_animation_length * Pulo.tabela.movimentos.get(nome, {}).get("pousa", 1.0) / duracao


## Pulando ou caindo.
func no_ar() -> bool:
	return _no_ar


## De um pulo de quem anda, continua andando, no pé certo.
func pousar(rapidez := 0.0) -> void:
	_no_ar = false
	if Pulo.tabela.movimentos.has(acao) and rapidez > PARADA:
		terminar_andando(rapidez, Pulo.tabela.movimentos[acao].sai)
		aparencia.firmar_os_pes(MISTURA, true)
	else:
		_tocar("pousar")


## "andar" ou "correr", contando o começo e o fim deles, ou vazio.
func passo_de_agora() -> String:
	return Arranque.tabela[acao].passo if arranque.ativo() else acao if acao in ["andar", "correr"] else ""


## Vai de um movimento a outro pelo que há entre os dois, como sentar, e devolve quantos segundos ele dura. Sem ele, só troca, e devolve zero.
func passar(de: String, para: String) -> float:
	var passagem := Movimentos.passagem(de, para)
	if passagem == "" or not aparencia.sabe(passagem):
		ficar(para)
		return 0.0
	_tocar(passagem, Movimentos.ritmo(passagem), MISTURA_DO_POSTO)
	return aparencia.duracao(passagem) / Movimentos.ritmo(passagem)


## Mostra a ação de um posto, como "sentado". A rapidez, em m/s, só importa nas de andar.
func ficar(nova: String, rapidez := 0.0) -> void:
	var ritmo := rapidez / aparencia.passo_medido(nova, aparencia.passo_carregando) if Movimentos.e_passo(nova) else 1.0
	_tocar(nova, ritmo, MISTURA_DO_POSTO)


func gesticular(nome: String) -> void:
	if _gesto == null:
		_comecar_gesto(nome)


## Faz a pose e a mantém, por cima do que o corpo estiver fazendo, até "soltar_pose".
func manter(nome: String) -> void:
	if _comecar_gesto(nome):
		_pose = nome


## O gesto que faz agora, ou vazio.
func gesto() -> String:
	return _nome_do_gesto if _gesto != null else ""


## A pose sai suave, como o fim de um gesto.
func soltar_pose() -> void:
	if _pose != "":
		_pose = ""
		_interromper_gesto()


## Sai pelo mesmo tanto que já tinha entrado, sem salto.
func _interromper_gesto() -> void:
	if _gesto != null:
		_tempo_do_gesto = maxf(_tempo_do_gesto, _gesto.length - minf(_tempo_do_gesto, MISTURA_DO_GESTO))


## Para ver um movimento, mesmo com o jogo parado e mesmo que nada no jogo o use ainda. Repete até "parar_de_mostrar".
func mostrar(nome: String) -> void:
	_mostrando = aparencia.animacao(nome)
	if _mostrando == "":
		return
	aparencia.usar_a_pose()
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


## Jogando, o tronco segue o movimento do corpo todo, que entra por baixo. Assim o braço não se atrasa.
func _por_a_mira(delta: float) -> void:
	var nome := aparencia.animacao(_mira)
	var movimento := _animacoes.get_animation(nome)
	var jogando := _corpo_todo and _animacoes.assigned_animation == nome
	_mira_em = instante() if jogando else minf(_mira_em + delta * _mira_ritmo, _mira_ate)
	_mira_peso = move_toward(_mira_peso, 0.0 if _mira_sai else 1.0, delta / MISTURA_DO_GESTO)
	if _mira_sai and _mira_peso == 0.0:
		_mira = ""
		return
	var peso := smoothstep(0.0, 1.0, _mira_peso)
	for trilha in _da_mira:
		var parte := _da_mira[trilha]
		var giro := movimento.rotation_track_interpolate(trilha, _mira_em)
		var quadril := _trilha_do_quadril(movimento, parte)
		if quadril >= 0:
			giro = parte.sobre_o_quadril(giro, movimento.rotation_track_interpolate(quadril, _mira_em), aparencia)
		parte.misturar(giro, peso)


## A trilha do osso de onde o tronco sai, se esta parte é o começo dele. Senão, -1.
func _trilha_do_quadril(movimento: Animation, parte: ParteDoCorpo) -> int:
	var esqueleto := parte.no as Skeleton3D
	if esqueleto == null or parte.osso < 0 or esqueleto.get_bone_name(esqueleto.get_bone_parent(parte.osso)) != QUADRIL:
		return -1
	return movimento.find_track(NodePath("%s:%s" % [_animacoes.get_node(_animacoes.root_node).get_path_to(esqueleto), QUADRIL]), Animation.TYPE_ROTATION_3D)


func _comecar_gesto(nome: String) -> bool:
	var animacao := aparencia.animacao(nome)
	if animacao == "":
		return false
	aparencia.usar_a_pose()
	_pose = ""
	_gesto = _animacoes.get_animation(animacao)
	_nome_do_gesto = nome
	var nomes: Array = aparencia.gestos.get(nome, [])
	_partes = _partes_do_movimento(_gesto, func(parte: String) -> bool: return parte in nomes)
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
	var agora := absf(Movimentos.rumo(acao))
	var de_lado := is_equal_approx(agora, PI / 2.0)
	var frente := ATE_A_FRENTE + (FOLGA if agora == 0.0 else -FOLGA if de_lado else 0.0)
	var lado := ATE_O_LADO + (FOLGA if de_lado else -FOLGA if is_equal_approx(agora, PI) else 0.0)
	if absf(angulo) <= frente:
		return "andar"
	if absf(angulo) >= lado:
		return "andar_tras"
	return "andar_esquerda" if angulo > 0.0 else "andar_direita"


## Quem ainda está freando, como quem corria e entrou em guarda, não dá os passos lentos em disparada.
func _dar_passos(nova: String, ritmo: float) -> void:
	_tocar(nova, minf(ritmo, RITMO_DOS_PASSOS))


## Dá passos, espera ou está sentada: o movimento se repete, e nada espera por ele.
func em_ciclo() -> bool:
	return (_de_pe(acao) and not arranque.ativo() and Movimentos.acaba_em(acao) == "" or acao == "sentado") and not _no_ar and not _corpo_todo and not is_processing() and _mostrando == ""


func _tocar(nova: String, ritmo := 1.0, mistura := Movimentos.entra(nova, MISTURA)) -> void:
	_animacoes.speed_scale = maxf(ritmo, 0.4)
	if acao == nova:
		return
	if not _de_pe(nova):
		aparencia.usar_a_pose()
	var mesmo_pe := Movimentos.e_passo(nova) and (arranque.ativo() or Movimentos.e_passo(acao) and tocando())
	var onde := fase() if mesmo_pe else 0.0
	var de_pe := (_de_pe(acao) or aparencia.investindo()) and _de_pe(nova) and mistura > 0.0
	# o que mal começou e já dá lugar a outro leva embora a pose de antes, e o corpo todo saltava. Emendado, o novo parte da pose que se vê
	var emenda := aparencia.emenda_trocas and mistura > 0.0 and misturando() and tocando()
	acao = nova
	_comecou = Engine.get_physics_frames()
	var nome := aparencia.animacao(nova)
	if nome == "":
		return
	if de_pe:
		aparencia.firmar_os_pes(mistura * maxf(_animacoes.speed_scale, 1.0) / _animacoes.speed_scale, Movimentos.e_passo(nova) or arranque.ativo() or aparencia.viram.has(nova))
	else:
		aparencia.soltar_os_pes()
	if emenda:
		aparencia.emendar_a_troca(mistura)
		mistura = 0.0
	_animacoes.play(nome, mistura * maxf(_animacoes.speed_scale, 1.0)) # a Godot conta a mistura no ritmo da animação, e com as pernas rápidas ela virava um salto
	if mesmo_pe:
		_animacoes.seek(onde * _animacoes.current_animation_length)


func _de_pe(qual: String) -> bool:
	return Movimentos.e_passo(qual) or Movimentos.em_pe(qual) or Movimentos.em_pe(Movimentos.sai_de(qual)) and Movimentos.em_pe(Movimentos.acaba_em(qual)) or Arranque.tabela.has(qual)


## Um pouco menor para quem já corre, para a animação não ficar trocando no limite.
func _limite_para_correr() -> float:
	var meio := (aparencia.passo_andando + aparencia.passo_correndo) * 0.5
	return meio - 0.3 if acao == "correr" else meio


## "serve" recebe o nome de cada osso ou nó e diz se ele entra.
func _partes_do_movimento(movimento: Animation, serve: Callable) -> Dictionary[int, ParteDoCorpo]:
	var partes: Dictionary[int, ParteDoCorpo] = {}
	var raiz := _animacoes.get_node(_animacoes.root_node)
	for trilha in movimento.get_track_count():
		if movimento.track_get_type(trilha) != Animation.TYPE_ROTATION_3D:
			continue
		var caminho := movimento.track_get_path(trilha)
		var parte := ParteDoCorpo.new()
		parte.no = raiz.get_node_or_null(NodePath(caminho.get_concatenated_names())) as Node3D
		if parte.no == null:
			continue
		var nome := String(parte.no.name)
		if caminho.get_subname_count() > 0 and parte.no is Skeleton3D:
			nome = caminho.get_subname(0)
			parte.osso = (parte.no as Skeleton3D).find_bone(nome)
		if serve.call(nome):
			partes[trilha] = parte
	return partes
