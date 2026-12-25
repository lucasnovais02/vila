@tool
class_name Aparencia
extends Node3D
## A "roupa" da pessoa: o modelo que aparece. Nenhum outro script procura nada dentro do modelo.
## Para trocar, basta trocar o modelo que é filho deste nó, com a frente virada para +Z.
## Os feitos por gerar_modelos.mjs funcionam direto. Para um de fora, preencher "Modelo de fora".
## O que o modelo não tiver é substituído pelo mais parecido, e o jogo continua funcionando.

## Camada de desenho das pessoas, para a luz que é só delas.
const CAMADA_DAS_PESSOAS := 2
static var POSES_DAS_MAOS: Dictionary = Tabela.ler("res://dados/poses_das_maos.json")
## Onde um golpe mira: o osso, quanto acima dele, e do meio até a pele, em metros.
const MIRAS := {"cabeca": ["Head", 0.09, 0.1], "peito": ["Chest", 0.08, 0.12]}
const OMBRO_PADRAO := Vector3(0.0, 1.3, 0.0)
const BRACO_PADRAO := 0.5
const PONTO_DE_CARGA_PADRAO := Vector3(0.0, 1.02, 0.3)
const PONTO_DA_CABECA_PADRAO := Vector3(0.0, 1.68, 0.0)

@export_group("Modelo de fora")
## Nome da animação no modelo para cada ação do jogo. Exemplo: "andar" → "Walking_A".
@export var nomes: Dictionary[String, String] = {}
## Os gestos que o modelo sabe fazer e os nós ou ossos que cada um mexe. O resto do corpo continua
## o que estava fazendo. Exemplo: "acenar" → ["ArmR"]. Os nossos modelos já trazem isto.
@export var gestos: Dictionary = {}
## Velocidades em que o pé não desliza, em m/s. O modelo pode trazer as dele.
@export var passo_agachado := 0.8
@export var passo_andando := 1.5
@export var passo_correndo := 3.4
@export var passo_carregando := 1.0

## Aumenta ou diminui a pessoa inteira. O corpo que esbarra nas coisas continua igual para todos.
@export var altura := 1.0

## De onde veio o movimento de cada ação. Só para mostrar, e só nos modelos que dizem.
var movimentos: Dictionary = {}
## O caminho do corpo nos movimentos que levam a pessoa: movimento → [para a frente, para cima], em amostras iguais no tempo, em metros.
var levam: Dictionary = {}
## Quanto da virada já foi, de 0 a 1, em amostras iguais no tempo, nos movimentos que viram a pessoa.
var viram: Dictionary = {}
## Passos para um rumo (os da guarda, de lado e de costas) → velocidade em que o pé não desliza, em m/s.
var passos_por_rumo: Dictionary = {}
## Com arma na mão, a guarda, os passos e a defesa são outros: ação → a que toma o lugar dela, se este corpo a sabe. Vem da pegada, em dados/pegadas.json.
var trocas: Dictionary = {}
var animacoes: AnimationPlayer
## Onde fica o que a pessoa carrega.
var ponto_carga: Node3D
## Onde assenta um chapéu.
var ponto_cabeca: Node3D

## O modelo da peça "corpo", de quem é a mão. Vazio nos bonecos inteiros. Quem escreve é a Montagem.
var corpo := ""
## Ele e os corpos de quem ele vem, do mais antigo ao mais novo. O que uma tabela diz de um vale para os que vieram dele. Vazio nos modelos de antes disso.
var linhagem: Array = []
## Se a cabeça sabe mostrar expressões. Quem escreve é a Montagem.
var com_expressoes := false
## Se a íris é uma peça que se move: coluna "iris" da cabeça, em expressoes.json. Quem escreve é a Montagem.
var com_iris := false
## Quem a põe é o Humano: ver a coluna dele.
var pega_firme := false
## O mesmo.
var emenda_trocas := false

