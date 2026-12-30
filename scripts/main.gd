extends Node3D
## Escena principal: una cuadra de Midtown Center (zona 161 de la TLC) en la hora pico de 17:00 a 18:00.
## Controla el tablero (mes y flota), la selección de taxis, el contador de rendimiento y la entrada a RV por WebXR.

const Estilo := preload("res://scripts/estilo.gd")
const FLOTA_MIN := 170
const FLOTA_MAX := 220
const TAXIS_POR_MODELO := 20  # cada taxi de la calle representa unos 20 taxis de la flota

## Viajes por hora en días laborables, de 17:00 a 18:00, en Midtown Center (Avance 1 del grupo, datos TLC 2023).
const VIAJES_POR_HORA := {"octubre": 524, "noviembre": 486}

@onready var camara: XRCamera3D = $OrigenXR/CamaraXR
@onready var origen: XROrigin3D = $OrigenXR
@onready var tablero = $Tablero
@onready var contador: Label = $HUD/Contador
@onready var contador_vr: Label3D = $OrigenXR/CamaraXR/ContadorVR
@onready var mensaje: Label = $HUD/Mensaje
@onready var mensaje_vr: Label3D = $OrigenXR/CamaraXR/MensajeVR
@onready var boton_vr: Button = $HUD/BotonesXR/BotonVR
@onready var boton_ar: Button = $HUD/BotonesXR/BotonAR
@onready var mano_izq: XRController3D = $OrigenXR/ManoIzquierda
@onready var mano_der: XRController3D = $OrigenXR/ManoDerecha
@onready var entorno: WorldEnvironment = $Entorno

var mes := "octubre"
var flota := 200
var en_xr := false
var webxr = null  # WebXRInterface sin tipo: la clase solo existe en la exportación web

var _ms_cuadro := 16.6
var _acumulado := 0.0
var _arrastrando := false
var _distancia_arrastre := 0.0
var _tween_aviso: Tween = null
var _ocultos_en_ar: Array[Node] = []
var _pose_origen: Transform3D
var _pose_camara: Transform3D


func _ready() -> void:
	_pose_origen = origen.transform
	_pose_camara = camara.transform
	var numero := 1
	for taxi in $Taxis.get_children():
		taxi.numero = numero
		numero += 1
	_preparar_panel()
	mano_der.button_pressed.connect(_boton_mano_derecha)
	mano_izq.button_pressed.connect(_boton_mano_izquierda)
	_actualizar_escena()
	_mostrar_elementos_xr(false)
	_configurar_webxr()


## Panel de la pantalla: mes, flota, entrada a RV y, plegado, el rendimiento con su medición.
func _preparar_panel() -> void:
	var tema := Estilo.tema()
	for nodo in $HUD.get_children():
		nodo.theme = tema
	for l in [mensaje_vr, contador_vr]:
		l.font = Estilo.letra(700)
	mensaje.add_theme_stylebox_override("normal", Estilo.caja(Color(Estilo.NEGRO, 0.9), 10, 18, 8))
	Estilo.principal(boton_vr)
	var grupo := ButtonGroup.new()
	for nombre in ["Octubre", "Noviembre"]:
		var b: Button = $HUD/Barra/Fila.get_node(nombre)
		b.button_group = grupo
		b.pressed.connect(_elegir_mes.bind(nombre.to_lower()))
	$HUD/Barra/Fila/Menos10.pressed.connect(_cambiar_flota.bind(-10))
	$HUD/Barra/Fila/Mas10.pressed.connect(_cambiar_flota.bind(10))
	$HUD/Rendimiento.toggled.connect(_ver_rendimiento)
	$HUD/Medicion.visible = false
	get_window().size_changed.connect(_ajustar_escala)
	_ajustar_escala()
	if OS.has_feature("web") and JavaScriptBridge.eval("location.search.includes('medir')", true):
		$HUD/Rendimiento.button_pressed = true


func _ver_rendimiento(abierto: bool) -> void:
	contador.visible = abierto
	$HUD/Medicion.visible = abierto


## En un teléfono el lienzo de 720 de alto se reduce: se agranda el panel para que cada botón mida unos 44 px reales.
func _ajustar_escala() -> void:
	var ventana := get_window()
	var alto := ventana.size.y / maxf(DisplayServer.screen_get_scale(), 1.0)
	var ancho := ventana.size.x / maxf(DisplayServer.screen_get_scale(), 1.0)
	var reduccion := minf(alto / 720.0, ancho / 1280.0)
	ventana.content_scale_factor = clampf(0.85 / reduccion, 1.0, 1.6)


