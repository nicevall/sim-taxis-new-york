extends MeshInstance3D
## Letrero montado en la fachada. Se dibuja una vez en una textura y solo se repite cuando cambia un dato,
## así que en cada cuadro cuesta una sola llamada de dibujo.

const Estilo := preload("res://scripts/estilo.gd")
const PIXELES := Vector2i(1536, 512)

var _vista: SubViewport
var _fecha: Label
var _cifras: Array[Label] = []
var _material := StandardMaterial3D.new()
var _pendiente := false


func _ready() -> void:
	_vista = SubViewport.new()
	_vista.size = PIXELES
	_vista.disable_3d = true
	_vista.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_vista)
	var fondo := PanelContainer.new()
	fondo.size = PIXELES
	fondo.add_theme_stylebox_override("panel", Estilo.caja(Estilo.NEGRO, 0))
	_vista.add_child(fondo)
	var columna := VBoxContainer.new()
	columna.add_theme_constant_override("separation", 0)
	fondo.add_child(columna)
	# Franja de cuadros de los taxis de Nueva York.
	var franja := Control.new()
	franja.custom_minimum_size.y = 48
	franja.draw.connect(_dibujar_franja.bind(franja))
	columna.add_child(franja)
	var margen := MarginContainer.new()
	margen.size_flags_vertical = Control.SIZE_EXPAND_FILL
	for lado in ["left", "right"]:
		margen.add_theme_constant_override("margin_" + lado, 64)
	margen.add_theme_constant_override("margin_top", 22)
	margen.add_theme_constant_override("margin_bottom", 10)
	columna.add_child(margen)
	var filas := VBoxContainer.new()
	margen.add_child(filas)
	var cabecera := HBoxContainer.new()
	filas.add_child(cabecera)
	var titulo := Estilo.texto("Midtown Center", 100, 800, Estilo.BLANCO)
	titulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cabecera.add_child(titulo)
	_fecha = Estilo.texto("", 52, 600, Estilo.TENUE)
	_fecha.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_fecha.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	cabecera.add_child(_fecha)
	var datos := HBoxContainer.new()
	datos.size_flags_vertical = Control.SIZE_EXPAND_FILL
	filas.add_child(datos)
	for rotulo in ["viajes por hora", "taxis en la flota", "viajes por taxi"]:
		var bloque := VBoxContainer.new()
		bloque.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bloque.alignment = BoxContainer.ALIGNMENT_CENTER
		bloque.add_theme_constant_override("separation", -26)
		var cifra := Estilo.texto("", 156, 800, Estilo.AMARILLO)
		bloque.add_child(cifra)
		bloque.add_child(Estilo.texto(rotulo, 54, 600, Estilo.BLANCO))
		datos.add_child(bloque)
		_cifras.append(cifra)
	_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_material.texture_repeat = false
	_material.disable_fog = true
	material_override = _material


func _dibujar_franja(c: Control) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Estilo.AMARILLO)
	var lado := c.size.y / 2.0
	for i in int(c.size.x / lado) + 1:
		c.draw_rect(Rect2(i * lado, lado * (i % 2), lado, lado), Estilo.NEGRO)


func mostrar(mes: String, viajes: int, flota: int) -> void:
	_fecha.text = "%s 2023\n17:00 a 18:00" % mes.capitalize()
	_cifras[0].text = str(viajes)
	_cifras[1].text = str(flota)
	_cifras[2].text = ("%.2f" % (float(viajes) / flota)).replace(".", ",")
	if not _pendiente:
		_pendiente = true
		_publicar()


## Copia el dibujo a una textura con mipmaps: sin ellos las letras tiemblan de lejos, sobre todo en el visor.
func _publicar() -> void:
	await get_tree().process_frame
	_pendiente = false
	_vista.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	var imagen := _vista.get_texture().get_image()
	imagen.generate_mipmaps()
	_material.albedo_texture = ImageTexture.create_from_image(imagen)
