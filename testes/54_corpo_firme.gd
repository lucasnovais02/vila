extends "res://testes/base.gd"
## O que o dono reprovou na npc53 e a npc54 consertou, medido na pose: os ombros não caem nem encolhem ao andar e correr, o chute tem o pé de apoio no chão, e quem se agacha ou se levanta não arrasta os pés.

## O corpo que vale de medida para os ombros, já aprovado, e o que se confere.
const PADRAO := "homem_p13"
const CORPO := "homem_p19"
## Se agacha por outra gravação: nele só isso se confere.
const AGACHA := "homem_p21"
const AMOSTRAS := 24
## Metros que os ombros podem ficar mais baixos ou mais estreitos que os do padrão, na média do movimento.
const CAI := 0.02
## Metros que o pé de apoio pode sair do chão, e o quadril subir ou descer, no chute.
const DO_CHAO := 0.05
const QUADRIL := 0.12
## Metros por amostra que um pé encostado no chão pode andar, e a altura até onde ele está encostado. Os dois joelhos não podem se afastar mais que isto.
const ARRASTA := 0.01
const ENCOSTADO := 0.045
const JOELHOS := 0.52

var _quem: Humano
var _esqueleto: Skeleton3D


func testar() -> void:
	Pessoas.moldes.merge(Tabela.ler("res://dados_do_jogo/moldes.json"))
	var ombros := {}
	_nova(AGACHA)
	for acao: String in ["agachar", "desagachar"]:
		_pes(acao)
	mundo.retirar(_quem)
	_quem.free()
	for corpo: String in [PADRAO, CORPO]:
		_nova(corpo)
		ombros[corpo] = {}
		for acao: String in ["andar", "correr"]:
			ombros[corpo][acao] = _ombros(acao)
		if corpo == CORPO:
			for acao: String in ["comecar_a_andar", "comecar_a_correr", "parar_de_andar", "parar_de_correr"]:
				var passo := "correr" if acao.ends_with("correr") else "andar"
				ombros[corpo][acao] = _ombros(acao)
				_comparar(acao, ombros[corpo][acao], ombros[PADRAO][passo], CAI * 2.0) # passa pela pose de parado, que já é um pouco mais baixa
			_chute()
			for acao: String in ["agachar", "desagachar"]:
				_pes(acao)
		mundo.retirar(_quem)
		_quem.free()
	for acao: String in ["andar", "correr"]:
		_comparar(acao, ombros[CORPO][acao], ombros[PADRAO][acao], CAI)


func _comparar(acao: String, dela: Vector2, do_padrao: Vector2, folga: float) -> void:
	conferir("%s: os ombros não caem" % acao, dela.x > do_padrao.x - folga, [dela.x, do_padrao.x])
	conferir("%s: os ombros não encolhem" % acao, dela.y > do_padrao.y - folga, [dela.y, do_padrao.y])


func _nova(corpo: String) -> void:
	Pessoas.npcs["npc95"] = {"molde": "homem", "pecas": {"cabeca": "careca_homem_2", "corpo": corpo}}
	_quem = mundo.criar("npc95", Transform3D(Basis.IDENTITY, Vector3(-20, 0, 20))) as Humano
	mundo.adicionar(_quem)
	_quem.set_physics_process(false)
	_esqueleto = _quem.aparencia.find_children("*", "Skeleton3D", true, false)[0]


func _por(acao: String, instante: float) -> void:
	var animacoes := _quem.aparencia.animacoes
	animacoes.play(_quem.aparencia.animacao(acao), 0.0)
	animacoes.seek(instante * animacoes.current_animation_length * 0.999, true)


func _ponto(osso: String) -> Vector3:
	return _quem.global_transform.affine_inverse() * _esqueleto.global_transform * _esqueleto.get_bone_global_pose(_esqueleto.find_bone(osso)).origin


## Na média: quanto a junta do ombro fica acima (ou abaixo) do pescoço, e a distância entre as duas.
func _ombros(acao: String) -> Vector2:
	var soma := Vector2.ZERO
	for i in AMOSTRAS:
		_por(acao, float(i) / AMOSTRAS)
		var l := _ponto("UpperArm.L")
		var r := _ponto("UpperArm.R")
		soma += Vector2((l.y + r.y) / 2.0 - _ponto("Neck").y, l.distance_to(r))
	return soma / AMOSTRAS


func _chute() -> void:
	_por("parado", 0.0)
	var em_pe := minf(_ponto("Toe.L").y, _ponto("Toe.R").y)
	var pe := 0.0
	var quadril := [INF, -INF]
	for i in AMOSTRAS + 1:
		_por("chute", float(i) / AMOSTRAS)
		pe = maxf(pe, minf(_ponto("Toe.L").y, _ponto("Toe.R").y) - em_pe)
		quadril = [minf(quadril[0], _ponto("Hips").y), maxf(quadril[1], _ponto("Hips").y)]
	conferir("chute: um pé fica sempre no chão", pe < DO_CHAO, pe)
	conferir("chute: o corpo não pula", quadril[1] - quadril[0] < QUADRIL, quadril)


func _pes(acao: String) -> void:
	var antes := {}
	var pior := 0.0
	var joelhos := 0.0
	for i in AMOSTRAS + 1:
		_por(acao, float(i) / AMOSTRAS)
		joelhos = maxf(joelhos, absf(_ponto("Shin.L").x - _ponto("Shin.R").x))
		for osso: String in ["Toe.L", "Toe.R"]:
			var onde := _ponto(osso)
			if antes.has(osso) and onde.y < ENCOSTADO and antes[osso].y < ENCOSTADO:
				pior = maxf(pior, onde.distance_to(antes[osso]))
			antes[osso] = onde
	conferir("%s: o pé no chão não arrasta" % acao, pior < ARRASTA, pior)
	conferir("%s: os joelhos não se abrem" % acao, joelhos < JOELHOS, joelhos)
