@tool
class_name Marca
extends Node3D
## Um quadro no chão, ou em cima de algo, que mede o que foi posto nele: a quantos centímetros do meio e quantos graus virado. Verde quando está certo.

const CADA := 0.2
## Até onde o meio do objeto pode estar para contar, dos lados e em altura, em metros.
const PERTO := Vector2(0.6, 0.12)
## O que é estar certo: metros e graus.
const CERTO := Vector2(0.03, 8.0)
const LINHA := 0.02
const ESPERA := Color(0.95, 0.95, 0.9)
const ERROU := Color(0.95, 0.6, 0.2)
const ACERTOU := Color(0.35, 0.85, 0.4)

## Os lados do quadro, em metros.
@export var largura := 0.5
@export var fundura := 0.5

var _material := StandardMaterial3D.new()

@onready var _texto: Label3D = $Texto


func _ready() -> void:
	_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for lado: float in [-0.5, 0.5]:
		_barra(Vector3(largura + LINHA, 0.004, LINHA), Vector3(0, 0.004, lado * fundura))
		_barra(Vector3(LINHA, 0.004, fundura + LINHA), Vector3(lado * largura, 0.004, 0))
	_mostrar({})
	if not Engine.is_editor_hint():
		var relogio := Timer.new()
		relogio.wait_time = CADA
		relogio.autostart = true
		relogio.timeout.connect(func() -> void: _mostrar(medir()))
		add_child(relogio)


## O que o Mundo grava na linha deste item, além da posição.
func dados_do_mapa() -> Dictionary:
	return {"largura": largura, "fundura": fundura}


## O objeto solto mais perto do meio: {"item", "longe", em metros, "virado", em graus até o lado mais perto}. Vazio se não há.
func medir() -> Dictionary:
	var achado := {}
	for item: Carregavel in get_tree().get_nodes_in_group(Carregavel.GRUPO):
		if item.dono != null or item.voando() or item.cravado():
			continue
		var onde := to_local(item.global_transform * Formas.caixa(item).get_center())
		var longe := Vector2(onde.x, onde.z).length()
		if longe < achado.get("longe", PERTO.x) and absf(to_local(item.global_transform * Vector3(0, item.base(), 0)).y) < PERTO.y:
			var giro := wrapf((global_basis.inverse() * item.global_basis).get_euler().y, -PI / 4.0, PI / 4.0)
			achado = {"item": item, "longe": longe, "virado": absf(rad_to_deg(giro))}
	return achado


func _mostrar(achado: Dictionary) -> void:
	_texto.visible = not achado.is_empty()
	var certo: bool = not achado.is_empty() and achado.longe <= CERTO.x and achado.virado <= CERTO.y
	_material.albedo_color = ESPERA if achado.is_empty() else ACERTOU if certo else ERROU
	if _texto.visible:
		_texto.text = Textos.de("mundo.marca", [roundi(achado.longe * 100.0), roundi(achado.virado)])
		_texto.modulate = _material.albedo_color


func _barra(lados: Vector3, onde: Vector3) -> void:
	var barra := MeshInstance3D.new()
	barra.mesh = BoxMesh.new()
	barra.mesh.size = lados
	barra.mesh.material = _material
	barra.position = onde
	add_child(barra)