## Los mandos y los letreros pegados a la cámara solo se ven dentro del visor.
func _mostrar_elementos_xr(visible_en_xr: bool) -> void:
	mano_izq.visible = visible_en_xr
	mano_der.visible = visible_en_xr
	contador_vr.visible = visible_en_xr
	mensaje_vr.visible = visible_en_xr


func _process(delta: float) -> void:
	_ms_cuadro = lerpf(_ms_cuadro, delta * 1000.0, 0.15)
	_acumulado += delta
	if _acumulado >= 0.25:
		_acumulado = 0.0
		var texto := "%d fps | %.1f ms por cuadro\n%d llamadas de dibujo | %d triángulos" % [
			Engine.get_frames_per_second(), _ms_cuadro,
			Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
			Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)]
		contador.text = texto
		contador_vr.text = texto


# ------------------------------------------------------------------
# Tablero: mes y flota
# ------------------------------------------------------------------
func _elegir_mes(nuevo: String) -> void:
	mes = nuevo
	_actualizar_escena()
	if en_xr:
		_avisar("Mes: " + mes.capitalize())


func _cambiar_flota(paso: int) -> void:
	flota = clampi(flota + paso, FLOTA_MIN, FLOTA_MAX)
	_actualizar_escena()
	if en_xr:
		_avisar("Flota: %d taxis" % flota)


func _actualizar_escena() -> void:
	var viajes: int = VIAJES_POR_HORA[mes]
	var visibles := clampi(roundi(float(flota) / TAXIS_POR_MODELO), 1, $Taxis.get_child_count())
	var i := 0
	for taxi in $Taxis.get_children():
		taxi.visible = i < visibles
		i += 1
	tablero.mostrar(mes, viajes, flota)
	$HUD/Barra/Fila/Flota.text = "%d taxis" % flota
	$HUD/Barra/Fila/Octubre.set_pressed_no_signal(mes == "octubre")
	$HUD/Barra/Fila/Noviembre.set_pressed_no_signal(mes == "noviembre")
	$HUD/Barra/Fila/Menos10.disabled = flota <= FLOTA_MIN
	$HUD/Barra/Fila/Mas10.disabled = flota >= FLOTA_MAX


# ------------------------------------------------------------------
# PC y celular: arrastrar para mirar, clic o toque para señalar un taxi
# ------------------------------------------------------------------
## El modo medición (scripts/medicion.gd) devuelve la cámara aquí antes de medir.
func volver_a_pose_inicial() -> void:
	_arrastrando = false
	if not en_xr:
		origen.transform = _pose_origen
		camara.transform = _pose_camara


func _unhandled_input(evento: InputEvent) -> void:
	if en_xr or $HUD/Medicion.midiendo:
		return
	if evento is InputEventMouseButton and evento.button_index == MOUSE_BUTTON_LEFT:
		if evento.pressed:
			_arrastrando = true
			_distancia_arrastre = 0.0
		else:
			_arrastrando = false
			if _distancia_arrastre < 8.0:
				_senalar(evento.position)
	elif evento is InputEventMouseMotion and _arrastrando:
		_distancia_arrastre += evento.relative.length()
		origen.rotate_y(-evento.relative.x * 0.004)
		camara.rotation.x = clampf(camara.rotation.x - evento.relative.y * 0.004, -1.2, 1.2)


func _senalar(punto: Vector2) -> void:
	var desde := camara.project_ray_origin(punto)
	var hacia := desde + camara.project_ray_normal(punto) * 100.0
	_seleccionar_con_rayo(desde, hacia)


func _seleccionar_con_rayo(desde: Vector3, hacia: Vector3) -> void:
	var consulta := PhysicsRayQueryParameters3D.create(desde, hacia)
	var choque := get_world_3d().direct_space_state.intersect_ray(consulta)
	if choque.is_empty():
		return
	var taxi = choque.collider.get_parent()
	if taxi.has_method("describir"):
		_avisar(taxi.describir())


