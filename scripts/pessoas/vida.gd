class_name Vida
extends Rotulo
## Quanto a pessoa ainda aguenta. Aparece em cima da cabeça quando ela já se feriu.
## É provisória, para testar o combate: cada golpe diz, em dados/golpes.json, quanto tira.

const TOTAL := 10
const CHEIA := Color(0.55, 0.85, 0.45)
const NO_FIM := Color(0.95, 0.3, 0.25)

var atual := TOTAL:
	set(valor):
		atual = clampi(valor, 0, TOTAL)
		visible = atual < TOTAL
		text = "%d / %d" % [atual, TOTAL]
		modulate = NO_FIM.lerp(CHEIA, float(atual) / TOTAL)


func morta() -> bool:
	return atual == 0
