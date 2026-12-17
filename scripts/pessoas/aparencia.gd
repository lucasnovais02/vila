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
	"sentado": "parado",
	"pular": "parado",
}
const REPETEM := ["parado", "andar", "correr", "carregar_parado", "carregar_andar", "sentado"]
const PONTO_DE_CARGA_PADRAO := Vector3(0.0, 1.02, 0.3)

@export_group("Modelo de fora")
## Nome da animação no modelo para cada ação do jogo. Exemplo: "andar" → "Walking_A".
@export var nomes: Dictionary[String, String] = {}
## Nós ou ossos que o aceno mexe. O resto do corpo continua andando.
@export var partes_do_aceno: PackedStringArray = ["braco_d", "antebraco_d", "cabeca"]
## Velocidades em que o pé não desliza, em m/s. O modelo pode trazer as dele.
@export var passo_andando := 1.5
@export var passo_correndo := 3.4
@export var passo_carregando := 1.0

var animacoes: AnimationPlayer
## Onde fica o que a pessoa carrega.
var ponto_carga: Node3D


func _ready() -> void:
	animacoes = _achar("*", "AnimationPlayer") as AnimationPlayer
	if animacoes == null:
		animacoes = AnimationPlayer.new()
		add_child(animacoes)
	ponto_carga = _achar("ponto_carga", "Node3D") as Node3D
	if ponto_carga == null:
		ponto_carga = Node3D.new()
		ponto_carga.position = PONTO_DE_CARGA_PADRAO
		add_child(ponto_carga)
	for acao: String in REPETEM:
		if _tem(acao):
			animacoes.get_animation(_nome(acao)).loop_mode = Animation.LOOP_LINEAR
	_ler_medidas()


## Nome da animação que mostra esta ação, ou vazio se não há nenhuma que sirva.
func animacao(acao: String) -> String:
	while not _tem(acao):
		if not RESERVAS.has(acao):
			return ""
		acao = RESERVAS[acao]
	return _nome(acao)


func _nome(acao: String) -> String:
	return nomes.get(acao, acao)


func _tem(acao: String) -> bool:
	return animacoes.has_animation(_nome(acao))


func _achar(nome: String, tipo: String) -> Node:
	var achados := find_children(nome, tipo, true, false)
	return null if achados.is_empty() else achados[0]


## Os modelos de gerar_modelos.mjs trazem as velocidades do passo gravadas dentro.
func _ler_medidas() -> void:
	for no in find_children("*", "Node3D", true, false):
		var medidas: Dictionary = no.get_meta("extras", {})
		for nome: String in medidas:
			if nome.begins_with("passo_"):
				set(nome, medidas[nome])
