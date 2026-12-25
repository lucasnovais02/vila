extends "res://testes/base.gd"
## O que a npc57 consertou na npc56: quem se apoia para passar por cima não quebra o pulso para trás. A palma fica onde pousou, e os dedos giram com o braço.

const LUGAR := Vector3(-20, 0, 20)
## Graus que o pulso sai da linha do antebraço, com a mão apoiada. Na npc56, uns 150 no banco e 134 na cerca. Com o braço em pé e a palma deitada já são 90. O jogo limita a 100; o meio grau é o arredondamento da conta.
const PULSO := 100.5
## Metros que o meio da palma pode andar, e se afastar da face, enquanto se apoia.
const ESCORREGA := 0.04
## Metros que ela pode ficar abaixo do alto da peça, apoiada ou já largando: caindo depois de largar, atravessaria o encosto.
const AFUNDA := 0.02
## Peça → de que lado ela é pulada: o banco, pelo encosto.
const PECAS := {"pista_cerca": 0.0, "banco": 0.0}
## Quadros com a mão toda apoiada. A menos de meio metro, ela só toca e larga.
const APOIA := 3
const DE_LONGE: Array[float] = [0.4, 0.8, 1.2]

var _quem: Humano
var _face := 0.0
var _esqueleto: Skeleton3D
var _vistas: Array[Dictionary] = []


func testar() -> void:
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"))
	Pessoas.npcs["npc91"] = Tabela.ler("res://dados_do_jogo/npcs.json").npc57
	_quem = mundo.criar("npc91", Transform3D(Basis.IDENTITY, LUGAR)) as Humano
	mundo.adicionar(_quem)
	_esqueleto = _quem.find_children("*", "Skeleton3D", true, false)[0]
	_esqueleto.skeleton_updated.connect(_ver)
	for tipo: String in PECAS:
		for longe in DE_LONGE:
			await _passar(tipo, longe)


func _passar(tipo: String, longe: float) -> void:
	var peca := mundo.criar(tipo, Transform3D(Basis(Vector3.UP, PECAS[tipo]), LUGAR))
	mundo.adicionar(peca)
	await esperar(0.1)
	var face := Formas.caixa(peca).position.z
	await por(_quem, LUGAR + Vector3(0.2, 0, face - longe), LUGAR + Vector3(0.2, 0, 9))
	var alto := _quem.manobra._altura_em(LUGAR + Vector3(0.2, 0, face + 0.03))
	_face = LUGAR.z + face
	_vistas.clear()
	_quem.pular()
	var nome := "%s a %.1f m" % [tipo, longe]
	conferir("%s: o Espaço passa por ele" % nome, _quem.manobra.preso())
	await ate(func() -> bool: return not _quem.manobra.preso(), 5.0)
	var pulso := 0.0
	var andou := 0.0
	var baixa := INF
	var apoios := 0
	for v in _vistas:
		pulso = maxf(pulso, v.pulso)
		baixa = minf(baixa, v.palma.y - LUGAR.y - alto)
		if v.largou:
			continue
		apoios += 1
		andou = maxf(andou, v.palma.distance_to(_vistas[0].palma))
	conferir("%s: a mão se apoia" % nome, apoios >= (1 if longe < 0.5 else APOIA), apoios)
	conferir("%s: a mão não desce atrás dele" % nome, baixa > -AFUNDA, baixa)
	conferir("%s: o pulso não quebra" % nome, pulso < PULSO, pulso)
	conferir("%s: a palma não escorrega" % nome, andou < ESCORREGA, andou)
	mundo.retirar(peca)
	peca.free()
	await esperar(0.3)


## Só com a mão toda apoiada, já com a pose final do quadro.
func _ver() -> void:
	if not _quem.manobra.preso():
		return
	var janela: Array = _quem.manobra._linha(_quem.manobra._passo.acao).get("maos", {}).get(".L", [2.0, 2.0])
	var agora: float = _quem.manobra._instante()
	if agora < janela[0] or agora > janela[1]:
		return
	var mao := _esqueleto.get_bone_global_pose(_esqueleto.find_bone("Hand.L"))
	var ante := mao.origin - _esqueleto.get_bone_global_pose(_esqueleto.find_bone("Forearm.L")).origin
	var dedos := (_esqueleto.get_bone_global_pose(_esqueleto.find_bone("Fingers.L")).origin - mao.origin).normalized()
	_vistas.append({"largou": _quem.global_position.z - _face > _quem.manobra._linha(_quem.manobra._passo.acao).pousa.larga, "pulso": rad_to_deg(dedos.angle_to(ante)), "palma": _esqueleto.global_transform * (mao.origin + dedos * Braco.ATE_O_MEIO)})
