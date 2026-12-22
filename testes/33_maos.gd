extends "res://testes/base.gd"
## As mãos encostam na superfície de qualquer objeto, sem entrar nele: caixa, balde, e outros de tamanho e forma que o jogo nunca viu.

const CORPOS: Array[String] = ["mulher_p2", "homem_base", "guild_tailor"]
## Metros. A palma fica a 2,4 cm da junta do pulso, e o objeto pode ter relevo.
const ENCOSTA := 0.035

var _quem: Humano
var _esqueleto: Skeleton3D
## Onde cada osso ficou depois que as mãos se acertaram.
var _ossos: Dictionary[String, Vector3] = {}
## Quantos graus cada dedo está longe da mão aberta.
var _dobra: Dictionary[String, float] = {}


func testar() -> void:
	teclado(false)
	for corpo in CORPOS:
		var aparencia := Montagem.montar({"cabeca": "cargo_pants_girl", "corpo": corpo})
		_quem = (load(Pessoas.CORPO) as PackedScene).instantiate() as Humano
		aparencia.name = "Aparencia"
		_quem.add_child(aparencia)
		mundo.add_child(_quem)
		await por(_quem, Vector3(-12, 0, -20))
		_esqueleto = aparencia.find_children("*", "Skeleton3D", true, false)[0]
		for tipo in ["caixa", "balde"]:
			await _pegar(corpo, tipo, mundo.criar(tipo, Transform3D(Basis.IDENTITY, Vector3(-12, 0, -19.4))))
		for tamanho: Vector3 in [Vector3(0.2, 0.15, 0.2), Vector3(0.46, 0.5, 0.4), Vector3(0.9, 0.2, 0.3)]:
			var malha := BoxMesh.new()
			malha.size = tamanho
			await _pegar(corpo, "caixa de %s" % tamanho, _objeto_novo(malha, tamanho.y))
		var bola := SphereMesh.new()
		bola.radius = 0.2
		bola.height = 0.4
		await _pegar(corpo, "bola", _objeto_novo(bola, 0.4))
		await _empurrar(corpo)
		_quem.free()


## Uma caixa comum com outra malha: o código não sabe nada dela.
func _objeto_novo(malha: Mesh, altura: float) -> Carregavel:
	var objeto := mundo.criar("caixa", Transform3D(Basis.IDENTITY, Vector3(-12, 0, -19.4))) as Carregavel
	objeto.get_node("Modelo").free()
	var modelo := MeshInstance3D.new()
	modelo.mesh = malha
	modelo.position.y = altura / 2.0
	objeto.add_child(modelo)
	return objeto


func _pegar(corpo: String, nome: String, item: Carregavel) -> void:
	mundo.adicionar(item)
	_quem.carregador.pegar(item)
	await esperar(0.8)
	await _olhar_ossos()
	for lado: String in [".L", ".R"]:
		_conferir_palma("%s, %s%s" % [corpo, nome, lado], item, lado, _quem.global_basis.z)
	var costas := (_quem.global_transform.affine_inverse() * item.global_transform * Formas.caixa(item)).position.z
	conferir("%s, %s: não entra no peito" % [corpo, nome], costas > 0.15, costas)
	_quem.carregador.soltar()
	await esperar(0.4)
	conferir("%s, %s: largou, e as mãos voltaram" % [corpo, nome], not _maos().active)
	mundo.retirar(item)
	item.free()


func _empurrar(corpo: String) -> void:
	var grande := objeto("caixa_grande") as CargaPesada
	_quem.ocupacao.ocupar(grande.get_node("Sul") as Alca)
	await esperar(1.0)
	await _olhar_ossos()
	for lado: String in [".L", ".R"]:
		_conferir_palma("%s, caixa grande%s" % [corpo, lado], grande, lado, Vector3.UP)
	_quem.ocupacao.soltar_e_afastar()


## Da palma sai um raio: a superfície está logo ali. E o meio da mão está fora do objeto.
func _conferir_palma(nome: String, item: Node3D, lado: String, dedos_para: Vector3) -> void:
	var pulso := _ossos["Hand" + lado]
	var dedos := (_ossos["Fingers" + lado] - pulso).normalized()
	var polegar := (_ossos["Thumb" + lado] - pulso).slide(dedos).normalized()
	var palma := dedos.cross(polegar) * (1.0 if lado == ".L" else -1.0)
	var meio := pulso + dedos * Braco.ATE_O_MEIO
	var toque := Formas.toque_no_objeto(item, meio - palma * 0.1, palma)
	var longe: float = (toque.position - meio).dot(palma) if not toque.is_empty() else 9.0
	conferir("%s: a palma encosta, sem entrar" % nome, longe > 0.005 and longe < Braco.ATE_A_PALMA + ENCOSTA, longe)
	conferir("%s: a mão está aberta, e não em punho" % nome, _dobra["Fingers" + lado] < 5.0 and _dobra["Thumb" + lado] < 5.0, _dobra)
	conferir("%s: os dedos apontam para o lado certo" % nome, dedos.dot(dedos_para) > 0.8, dedos.dot(dedos_para))


func _maos() -> Maos:
	return _esqueleto.find_children("*", "Maos", false, false)[0]


## A Godot só mostra a pose final no instante em que ela é feita.
func _olhar_ossos() -> void:
	_maos().modification_processed.connect(func() -> void:
		for osso: String in ["Hand.L", "Hand.R", "Fingers.L", "Fingers.R", "Thumb.L", "Thumb.R"]:
			var i := _esqueleto.find_bone(osso)
			_dobra[osso] = rad_to_deg(_esqueleto.get_bone_pose_rotation(i).angle_to(_esqueleto.get_bone_rest(i).basis.get_rotation_quaternion()))
			_ossos[osso] = _esqueleto.global_transform * _esqueleto.get_bone_global_pose(_esqueleto.find_bone(osso)).origin, CONNECT_ONE_SHOT)
	await quadros(3)
