extends Node3D

# A deterministic small landscape. Coordinates are in metres.
var rng := RandomNumberGenerator.new()
var mats: Dictionary = {}

func _ready() -> void:
    rng.seed = 4271
    setup_materials()
    setup_light()
    build_terrain()
    populate()
    habitat_details()
    spawn_encounters()

func make_material(color: Color) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.roughness = 0.9
    return m

func setup_materials() -> void:
    mats["bark"] = make_material(Color(0.26, 0.16, 0.10))
    mats["acacia"] = make_material(Color(0.29, 0.40, 0.16))
    mats["leaf"] = make_material(Color(0.11, 0.31, 0.15))
    mats["leaf2"] = make_material(Color(0.18, 0.40, 0.19))
    mats["grass"] = make_material(Color(0.64, 0.57, 0.23))
    mats["fern"] = make_material(Color(0.20, 0.43, 0.20))
    mats["rock"] = make_material(Color(0.39, 0.37, 0.33))
    mats["water"] = make_material(Color(0.24, 0.43, 0.42))
    mats["wild"] = make_material(Color(0.62, 0.43, 0.25))
    mats["dark"] = make_material(Color(0.28, 0.22, 0.17))

func setup_light() -> void:
    var env := Environment.new()
    env.background_mode = Environment.BG_COLOR
    env.background_color = Color(0.55, 0.69, 0.77)
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.75, 0.80, 0.78)
    env.ambient_light_energy = 0.75
    var we := WorldEnvironment.new()
    we.environment = env
    add_child(we)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-52, -35, 0)
    sun.light_energy = 1.1
    sun.shadow_enabled = true
    add_child(sun)

func height_at(x: float, z: float) -> float:
    var h := 0.55 * sin(x * 0.11) * cos(z * 0.09) + 0.25 * sin(z * 0.21 + x * 0.06)
    var rise := smoothstep(16.0, 55.0, x)
    h += rise * (13.0 + 1.1 * sin(z * 0.18) + 0.8 * sin(x * 0.3))
    var d := Vector2(x + 23.0, z - 18.0).length()
    h = lerpf(h, -1.4, 1.0 - smoothstep(5.0, 9.0, d))
    return h

func ground_color(x: float, z: float) -> Color:
    var forest := smoothstep(10.0, 30.0, -z) * (1.0 - smoothstep(18.0, 35.0, x))
    var mountain := smoothstep(18.0, 43.0, x)
    var c := Color(0.58, 0.53, 0.29).lerp(Color(0.25, 0.31, 0.19), forest)
    return c.lerp(Color(0.44, 0.42, 0.36), mountain)

func vertex(st: SurfaceTool, x: float, z: float) -> void:
    st.set_color(ground_color(x, z))
    st.add_vertex(Vector3(x, height_at(x, z), z))

func build_terrain() -> void:
    var st := SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    for ix in range(60):
        for iz in range(60):
            var x := -60.0 + ix * 2.0
            var z := -60.0 + iz * 2.0
            vertex(st, x, z)
            vertex(st, x + 2.0, z)
            vertex(st, x, z + 2.0)
            vertex(st, x, z + 2.0)
            vertex(st, x + 2.0, z)
            vertex(st, x + 2.0, z + 2.0)
    st.generate_normals()
    var terrain_mesh := st.commit()
    var body := StaticBody3D.new()
    body.name = "TerrainCollision"
    add_child(body)
    var surface := MeshInstance3D.new()
    surface.mesh = terrain_mesh
    var m := ShaderMaterial.new()
    m.shader = preload("res://scripts/terrain_ink.gdshader")
    surface.material_override = m
    body.add_child(surface)
    var collider := CollisionShape3D.new()
    collider.shape = terrain_mesh.create_trimesh_shape()
    body.add_child(collider)
    for p in [Vector3(-61, 8, 0), Vector3(61, 8, 0), Vector3(0, 8, -61), Vector3(0, 8, 61)]:
        var wall := StaticBody3D.new()
        wall.position = p
        add_child(wall)
        var cs := CollisionShape3D.new()
        var boxshape := BoxShape3D.new()
        boxshape.size = Vector3(2, 40, 124) if absf(p.x) > 0 else Vector3(124, 40, 2)
        cs.shape = boxshape
        wall.add_child(cs)


