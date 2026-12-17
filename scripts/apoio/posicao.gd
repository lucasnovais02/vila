class_name Posicao
## Transforma posição e giro em uma lista de números, e de volta, para guardar em arquivo.


static func para_lista(lugar: Transform3D) -> Array:
	var giro := lugar.basis.get_rotation_quaternion()
	return [lugar.origin.x, lugar.origin.y, lugar.origin.z, giro.x, giro.y, giro.z, giro.w] \
			.map(func(numero: float) -> float: return snappedf(numero, 0.0001))


static func de_lista(numeros: Array) -> Transform3D:
	var giro := Quaternion(numeros[3], numeros[4], numeros[5], numeros[6]).normalized()
	return Transform3D(Basis(giro), Vector3(numeros[0], numeros[1], numeros[2]))
