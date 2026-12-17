extends "res://testes/base.gd"


func testar() -> void:
	await _banco()
	await _poco()
	await _dois_botoes()


func _frente(banco: Node3D, distancia: float, lado := -0.42) -> Vector3:
	return banco.global_position + banco.global_basis.z * distancia + banco.global_basis.x * lado


func _banco() -> void:
	var banco := objeto("banco")
	var lugar1: Assento = banco.get_node("Assento1")
	var lugar2: Assento = banco.get_node("Assento2")
	var outra := pessoa(2)
	await por(jogador, _frente(banco, 0.75), banco.global_position)
	var dica: Label3D = controle.get_node("DicaUsar")
	conferir("mostra F Sentar", dica.visible and dica.text == "F  Sentar", dica.text)
	await teclar(KEY_F)
	await esperar(0.8)
	conferir("senta", lugar1.ocupante == jogador and animacao(jogador) == "sentado")
	await por(outra, _frente(banco, 0.75, 0.42), banco.global_position)
	outra.usar()
	await esperar(0.8)
	conferir("cabem dois", lugar2.ocupante == outra)
	var terceira := pessoa(3)
	await por(terceira, _frente(banco, 1.3, 0.0), banco.global_position)
	terceira.usar()
	await esperar(0.6)
	conferir("três não cabem", terceira.ocupacao.posto == null)
	await por(terceira, Vector3(10, 0, 10))
	await teclar(KEY_F)
	await esperar(0.7)
	conferir("levanta com F", lugar1.ocupante == null and jogador.is_on_floor())
	await teclar(KEY_F)
	await esperar(0.8)
	await segurar(KEY_W)
	await esperar(0.5)
	await soltar(KEY_W)
	conferir("levanta andando", lugar1.ocupante == null)
	await por(outra, Vector3(12, 0, 12))
	await por(jogador, _frente(banco, -0.85), banco.global_position)
	conferir("não senta por trás", not dica.visible)
	teclado(false)
	await por(jogador, _frente(banco, 0.55, 0.0), banco.global_position)
	jogador.direcao = -banco.global_basis.z
	await esperar(0.2)
	jogador.pular()
	await esperar(0.8)
	jogador.direcao = Vector3.ZERO
	await esperar(0.4)
	conferir("o pulo sobe no assento", absf(jogador.global_position.y - 0.44) < 0.03, jogador.global_position)
	teclado(true)
	await por(jogador, _frente(banco, 0.75), banco.global_position)
	jogador.usar()
	await esperar(0.6)
	mundo.retirar(banco)
	await esperar(0.2)
	conferir("apagar o banco libera a pessoa", jogador.ocupacao.posto == null)
	mundo.adicionar(banco)


func _poco() -> void:
	var poco := objeto("poco")
	var balde := objeto("balde") as Balde
	await por_objeto(balde, Vector3(6, 0, 0))
	await por(jogador, poco.global_position + Vector3(0.2, 0, 1.25), poco.global_position)
	await teclar(KEY_F)
	conferir("sem balde, avisa", jogador.fala.visible and jogador.fala.text == "Preciso de um balde", jogador.fala.text)
	await por_objeto(balde, Vector3(1.1, 0, 1.5))
	await por(jogador, Vector3(0.5, 0, 1.15), balde.global_position)
	await teclar(KEY_E)
	await esperar(0.5)
	jogador.olhar_para(poco.global_position)
	await esperar(0.5)
	await teclar(KEY_F)
	conferir("enche o balde", balde.cheio and balde.agua.visible and jogador.carregador.item == balde)
	await teclar(KEY_F)
	conferir("cheio, F não solta", jogador.carregador.item == balde)
	await teclar(KEY_E)
	await esperar(1.0)
	conferir("E sempre solta", jogador.carregador.item == null)


func _dois_botoes() -> void:
	var banco := objeto("banco")
	var balde := objeto("balde") as Carregavel
	await por(jogador, Vector3(8, 0, 8))
	await por_objeto(balde, _frente(banco, 0.5, -0.1))
	await por(jogador, _frente(banco, 0.95), banco.global_position)
	conferir("dois textos juntos", controle.get_node("DicaUsar").visible and controle.get_node("DicaPegar").visible)
	await teclar(KEY_F)
	await esperar(0.7)
	conferir("F senta e não pega", jogador.ocupacao.posto != null and jogador.carregador.item == null)
	await teclar(KEY_F)
	await esperar(0.7)
	await por(jogador, _frente(banco, 0.95), banco.global_position)
	await teclar(KEY_E)
	await esperar(0.6)
	conferir("E pega e não senta", jogador.ocupacao.posto == null and jogador.carregador.item == balde)
