@tool
class_name Aparencia
extends Node3D
## A "roupa" da pessoa: o modelo que aparece. Nenhum outro script procura nada dentro do modelo.
## Para trocar, basta trocar o modelo que é filho deste nó, com a frente virada para +Z.
## Os feitos por gerar_modelos.mjs funcionam direto. Para um de fora, preencher "Modelo de fora".
## O que o modelo não tiver é substituído pelo mais parecido, e o jogo continua funcionando.

## O que usar quando falta uma animação. As que não estão aqui são apenas puladas.
const RESERVAS := {
	"correr": "andar",
	"andar": "parado",
	"carregar_andar": "andar",
	"carregar_parado": "parado",
	"segurar": "carregar_parado",
	"sentado": "parado",
	"pular": "parado",
	"cair": "pular",
	"agachado": "parado",
	"andar_agachado": "andar",
	"guarda": "parado",
	"guarda_frente": "andar",
	"guarda_tras": "andar",
	"guarda_esquerda": "andar",
	"guarda_direita": "andar",
}
const REPETEM := ["parado", "andar", "correr", "carregar_parado", "carregar_andar", "segurar", "sentado"]
## Camada de desenho das pessoas, para a luz que é só delas.
const CAMADA_DAS_PESSOAS := 2
static var POSES_DAS_MAOS: Dictionary = Tabela.ler("res://dados/poses_das_maos.json")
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
## Passos para um rumo (os da guarda, de lado e de costas) → velocidade em que o pé não desliza, em m/s.
var passos_por_rumo: Dictionary = {}
var animacoes: AnimationPlayer
## Onde fica o que a pessoa carrega.
var ponto_carga: Node3D
## Onde assenta um chapéu.
var ponto_cabeca: Node3D

## Só nos modelos com ossos.
var _esqueleto: Skeleton3D
## Vira a cabeça para onde a pessoa presta atenção. Só nos modelos com pescoço.
var _olhar: Olhar
## Fecha as mãos na luta e em volta do que se segura.
var _dedos: Dedos
## O braço de quem tem um objeto na mão, e onde o objeto se prende.
var _empunhadura: Empunhadura
var _ponto_da_mao: Node3D
## Encosta as mãos no que a pessoa segura. Só existe nos modelos com ossos, e a partir da primeira vez.
var _maos: Maos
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
	for acao: String in REPETEM:
		if sabe(acao):
			animacoes.get_animation(_nome(acao)).loop_mode = Animation.LOOP_LINEAR
	for malha: VisualInstance3D in find_children("*", "VisualInstance3D", true, false):
		malha.set_layer_mask_value(CAMADA_DAS_PESSOAS, true)
	_ler_medidas()
	_esqueleto = _achar("*", "Skeleton3D") as Skeleton3D
	if _esqueleto != null and Olhar.serve(_esqueleto):
		_olhar = Olhar.new(self)
		_esqueleto.add_child(_olhar) # antes das mãos, porque o peito mexe nos braços
	if altura != 1.0:
		_mudar_altura()


## Nome da animação que mostra esta ação, ou vazio se não há nenhuma que sirva.
func animacao(acao: String) -> String:
	while not sabe(acao):
		if not RESERVAS.has(acao):
			return ""
		acao = RESERVAS[acao]
	return _nome(acao)


## O passo acompanha a perna. O que está nas mãos não muda de tamanho.
func _mudar_altura() -> void:
	for filho in get_children():
		if filho is Node3D:
			filho.scale *= altura
	ponto_carga.scale /= altura
	for passo: String in ["passo_agachado", "passo_andando", "passo_correndo", "passo_carregando"]:
		set(passo, get(passo) * altura)


## Onde cada mão encosta agora, no mundo. Vazio se não segura nada.
func onde_as_maos_encostam() -> Array[Vector3]:
	return _maos.contatos_no_mundo() if _maos != null and _maos.objeto != null else [] as Array[Vector3]


## null volta a olhar para a frente. "rapida" é a cabeça de quem luta.
func olhar_para(ponto: Variant, rapida := false, falando := false) -> void:
	if _olhar != null:
		_olhar.alvo = ponto
		_olhar.rapida = rapida
		_olhar.falando = falando
		if falando:
			_olhar.active = true


## As mãos passam a acompanhar a superfície deste objeto. O modelo sem ossos fica com o movimento dele.
func segurar(objeto: Node3D, jeito := Maos.Jeito.LADOS) -> void:
	if _tem_maos():
		_maos.segurar(objeto, jeito)


func largar() -> void:
	if _maos != null:
		_maos.soltar()


## Se as mãos fecham, e então seguram um objeto cada uma.
func tem_dedos() -> bool:
	return _esqueleto != null and Dedos.serve(_esqueleto)


## Fecha uma mão, ".L" ou ".R", em uma pegada de dados/pegadas.json. Vazia, ela volta ao movimento.
func fechar_a_mao(lado: String, pegada: String) -> void:
	if not tem_dedos():
		return
	if _dedos == null:
		_dedos = Dedos.new()
		_por_no_esqueleto(_dedos)
	_dedos.fechar(lado, pegada)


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
		_empunhadura.por_o_braco(POSES_DAS_MAOS[pose] if pose != "" else {}, segundos)


## A mão esquerda segura o segundo cabo deste objeto. Com null, larga.
func usar_a_esquerda(objeto: ObjetoDeMao) -> void:
	if objeto != null and _tem_empunhadura() or _empunhadura != null:
		_empunhadura.usar_a_esquerda(objeto)


func _tem_empunhadura() -> bool:
	if _empunhadura == null and tem_dedos():
		_empunhadura = Empunhadura.new(self, ponto_da_mao().transform)
		_por_no_esqueleto(_empunhadura)
	return _empunhadura != null


## As Maos são sempre as últimas: a defesa e a pista mandam mais que o resto.
func _por_no_esqueleto(peca: SkeletonModifier3D) -> void:
	_esqueleto.add_child(peca)
	if _maos != null:
		_esqueleto.move_child(_maos, -1)


## Uma pose das mãos de dados/poses_das_maos.json, como a defesa.
func posar_maos(nome: String) -> void:
	if _tem_maos():
		var pose: Dictionary = POSES_DAS_MAOS[nome]
		_maos.posar(pose.esquerda, pose.segundos, pose.frente)


## Na pista, "onde" diz em que ponto cada mão se apoia. Ver Maos.apoiar. Um Callable vazio solta as duas.
func apoiar_maos(onde: Callable, parede: Variant = null) -> void:
	if _maos != null or (onde.is_valid() and _tem_maos()):
		_maos.apoiar(onde, parede)


## Cria as Maos na primeira vez. Falso se o modelo não tem braços que elas saibam dobrar.
func _tem_maos() -> bool:
	if _maos == null and _esqueleto != null and Maos.serve(_esqueleto):
		_maos = Maos.new(self)
		_esqueleto.add_child(_maos)
	return _maos != null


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


func _achar(nome: String, tipo: String) -> Node:
	var achados := find_children(nome, tipo, true, false)
	return null if achados.is_empty() else achados[0]


## Os modelos de gerar_modelos.mjs trazem as velocidades do passo e os gestos gravados dentro.
func _ler_medidas() -> void:
	for no in find_children("*", "Node3D", true, false):
		var medidas: Dictionary = no.get_meta("extras", {})
		for nome: String in medidas:
			if nome in ["gestos", "levam", "movimentos", "passos_por_rumo"] or nome.begins_with("passo_"):
				set(nome, medidas[nome])
