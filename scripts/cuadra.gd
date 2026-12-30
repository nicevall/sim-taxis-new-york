extends Node3D
## Arma la cuadra con los edificios horneados: cada uno es una malla con una sola textura, sin luces en tiempo real.
## Modelos de Quaternius (CC0), simplificados y horneados con herramientas/hornear_edificio.py.

const CARPETA := "res://modelos/cuadra/"
## [modelo, x, tinte]. Las posiciones son las mismas que en herramientas/hornear_calle.py.
const FILA := [
	["building_large_2", -48.2, Color(0.92, 0.95, 1.0)],
	["building_medium_2_001", -30.3, Color(1.0, 0.94, 0.86)],
	["building_small_1", -16.55, Color(1.0, 1.0, 1.0)],
	["building_large_2", 0.0, Color(1.0, 1.0, 1.0)],
	["building_medium_2_001", 17.85, Color(1.0, 1.0, 1.0)],
	["building_small_1", 31.6, Color(0.9, 0.92, 0.95)],
	["building_large_2", 48.2, Color(0.95, 0.9, 0.86)],
]
const Z_NORTE := -8.0
const Z_SUR := 8.6

var _mallas := {}


func _ready() -> void:
	for dato in FILA:
		_poner(dato[0] + "_norte", Vector3(dato[1], 0, Z_NORTE), 0.0, dato[2])
		_poner(dato[0] + "_sur", Vector3(dato[1], 0, Z_SUR), PI, dato[2])
	_poner_fondo()


## Torres lejanas en un solo MultiMesh: continúan la calle a los dos lados y asoman sobre los techos.
func _poner_fondo() -> void:
	var azar := RandomNumberGenerator.new()
	azar.seed = 161
	var torres: Array[Transform3D] = []
	for lado in [-1.0, 1.0]:
		for i in 6:
			for x in [-68.0 - 17.0 * i, 68.0 + 17.0 * i]:
				var alto := azar.randf_range(22.0, 60.0)
				torres.append(Transform3D(Basis.from_scale(Vector3(16.0, alto, 14.0)), Vector3(x, alto / 2.0, lado * 15.3)))
		for i in 6:
			var alto := azar.randf_range(48.0, 95.0)
			torres.append(Transform3D(Basis.from_scale(Vector3(15.0, alto, 14.0)), Vector3(-55.0 + 22.0 * i, alto / 2.0, lado * 46.0)))
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = BoxMesh.new()
	mm.instance_count = torres.size()
	for i in torres.size():
		mm.set_instance_transform(i, torres[i])
	var material := ShaderMaterial.new()
	material.shader = preload("res://materiales/torres.gdshader")
	var nodo := MultiMeshInstance3D.new()
	nodo.multimesh = mm
	nodo.material_override = material
	nodo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(nodo)


func _poner(nombre: String, donde: Vector3, giro: float, tinte: Color) -> void:
	if not _mallas.has(nombre):
		_mallas[nombre] = malla_de(CARPETA + nombre + ".glb")
	var material := ShaderMaterial.new()
	material.shader = preload("res://materiales/horneado.gdshader")
	material.set_shader_parameter("horneado", load(CARPETA + nombre + ".png"))
	material.set_shader_parameter("tinte", tinte)
	var nodo := MeshInstance3D.new()
	nodo.mesh = _mallas[nombre]
	nodo.material_override = material
	nodo.position = donde
	nodo.rotation.y = giro
	nodo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(nodo)


## Malla de un .glb importado, sin instanciar su escena en el árbol.
static func malla_de(ruta: String) -> Mesh:
	var escena: Node = load(ruta).instantiate()
	var malla: Mesh = escena.find_children("*", "MeshInstance3D", true, false)[0].mesh
	escena.free()
	return malla
