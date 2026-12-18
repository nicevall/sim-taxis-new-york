extends Node3D
## Taxi amarillo reutilizable (escenas/taxi.tscn). Se instancia una vez por taxi en la cuadra.
## El letrero del techo encendido indica taxi libre; apagado, taxi ocupado.

@export var numero := 1
@export var libre := true:
	set(valor):
		libre = valor
		_pintar_letrero()

var _material_letrero := StandardMaterial3D.new()


func _ready() -> void:
	# Cada instancia lleva su propio material para que encender un letrero no encienda todos.
	_material_letrero.albedo_color = Color(1.0, 0.95, 0.75)
	$Letrero.material_override = _material_letrero
	_pintar_letrero()


func _pintar_letrero() -> void:
	if not is_node_ready():
		return
	_material_letrero.emission_enabled = libre
	_material_letrero.emission = Color(1.0, 0.85, 0.3)
	_material_letrero.emission_energy_multiplier = 2.0
	_material_letrero.albedo_color = Color(1.0, 0.95, 0.75) if libre else Color(0.25, 0.25, 0.25)


func describir() -> String:
	return "Taxi %02d: %s" % [numero, "libre (letrero encendido)" if libre else "ocupado (letrero apagado)"]
