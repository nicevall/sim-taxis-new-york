"""Une el taxi de Quaternius (CC0) en una sola malla con color por vértice y hornea la luz del suelo.
Uso: blender -b --factory-startup -P hornear_calle.py -- <Taxi.fbx> <carpeta de salida> [taxi|suelo]"""
import math, sys, bpy, bmesh
import numpy as np
from mathutils import Matrix, Vector

fbx, salida, que = sys.argv[sys.argv.index("--") + 1:]
bpy.ops.wm.read_factory_settings(use_empty=True)
esc = bpy.context.scene

# Posición de cada edificio: (modelo, x). La misma lista está en scripts/cuadra.gd.
NORTE = [("building_large_2", -48.2), ("building_medium_2_001", -30.3), ("building_small_1", -16.55), ("building_large_2", 0.0),
         ("building_medium_2_001", 17.85), ("building_small_1", 31.6), ("building_large_2", 48.2)]


def taxi():
    bpy.ops.import_scene.fbx(filepath=fbx)
    piezas = [o for o in bpy.data.objects if o.type == "MESH"]
    bpy.context.view_layer.update()
    delante = next(o for o in piezas if "FrontLeft" in o.name).matrix_world.translation.y
    atras = next(o for o in piezas if "BackWheels" in o.name).matrix_world.translation.y
    giro = Matrix.Rotation(math.radians(-90 if delante > atras else 90), 4, "Z")
    rugoso = {"Yellow": 0.28, "Windows": 0.08, "Black": 0.6, "Grey": 0.35, "Headlights": 0.2, "TailLights": 0.25}
    color = {"Yellow": (0.88, 0.60, 0.015), "Windows": (0.02, 0.025, 0.03), "Headlights": (0.9, 0.8, 0.6)}
    bm = bmesh.new(); capa = bm.loops.layers.float_color.new("Color")
    for o in piezas:
        m = o.data.copy(); m.transform(Matrix.Scale(1.12, 4) @ giro @ o.matrix_world)
        n = len(bm.faces); bm.from_mesh(m); bm.faces.ensure_lookup_table()
        for f in bm.faces[n:]:
            mt = o.data.materials[f.material_index]
            c = color.get(mt.name, tuple(mt.diffuse_color[:3]))
            for l in f.loops: l[capa] = (*c, rugoso.get(mt.name, 0.5))
    # Partes sueltas altas: ahí está el letrero del techo.
    vistas = set()
    for v in bm.verts:
        if v in vistas: continue
        pila, isla = [v], set()
        while pila:
            w = pila.pop()
            if w in isla: continue
            isla.add(w); pila += [e.other_vert(w) for e in w.link_edges]
        vistas |= isla
        zs = [w.co.z for w in isla]
        if min(zs) > 1.2: print("ISLA", len(isla), [round(f([w.co[i] for w in isla]), 3) for i in range(3) for f in (min, max)])
    # Sombreado suave en la carrocería; arista viva donde el ángulo pasa de 32 grados.
    for f in bm.faces: f.smooth = True
    for e in bm.edges: e.smooth = len(e.link_faces) == 2 and e.calc_face_angle() < math.radians(32)
    bmesh.ops.triangulate(bm, faces=bm.faces[:])
    zmin = min(v.co.z for v in bm.verts); bmesh.ops.translate(bm, verts=bm.verts[:], vec=(0, 0, -zmin))
    me = bpy.data.meshes.new("taxi"); bm.to_mesh(me)
    for o in list(bpy.data.objects): bpy.data.objects.remove(o)
    o = bpy.data.objects.new("taxi", me); esc.collection.objects.link(o); o.select_set(True); bpy.context.view_layer.objects.active = o
    me.color_attributes.active_color_index = 0; me.color_attributes.render_color_index = 0
    bpy.ops.export_scene.gltf(filepath=f"{salida}/taxi.glb", use_selection=True, export_materials="NONE", export_vertex_color="ACTIVE", export_active_vertex_color_when_no_material=True)
    print("TAXI", len(me.polygons), "triángulos", o.dimensions[:], "delante", delante, "atrás", atras)


def suelo():
    gris = bpy.data.materials.new("gris"); gris.use_nodes = True; gris.node_tree.nodes["Principled BSDF"].inputs[0].default_value = (0.42, 0.35, 0.31, 1)
    for giro, y in ((0, 8.0), (180, -8.6)):
        for nombre, x in NORTE:
            bpy.ops.import_scene.gltf(filepath=f"{salida}/{nombre}_norte.glb")
            o = next(q for q in bpy.context.selected_objects if q.type == "MESH"); o.parent = None
            o.matrix_world = Matrix.Translation((x, y, 0)) @ Matrix.Rotation(math.radians(giro), 4, "Z"); o.data.materials.append(gris)
    bpy.ops.mesh.primitive_plane_add(size=1); p = bpy.context.object; p.scale = (120, 17, 1); p.location = (0, -0.25, 0.1)
    img = bpy.data.images.new("luz", 1024, 256, float_buffer=True)
    m = bpy.data.materials.new("p"); m.use_nodes = True; m.node_tree.nodes["Principled BSDF"].inputs[0].default_value = (0.8, 0.8, 0.8, 1)
    t = m.node_tree.nodes.new("ShaderNodeTexImage"); t.image = img; m.node_tree.nodes.active = t; p.data.materials.append(m)
    esc.world = bpy.data.worlds.new("cielo"); esc.world.use_nodes = True
    f = esc.world.node_tree.nodes["Background"]; f.inputs[0].default_value = (0.68, 0.79, 1.0, 1); f.inputs[1].default_value = 1.15
    s = bpy.data.objects.new("sol", bpy.data.lights.new("sol", "SUN")); esc.collection.objects.link(s)
    s.data.energy, s.data.color = 5.5, (1.0, 0.76, 0.50); s.rotation_euler = Vector((0.62, 0.62, -0.48)).to_track_quat("-Z", "Y").to_euler()
    esc.render.engine = "CYCLES"; esc.cycles.samples = 256
    pref = bpy.context.preferences.addons["cycles"].preferences; pref.compute_device_type = "OPTIX"; pref.get_devices()
    for d in pref.devices: d.use = d.type == "OPTIX"
    esc.cycles.device = "GPU"; esc.render.bake.margin = 0
    bpy.ops.object.select_all(action="DESELECT"); p.select_set(True); bpy.context.view_layer.objects.active = p
    bpy.ops.object.bake(type="DIFFUSE", pass_filter={"DIRECT", "INDIRECT"})
    v = np.empty(1024 * 256 * 4, dtype=np.float32); img.pixels.foreach_get(v); v = v.reshape(-1, 4)
    print("LUZ media", v[:, :3].mean(0), "max", v[:, :3].max(0))
    v[:, :3] = np.clip(v[:, :3] / 2.0, 0, 1) ** (1 / 2.2); v[:, 3] = 1  # el shader deshace: 2 * pow(t, 2.2)
    g = bpy.data.images.new("luz8", 1024, 256); g.colorspace_settings.name = "Non-Color"; g.pixels.foreach_set(v.ravel())
    g.filepath_raw = f"{salida}/luz_suelo.png"; g.file_format = "PNG"; g.save()


taxi() if que == "taxi" else suelo()
