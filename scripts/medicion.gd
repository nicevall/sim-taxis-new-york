extends Control
## Modo medición de la GTA S8: aplica el mismo protocolo en cada dispositivo.
## MEDIR devuelve la cámara a su pose inicial, espera 30 s de calentamiento y toma 5 réplicas de 30 s.
## Las pruebas de diagnóstico (escala 0,5 y sin taxis) se activan con sus botones antes de MEDIR.
## Al terminar se ve la tabla en pantalla y se descarga un CSV (en la web) o se guarda en user:// (en el editor).

## Versión de la escena que se mide: base, opt1 u opt2. Cambia con cada commit de optimización.
const VERSION := "cuadra_b"
const CALENTAMIENTO_S := 30.0
const REPLICA_S := 30.0
const REPLICAS := 5

var midiendo := false

var _main: Node3D
var _escala_baja := false
var _sin_taxis := false
var _fase := ""  # "", "calentamiento" o "replica"
var _replica := 0
var _inicio_fase_us := 0
var _cuadros := 0
var _suma_llamadas := 0.0
var _suma_triangulos := 0.0
var _suma_logica := 0.0
var _logica_ms := 0.0
var _inicio_logica_us := 0
var _suma_fisica := 0.0
var _peor_ms := 0.0
var _ultimo_us := 0
var _filas: Array[String] = []
var _duracion_calentamiento := CALENTAMIENTO_S
var _duracion_replica := REPLICA_S

var _boton_medir: Button
var _boton_escala: Button
var _boton_taxis: Button
var _boton_csv: Button
var _estado: Label
var _tabla: Label


func _ready() -> void:
	# Entre estas dos señales corren todos los _process de la escena, antes de dibujar.
	get_tree().process_frame.connect(_empieza_logica)
	RenderingServer.frame_pre_draw.connect(_termina_logica)
	_main = get_parent().get_parent()
	if "--rapido" in OS.get_cmdline_user_args():
		# Solo para comprobar el script: 2 s por fase en lugar de 30.
		_duracion_calentamiento = 2.0
		_duracion_replica = 2.0
	if OS.has_feature("editor"):
		# El protocolo pide medir la PC en el editor con el V-Sync desactivado.
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	_construir_panel()
	# Pruebas de diagnóstico desde la línea de comandos, con el mismo protocolo.
	if "--escala" in OS.get_cmdline_user_args():
		_alternar_escala()
	if "--sin-taxis" in OS.get_cmdline_user_args():
		_alternar_taxis.call_deferred()
	var pedido_web: bool = OS.has_feature("web") and JavaScriptBridge.eval("location.search.includes('medir')", true)
	if pedido_web or "--medir" in OS.get_cmdline_user_args():
		_empezar.call_deferred()


func _empieza_logica() -> void:
	_inicio_logica_us = Time.get_ticks_usec()


func _termina_logica() -> void:
	_logica_ms = (Time.get_ticks_usec() - _inicio_logica_us) / 1000.0


func _construir_panel() -> void:
	set_anchors_preset(Control.PRESET_TOP_RIGHT)
	# Con position el panel quedaba a la izquierda de la pantalla: los offsets sí parten del borde derecho.
	offset_left = -292.0
	offset_right = -12.0
	offset_top = 72.0
	offset_bottom = 72.0
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 6)
	caja.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(caja)
	_boton_medir = _boton(caja, "MEDIR (%s)" % VERSION, _empezar)
	_boton_escala = _boton(caja, "", _alternar_escala)
	_boton_taxis = _boton(caja, "", _alternar_taxis)
	_boton_csv = _boton(caja, "DESCARGAR CSV", _descargar)
	_boton_csv.disabled = true
	_estado = _etiqueta(caja, 16)
	_tabla = _etiqueta(caja, 13)
	_pintar_botones()


func _boton(padre: Node, texto: String, accion: Callable) -> Button:
	var b := Button.new()
	b.text = texto
	b.custom_minimum_size = Vector2(280, 40)
	b.pressed.connect(accion)
	padre.add_child(b)
	return b


func _etiqueta(padre: Node, tamano: int) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", tamano)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 5)
	l.custom_minimum_size = Vector2(280, 0)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	padre.add_child(l)
	return l


func condicion() -> String:
	var partes: Array[String] = []
	if _escala_baja:
		partes.append("escala_0.5")
	if _sin_taxis:
		partes.append("sin_taxis")
	return "linea_base" if partes.is_empty() else "+".join(partes)


func _pintar_botones() -> void:
	_boton_escala.text = "ESCALA 0,5: %s" % ("SÍ" if _escala_baja else "NO")
	_boton_taxis.text = "OCULTAR TAXIS: %s" % ("SÍ" if _sin_taxis else "NO")
	_boton_escala.disabled = midiendo
	_boton_taxis.disabled = midiendo
	_boton_medir.disabled = midiendo


func _alternar_escala() -> void:
	_escala_baja = not _escala_baja
	get_viewport().scaling_3d_scale = 0.5 if _escala_baja else 1.0
	_pintar_botones()


func _alternar_taxis() -> void:
	_sin_taxis = not _sin_taxis
	_main.get_node("Taxis").visible = not _sin_taxis
	_pintar_botones()


