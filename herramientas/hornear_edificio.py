"""Simplifica un edificio del kit de Quaternius (CC0) y hornea su color y su luz en una sola textura.
Uso: blender -b --factory-startup -P hornear_edificio.py -- <carpeta glTF> <modelo> <norte|sur> <triángulos> <lado px> <salida>
Deja <salida>/<nombre>_<lado>.glb, sin materiales, y <salida>/<nombre>_<lado>.png."""
import math, sys, time, bpy, bmesh
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree

kit, modelo, lado, tope, px, salida = sys.argv[sys.argv.index("--") + 1:]
VECINO = 16.5
tope, px, ini = int(tope), int(px), time.time()
nombre = f"{modelo}_{lado}".lower()
bpy.ops.wm.read_factory_settings(use_empty=True)
esc = bpy.context.scene


def activar(o, otros=()):
    bpy.ops.object.select_all(action="DESELECT")
    for x in (*otros, o):
        x.select_set(True)
    bpy.context.view_layer.objects.active = o


# 1. Modelo completo, con el frente en y = 0 y centrado en x (frente hacia -Y).
bpy.ops.import_scene.gltf(filepath=f"{kit}/{modelo}.gltf")
alta = next(o for o in bpy.data.objects if o.type == "MESH")
activar(alta)
alta.data.transform(alta.matrix_world)
alta.parent, alta.matrix_world = None, Matrix()
for a in alta.data.color_attributes:  # máscara de desgaste del autor: blanco la anula
    a.data.foreach_set("color", [1.0] * (4 * len(a.data)))
# El plano de la fachada, no el del cornisón: la mediana de los vértices del frente.
xs = [v.co.x for v in alta.data.vertices]
frente = min(p.center.y for p in alta.data.polygons if p.normal.y < -0.9 and p.area > 1.0)
alta.data.transform(Matrix.Translation((-(min(xs) + max(xs)) / 2, -frente, 0)))

# 2. Copia ligera: solo las caras que se ven desde la calle.
baja = alta.copy(); baja.data = alta.data.copy(); baja.name = nombre
esc.collection.objects.link(baja)
bm = bmesh.new(); bm.from_mesh(baja.data); bmesh.ops.triangulate(bm, faces=bm.faces[:]); bm.faces.ensure_lookup_table()
# Fondo del portal: tapa el interior del edificio, que no hace falta. En cuadros, para guardar solo lo que se ve.
ancho = max(xs) - min(xs)
propias = len(bm.faces)
for i in range(int(ancho * 2) - 2):
    for k in range(10):
        x, z = -ancho / 2 + 0.5 + i / 2, k / 2
        bm.faces.new([bm.verts.new(q) for q in ((x, 0.9, z), (x + 0.5, 0.9, z), (x + 0.5, 0.9, z + 0.5), (x, 0.9, z + 0.5))])
# Edificios vecinos: tapan los costados hasta VECINO metros.
tapas = []
for s in (-1, 1):
    x = s * (ancho / 2 + 0.02)
    tapas.append(bm.faces.new([bm.verts.new(q) for q in ((x, 0.1, 0), (x, 20, 0), (x, 20, VECINO), (x, 0.1, VECINO))]))
bm.normal_update(); bm.faces.ensure_lookup_table(); bm.verts.ensure_lookup_table()
arbol = BVHTree.FromBMesh(bm)
ojos = [Vector((x, y, z)) for x in (-60, -35, -20, -12, -6, 0, 6, 12, 20, 35, 60) for y in (-3, -8, -15) for z in (1.4, 3.0)]


def se_ve(cara):
    c = cara.calc_center_median()
    puntos = [c] + [c.lerp(v.co, 0.8) for v in cara.verts]
    for ojo in ojos:
        if (ojo - c).dot(cara.normal) <= 0:
            continue
        for p in puntos:
            d = p - ojo
            _, _, _, dist = arbol.ray_cast(ojo, d.normalized())
            if dist is not None and dist > d.length - 0.02:
                return True
    return False


bmesh.ops.delete(bm, geom=[f for f in bm.faces if f in tapas or not se_ve(f)], context="FACES")
bmesh.ops.remove_doubles(bm, verts=bm.verts[:], dist=0.003)
visibles = len(bm.faces)
bm.to_mesh(baja.data); bm.free()
for a in list(baja.data.color_attributes):
    baja.data.color_attributes.remove(a)
while baja.data.uv_layers:
    baja.data.uv_layers.remove(baja.data.uv_layers[0])
activar(baja)
m = baja.modifiers.new("plano", "DECIMATE"); m.decimate_type = "DISSOLVE"; m.angle_limit = math.radians(3)
bpy.ops.object.modifier_apply(modifier="plano")
m = baja.modifiers.new("tri", "TRIANGULATE"); bpy.ops.object.modifier_apply(modifier="tri")
if len(baja.data.polygons) > tope:
    m = baja.modifiers.new("menos", "DECIMATE"); m.ratio = tope / len(baja.data.polygons)
    bpy.ops.object.modifier_apply(modifier="menos")
finales = len(baja.data.polygons)

# 3. Un solo mapa UV y una sola textura.
baja.data.transform(Matrix.Diagonal((1, 0.4, 1, 1)))  # la fachada recibe más textura que los costados
bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT")
bpy.ops.uv.smart_project(angle_limit=math.radians(60), island_margin=2 / px, area_weight=0.0)
bpy.ops.object.mode_set(mode="OBJECT")
baja.data.transform(Matrix.Diagonal((1, 2.5, 1, 1)))
img = bpy.data.images.new(nombre, px, px, float_buffer=True)
mat = bpy.data.materials.new("horneado"); mat.use_nodes = True
nodo = mat.node_tree.nodes.new("ShaderNodeTexImage"); nodo.image = img; mat.node_tree.nodes.active = nodo
baja.data.materials.clear(); baja.data.materials.append(mat)
for p in baja.data.polygons:
    p.material_index = 0; p.use_smooth = False

