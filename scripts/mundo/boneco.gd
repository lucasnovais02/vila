class_name Boneco
extends StaticBody3D
## Boneco de treino: apanha, balança, mostra o dano e volta ao normal sozinho. Não sai do lugar nem revida.

## A altura em que o modelo foi feito, em metros.
const ALTURA_DO_MODELO := 1.7
## Segundos sem apanhar até ficar inteiro de novo.
const DESCANSO := 3.0
## Graus que ele deita: por segundo que o golpe prenderia uma pessoa, com um que derruba, e sem vida.
const BALANCA_POR_SEGUNDO := 30.0
const BALANCA_MUITO := 30.0
const CAIDO := 70.0

## Onde ficam as partes no modelo, e do meio até a pele, em metros.
const MIRAS := {"cabeca": [1.55, 0.1], "peito": [1.2, 0.14]}

@export var altura := ALTURA_DO_MODELO

var _movimento: Tween

@onready var vida: Vida = $Vida
@onready var _corpo: Node3D = $Corpo
@onready var _descanso: Timer = $Descanso


func _enter_tree() -> void:
	add_to_group(Luta.ALVOS)


func _ready() -> void:
	var tamanho := altura / ALTURA_DO_MODELO
	_corpo.scale = Vector3.ONE * tamanho
	$Forma.scale = Vector3.ONE * tamanho
	vida.position.y = altura + 0.3
	_descanso.timeout.connect(_voltar)


## O que o Mundo grava na linha deste item, além da posição.
func dados_do_mapa() -> Dictionary:
	return {"altura": altura}


func aceita_golpe() -> bool:
	return not vida.morta()


## Onde um golpe encosta. Ver Aparencia.mira.
func mira(parte: String) -> Vector4:
	var onde := _corpo.global_transform * Vector3(0.0, MIRAS[parte][0], 0.0)
	return Vector4(onde.x, onde.y, onde.z, MIRAS[parte][1] * altura / ALTURA_DO_MODELO)


## O que crava nele balança junto.
func onde_crava() -> Node3D:
	return _corpo


func apanhar(de: Humano, golpe: Dictionary) -> void:
	var para_longe := de.global_position.direction_to(global_position).slide(Vector3.UP).normalized()
	ser_atingido(para_longe, golpe, global_position - para_longe * 0.2 + Vector3.UP * minf(Luta.ALTURA_DO_IMPACTO, altura * 0.8))
	var parada: float = golpe.get("parada", Luta.PARADA)
	de.luta.parar(parada)
	de.animador.travar(parada)


## O que chega voando. Ele nunca defende.
func ser_atingido(para_longe: Vector3, golpe: Dictionary, onde: Vector3) -> bool:
	Impacto.mostrar(get_parent(), onde, para_longe, Impacto.FERIU)
	vida.atual -= golpe.dano
	_descanso.start(DESCANSO)
	_deitar(para_longe, CAIDO if vida.morta() else BALANCA_MUITO if golpe.get("derruba", false) else BALANCA_POR_SEGUNDO * golpe.get("balanco", Luta.regras.balanco).solta)
	return false


## Sem vida, fica deitado até descansar.
func _deitar(para: Vector3, graus: float) -> void:
	var eixo := global_basis.inverse() * Vector3.UP.cross(para)
	var deitado := Quaternion(eixo.normalized(), deg_to_rad(graus))
	_mover(deitado, 0.08)
	if not vida.morta():
		_movimento.tween_property(_corpo, "quaternion", Quaternion.IDENTITY, 0.7).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


func _voltar() -> void:
	vida.atual = Vida.TOTAL
	_mover(Quaternion.IDENTITY, 0.4)


func _mover(ate: Quaternion, segundos: float) -> void:
	if _movimento != null:
		_movimento.kill()
	_movimento = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	_movimento.tween_property(_corpo, "quaternion", ate, segundos)