## Só nos modelos com ossos.
var _esqueleto: Skeleton3D
## Se as mãos fecham. Perguntado muitas vezes por passo, e procurar os ossos custa.
var _com_dedos := false
## A malha que mostra a expressão. Procurada na primeira vez.
var _rosto: MeshInstance3D
## Vira a cabeça para onde a pessoa presta atenção. Só nos modelos com pescoço.
var _olhar: Olhar
## Fecha as mãos na luta e em volta do que se segura.
var _dedos: Dedos
var _no_chao: DedosNoChao
## O braço de quem tem um objeto na mão, e onde o objeto se prende.
var _empunhadura: Empunhadura
var _ponto_da_mao: Node3D
## Encosta as mãos no que a pessoa segura. Só existe nos modelos com ossos, e a partir da primeira vez.
var _maos: Maos
## Tira braços e pernas de dentro das paredes. Só existe a partir da primeira parede.
var _desvio: Desvio
## Segura o pé apoiado nas trocas de movimento. Só existe a partir da primeira.
var _pisada: Pisada
## Prende o pé de quem escala. Só existe a partir da primeira escalada.
var _apoio_dos_pes: ApoioDosPes
## A mesma peça, só para emendar_a_troca.
var _emenda: ApoioDosPes
## O quadril e o punho de quem golpeia com o corpo todo. Só existe a partir do primeiro golpe.
var _investida: Investida
## O cabelo que o chapéu esconde. Pode não haver.
var _sem_chapeu: Node3D


func _ready() -> void:
	if Engine.is_editor_hint():
		return # na Godot é só visualização
	animacoes = _achar("*", "AnimationPlayer") as AnimationPlayer
	if animacoes == null:
		animacoes = AnimationPlayer.new()
		add_child(animacoes)
	ponto_carga = _ponto("ponto_carga", PONTO_DE_CARGA_PADRAO)
	ponto_cabeca = _ponto("ponto_cabeca", PONTO_DA_CABECA_PADRAO)
	_sem_chapeu = _achar("sem_chapeu", "VisualInstance3D") as Node3D
	for acao: String in Movimentos.que_repetem():
		if sabe(acao):
			animacoes.get_animation(_nome(acao)).loop_mode = Animation.LOOP_LINEAR
	for malha: VisualInstance3D in find_children("*", "VisualInstance3D", true, false):
		malha.set_layer_mask_value(CAMADA_DAS_PESSOAS, true)
	_ler_medidas()
	_esqueleto = _achar("*", "Skeleton3D") as Skeleton3D
	_com_dedos = _esqueleto != null and Dedos.serve(_esqueleto)
	if _esqueleto != null and Olhar.serve(_esqueleto):
		_olhar = Olhar.new(self)
		_esqueleto.add_child(_olhar) # antes das mãos, porque o peito mexe nos braços
	if altura != 1.0:
		_mudar_altura()


## Nome da animação que mostra esta ação, ou vazio se não há nenhuma que sirva.
func animacao(acao: String) -> String:
	acao = trocada(acao)
	while not sabe(acao):
		acao = Movimentos.reserva(acao)
		if acao == "":
			return ""
	return _nome(acao)


func trocada(acao: String) -> String:
	var outra: String = trocas.get(acao, acao)
	return outra if sabe(outra) else acao


## A rapidez, em m/s, em que o pé deste passo não desliza.
func passo_medido(passo: String, sem_ele := passo_andando) -> float:
	return passos_por_rumo.get(trocada(passo), sem_ele)


## O passo acompanha a perna. O que está nas mãos não muda de tamanho.
func _mudar_altura() -> void:
	for filho in get_children():
		if filho is Node3D:
			filho.scale *= altura
	ponto_carga.scale /= altura
	for passo: String in ["passo_agachado", "passo_andando", "passo_correndo", "passo_carregando"]:
		set(passo, get(passo) * altura)


## Alguém vai olhar ou mudar onde o corpo está: se a animação estava parada, ela volta antes disso. Ver Pausa.
func usar_a_pose() -> void:
	var pessoa := get_parent() as Humano
	if pessoa != null and pessoa.pausa != null:
		pessoa.pausa.voltar()


## Falso para a animação e os ajustes do esqueleto. Verdadeiro volta, já com os segundos que passaram.
func animar_sozinha(sim: bool, passaram := 0.0) -> void:
	animacoes.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_IDLE if sim else AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	if _esqueleto != null:
		_esqueleto.modifier_callback_mode_process = Skeleton3D.MODIFIER_CALLBACK_MODE_PROCESS_IDLE if sim else Skeleton3D.MODIFIER_CALLBACK_MODE_PROCESS_MANUAL
	if sim:
		animacoes.advance(passaram)
		animacoes.advance(0.0) # na primeira vez, o movimento de antes ainda aparece misturado



