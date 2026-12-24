extends Node3D
# Prototype character: UAL skinned body with original hide, cord and hair design.
var skeleton: Skeleton3D
var anim: AnimationPlayer
var tree: AnimationTree
var playback: AnimationNodeStateMachinePlayback
var hand_socket: BoneAttachment3D
var current := ""
var grounded_last := true
var land_time := 0.0
func _ready() -> void:
    var rig := preload("res://assets/UAL1_Standard.glb").instantiate()
    add_child(rig)
    skeleton = rig.get_node("Armature/Skeleton3D")
    anim = rig.get_node("AnimationPlayer")
    var body: MeshInstance3D = skeleton.get_node("Mannequin")
    var skin := StandardMaterial3D.new()
    skin.albedo_color = Color(0.24, 0.105, 0.06)
    skin.roughness = 1.0
    body.material_override = skin
    design()
    make_tree()
func material(color: Color) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.roughness = 1.0
    return m
func attach(bone: String, mesh: Mesh, pose: Transform3D, color: Color) -> void:
    var socket := BoneAttachment3D.new()
    socket.bone_name = bone
    skeleton.add_child(socket)
    var piece := MeshInstance3D.new()
    piece.mesh = mesh
    piece.material_override = material(color)
    socket.add_child(piece)
    piece.transform = skeleton.get_bone_global_rest(skeleton.find_bone(bone)).affine_inverse() * pose
func oval(bone: String, size: Vector3, pos: Vector3, color: Color) -> void:
    var sphere := SphereMesh.new()
    sphere.radius = 0.5
    sphere.height = 1.0
    sphere.radial_segments = 16
    sphere.rings = 8
    attach(bone, sphere, Transform3D(Basis.IDENTITY.scaled(size), pos), color)
func design() -> void:
    var hide := Color(0.47, 0.25, 0.10)
    var ochre := Color(0.72, 0.40, 0.16)
    var cord := Color(0.24, 0.14, 0.08)
    var hair := Color(0.045, 0.024, 0.02)
    var skirt := CylinderMesh.new()
    skirt.top_radius = 0.18
    skirt.bottom_radius = 0.27
    skirt.height = 0.38
    attach("pelvis", skirt, Transform3D(Basis.IDENTITY, Vector3(0, 0.91, -0.05)), hide)
    var belt := CylinderMesh.new()
    belt.top_radius = 0.19
    belt.bottom_radius = 0.19
    belt.height = 0.045
    attach("pelvis", belt, Transform3D(Basis.IDENTITY, Vector3(0, 1.06, -0.04)), cord)
    var wrap := BoxMesh.new()
    wrap.size = Vector3(0.16, 0.58, 0.25)
    attach("spine_02", wrap, Transform3D(Basis(Vector3.FORWARD, 0.52), Vector3(-0.06, 1.29, 0)), hide)
    oval("Head", Vector3(0.26, 0.19, 0.27), Vector3(0, 1.72, 0.02), hair)
    for x in [-0.08, 0.0, 0.08]:
        oval("Head", Vector3(0.09, 0.09, 0.09), Vector3(x, 1.78, -0.02), hair)
    for x in [-0.055, 0.055]:
        oval("Head", Vector3(0.026, 0.018, 0.012), Vector3(x, 1.64, 0.105), hair)
    for x in [-0.08, 0.0, 0.08]:
        oval("pelvis", Vector3(0.035, 0.035, 0.035), Vector3(x, 1.06, 0.15), ochre)
    hand_socket = BoneAttachment3D.new()
    hand_socket.bone_name = "hand_r"
    skeleton.add_child(hand_socket)
func attach_spear(spear: Node3D) -> void:
    hand_socket.add_child(spear)
    var rest := skeleton.get_bone_global_rest(skeleton.find_bone("hand_r"))
    spear.transform = rest.affine_inverse() * Transform3D(Basis.IDENTITY, rest.origin)
func make_tree() -> void:
    var clips := {"Idle": "Idle", "Walk": "Walk", "Run": "Sprint", "Rise": "Jump_Start", "Fall": "Jump", "Land": "Jump_Land", "Attack": "Sword_Attack", "Dodge": "Roll"}
    for clip in ["Idle", "Walk", "Sprint", "Jump"]:
        anim.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
    var machine := AnimationNodeStateMachine.new()
    var i := 0
    for state in clips:
        var node := AnimationNodeAnimation.new()
        node.animation = clips[state]
        machine.add_node(state, node, Vector2(i * 180, 0))
        i += 1
    for from_state in clips:
        for to_state in clips:
            if from_state != to_state:
                var transition := AnimationNodeStateMachineTransition.new()
                transition.xfade_time = 0.12
                machine.add_transition(from_state, to_state, transition)
    tree = AnimationTree.new()
    add_child(tree)
    tree.anim_player = tree.get_path_to(anim)
    tree.tree_root = machine
    tree.active = true
    playback = tree.get("parameters/playback")
    playback.start("Idle")
    current = "Idle"
func _physics_process(delta: float) -> void:
    var actor := get_parent() as CharacterBody3D
    var on_ground := actor.is_on_floor()
    if on_ground and not grounded_last:
        land_time = 0.25
    grounded_last = on_ground
    land_time = maxf(0.0, land_time - delta)
    var next := "Idle"
    var combat := actor.get_node_or_null("Combat")
    if combat != null and combat.get("dodge_time") > 0.0:
        next = "Dodge"
    elif combat != null and combat.get("phase") > 0.0:
        next = "Attack"
    elif not on_ground:
        next = "Rise" if actor.velocity.y > 0.5 else "Fall"
    elif land_time > 0.0:
        next = "Land"
    else:
        var speed := Vector2(actor.velocity.x, actor.velocity.z).length()
        if speed > 6.5:
            next = "Run"
        elif speed > 0.3:
            next = "Walk"
    if next != current:
        playback.travel(next)
        current = next
