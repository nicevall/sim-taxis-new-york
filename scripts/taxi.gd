extends Node3D
## Taxi amarillo reutilizable (escenas/taxi.tscn). Se instancia una vez por taxi en la cuadra.
## El letrero del techo encendido indica taxi libre; apagado, taxi ocupado.
## Sus piezas las dibuja scripts/flota.gd con MultiMesh.

signal estado_cambiado

@export var numero := 1
@export var libre := true:
	set(valor):
		libre = valor
		estado_cambiado.emit()


func material_letrero(encendido: bool) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(1.0, 0.95, 0.75) if encendido else Color(0.25, 0.25, 0.25)
	material.emission_enabled = encendido
	material.emission = Color(1.0, 0.85, 0.3)
	material.emission_energy_multiplier = 2.0
	return material


func describir() -> String:
	return "Taxi %02d: %s" % [numero, "libre (letrero encendido)" if libre else "ocupado (letrero apagado)"]