## Anda a animação e os ajustes do esqueleto, de quem não se anima sozinha.
func avancar(segundos: float) -> void:
	animacoes.advance(segundos)
	if _esqueleto != null:
		_esqueleto.advance(segundos)


## Onde cada mão encosta agora, no mundo. Vazio se não segura nada.
func onde_as_maos_encostam() -> Array[Vector3]:
	return _maos.contatos_no_mundo() if _maos != null and _maos.objeto != null else [] as Array[Vector3]


## null volta a olhar para a frente. "rapida" é a cabeça de quem luta.
func olhar_para(ponto: Variant, rapida := false, falando := false, de_onde_esta := false) -> void:
	if _olhar != null:
		_olhar.alvo = ponto
		_olhar.rapida = rapida
		_olhar.falando = falando
		_olhar.de_onde_esta = de_onde_esta
		if falando:
			_olhar.active = true


## Muda a sobrancelha, a boca e a pálpebra. Ver Expressao.forma.
func expressar(partes: Array[Vector4]) -> void:
	if not com_expressoes:
		return
	Expressao.mostrar(_o_rosto(), partes)


## Para onde a íris vai, em metades da largura do olho: para a esquerda da pessoa e para cima. Só com_iris.
func mover_os_olhos(para: Vector2) -> void:
	if com_iris:
		_o_rosto().set_instance_shader_parameter("olhar", para)


func _o_rosto() -> MeshInstance3D:
	if _rosto == null:
		_rosto = _achar("cabeca", "MeshInstance3D") as MeshInstance3D
	return _rosto


## Quanto falta a cabeça virar para ver o que olha, em radianos: os olhos cobrem.
func falta_virar() -> Vector2:
	return _olhar.falta if _olhar != null and _olhar.active else Vector2.ZERO


## As mãos passam a acompanhar a superfície deste objeto. O modelo sem ossos fica com o movimento dele.
func segurar(objeto: Node3D, jeito := Maos.Jeito.LADOS, segundos := Maos.TEMPO_PARA_CHEGAR, curvando := false) -> void:
	if _tem_maos():
		_maos.segurar(objeto, jeito, segundos, curvando)


## Em cada quadro, "como" leva o objeto que está nas duas mãos. Vazio, ele volta a ficar onde está preso. Ver Maos.levar.
func levar(como: Callable) -> void:
	if _maos != null:
		_maos.levar(como)


func largar() -> void:
	if _maos != null:
		_maos.soltar()


## Se as mãos fecham, e então seguram um objeto cada uma.
func tem_dedos() -> bool:
	return _com_dedos


## Fecha uma mão, ".L" ou ".R", nestes graus: ver Dedos.fechar. Vazia, ela volta ao movimento.
func fechar_a_mao(lado: String, pegada: Dictionary) -> void:
	if not tem_dedos():
		return
	_com_os_dedos().fechar(lado, pegada)


## Os dedos desta mão param nesta altura, no mundo: ver DedosNoChao.
func parar_os_dedos(lado: String, altura: float) -> void:
	if _no_chao == null and is_finite(altura) and tem_dedos():
		_no_chao = DedosNoChao.new(_com_os_dedos())
		_por_no_esqueleto(_no_chao)
	if _no_chao != null:
		_no_chao.parar_em(lado, altura)


func _com_os_dedos() -> Dedos:
	if _dedos == null:
		_dedos = Dedos.new()
		_por_no_esqueleto(_dedos)
	return _dedos


## Onde se prende o que está na mão direita: no meio da palma, com +X para longe dela, +Y para o polegar e +Z para os dedos.
func ponto_da_mao() -> Node3D:
	if _ponto_da_mao == null:
		var preso := BoneAttachment3D.new()
		preso.name = "NaMao"
		preso.bone_name = "Hand" + Empunhadura.DIREITA
		_esqueleto.add_child(preso)
		_ponto_da_mao = Node3D.new()
		var solta := Braco.direcoes_soltas(_esqueleto, Empunhadura.DIREITA)
		var osso := _esqueleto.get_bone_global_rest(_esqueleto.find_bone(preso.bone_name))
		var tamanho := (_esqueleto.global_basis * osso.basis).get_scale().x # o objeto não muda de tamanho com a pessoa
		var palma := Transform3D(Basis(solta.palma, solta.polegar, solta.dedos), osso.origin + (solta.palma * Braco.ATE_A_PALMA + solta.dedos * Braco.ATE_O_MEIO) / tamanho)
		_ponto_da_mao.transform = (osso.affine_inverse() * palma).scaled_local(Vector3.ONE / tamanho)
		preso.add_child(_ponto_da_mao)
	return _ponto_da_mao