# Shared primitive meshes and collision-bearing prop factories.
var unit_sphere := SphereMesh.new()
var unit_box := BoxMesh.new()

func part(parent: Node3D, mesh: Mesh, pos: Vector3, size: Vector3, material: Material) -> MeshInstance3D:
    var instance := MeshInstance3D.new()
    instance.mesh = mesh
    instance.material_override = material
    instance.position = pos
    instance.scale = size
    parent.add_child(instance)
    return instance

func point(x: float, z: float) -> Vector3:
    return Vector3(x, height_at(x, z), z)

func tree(p: Vector3, forest: bool) -> void:
    var h := rng.randf_range(7.0, 10.0) if forest else rng.randf_range(4.5, 6.0)
    var trunk := StaticBody3D.new()
    trunk.name = "BroadleafTree" if forest else "AcaciaTree"
    trunk.position = p
    add_child(trunk)
    var cylinder := CylinderMesh.new()
    cylinder.height = h
    cylinder.bottom_radius = 0.45 if forest else 0.32
    cylinder.top_radius = 0.25
    part(trunk, cylinder, Vector3(0, h * 0.5, 0), Vector3.ONE, mats["bark"])
    var shape := CylinderShape3D.new()
    shape.height = h
    shape.radius = 0.4 if forest else 0.3
    var coll := CollisionShape3D.new()
    coll.shape = shape
    coll.position.y = h * 0.5
    trunk.add_child(coll)
    if forest:
        part(trunk, unit_sphere, Vector3(0, h, 0), Vector3(2.5, 1.7, 2.4), mats["leaf"])
        part(trunk, unit_sphere, Vector3(1.6, h - 1.1, 0.7), Vector3(1.7, 1.3, 1.7), mats["leaf2"])
        part(trunk, unit_sphere, Vector3(-1.5, h - 1.7, -0.6), Vector3(1.8, 1.2, 1.8), mats["leaf"])
        part(trunk, unit_box, Vector3(1.5, h - 3.0, 0.6), Vector3(0.07, 4.0, 0.07), mats["fern"])
    else:
        part(trunk, unit_sphere, Vector3(0, h, 0), Vector3(3.2, 0.75, 2.6), mats["acacia"])
        part(trunk, unit_sphere, Vector3(1.8, h - 0.4, 0), Vector3(1.8, 0.6, 1.7), mats["acacia"])

func rock(p: Vector3, size: Vector3) -> void:
    var body := StaticBody3D.new()
    body.name = "Rock"
    body.position = p + Vector3(0, size.y * 0.4, 0)
    body.rotation.y = rng.randf_range(0, TAU)
    add_child(body)
    part(body, unit_sphere, Vector3.ZERO, size * 0.5, mats["rock"])
    var shape := BoxShape3D.new()
    shape.size = size * 0.75
    var coll := CollisionShape3D.new()
    coll.shape = shape
    body.add_child(coll)

func log_prop(p: Vector3) -> void:
    var body := StaticBody3D.new()
    body.name = "FallenLog"
    body.position = p + Vector3(0, 0.35, 0)
    body.rotation.y = rng.randf_range(0, TAU)
    add_child(body)
    part(body, unit_box, Vector3.ZERO, Vector3(3.8, 0.7, 0.7), mats["bark"])
    var shape := BoxShape3D.new()
    shape.size = Vector3(3.8, 0.7, 0.7)
    var coll := CollisionShape3D.new()
    coll.shape = shape
    body.add_child(coll)

func plant(p: Vector3, forest: bool) -> void:
    var root := Node3D.new()
    root.position = p
    add_child(root)
    var material: Material = mats["fern"] if forest else mats["grass"]
    for i in range(4):
        var blade := part(root, unit_box, Vector3(0, 0.35, 0), Vector3(0.09, 0.75 if forest else 0.55, 0.08), material)
        blade.rotation = Vector3(0.0, i * PI * 0.5, 0.45 if forest else 0.2)

func animal(p: Vector3, kind: String) -> void:
    var creature = preload("res://scripts/wildlife.gd").new()
    creature.kind = kind
    creature.position = p
    add_child(creature)
    creature.model.rotation.y = rng.randf_range(0.0, TAU)

