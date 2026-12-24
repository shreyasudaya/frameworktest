extends Node3D

# Habitat-specific large fauna, built from original low-poly primitives.
var kind := "buffalo"
var home: Vector3
var model: Node3D
var clock := 0.0
var is_moving := false
var grey := Color(0.40, 0.38, 0.34)
var brown := Color(0.31, 0.22, 0.14)
var dark := Color(0.13, 0.11, 0.09)
var ivory := Color(0.80, 0.76, 0.61)

func _ready() -> void:
    add_to_group("wildlife")
    home = position
    model = Node3D.new()
    add_child(model)
    if kind == "elephant" or kind == "forest elephant":
        build_elephant()
    elif kind == "gorilla":
        build_gorilla()
    else:
        build_grazer()
    var body = StaticBody3D.new()
    add_child(body)
    var shape = BoxShape3D.new()
    shape.size = Vector3(1.4, 1.6, 2.0) if kind != "elephant" and kind != "forest elephant" else Vector3(2.2, 2.5, 3.6)
    var coll = CollisionShape3D.new()
    coll.shape = shape
    coll.position.y = shape.size.y * 0.5
    body.add_child(coll)

func orb(size: Vector3, pos: Vector3, color: Color) -> MeshInstance3D:
    var m = MeshInstance3D.new()
    var s = SphereMesh.new()
    s.radius = 0.5
    s.height = 1.0
    s.radial_segments = 12
    s.rings = 6
    m.mesh = s
    m.scale = size
    m.position = pos
    var mat = StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 1.0
    m.material_override = mat
    model.add_child(m)
    return m

func box(size: Vector3, pos: Vector3, color: Color) -> MeshInstance3D:
    var m = MeshInstance3D.new()
    var b = BoxMesh.new()
    b.size = size
    m.mesh = b
    m.position = pos
    var mat = StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 1.0
    m.material_override = mat
    model.add_child(m)
    return m

func build_elephant() -> void:
    if kind == "forest elephant":
        grey = Color(0.32, 0.30, 0.27)
        model.scale = Vector3.ONE * 0.82
    orb(Vector3(2.5, 2.0, 3.6), Vector3(0, 2.1, 0), grey)
    orb(Vector3(1.5, 1.55, 1.35), Vector3(0, 2.13, -1.85), grey)
    for x in [-0.80, 0.80]:
        orb(Vector3(0.30, 1.5, 1.2), Vector3(x, 2.2, -1.72), grey)
        for z in [-1.05, 1.05]:
            box(Vector3(0.55, 1.35, 0.55), Vector3(x, 0.67, z), grey)
        var tusk = box(Vector3(0.12, 0.12, 0.9), Vector3(x * 0.42, 1.50, -2.65), ivory)
        tusk.rotation.x = -0.25
    var trunk = box(Vector3(0.35, 1.35, 0.38), Vector3(0, 1.30, -2.60), grey)
    trunk.rotation.x = -0.12
    orb(Vector3(0.13, 0.13, 0.13), Vector3(-0.48, 2.35, -2.47), dark)
    orb(Vector3(0.13, 0.13, 0.13), Vector3(0.48, 2.35, -2.47), dark)
    box(Vector3(0.10, 0.8, 0.10), Vector3(0, 1.45, 1.95), grey)

func build_grazer() -> void:
    var fur = brown if kind == "eland" else dark
    orb(Vector3(1.35, 1.25, 2.4), Vector3(0, 1.20, 0), fur)
    orb(Vector3(0.72, 0.75, 0.95), Vector3(0, 1.48, -1.28), fur)
    for x in [-0.46, 0.46]:
        for z in [-0.78, 0.78]:
            box(Vector3(0.22, 0.85, 0.22), Vector3(x, 0.43, z), fur)
        var horn = box(Vector3(0.13, 0.65, 0.13), Vector3(x * 0.70, 1.98, -1.28), ivory if kind == "eland" else grey)
        horn.rotation.z = -x * (0.7 if kind == "eland" else 1.2)
        orb(Vector3(0.24, 0.13, 0.35), Vector3(x, 1.70, -1.23), fur)
        orb(Vector3(0.09, 0.09, 0.09), Vector3(x * 0.5, 1.58, -1.71), dark)
    box(Vector3(0.08, 0.65, 0.08), Vector3(0, 1.10, 1.28), fur)

func build_gorilla() -> void:
    orb(Vector3(1.25, 1.35, 0.9), Vector3(0, 1.25, 0), dark)
    orb(Vector3(0.70, 0.65, 0.62), Vector3(0, 2.05, -0.08), dark)
    orb(Vector3(0.55, 0.35, 0.20), Vector3(0, 1.95, -0.39), grey)
    for x in [-0.62, 0.62]:
        box(Vector3(0.30, 1.1, 0.32), Vector3(x, 0.82, -0.08), dark)
        box(Vector3(0.28, 0.60, 0.32), Vector3(x * 0.55, 0.30, 0.05), dark)
        orb(Vector3(0.08, 0.08, 0.08), Vector3(x * 0.30, 2.08, -0.43), dark)

func _physics_process(delta: float) -> void:
    clock += delta
    var player = get_tree().get_first_node_in_group("explorer") as Node3D
    is_moving = false
    if player:
        var away = Vector3(position.x - player.global_position.x, 0, position.z - player.global_position.z)
        var radius = 8.0 if Input.is_physical_key_pressed(KEY_SHIFT) else 5.5
        if away.length() < radius and away.length() > 0.01:
            var next = position + away.normalized() * delta * 1.4
            if Vector2(next.x - home.x, next.z - home.z).length() < 4.0:
                position.x = next.x
                position.z = next.z
                position.y = get_parent().height_at(position.x, position.z)
                model.rotation.y = atan2(-away.x, -away.z)
                is_moving = true
    model.position.y = 0.025 * sin(clock * (8.0 if is_moving else 2.0))

func description() -> String:
    match kind:
        "elephant": return "Savanna elephant: a large grazer and browser near seasonal water. It gives you space."
        "forest elephant": return "Forest elephant: smaller, dark and suited to moving through dense woodland."
        "gorilla": return "Gorilla: a large forest ape. It watches, then retreats if approached."
        "eland": return "Eland: a heavy antelope browsing the rocky foothills."
        _: return "African buffalo: a grazing bovid that keeps its distance."
