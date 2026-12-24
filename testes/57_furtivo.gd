extends "res://testes/base.gd"
## O que a npc56 consertou na npc55: o pescoço não se deita na guarda, e a cabeça olha para o mesmo lado; agachada, ela tem a mesma altura parada e andando, cabe no corpo que colide, e os braços se mexem; os dedos se dobram em escada, sem leque; e o rolar é o da npc53.

const ANTES := "homem_p20"
const CORPO := "homem_p21"
const DO_ROLAR := "homem_p18"
const AMOSTRAS := 24
## Graus que o pescoço se inclina para a frente, na média do movimento. Na npc55, 36 e 49.
const PESCOCO := {"guarda": 22.0, "defender": 37.0}
## Graus que a cabeça pode virar em relação à da npc55.
const OLHA := 1.0
const AGACHADOS: Array[String] = ["agachado", "andar_agachado", "andar_agachado_tras", "andar_agachado_esquerda", "andar_agachado_direita"]
## Metros da junta da cabeça até o alto do cabelo; o que a altura muda entre os agachados; e o que o cabelo pode passar do corpo que colide.
const ATE_O_ALTO := 0.21
const MUDA := 0.1
const PASSA := 0.05
## Metros que a mão anda em volta do quadril a cada passo agachado. Na npc55, 0,06.
const VIVA := 0.1
## Metros que a ponta de um pé parado pode ficar acima da do outro.
const NO_AR := 0.02
## Graus entre o indicador e o mindinho com a mão solta. Na npc55, uns 20.
const LEQUE := 12.0

var _pessoas := {}


func testar() -> void:
	for corpo: String in [ANTES, CORPO, DO_ROLAR]:
		var pessoa := Montagem.montar({"cabeca": "careca_homem_2", "corpo": corpo})
		mundo.add_child(pessoa)
		_pessoas[corpo] = pessoa
	_pescoco()
	_agachada()
	_mao()
	_tabelas()


func _pescoco() -> void:
	for acao: String in PESCOCO:
		var soma := 0.0
		var virou := 0.0
		for i in AMOSTRAS:
			for corpo: String in [ANTES, CORPO]:
				_por(corpo, acao, float(i) / AMOSTRAS)
			var lado := _ponto(CORPO, "Thigh.L") - _ponto(CORPO, "Thigh.R")
			var frente := Vector3(lado.x, 0, lado.z).normalized().cross(Vector3.UP)
			var sobe := _ponto(CORPO, "Head") - _ponto(CORPO, "Neck")
			soma += rad_to_deg(atan2(sobe.dot(frente), sobe.y))
			virou = maxf(virou, rad_to_deg(_giro(CORPO, "Head").angle_to(_giro(ANTES, "Head"))))
		conferir("%s: o pescoço fica erguido" % acao, soma / AMOSTRAS < PESCOCO[acao], soma / AMOSTRAS)
		conferir("%s: a cabeça olha para onde olhava" % acao, virou < OLHA, virou)


func _agachada() -> void:
	var baixa := INF
	var alta := 0.0
	for acao in AGACHADOS:
		var mao := Vector3.ZERO
		var anda := 0.0
		for i in AMOSTRAS:
			_por(CORPO, acao, float(i) / AMOSTRAS)
			var cabeca := _ponto(CORPO, "Head").y
			baixa = minf(baixa, cabeca)
			alta = maxf(alta, cabeca)
			var agora := _ponto(CORPO, "Hand.L") - _ponto(CORPO, "Hips")
			if i == 0:
				mao = agora
			anda = maxf(anda, mao.distance_to(agora))
		if acao == "andar_agachado":
			conferir("andar_agachado: os braços se mexem", anda > VIVA, anda)
	conferir("agachada, a altura não muda ao andar", alta - baixa < MUDA, [baixa, alta])
	conferir("agachada, a cabeça cabe no corpo que colide", alta + ATE_O_ALTO < Estatura.ALTURA_AGACHADO + PASSA, alta + ATE_O_ALTO)
	_por(CORPO, "agachado", 0.0)
	var pes := [_ponto(CORPO, "Toe.L").y, _ponto(CORPO, "Toe.R").y]
	conferir("agachada e parada, os dois pés no chão", absf(pes[0] - pes[1]) < NO_AR, pes)