## Uma pose do braço direito, de dados/poses_das_maos.json. Vazia, ele volta ao movimento.
func por_o_braco(pose: String, segundos := Empunhadura.TEMPO_PARA_CHEGAR) -> void:
	if pose != "" and _tem_empunhadura() or _empunhadura != null:
		_empunhadura.por_o_braco(_pose_das_maos(pose) if pose != "" else {}, segundos)


## A mão esquerda segura o segundo cabo deste objeto. Com null, larga.
func usar_a_esquerda(objeto: ObjetoDeMao) -> void:
	if objeto != null and _tem_empunhadura() or _empunhadura != null:
		_empunhadura.usar_a_esquerda(objeto)


func _tem_empunhadura() -> bool:
	if _empunhadura == null and tem_dedos():
		_empunhadura = Empunhadura.new(self, ponto_da_mao().transform)
		_por_no_esqueleto(_empunhadura)
	return _empunhadura != null


## A Pisada vem depois de quem mexe no quadril. Depois as Maos: a defesa e a pista mandam mais que o resto. Depois o Desvio, e por fim os DedosNoChao.
func _por_no_esqueleto(peca: SkeletonModifier3D) -> void:
	_esqueleto.add_child(peca)
	for ultima: SkeletonModifier3D in [_pisada, _maos, _desvio, _no_chao]:
		if ultima != null:
			_esqueleto.move_child(ultima, -1)


## Um corpo pode ter a sua, na linha com o nome dele.
func _pose_das_maos(nome: String) -> Dictionary:
	return POSES_DAS_MAOS.get(corpo, {}).get(nome, POSES_DAS_MAOS[nome])


## Uma pose das mãos de dados/poses_das_maos.json, como a defesa.
func posar_maos(nome: String) -> void:
	if _tem_maos():
		var pose := _pose_das_maos(nome)
		_maos.posar(pose.esquerda, pose.segundos, pose.frente)


## Na pista, "onde" diz em que ponto cada mão se apoia. Ver Maos.apoiar. Um Callable vazio solta as duas.
func apoiar_maos(onde: Callable, parede: Variant = null) -> void:
	if onde.is_valid():
		desviar(false) # na pista, a mão encosta de propósito
	if _maos != null or (onde.is_valid() and _tem_maos()):
		_maos.tira_a_mao = emenda_trocas
		_maos.apoiar(onde, parede)


## Onde está a junta deste ombro agora, no mundo. No modelo sem ossos, a altura de sempre.
func ombro(lado: String) -> Vector3:
	usar_a_pose()
	var osso := _esqueleto.find_bone("UpperArm" + lado) if _esqueleto != null else -1
	if osso < 0:
		return global_transform * OMBRO_PADRAO
	return _esqueleto.global_transform * _esqueleto.get_bone_global_pose(osso).origin


## Do ombro até o pulso, com o braço esticado, em metros.
func alcance_do_braco() -> float:
	if _esqueleto == null or not Maos.serve(_esqueleto):
		return BRACO_PADRAO
	var pontos: Array = ["UpperArm.L", "Forearm.L", "Hand.L"].map(func(osso: String) -> Vector3: return _esqueleto.global_transform * _esqueleto.get_bone_global_rest(_esqueleto.find_bone(osso)).origin)
	return pontos[0].distance_to(pontos[1]) + pontos[1].distance_to(pontos[2])


## Da junta do pulso até a face da palma, em metros.
func grossura_da_mao() -> float:
	return Pegadas.encaixes.get(corpo, {}).get("aberta", {}).get("palma", Braco.ATE_A_PALMA)


## Cria as Maos na primeira vez. Falso se o modelo não tem braços que elas saibam dobrar.
func _tem_maos() -> bool:
	usar_a_pose()
	if _maos == null and _esqueleto != null and Maos.serve(_esqueleto):
		_maos = Maos.new(self)
		_por_no_esqueleto(_maos)
	return _maos != null


## Perto de uma parede, os braços e as pernas não entram nela.
func desviar(perto: bool) -> void:
	if _desvio == null:
		if not perto or _esqueleto == null or not Desvio.serve(_esqueleto):
			return
		_desvio = Desvio.new(self)
		_por_no_esqueleto(_desvio)
	_desvio.perto = perto
	_desvio.active = _desvio.active or perto
	_desvio.bracos = _maos == null or not _maos.ocupadas()


