extends Rotina
## Vai pela mão de quem a leva, no ritmo de quem leva.
## Solta sozinha se ficar longe demais, por exemplo presa atrás de uma pedra.
## Quem começa é a Mao, e quem solta pode ser qualquer um dos dois.

## Os jeitos de levar alguém: onde a pessoa vai, em metros, e a pose do braço de cada um.
const JEITOS := {
	"puxar": {"ao_lado": 0.3, "atras": 0.62, "quem_leva": "puxar", "quem_vai": "ser_puxado"},
	"mao_dada": {"ao_lado": 0.6, "atras": 0.1, "quem_leva": "mao", "quem_vai": "mao"},
}
const SOLTA_DE := 1.5
## Quão rápido corrige a distância até o seu lugar, por segundo.
const FIRMEZA := 4.0
## Até quanto acima da própria velocidade pode ir para alcançar.
const PRESSA := 1.4

var lider: Humano
var jeito := "puxar"
## 1 à esquerda de quem leva, -1 à direita.
var lado := 1.0


func decidir(cabeca: Cabeca) -> void:
	var eu := cabeca.humano
	if not is_instance_valid(lider) or eu.carregador.de_mao_dada() != lider \
			or eu.global_position.distance_to(lider.global_position) > SOLTA_DE:
		cabeca.liberar()
		return
	var medidas: Dictionary = JEITOS[jeito]
	var vaga := lider.global_position + lider.global_basis * Vector3(lado * medidas.ao_lado, 0.0, -medidas.atras)
	var querida := lider.get_real_velocity() + (vaga - eu.global_position) * FIRMEZA
	querida.y = 0.0
	eu.correndo = lider.correndo
	eu.direcao = (querida / eu.passo.velocidade_maxima()).limit_length(PRESSA)
	if eu.direcao.length() < 0.05: # chegou: olha para onde quem leva olha
		eu.direcao = Vector3.ZERO
		eu.passo.fixar_giro(lider.rotation.y)


func ao_sair(cabeca: Cabeca) -> void:
	cabeca.humano.direcao = Vector3.ZERO
	cabeca.humano.correndo = false
	cabeca.humano.carregador.soltar_mao()


func pausa(_humano: Humano) -> float:
	return 0.0


## Não continua depois de fechar o jogo: as mãos voltam soltas.
func restaurar(_estado: Dictionary, _mundo: Mundo) -> bool:
	return false
