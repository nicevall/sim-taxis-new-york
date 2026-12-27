extends Node3D
## Optimización 1 de la GTA S8: dibuja las piezas repetidas de los taxis con MultiMesh.
## Cada taxi conserva su nodo, su colisión y su estado; solo deja de dibujarse por separado.
## Son cinco grupos: carrocería, cabina, rueda, letrero encendido y letrero apagado.

const PIEZAS := {
	"carroceria": ["Carroceria"],
	"cabina": ["Cabina"],
	"rueda": ["RuedaDI", "RuedaDD", "RuedaTI", "RuedaTD"],
}

var _grupos := {}
var _pendiente := false


func _ready() -> void:
	var modelo: Node3D = get_child(0)
	for grupo in PIEZAS:
		var pieza: MeshInstance3D = modelo.get_node(PIEZAS[grupo][0])
		_crear_grupo(grupo, pieza.mesh, pieza.get_active_material(0))
	var letrero: MeshInstance3D = modelo.get_node("Letrero")
	_crear_grupo("libre", letrero.mesh, modelo.material_letrero(true))
	_crear_grupo("ocupado", letrero.mesh, modelo.material_letrero(false))
	for taxi in get_children():
		for hijo in taxi.get_children():
			if hijo is MeshInstance3D:
				hijo.visible = false
		taxi.visibility_changed.connect(_pedir_cambio)
		taxi.estado_cambiado.connect(_pedir_cambio)
	_reconstruir()


func _crear_grupo(nombre: String, malla: Mesh, material: Material) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = malla
	mm.instance_count = get_child_count() * (4 if nombre == "rueda" else 1)
	var nodo := MultiMeshInstance3D.new()
	nodo.multimesh = mm
	nodo.material_override = material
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
		for grupo in PIEZAS:
			for nombre in PIEZAS[grupo]:
				_poner(grupo, usados, taxi, nombre)
		_poner("libre" if taxi.libre else "ocupado", usados, taxi, "Letrero")
	for grupo in _grupos:
		_grupos[grupo].multimesh.visible_instance_count = usados[grupo]
		_grupos[grupo].visible = usados[grupo] > 0


func _poner(grupo: String, usados: Dictionary, taxi: Node3D, pieza: String) -> void:
	_grupos[grupo].multimesh.set_instance_transform(usados[grupo], taxi.transform * taxi.get_node(pieza).transform)
	usados[grupo] += 1
