extends Node3D
## Dibuja todos los taxis con MultiMesh (optimización 1 de la GTA S8), ahora con el modelo de Quaternius (CC0).
## Cada taxi conserva su nodo, su colisión y su estado; solo deja de dibujarse por separado.
## Son cuatro grupos: taxi completo, sombra de contacto, letrero encendido y letrero apagado.

const Cuadra := preload("res://scripts/cuadra.gd")
const LETRERO := Transform3D(Basis.IDENTITY, Vector3(0.074, 1.4, 0))
const SOMBRA := Transform3D(Basis.IDENTITY, Vector3(0, 0.02, 0))

var _grupos := {}
var _pendiente := false


func _ready() -> void:
	var modelo = get_child(0)
	var pintura := ShaderMaterial.new()
	pintura.shader = preload("res://materiales/taxi.gdshader")
	_crear_grupo("taxi", Cuadra.malla_de("res://modelos/cuadra/taxi.glb"), pintura)
	var plano := PlaneMesh.new()
	plano.size = Vector2(5.8, 3.1)
	var mancha := ShaderMaterial.new()
	mancha.shader = preload("res://materiales/sombra.gdshader")
	_crear_grupo("sombra", plano, mancha)
	var letrero := BoxMesh.new()
	letrero.size = Vector3(0.26, 0.13, 0.42)
	_crear_grupo("libre", letrero, modelo.material_letrero(true))
	_crear_grupo("ocupado", letrero, modelo.material_letrero(false))
	for taxi in get_children():
		taxi.visibility_changed.connect(_pedir_cambio)
		taxi.estado_cambiado.connect(_pedir_cambio)
	_reconstruir()


func _crear_grupo(nombre: String, malla: Mesh, material: Material) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = malla
	mm.instance_count = get_child_count()
	var nodo := MultiMeshInstance3D.new()
	nodo.multimesh = mm
	nodo.material_override = material
	nodo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Interno: main.gd recorre get_children() y ahí solo debe encontrar taxis.
	add_child(nodo, false, Node.INTERNAL_MODE_BACK)
	_grupos[nombre] = nodo


## Varios taxis pueden cambiar en el mismo cuadro: se reconstruye una sola vez.
func _pedir_cambio() -> void:
	if not _pendiente:
		_pendiente = true
		_reconstruir.call_deferred()


func _reconstruir() -> void:
	_pendiente = false
	var usados := {}
	for grupo in _grupos:
		usados[grupo] = 0
	for taxi in get_children():
		if not taxi.visible:
			continue
		_poner("taxi", usados, taxi.transform)
		_poner("sombra", usados, taxi.transform * SOMBRA)
		_poner("libre" if taxi.libre else "ocupado", usados, taxi.transform * LETRERO)
	for grupo in _grupos:
		_grupos[grupo].multimesh.visible_instance_count = usados[grupo]
		_grupos[grupo].visible = usados[grupo] > 0


func _poner(grupo: String, usados: Dictionary, donde: Transform3D) -> void:
	_grupos[grupo].multimesh.set_instance_transform(usados[grupo], donde)
	usados[grupo] += 1
