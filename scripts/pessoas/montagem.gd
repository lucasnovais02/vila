class_name Montagem
## Monta a aparência de uma pessoa com peças de modelos diferentes. Cada peça existe em um arquivo só, e todas encaixam,
## porque fazer_pecas.mjs deixa o pescoço e os ossos iguais. Os movimentos vêm do corpo, que tem a medida certa para eles.
## As cores são trocadas na hora, sem imagem nova. A pele do corpo sempre fica da cor da do rosto.

const PASTA := "res://vila_modelos/pessoas/%s.glb"
const SOMBREADOR := preload("res://shaders/pessoa.gdshader")
## As malhas que vêm do modelo da cabeça. A segunda só existe em quem usa um chapéu de tirar.
const DA_CABECA: Array[String] = ["cabeca", "sem_chapeu"]

## Um material por imagem, usado por todas as pessoas que têm aquela peça.
static var _materiais: Dictionary[Texture2D, ShaderMaterial] = {}


## Tudo vem da tabela. "pecas" diz os modelos: {"cabeca": "guild_tailor", "corpo": "fazendeiro"}.
## "cores" diz só o que muda: {"cabelo": "#c9a24a", "camisa": "#3f5f7a"}. O nome dos tecidos é o do modelo do corpo.
## "medidas" também: {"peso": 0.8, "altura": 1.04}. Zero é como o modelo veio, e a altura normal é 1.
static func montar(pecas: Dictionary, cores := {}, medidas := {}) -> Aparencia:
	var aparencia := Aparencia.new()
	aparencia.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var do_corpo := _abrir(pecas.corpo)
	aparencia.add_child(do_corpo)
	var corpo := _malha(do_corpo, "corpo")
	var medidas_do_corpo := _medidas(do_corpo)
	var da_cabeca := do_corpo if pecas.cabeca == pecas.corpo else _abrir(pecas.cabeca)
	var medidas_da_cabeca := _medidas(da_cabeca)
	if da_cabeca != do_corpo:
		_trocar_cabeca(corpo.get_parent(), do_corpo, da_cabeca)
		corpo.set_instance_shader_parameter("tom_da_pele", _tom(_pele(medidas_do_corpo), _pele(medidas_da_cabeca)))
		da_cabeca.free()
	if medidas_da_cabeca.has("chapeu"):
		_assentar_chapeu(do_corpo, medidas_da_cabeca.chapeu)

	for nome in ["corpo"] + DA_CABECA:
		var malha := _malha(do_corpo, nome)
		if malha == null:
			continue
		malha.material_override = _material_de(malha)
		if nome != "corpo":
			_tingir(malha, 0, cores.get("cabelo", ""), medidas_da_cabeca)
	for i: int in medidas_do_corpo.tecidos.size():
		_tingir(corpo, i + 1, cores.get(medidas_do_corpo.tecidos[i], ""), medidas_do_corpo)
	for nome: String in medidas:
		_medir(aparencia, corpo, nome, medidas[nome], medidas_do_corpo)
	return aparencia


## O que o script de modelos gravou no arquivo: pele, tecidos que mudam de cor, tipo de corpo.
static func medidas_de(modelo: String) -> Dictionary:
	var aberto := _abrir(modelo)
	var medidas := _medidas(aberto)
	aberto.free()
	return medidas


static func _abrir(nome: String) -> Node3D:
	return (load(PASTA % nome) as PackedScene).instantiate() as Node3D


static func _medidas(modelo: Node3D) -> Dictionary:
	return modelo.find_child("pessoa", true, false).get_meta("extras")


static func _malha(modelo: Node3D, nome: String) -> MeshInstance3D:
	return modelo.find_child(nome, true, false) as MeshInstance3D


static func _trocar_cabeca(esqueleto: Node, de: Node3D, para: Node3D) -> void:
	for nome in DA_CABECA:
		var sai := _malha(de, nome)
		if sai != null:
			sai.free()
		var modelo := _malha(para, nome)
		if modelo != null:
			var entra := MeshInstance3D.new()
			entra.name = nome
			entra.mesh = modelo.mesh
			entra.skin = modelo.skin
			esqueleto.add_child(entra)
			entra.skeleton = NodePath("..")


## O lugar do chapéu vem em relação ao osso da cabeça: três números de lugar e um de tamanho.
static func _assentar_chapeu(modelo: Node3D, medida: Array) -> void:
	var ponto := modelo.find_child("ponto_cabeca", true, false) as Node3D
	var direcao := ponto.transform.basis.orthonormalized()
	ponto.transform = Transform3D(direcao.scaled(Vector3.ONE * float(medida[3])), direcao * Vector3(medida[0], medida[1], medida[2]))


static func _pele(medidas: Dictionary) -> Color:
	return Color8(int(medidas.pele[0]), int(medidas.pele[1]), int(medidas.pele[2])).srgb_to_linear()


static func _tom(de: Color, para: Color) -> Vector3:
	return Vector3(para.r / de.r, para.g / de.g, para.b / de.b)


## Cada tipo de corpo diz até onde cada medida vai. A altura muda a pessoa inteira, e as outras deformam o corpo.
static func _medir(aparencia: Aparencia, corpo: MeshInstance3D, nome: String, valor: float, do_corpo: Dictionary) -> void:
	var limites: Dictionary = do_corpo.limites
	if not limites.has(nome):
		push_warning("Medida desconhecida: %s" % nome)
		return
	valor = clampf(valor, limites[nome][0], limites[nome][1])
	if nome == "altura":
		aparencia.altura = valor
	else:
		corpo.set_blend_shape_value(corpo.find_blend_shape_by_name(nome), valor)
		# a barriga não entra na caixa que a pessoa leva
		var carga := aparencia.find_child("ponto_carga", true, false) as Node3D
		carga.position.z += maxf(valor, 0.0) * float(do_corpo.afasta_a_carga.get(nome, 0.0))


static func _tingir(malha: MeshInstance3D, qual: int, cor: String, medidas: Dictionary) -> void:
	var brilho := float(medidas.brilhos[qual])
	if cor != "" and brilho > 0.0:
		var nova := Color(cor).srgb_to_linear()
		malha.set_instance_shader_parameter("cor_%d" % qual, Vector4(nova.r / brilho, nova.g / brilho, nova.b / brilho, 1.0))


static func _material_de(malha: MeshInstance3D) -> ShaderMaterial:
	var imagem := (malha.mesh.surface_get_material(0) as BaseMaterial3D).albedo_texture
	if not _materiais.has(imagem):
		var novo := ShaderMaterial.new()
		novo.shader = SOMBREADOR
		novo.set_shader_parameter("imagem", imagem)
		_materiais[imagem] = novo
	return _materiais[imagem]
