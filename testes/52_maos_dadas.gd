extends "res://testes/base.gd"
## De mão dada, as mãos se encontram: parada, andando, correndo e na curva, nos dois jeitos e dos dois lados. E voltam sem salto ao soltar.

const LUGAR := Vector3(-20, 0, 20)
const QUEM := {"npc88": ["homem", {}], "npc89": ["mulher_padrao", {}]}
## Entre os meios das duas palmas, em metros.
const JUNTAS := 0.03
## O máximo que a mão anda em um quadro, vista pela pessoa: 18 m/s, o limite do vigia.
const SALTO := 0.3
## Metros que o quadril pode andar em um quadro, visto pelo corpo.
const NO_QUADRIL := 0.06

var _leva: Humano
var _vai: Humano
var _lado := 1.0
## Por pessoa e lado, onde está o meio da palma, visto pela pessoa.
var _dela := {}
var _salto := 0.0
## O quadro em que cada pessoa foi atualizada, e a distância entre as palmas quando as duas já estavam no mesmo.
var _quadro := {}
var _longe: Array[float] = []


func testar() -> void:
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"))
	for nome: String in QUEM:
		Pessoas.npcs[nome] = {"molde": QUEM[nome][0], "pecas": QUEM[nome][1]}
	_leva = mundo.criar("npc88", Transform3D(Basis.IDENTITY, LUGAR)) as Humano
	_vai = mundo.criar("npc89", Transform3D(Basis.IDENTITY, LUGAR + Vector3(1, 0, 0))) as Humano
	mundo.adicionar(_leva)
	mundo.adicionar(_vai)
	_leva.cabeca.definir_rotina("")
	for quem: Humano in [_leva, _vai]:
		var esqueleto: Skeleton3D = quem.aparencia.find_children("*", "Skeleton3D", true, false)[0]
		esqueleto.skeleton_updated.connect(_olhar.bind(quem, esqueleto))
	for jeito: String in ["puxar", "mao_dada"]:
		for lado: float in [1.0, -1.0]:
			_lado = lado
			await _ver("%s, %s" % [jeito, "esquerda" if lado > 0.0 else "direita"], jeito)
	await _parar_longe()


func _ver(nome: String, jeito: String) -> void:
	await por(_leva, LUGAR, LUGAR + Vector3(0, 0, 5))
	await por(_vai, LUGAR + Vector3(_lado * 0.5, 0, -0.6), LUGAR + Vector3(_lado * 0.5, 0, 5))
	_vai.get_node("Mao").jeito = jeito
	await esperar(0.3)
	_salto = 0.0
	conferir("%s: dá a mão" % nome, _vai.get_node("Mao").interagir(_leva))
	await esperar(0.6)
	await _medir("%s, parados" % nome, Vector3.ZERO, false)
	await _medir("%s, andando" % nome, Vector3.BACK, false)
	await _medir("%s, na curva" % nome, Vector3.LEFT, false)
	await _medir("%s, correndo" % nome, Vector3.LEFT, true)
	await _medir("%s, parados de novo" % nome, Vector3.ZERO, false)
	_leva.carregador.soltar_mao()
	await esperar(0.5)
	conferir("%s: soltas, os braços voltam" % nome, _palma(_leva, _lado).distance_to(_palma(_vai, -_lado)) > 0.1)
	conferir("%s: nenhuma mão salta" % nome, _salto < SALTO, _salto)


## Quem vai fica longe e quem leva para de correr. O corpo, que ia atrás da mão, voltava 33 cm em um quadro.
func _parar_longe() -> void:
	_lado = 1.0
	await por(_leva, LUGAR, LUGAR + Vector3(0, 0, 5))
	await por(_vai, LUGAR + Vector3(0.5, 0, -0.6), LUGAR + Vector3(0.5, 0, 5))
	_vai.get_node("Mao").jeito = "mao_dada"
	await esperar(0.3)
	_vai.get_node("Mao").interagir(_leva)
	await esperar(0.6)
	var esqueleto: Skeleton3D = _leva.aparencia.find_children("*", "Skeleton3D", true, false)[0]
	var visto := {"antes": Vector3.INF, "pior": 0.0, "puxou": 0.0}
	var ver := func() -> void:
		var quadril := esqueleto.get_bone_global_pose(esqueleto.find_bone("Hips")).origin
		if visto.antes.is_finite():
			visto.pior = maxf(visto.pior, quadril.distance_to(visto.antes))
		visto.puxou = maxf(visto.puxou, Vector2(quadril.x, quadril.z).length())
		visto.antes = quadril
	esqueleto.skeleton_updated.connect(ver)
	await andar(_leva, Vector3.BACK, 1.2, true)
	_vai.set_physics_process(false)
	for quadro in 60: # como quem ficou para trás, quase no limite de soltar
		_vai.global_position = _leva.global_position + (_vai.global_position - _leva.global_position).move_toward(Vector3(0.3, 0, -1.35), 0.03)
		await physics_frame
	esqueleto.skeleton_updated.disconnect(ver)
	_vai.set_physics_process(true)
	var ainda := _leva.carregador.de_mao_dada() == _vai
	_leva.carregador.soltar_mao()
	print("MEDIDA parar longe: o quadril anda %.1f cm em um quadro, e foi puxado %.0f cm" % [visto.pior * 100.0, visto.puxou * 100.0])
	conferir("parar com a outra pessoa longe: ainda de mão dada", ainda)
	conferir("parar com a outra pessoa longe: o corpo é puxado e não salta", visto.puxou > 0.15 and visto.pior < NO_QUADRIL, visto)


func _medir(nome: String, rumo: Vector3, correndo: bool) -> void:
	_leva.direcao = rumo
	_leva.correndo = correndo
	_longe.clear()
	await esperar(1.0)
	var pior: float = _longe.max()
	print("MEDIDA %-36s entre as palmas: %.1f cm no pior de %d quadros" % [nome, pior * 100.0, _longe.size()])
	conferir("%s: as mãos se encontram" % nome, _longe.size() > 50 and pior < JUNTAS, [pior, _longe.size()])


func _palma(quem: Humano, lado: float) -> Vector3:
	return quem.to_global(_dela[[quem, ".L" if lado > 0.0 else ".R"]])


func _olhar(quem: Humano, esqueleto: Skeleton3D) -> void:
	for lado: String in Braco.LADOS:
		var osso := esqueleto.find_bone("Hand" + lado)
		var solta := Braco.direcoes_soltas(esqueleto, lado)
		var virou := (esqueleto.global_basis * esqueleto.get_bone_global_pose(osso).basis * esqueleto.get_bone_global_rest(osso).basis.inverse()).orthonormalized()
		var onde: Vector3 = esqueleto.global_transform * esqueleto.get_bone_global_pose(osso).origin + virou * (solta.palma * quem.aparencia.grossura_da_mao() + solta.dedos * Braco.ATE_O_MEIO)
		var chave := [quem, lado]
		var visto := quem.to_local(onde)
		if _dela.has(chave):
			_salto = maxf(_salto, visto.distance_to(_dela[chave]))
		_dela[chave] = visto
	_quadro[quem] = Engine.get_process_frames()
	if _quadro.get(_leva) == _quadro.get(_vai):
		_longe.append(_palma(_leva, _lado).distance_to(_palma(_vai, -_lado)))