# ------------------------------------------------------------------
# Quest: gatillo derecho señala un taxi, A cambia de mes, gatillo izquierdo suma 10 a la flota
# ------------------------------------------------------------------
func _boton_mano_derecha(nombre: String) -> void:
	if nombre == "trigger_click":
		var desde := mano_der.global_position
		_seleccionar_con_rayo(desde, desde - mano_der.global_basis.z * 100.0)
	elif nombre == "ax_button":
		_elegir_mes("noviembre" if mes == "octubre" else "octubre")


func _boton_mano_izquierda(nombre: String) -> void:
	if nombre == "trigger_click":
		_cambiar_flota(10 if flota < FLOTA_MAX else FLOTA_MIN - flota)


func _avisar(texto: String, segundos := 3.0) -> void:
	if _tween_aviso != null and _tween_aviso.is_valid():
		_tween_aviso.kill()
	mensaje.text = texto
	mensaje_vr.text = texto
	mensaje.modulate.a = 1.0
	mensaje_vr.modulate.a = 1.0
	_tween_aviso = create_tween()
	_tween_aviso.tween_interval(segundos)
	_tween_aviso.tween_property(mensaje, "modulate:a", 0.0, 0.6)
	_tween_aviso.parallel().tween_property(mensaje_vr, "modulate:a", 0.0, 0.6)


# ------------------------------------------------------------------
# WebXR: solo existe cuando la escena corre en un navegador (exportación web)
# ------------------------------------------------------------------
func _configurar_webxr() -> void:
	boton_vr.visible = false
	boton_ar.visible = false
	webxr = XRServer.find_interface("WebXR")
	if webxr == null:
		_avisar("Modo ventana: la RV se abre desde la versión web en un navegador con WebXR.", 6.0)
		return
	webxr.session_supported.connect(_al_consultar_soporte)
	webxr.session_started.connect(_al_iniciar_sesion)
	webxr.session_ended.connect(_al_terminar_sesion)
	webxr.session_failed.connect(func(motivo: String) -> void: _avisar("No se pudo entrar en RV: " + motivo, 6.0))
	boton_vr.pressed.connect(_entrar.bind("immersive-vr"))
	boton_ar.pressed.connect(_entrar.bind("immersive-ar"))
	webxr.is_session_supported("immersive-vr")
	webxr.is_session_supported("immersive-ar")


func _al_consultar_soporte(modo: String, soportado: bool) -> void:
	if modo == "immersive-vr":
		boton_vr.visible = soportado
		if not soportado:
			_avisar("Este navegador no ofrece RV inmersiva: la escena sigue en modo ventana.", 6.0)
	elif modo == "immersive-ar":
		boton_ar.visible = soportado


func _entrar(modo: String) -> void:
	# El navegador solo abre una sesión inmersiva tras un gesto del usuario: por eso se entra con un botón.
	webxr.session_mode = modo
	webxr.requested_reference_space_types = "local-floor, local"
	webxr.required_features = ""
	webxr.optional_features = "local-floor"
	if not webxr.initialize():
		_avisar("El navegador no permitió iniciar " + modo, 6.0)


func _al_iniciar_sesion() -> void:
	get_viewport().use_xr = true
	en_xr = true
	origen.rotation = Vector3.ZERO
	camara.rotation = Vector3.ZERO
	$HUD.visible = false
	_mostrar_elementos_xr(true)
	if webxr.session_mode == "immersive-ar":
		# Realidad mixta en el Quest 3: fondo transparente para ver el aula real.
		get_viewport().transparent_bg = true
		entorno.environment.background_mode = Environment.BG_CLEAR_COLOR
		RenderingServer.set_default_clear_color(Color(0, 0, 0, 0))
		_ocultos_en_ar = get_tree().get_nodes_in_group("oculto_en_ar")
		for n in _ocultos_en_ar:
			n.visible = false
	_avisar("Quest: gatillo derecho señala un taxi, A cambia de mes\nCelular: mueve el equipo despacio para mirar", 5.0)


func _al_terminar_sesion() -> void:
	get_viewport().use_xr = false
	get_viewport().transparent_bg = false
	en_xr = false
	entorno.environment.background_mode = Environment.BG_SKY
	for n in _ocultos_en_ar:
		n.visible = true
	_ocultos_en_ar.clear()
	$HUD.visible = true
	_mostrar_elementos_xr(false)
	camara.position = Vector3(0, 1.2, 0)