# 4. Ventanas: se quita el vidrio del modelo completo y el horneado toma el interior pintado que hay detrás,
#    con algo de luz propia y un velo azul que hace de reflejo del cielo.
vidrios = {i for i, mt in enumerate(alta.data.materials) if "Glass" in mt.name}
bm = bmesh.new(); bm.from_mesh(alta.data)
bmesh.ops.delete(bm, geom=[f for f in bm.faces if f.material_index in vidrios], context="FACES")
bm.to_mesh(alta.data); bm.free()
for mt in alta.data.materials:
    if "FakeInterior" in mt.name:
        nt = mt.node_tree
        sal = next(n for n in nt.nodes if n.type == "OUTPUT_MATERIAL")
        t = next(n for n in nt.nodes if n.type == "TEX_IMAGE")
        mz, a, b = nt.nodes.new("ShaderNodeMixShader"), nt.nodes.new("ShaderNodeEmission"), nt.nodes.new("ShaderNodeEmission")
        nt.links.new(t.outputs[0], a.inputs[0]); a.inputs[1].default_value = 0.7
        b.inputs[0].default_value = (0.35, 0.50, 0.72, 1); b.inputs[1].default_value = 0.42; mz.inputs[0].default_value = 0.3
        nt.links.new(a.outputs[0], mz.inputs[1]); nt.links.new(b.outputs[0], mz.inputs[2]); nt.links.new(mz.outputs[0], sal.inputs[0])

# 5. Luz de las 17:30 en octubre: sol bajo a lo largo de la calle y cielo azul. La acera de enfrente hace de rebote.
giro = 0 if lado == "norte" else 180
esc.world = bpy.data.worlds.new("cielo"); esc.world.use_nodes = True
fondo = esc.world.node_tree.nodes["Background"]; fondo.inputs[0].default_value = (0.68, 0.79, 1.0, 1); fondo.inputs[1].default_value = 1.15
sol = bpy.data.objects.new("sol", bpy.data.lights.new("sol", "SUN")); esc.collection.objects.link(sol)
sol.data.energy, sol.data.color, sol.data.angle = 5.5, (1.0, 0.76, 0.50), math.radians(1)
hacia = Matrix.Rotation(math.radians(giro), 4, "Z") @ Vector((0.62, 0.62, -0.48))
sol.rotation_euler = hacia.to_track_quat("-Z", "Y").to_euler()


def caja(tam, pos, color):
    bpy.ops.mesh.primitive_cube_add(size=1, location=pos); o = bpy.context.object; o.scale = tam
    k = bpy.data.materials.new("proxy"); k.use_nodes = True
    k.node_tree.nodes["Principled BSDF"].inputs[0].default_value = (*color, 1); o.data.materials.append(k)


caja((200, 60, 0.1), (0, -20, -0.06), (0.30, 0.29, 0.28))
caja((60, 10, 20), (0, -21.5, 10), (0.42, 0.34, 0.29))
for s in (-1, 1):
    caja((30, 16, VECINO), (s * (ancho / 2 + 15.05), 8.1, VECINO / 2), (0.42, 0.34, 0.29))

# 6. Hornear con Cycles en la GPU si la hay.
esc.render.engine = "CYCLES"
pref = bpy.context.preferences.addons["cycles"].preferences
for tipo in ("OPTIX", "CUDA"):
    try:
        pref.compute_device_type = tipo; pref.get_devices()
        for d in pref.devices: d.use = d.type == tipo
        esc.cycles.device = "GPU"; break
    except TypeError:
        pass
esc.cycles.samples = 96; esc.cycles.max_bounces = 4
esc.render.bake.margin = 6
activar(baja, [alta])
bpy.ops.object.bake(type="COMBINED", use_selected_to_active=True, cage_extrusion=0.12, max_ray_distance=3.0, pass_filter={"DIRECT", "INDIRECT", "DIFFUSE", "EMIT", "TRANSMISSION"})

# 7. Curva suave para que las luces no se quemen, y a sRGB de 8 bits.
import numpy as np
v = np.empty(px * px * 4, dtype=np.float32); img.pixels.foreach_get(v); v = v.reshape(-1, 4)
c = np.maximum(v[:, :3], 0) * 1.7; c = c * (1 + c / 6.0) / (1 + c)  * 1.35
c = np.clip(c, 0, 1); v[:, :3] = np.where(c <= 0.0031308, c * 12.92, 1.055 * c ** (1 / 2.4) - 0.055); v[:, 3] = 1
fin = bpy.data.images.new(nombre + "_8", px, px); fin.colorspace_settings.name = "Non-Color"; fin.pixels.foreach_set(v.ravel())
fin.filepath_raw = f"{salida}/{nombre}.png"; fin.file_format = "PNG"; fin.save()

# 8. Exportar solo la malla ligera.
baja.data.materials.clear(); activar(baja)
bpy.ops.export_scene.gltf(filepath=f"{salida}/{nombre}.glb", use_selection=True, export_materials="NONE", export_normals=False)
print(f"HORNEADO {nombre}: {visibles} visibles, {finales} finales, ancho {max(xs) - min(xs):.2f}, {esc.cycles.device}, {time.time() - ini:.0f} s")