func populate() -> void:
    unit_sphere.radius = 1.0
    unit_sphere.height = 2.0
    unit_sphere.radial_segments = 8
    unit_sphere.rings = 4
    var pool := CylinderMesh.new()
    pool.top_radius = 5.4
    pool.bottom_radius = 5.4
    pool.height = 0.08
    pool.radial_segments = 32
    part(self, pool, Vector3(-23, -0.65, 18), Vector3.ONE, mats["water"])
    # Open savanna; leave the spawn and shoreline navigable.
    for i in range(30):
        var x := rng.randf_range(-55, 14)
        var z := rng.randf_range(-12, 55)
        if Vector2(x + 23, z - 18).length() > 10.0 and Vector2(x + 10, z - 18).length() > 7.0:
            tree(point(x, z), false)
    # Forest density grows beyond the transition strip.
    for i in range(70):
        var x := rng.randf_range(-56, 18)
        var z := rng.randf_range(-57, -17)
        tree(point(x, z), true)
        if i % 8 == 0:
            hanging_vines(point(x, z))
    for i in range(12):
        log_prop(point(rng.randf_range(-52, 15), rng.randf_range(-55, -22)))
    for i in range(190):
        var x := rng.randf_range(-57, 57)
        var z := rng.randf_range(-57, 57)
        if Vector2(x + 23, z - 18).length() < 8.0:
            continue
        if x > 25.0 and rng.randf() < 0.7:
            continue
        plant(point(x, z), z < -18.0 and x < 22.0)
    for i in range(35):
        var x := rng.randf_range(-55, 52)
        var z := rng.randf_range(-55, 55)
        if Vector2(x + 23, z - 18).length() > 9.0:
            var shrub := Node3D.new()
            shrub.position = point(x, z)
            add_child(shrub)
            var color: Material = mats["leaf2"] if z < -20.0 and x < 20.0 else mats["acacia"]
            part(shrub, unit_sphere, Vector3(0, 0.45, 0), Vector3(0.8, 0.5, 0.7), color)
    for i in range(55):
        var x := rng.randf_range(18, 57) if i < 40 else rng.randf_range(-55, 15)
        var z := rng.randf_range(-55, 55)
        var s := rng.randf_range(0.6, 2.3)
        rock(point(x, z), Vector3(s * 1.3, s, s))
    # Silhouette landmarks on the high ground, with open routes between them.
    for v in [Vector2(48, -32), Vector2(53, -12), Vector2(49, 18), Vector2(55, 40)]:
        rock(point(v.x, v.y), Vector3(5, 6, 4))
    animal(point(-31, 29), "elephant")
    animal(point(-27, 32), "buffalo")
    animal(point(-38, -39), "forest elephant")
    animal(point(-20, -32), "gorilla")
    animal(point(37, 4), "eland")
    animal(point(40, 8), "buffalo")


func hanging_vines(p: Vector3) -> void:
    for x in [-0.7, 0.0, 0.7]:
        var vine = part(self, unit_box, p + Vector3(x, 3.7, 0.45), Vector3(0.07, 2.8, 0.07), mats["leaf"])
        vine.rotation.z = x * 0.08
        part(self, unit_sphere, p + Vector3(x, 2.4, 0.45), Vector3(0.28, 0.16, 0.22), mats["fern"])

func habitat_details() -> void:
    # Reed clusters mark the damp shoreline, without blocking the player.
    for i in range(20):
        var a = TAU * float(i) / 20.0 + rng.randf_range(-0.1, 0.1)
        var r = rng.randf_range(6.1, 7.8)
        var p = point(-23.0 + r * cos(a), 18.0 + r * sin(a))
        for j in range(3):
            var reed = part(self, unit_box, p + Vector3((j - 1) * 0.12, 0.65, 0), Vector3(0.055, 1.3, 0.055), mats["fern"])
            reed.rotation.z = (j - 1) * 0.12
            part(self, unit_sphere, p + Vector3((j - 1) * 0.12, 1.35, 0), Vector3(0.05, 0.12, 0.05), mats["bark"])


func spawn_actor(species: String, x: float, z: float) -> void:
    var actor = preload("res://scripts/combat_actor.gd").new()
    actor.kind = species
    actor.position = point(x, z)
    add_child(actor)

func spawn_encounters() -> void:
    spawn_actor("spirit", 12, 18)
    spawn_actor("spirit", 5, -28)
    spawn_actor("spirit", 34, -2)
    spawn_actor("lion", -16, 27)
    spawn_actor("leopard", -25, -30)
    spawn_actor("hyena", 33, 18)