func _empezar() -> void:
	if midiendo:
		return
	midiendo = true
	_main.volver_a_pose_inicial()
	_fase = "calentamiento"
	_replica = 0
	_inicio_fase_us = Time.get_ticks_usec()
	_ultimo_us = _inicio_fase_us
	_pintar_botones()


func _process(_delta: float) -> void:
	if not midiendo:
		return
	var ahora := Time.get_ticks_usec()
	var transcurrido := (ahora - _inicio_fase_us) / 1e6
	if _fase == "calentamiento":
		_estado.text = "Calentamiento (%s): %d s. No toques la pantalla." % [condicion(), ceili(_duracion_calentamiento - transcurrido)]
		if transcurrido >= _duracion_calentamiento:
			_nueva_replica(ahora)
		return
	# Réplica en curso: cada cuadro suma su duración y lo que dibujó.
	var ms := (ahora - _ultimo_us) / 1000.0
	_ultimo_us = ahora
	_cuadros += 1
	_peor_ms = maxf(_peor_ms, ms)
	_suma_llamadas += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
	_suma_triangulos += Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
	# Prueba 3: la lógica se cronometra; la física es el monitor de Godot, que guarda el peor paso reciente.
	_suma_logica += _logica_ms
	_suma_fisica += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0
	_estado.text = "Réplica %d de %d (%s): %d s" % [_replica, REPLICAS, condicion(), ceili(_duracion_replica - transcurrido)]
	if transcurrido >= _duracion_replica:
		_cerrar_replica(transcurrido)
		if _replica < REPLICAS:
			_nueva_replica(Time.get_ticks_usec())
		else:
			_terminar()


func _nueva_replica(ahora: int) -> void:
	_fase = "replica"
	_replica += 1
	_inicio_fase_us = ahora
	_ultimo_us = ahora
	_cuadros = 0
	_peor_ms = 0.0
	_suma_llamadas = 0.0
	_suma_triangulos = 0.0
	_suma_logica = 0.0
	_suma_fisica = 0.0
	if _main.en_xr:
		# Dentro del visor el HUD no se ve: el aviso sale en el letrero pegado a la cámara.
		_main._avisar("Réplica %d de %d: quédate quieto" % [_replica, REPLICAS], 4.0)


func _cerrar_replica(segundos: float) -> void:
	var n := maxi(_cuadros, 1)
	var fps := _cuadros / segundos
	var ms := segundos * 1000.0 / n
	var fila := "%s,%s,%d,%.2f,%d,%.2f,%.3f,%.2f,%.1f,%.0f,%s,%s,%dx%d,%s,%.3f,%.3f" % [
		VERSION, condicion(), _replica, segundos, _cuadros, fps, ms, _peor_ms,
		_suma_llamadas / n, _suma_triangulos / n, OS.get_name(), _navegador(),
		get_viewport().get_visible_rect().size.x, get_viewport().get_visible_rect().size.y,
		Time.get_datetime_string_from_system(), _suma_logica / n, _suma_fisica / n]
	_filas.append(fila)
	print("MEDICION ", fila)


func _terminar() -> void:
	midiendo = false
	_fase = ""
	_estado.text = "Listo: %s. Toma la captura y descarga el CSV." % condicion()
	var lineas: Array[String] = ["cond | rep | fps | ms | llamadas | triang"]
	for fila in _filas:
		var c := fila.split(",")
		lineas.append("%s | %s | %s | %s | %s | %s" % [c[1], c[2], c[5], c[6], c[8], c[9]])
	_tabla.text = "\n".join(lineas)
	_boton_csv.disabled = false
	_pintar_botones()
	if _main.en_xr:
		_main._avisar("Medición lista. Sal de la RV y toca DESCARGAR CSV.", 10.0)
	if not OS.has_feature("web"):
		_guardar_local()
		if "--medir" in OS.get_cmdline_user_args():
			get_tree().quit()


func _csv() -> String:
	var cabecera := "version,condicion,replica,segundos,cuadros,fps_medio,ms_medio,ms_peor,llamadas_dibujo,triangulos,sistema,navegador,ventana_px,fecha_hora,logica_ms,fisica_ms"
	return cabecera + "\n" + "\n".join(_filas) + "\n"


func _nombre_csv() -> String:
	return "medicion_%s_%s.csv" % [VERSION, Time.get_datetime_string_from_system().replace(":", "-")]


func _descargar() -> void:
	if OS.has_feature("web"):
		JavaScriptBridge.download_buffer(_csv().to_utf8_buffer(), _nombre_csv(), "text/csv")
	else:
		_guardar_local()


func _guardar_local() -> void:
	var ruta := "user://" + _nombre_csv()
	var f := FileAccess.open(ruta, FileAccess.WRITE)
	f.store_string(_csv())
	f.close()
	_estado.text += "\nCSV en " + ProjectSettings.globalize_path(ruta)


func _navegador() -> String:
	if not OS.has_feature("web"):
		return "editor" if OS.has_feature("editor") else "nativo"
	var ua = JavaScriptBridge.eval("navigator.userAgent", true)
	# Las comas romperían el CSV.
	return str(ua).replace(",", ";")