func _mao() -> void:
	_por(CORPO, "andar", 0.25)
	for lado: String in [".L", ".R"]:
		var dobra := func(dedo: String) -> float: return rad_to_deg((_ponto(CORPO, dedo + "2" + lado) - _ponto(CORPO, dedo + "1" + lado)).angle_to(_ponto(CORPO, dedo + "1" + lado) - _ponto(CORPO, "Hand" + lado)))
		var dedos := ["Indicador", "Medio", "Anelar", "Minimo"].map(dobra)
		conferir("mão%s: do indicador ao mindinho, cada dedo dobra mais" % lado, dedos[0] < dedos[1] and dedos[1] < dedos[2] and dedos[2] < dedos[3], dedos)
		var aponta := func(dedo: String) -> float:
			var atravessa := (_ponto(CORPO, "Indicador1" + lado) - _ponto(CORPO, "Minimo1" + lado)).normalized()
			return rad_to_deg(asin((_ponto(CORPO, dedo + "2" + lado) - _ponto(CORPO, dedo + "1" + lado)).normalized().dot(atravessa)))
		conferir("mão%s: os dedos não abrem em leque" % lado, absf(aponta.call("Indicador") - aponta.call("Minimo")) < LEQUE, [aponta.call("Indicador"), aponta.call("Minimo")])


## O que uma tabela diz de um corpo vale para os que vieram dele, menos onde o novo diz outra coisa.
func _tabelas() -> void:
	for golpe in ["soco_curto", "direto", "gancho", "gancho_de_baixo", "soco_forte", "chute"]:
		conferir("%s: herda os tempos da npc55" % golpe, _linha(CORPO, Luta.golpes[golpe]) == _linha(ANTES, Luta.golpes[golpe]))
	for manobra in ["rolar", "esquivar_rolando"]:
		var minha := _linha(CORPO, Manobra.tabela[manobra])
		var dela := _linha(DO_ROLAR, Manobra.tabela[manobra])
		conferir("%s: nos tempos da npc53" % manobra, dela.keys().all(func(coluna: String) -> bool: return minha[coluna] == dela[coluna]), minha)
	conferir("rolar: a mesma gravação da npc53", _pessoas[CORPO].movimentos.rolar == _pessoas[DO_ROLAR].movimentos.rolar, _pessoas[CORPO].movimentos.rolar)


func _linha(corpo: String, linha: Dictionary) -> Dictionary:
	var minha: Dictionary = _pessoas[corpo].no_corpo(linha)
	minha.erase("do_corpo")
	return minha


func _por(corpo: String, acao: String, instante: float) -> void:
	var pessoa: Aparencia = _pessoas[corpo]
	pessoa.animacoes.play(pessoa.animacao(acao), 0.0)
	pessoa.animacoes.seek(instante * pessoa.animacoes.current_animation_length * 0.999, true)


func _osso(corpo: String, osso: String) -> Transform3D:
	var pessoa: Aparencia = _pessoas[corpo]
	var esqueleto: Skeleton3D = pessoa.find_children("*", "Skeleton3D", true, false)[0]
	return pessoa.global_transform.affine_inverse() * esqueleto.global_transform * esqueleto.get_bone_global_pose(esqueleto.find_bone(osso))


func _ponto(corpo: String, osso: String) -> Vector3:
	return _osso(corpo, osso).origin


func _giro(corpo: String, osso: String) -> Quaternion:
	return _osso(corpo, osso).basis.orthonormalized().get_rotation_quaternion()
