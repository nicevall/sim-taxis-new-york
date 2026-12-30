extends SceneTree
## Capturas de la escena desde varios puntos, y la primera también con el panel.
## Uso: godot --path . --resolution 1280x720 --script herramientas/capturas.gd -- <carpeta de salida>

const VISTAS := [
	[Vector3(0, 1.45, 7.5), Vector3(0, 1.45, 0)],
	[Vector3(-12, 1.6, 5.2), Vector3(20, 3.5, -2)],
	[Vector3(0, 1.45, 7.5), Vector3(-14, 8, -8)],
	[Vector3(14, 1.6, -5.2), Vector3(-10, 4.5, 6)],
]


func _initialize() -> void:
	_tomar.call_deferred()


func _tomar() -> void:
	var escena: Node = load("res://escenas/main.tscn").instantiate()
	root.add_child(escena)
	escena.get_node("HUD").visible = false
	var camara: Camera3D = escena.get_node("OrigenXR/CamaraXR")
	for i in VISTAS.size():
		camara.global_position = VISTAS[i][0]
		camara.look_at(VISTAS[i][1])
		for k in 4:
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0] + "/v%d.png" % i)
		print("VISTA %d: %d llamadas, %d triángulos" % [i, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)])
	camara.global_position = VISTAS[0][0]
	camara.look_at(VISTAS[0][1])
	escena.get_node("HUD").visible = true
	for k in 10:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0] + "/panel.png")
	quit()