## Quem freia põe o peso para trás: contra este rumo, no mundo, com a força de 0 a 1. Vale por um instante, e quem freia chama a cada passo. Ver Pisada.
func pesar(contra: Vector3) -> void:
	if _tem_pisada():
		_pisada.pesar(contra)


func _tem_pisada() -> bool:
	if _pisada == null and _esqueleto != null and Pisada.serve(_esqueleto):
		_pisada = Pisada.new(self)
		_por_no_esqueleto(_pisada)
	return _pisada != null


## Um movimento de pé vira outro, e a mistura dura isto. O pé apoiado não arrasta.
func firmar_os_pes(segundos: float, anda: bool) -> void:
	if not _tem_pisada():
		return
	var corpo := get_parent() as CharacterBody3D
	var andou := corpo.get_position_delta() if corpo != null else Vector3.ZERO
	if emenda_trocas and investindo(): # no golpe, a Godot soma o caminho desde o começo dele
		andou = corpo.global_position - _investida.corpo
	_pisada.trocar(segundos, anda, andou - (_investida.deslocou if investindo() else Vector3.ZERO))


## Escalando, "onde" diz em que ponto cada pé se apoia. Ver ApoioDosPes.apoiar. Um Callable vazio solta os dois.
func apoiar_pes(onde: Callable) -> void:
	_apoio_dos_pes.apoiar(onde)


## A pose de agora vira aos poucos a do movimento que vai começar.
func emendar(segundos: float) -> void:
	usar_a_pose()
	if _apoio_dos_pes == null:
		_apoio_dos_pes = ApoioDosPes.new()
		_por_no_esqueleto(_apoio_dos_pes)
	_apoio_dos_pes.emendar(segundos)


## Como em "emendar", mas antes de todas as peças: elas mexem na pose já emendada, como mexeriam na de um movimento só. Depois delas, o quadril da Investida saía duas vezes do lugar.
func emendar_a_troca(segundos: float) -> void:
	usar_a_pose()
	if _emenda == null:
		_emenda = ApoioDosPes.new()
		_emenda.name = "Emenda"
		_esqueleto.add_child(_emenda)
		_esqueleto.move_child(_emenda, 0)
	_emenda.emendar(segundos)


## O movimento vai para este ponto, de 0 a 1, sem mistura.
func por_no_ponto(acao: String, ponto: float, ao_contrario: bool) -> void:
	animacoes.stop(true)
	animacoes.play(animacao(acao), 0.0, -1.0 if ao_contrario else 1.0, ao_contrario)
	animacoes.seek(fposmod(ponto, 1.0) * animacoes.current_animation_length if ponto != 1.0 else animacoes.current_animation_length, true)


## Onde está esta junta agora, no mundo, sem contar os ajustes por cima do movimento.
func junta(osso: String) -> Vector3:
	usar_a_pose()
	return _esqueleto.global_transform * _esqueleto.get_bone_global_pose(_esqueleto.find_bone(osso)).origin


func soltar_os_pes() -> void:
	if _pisada != null:
		_pisada.soltar()


## Começa um golpe com o corpo todo. "com" é o osso que encosta no alvo. Devolve falso se o modelo não tem ossos para isso.
func investir(com: String) -> bool:
	usar_a_pose()
	if _esqueleto == null or not Desvio.serve(_esqueleto):
		return false
	if _investida == null:
		_investida = Investida.new(self)
		_por_no_esqueleto(_investida)
	_investida.comecar(_quadril_em("guarda", 0.0), com)
	return true


## A Luta diz a ela quem apanha e quanto falta para o acerto.
func investida() -> Investida:
	return _investida


func acabar_a_investida() -> void:
	if _investida != null:
		_investida.acabar()


func investindo() -> bool:
	return _investida != null and _investida.active


## Quanto o quadril já andou, no chão, neste segundo do movimento, a partir de onde ele fica na guarda. No mundo.
func avanco_do_golpe(acao: String, segundo: float) -> Vector3:
	return global_basis * (_quadril_em(acao, segundo) - _quadril_em("guarda", 0.0)).slide(Vector3.UP)


