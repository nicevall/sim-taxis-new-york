@tool
extends MeshInstance3D
## Edificio reutilizable (escenas/edificio.tscn): una caja cuyo alto, ancho, fondo y color
## se cambian en el Inspector de cada instancia.

@export var alto := 20.0:
	set(v):
		alto = v
		_construir()
@export var ancho := 8.0:
	set(v):
		ancho = v
		_construir()
@export var fondo := 8.0:
	set(v):
		fondo = v
		_construir()
@export var color := Color(0.55, 0.5, 0.45):
	set(v):
		color = v
		_construir()


func _ready() -> void:
	_construir()


func _construir() -> void:
	var caja := BoxMesh.new()
	caja.size = Vector3(ancho, alto, fondo)
	mesh = caja
	position.y = alto / 2.0
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.85
	material_override = material
