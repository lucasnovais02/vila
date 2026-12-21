extends Interagivel
## Levar uma pessoa pela mão. Quem pega a mão conduz, e a outra vai junto.
## Fica no botão de pegar, porque ocupa a mão: com algo nas mãos, o mesmo botão solta.

const IR_PELA_MAO := preload("res://scripts/rotinas/ir_pela_mao.gd")

## Um dos JEITOS de ir_pela_mao.gd.
@export_enum("puxar", "mao_dada") var jeito := "puxar"
@export var dono: Humano


## As duas precisam de mãos livres. Sentada, ela levanta. Segurando uma alça, não.
func aceita(quem: Humano) -> bool:
	return super(quem) and dono.cabeca.ligada and not dono.vida.morta() and dono.carregador.tipo_nas_maos() == "" \
			and not dono.ocupacao.em_transicao() and not dono.ocupacao.presa_por(Interagivel.Modo.PEGAR)


func interagir(quem: Humano) -> bool:
	if dono.ocupacao.ativa() and not dono.ocupacao.deixar():
		return false
	var rotina := IR_PELA_MAO.new()
	rotina.lider = quem
	rotina.jeito = jeito
	rotina.lado = signf(quem.global_basis.x.dot(dono.global_position - quem.global_position))
	if rotina.lado == 0.0:
		rotina.lado = 1.0
	dono.cabeca.obedecer(rotina)
	var poses: Dictionary = IR_PELA_MAO.JEITOS[jeito]
	quem.carregador.dar_a_mao(dono, rotina.lado, poses.quem_leva, poses.quem_vai)
	return true
