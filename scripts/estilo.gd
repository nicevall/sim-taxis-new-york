extends RefCounted
## Estilo común del letrero y del panel: tipografía Overpass (licencia OFL), negro cálido, blanco y amarillo taxi.

const NEGRO := Color(0.075, 0.07, 0.068)
const GRIS := Color(0.17, 0.16, 0.155)
const BLANCO := Color(0.97, 0.955, 0.93)
const TENUE := Color(0.74, 0.71, 0.67)
const AMARILLO := Color(1.0, 0.77, 0.1)


static func letra(peso: int) -> FontVariation:
	var f := FontVariation.new()
	f.base_font = preload("res://fuentes/Overpass.ttf")
	f.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): peso}
	return f


static func texto(contenido: String, tamano: int, peso: int, color: Color) -> Label:
	var l := Label.new()
	l.text = contenido
	l.add_theme_font_override("font", letra(peso))
	l.add_theme_font_size_override("font_size", tamano)
	l.add_theme_color_override("font_color", color)
	return l


static func caja(color: Color, radio: int, margen_x := 0, margen_y := 0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = color
	s.set_corner_radius_all(radio)
	s.content_margin_left = margen_x
	s.content_margin_right = margen_x
	s.content_margin_top = margen_y
	s.content_margin_bottom = margen_y
	return s


## Tema del panel de la pantalla. El botón presionado de un grupo queda en amarillo.
static func tema() -> Theme:
	var t := Theme.new()
	t.default_font = letra(600)
	t.default_font_size = 20
	t.set_stylebox("normal", "Button", caja(GRIS, 10, 20, 8))
	t.set_stylebox("hover", "Button", caja(GRIS.lightened(0.12), 10, 20, 8))
	t.set_stylebox("pressed", "Button", caja(AMARILLO, 10, 20, 8))
	t.set_stylebox("hover_pressed", "Button", caja(AMARILLO.lightened(0.15), 10, 20, 8))
	t.set_stylebox("disabled", "Button", caja(Color(GRIS, 0.5), 10, 20, 8))
	var foco := caja(Color.TRANSPARENT, 12)
	foco.set_border_width_all(3)
	foco.border_color = BLANCO
	foco.set_expand_margin_all(3)
	t.set_stylebox("focus", "Button", foco)
	t.set_color("font_color", "Button", BLANCO)
	t.set_color("font_hover_color", "Button", BLANCO)
	t.set_color("font_focus_color", "Button", BLANCO)
	t.set_color("font_pressed_color", "Button", NEGRO)
	t.set_color("font_hover_pressed_color", "Button", NEGRO)
	t.set_color("font_disabled_color", "Button", Color(TENUE, 0.55))
	t.set_stylebox("panel", "PanelContainer", caja(Color(NEGRO, 0.9), 16, 14, 12))
	t.set_color("font_color", "Label", BLANCO)
	return t


## Botón principal de la pantalla, siempre en amarillo.
static func principal(b: Button) -> void:
	b.add_theme_stylebox_override("normal", caja(AMARILLO, 10, 20, 8))
	b.add_theme_stylebox_override("hover", caja(AMARILLO.lightened(0.2), 10, 20, 8))
	for c in ["font_color", "font_hover_color", "font_focus_color"]:
		b.add_theme_color_override(c, NEGRO)
