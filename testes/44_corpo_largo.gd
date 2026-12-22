extends "res://testes/estudio.gd"
## O homem padrão tem parado e andar próprios. O da mulher, em um corpo largo, dava pés juntos, joelhos dobrados, tronco caído para trás e braço colado; e o andar antigo era de marcha.
## Relatos do dono em 21/12/2026. Medido nos ossos, no movimento inteiro.

## Por corpo de npcs.json, o que cada movimento tem de cumprir. joelho_de_apoio: o da perna mais reta, em cada quadro.
const MOVIMENTOS := {
	"npc38": {"parado": {"pes": [0.24, 0.32], "joelho_de_apoio": 15.0, "tronco": 9.0, "braco": 5.0}},
	"npc39": {
		"parado": {"pes": [0.24, 0.32], "joelho_de_apoio": 15.0, "tronco": 9.0, "braco": 5.0},
		"andar": {"joelho": 75.0, "coxa": 40.0, "tronco": 6.0, "braco": 2.0},
	},
}
const QUADROS := 40


func testar() -> void:
	_montar_sala()
	for npc: String in MOVIMENTOS:
		var ela := _pessoa(npc)
		await quadros()
		for acao: String in MOVIMENTOS[npc]:
			_conferir(ela, "%s, %s" % [npc, acao], acao, MOVIMENTOS[npc][acao])
		ela.free()


func _conferir(ela: Node3D, titulo: String, acao: String, limite: Dictionary) -> void:
	var visto := {"pes_perto": 9.0, "pes_longe": 0.0, "joelho_de_apoio": 0.0, "joelho": 0.0, "coxa": 0.0, "tronco": 0.0, "braco": 90.0}
	for i in QUADROS:
		_posar(ela, "%s:%f" % [acao, float(i) / QUADROS])
		var joelhos: Array[float] = []
		for lado: String in ["L", "R"]:
			var coxa := _osso(ela, "Shin." + lado) - _osso(ela, "Thigh." + lado)
			joelhos.append(rad_to_deg(coxa.angle_to(_osso(ela, "Foot." + lado) - _osso(ela, "Shin." + lado))))
			visto.coxa = maxf(visto.coxa, rad_to_deg(atan2(coxa.z, -coxa.y)))
			var braco := _osso(ela, "Forearm." + lado) - _osso(ela, "UpperArm." + lado)
			visto.braco = minf(visto.braco, rad_to_deg(atan2(braco.x * (1.0 if lado == "L" else -1.0), -braco.y)))
		visto.joelho_de_apoio = maxf(visto.joelho_de_apoio, joelhos.min())
		visto.joelho = maxf(visto.joelho, joelhos.max())
		var tronco := _osso(ela, "Neck") - _osso(ela, "Hips")
		visto.tronco = maxf(visto.tronco, rad_to_deg(absf(atan2(tronco.z, tronco.y))))
		var pes := absf(_osso(ela, "Foot.L").x - _osso(ela, "Foot.R").x)
		visto.pes_perto = minf(visto.pes_perto, pes)
		visto.pes_longe = maxf(visto.pes_longe, pes)
	if limite.has("pes"):
		conferir(titulo + ": os pés ficam na largura dos ombros", visto.pes_perto > limite.pes[0] and visto.pes_longe < limite.pes[1], [visto.pes_perto, visto.pes_longe])
	for medida: String in ["joelho_de_apoio", "joelho", "coxa", "tronco"]:
		if limite.has(medida):
			conferir("%s: %s até %d graus" % [titulo, medida.replace("_", " "), limite[medida]], visto[medida] < limite[medida], visto[medida])
	conferir(titulo + ": o braço não encosta no corpo", visto.braco > limite.braco, visto.braco)
