extends Node3D

# Original low-poly teenage explorer: skin, short coiled hair, hide wrap and belt.
var limbs: Array[Node3D] = []
var clock := 0.0
var skin := Color(0.22, 0.105, 0.065)
var hide := Color(0.43, 0.27, 0.14)
var dark := Color(0.11, 0.075, 0.045)

func _ready() -> void:
    piece(self, Vector3(0.55, 0.50, 0.30), Vector3(0, 1.15, 0), skin)
    piece(self, Vector3(0.58, 0.52, 0.33), Vector3(0, 1.10, 0), hide)
    var strap = piece(self, Vector3(0.12, 0.65, 0.35), Vector3(0, 1.22, 0), Color(0.31, 0.18, 0.09))
    strap.rotation.z = -0.4
    piece(self, Vector3(0.64, 0.31, 0.37), Vector3(0, 0.76, 0), hide)
    piece(self, Vector3(0.65, 0.06, 0.39), Vector3(0, 0.91, 0), dark)
    piece(self, Vector3(0.18, 0.25, 0.15), Vector3(0.34, 0.76, 0), Color(0.31, 0.19, 0.10))
    orb(self, Vector3(0.38, 0.45, 0.37), Vector3(0, 1.58, 0), skin)
    orb(self, Vector3(0.40, 0.20, 0.39), Vector3(0, 1.78, 0), Color(0.055, 0.035, 0.025))
    # Small face features and clustered hair texture.
    for x in [-0.09, 0.09]:
        orb(self, Vector3(0.045, 0.045, 0.03), Vector3(x, 1.62, 0.183), Color(0.04, 0.025, 0.02))
    orb(self, Vector3(0.09, 0.09, 0.07), Vector3(0, 1.55, 0.20), skin)
    for x in [-0.12, 0.0, 0.12]:
        for z in [-0.10, 0.0, 0.10]:
            orb(self, Vector3(0.11, 0.08, 0.11), Vector3(x, 1.86, z), Color(0.055, 0.035, 0.025))
    for x in [-0.24, -0.12, 0.0, 0.12, 0.24]:
        piece(self, Vector3(0.10, 0.12, 0.35), Vector3(x, 0.57 + 0.02 * abs(x), 0), hide)
    for x in [-0.22, 0.22]:
        orb(self, Vector3(0.09, 0.12, 0.09), Vector3(x, 1.58, 0), skin)
    for x in [-0.17, 0.17]:
        var leg = Node3D.new()
        leg.position = Vector3(x, 0.68, 0)
        add_child(leg)
        limbs.append(leg)
        piece(leg, Vector3(0.18, 0.58, 0.20), Vector3(0, -0.28, 0), skin)
        piece(leg, Vector3(0.20, 0.09, 0.30), Vector3(0, -0.61, 0.05), skin)
    for x in [-0.36, 0.36]:
        var arm = Node3D.new()
        arm.position = Vector3(x, 1.35, 0)
        add_child(arm)
        limbs.append(arm)
        piece(arm, Vector3(0.16, 0.54, 0.17), Vector3(0, -0.25, 0), skin)
        orb(arm, Vector3(0.16, 0.17, 0.16), Vector3(0, -0.55, 0), skin)

func piece(parent: Node3D, size: Vector3, pos: Vector3, color: Color) -> MeshInstance3D:
    var m = MeshInstance3D.new()
    var box = BoxMesh.new()
    box.size = size
    m.mesh = box
    var mat = StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 1.0
    m.material_override = mat
    m.position = pos
    parent.add_child(m)
    return m

func orb(parent: Node3D, size: Vector3, pos: Vector3, color: Color) -> void:
    var m = MeshInstance3D.new()
    var sphere = SphereMesh.new()
    sphere.radius = 0.5
    sphere.height = 1.0
    sphere.radial_segments = 12
    sphere.rings = 6
    m.mesh = sphere
    m.scale = size
    var mat = StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 1.0
    m.material_override = mat
    m.position = pos
    parent.add_child(m)

func _process(delta: float) -> void:
    clock += delta * 9.0
    var actor = get_parent() as CharacterBody3D
    var amount = clampf(Vector2(actor.velocity.x, actor.velocity.z).length() / 5.0, 0.0, 1.0)
    var swing = sin(clock) * 0.42 * amount
    if limbs.size() == 4:
        limbs[0].rotation.x = swing
        limbs[1].rotation.x = -swing
        limbs[2].rotation.x = -swing
        limbs[3].rotation.x = swing
