extends Node3D
## Optimización 2 de la GTA S8: los edificios se dibujan juntos, en un solo MultiMesh.
## Cada uno conserva su nodo y sus valores del Inspector; aquí se leen su tamaño y su color.


func _ready() -> void:
	var edificios := get_children()
	var caja := BoxMesh.new()
	caja.size = Vector3.ONE
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.roughness = 0.85
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = caja
	mm.instance_count = edificios.size()
	for i in edificios.size():
		var e = edificios[i]
		mm.set_instance_transform(i, e.transform.scaled_local(Vector3(e.ancho, e.alto, e.fondo)))
		mm.set_instance_color(i, e.color)
		e.visible = false
	var nodo := MultiMeshInstance3D.new()
	nodo.multimesh = mm
	nodo.material_override = material
	add_child(nodo)