## Visto pela pessoa.
func _quadril_em(acao: String, segundo: float) -> Vector3:
	var gravado := animacoes.get_animation(animacao(acao))
	var quadril := _esqueleto.find_bone("Hips")
	for trilha in gravado.get_track_count():
		if gravado.track_get_type(trilha) == Animation.TYPE_POSITION_3D and gravado.track_get_path(trilha).get_concatenated_subnames() == &"Hips":
			var pai := _esqueleto.get_bone_parent(quadril)
			var do_pai := _esqueleto.get_bone_global_rest(pai) if pai >= 0 else Transform3D.IDENTITY
			return global_transform.affine_inverse() * _esqueleto.global_transform * do_pai * gravado.position_track_interpolate(trilha, segundo)
	return Vector3.ZERO


## Onde um golpe encosta, no mundo: o meio da parte mirada, e a grossura dela.
func mira(parte: String) -> Vector4:
	usar_a_pose()
	var linha: Array = MIRAS[parte]
	var osso := _esqueleto.find_bone(linha[0]) if _esqueleto != null else -1
	var onde := _esqueleto.global_transform * _esqueleto.get_bone_global_pose(osso).origin if osso >= 0 else global_transform * OMBRO_PADRAO
	return Vector4(onde.x, onde.y + linha[1], onde.z, linha[2])


func largar_pose() -> void:
	if _maos != null and _maos.posando:
		_maos.soltar(POSES_DAS_MAOS.bloquear.segundos)


## Continua segurando o que a aparência antiga segurava.
func herdar_maos(antiga: Aparencia) -> void:
	if antiga._maos != null and antiga._maos.objeto != null:
		segurar(antiga._maos.objeto, antiga._maos.jeito)


## Quanto dura este movimento, em segundos, no ritmo dele.
func duracao(acao: String) -> float:
	return animacoes.get_animation(animacao(acao)).length


## Onde o corpo está neste ponto do movimento, de 0 a 1: para a frente, em x, e para cima, em y.
func caminho(acao: String, andamento: float) -> Vector2:
	var frente: Array = levam[acao][0]
	var alto: Array = levam[acao][1]
	var onde := andamento * (frente.size() - 1)
	var i := mini(int(onde), frente.size() - 2)
	return Vector2(lerpf(frente[i], frente[i + 1], onde - i), lerpf(alto[i], alto[i + 1], onde - i)) * altura


## Quanto da virada já foi neste ponto do movimento. Os dois vão de 0 a 1.
func virada(acao: String, andamento: float) -> float:
	var amostras: Array = viram[acao]
	var onde := andamento * (amostras.size() - 1)
	var i := mini(int(onde), amostras.size() - 2)
	return lerpf(amostras[i], amostras[i + 1], onde - i)


func cobrir_cabeca(coberta: bool) -> void:
	if _sem_chapeu != null:
		_sem_chapeu.visible = not coberta


## Um lugar marcado no modelo. Se ele não tiver, vale o padrão.
func _ponto(nome: String, padrao: Vector3) -> Node3D:
	var achado := _achar(nome, "Node3D") as Node3D
	if achado == null:
		achado = Node3D.new()
		achado.position = padrao
		add_child(achado)
	return achado


func _nome(acao: String) -> String:
	return nomes.get(acao, acao)


## Se o modelo tem esta ação de verdade, sem usar outra no lugar.
func sabe(acao: String) -> bool:
	return animacoes.has_animation(_nome(acao))


## A linha de uma tabela com o que ela muda neste corpo, em "do_corpo": outra gravação do mesmo movimento tem outros tempos.
func no_corpo(linha: Dictionary) -> Dictionary:
	var dele: Dictionary = linha.get("do_corpo", {})
	var minha := linha.duplicate()
	for nome: String in linhagem if not linhagem.is_empty() else [corpo]:
		minha.merge(dele.get(nome, {}), true)
	return minha


func _achar(nome: String, tipo: String) -> Node:
	var achados := find_children(nome, tipo, true, false)
	return null if achados.is_empty() else achados[0]


## Os modelos de gerar_modelos.mjs trazem as velocidades do passo e os gestos gravados dentro.
func _ler_medidas() -> void:
	for no in find_children("*", "Node3D", true, false):
		var medidas: Dictionary = no.get_meta("extras", {})
		for nome: String in medidas:
			if nome in ["gestos", "levam", "linhagem", "movimentos", "passos_por_rumo", "viram"] or nome.begins_with("passo_"):
				set(nome, medidas[nome])
