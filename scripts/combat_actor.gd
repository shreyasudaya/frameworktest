extends Node3D
@export var kind := "spirit"
@export var health := 3
@export var speed := 3.5
var home := Vector3.ZERO
var aggression := 0.0
var cooldown := 0.0
var clock := 0.0
var model: Node3D

func _ready() -> void:
    home = position
    add_to_group("combat_targets")
    if kind != "spirit":
        add_to_group("wildlife")
    model = Node3D.new()
    add_child(model)
    build_model()
    add_hurtbox()

func part(size: Vector3, pos: Vector3, color: Color) -> void:
    var mesh := MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = 0.5
    sphere.height = 1.0
    mesh.mesh = sphere
    mesh.scale = size
    mesh.position = pos
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mesh.material_override = mat
    model.add_child(mesh)

func build_model() -> void:
    if kind == "spirit":
        var blue := Color(0.19, 0.60, 0.72)
        part(Vector3(0.7, 1.3, 0.5), Vector3(0, 1.2, 0), blue)
        part(Vector3(0.48, 0.55, 0.48), Vector3(0, 2.0, 0), blue)
        part(Vector3(1.5, 0.16, 0.2), Vector3(0, 1.45, 0), blue)
        return
    var fur := Color(0.62, 0.43, 0.24)
    if kind == "hyena":
        fur = Color(0.42, 0.34, 0.26)
    part(Vector3(0.9, 0.65, 1.6), Vector3(0, 0.85, 0), fur)
    part(Vector3(0.7, 0.65, 0.7), Vector3(0, 1.05, 0.9), fur)
    if kind == "lion":
        part(Vector3(0.9, 0.9, 0.7), Vector3(0, 1.1, 0.65), Color(0.3, 0.18, 0.08))
    for x in [-0.3, 0.3]:
        for z in [-0.55, 0.55]:
            part(Vector3(0.22, 0.7, 0.23), Vector3(x, 0.35, z), fur)
        part(Vector3(0.10, 0.09, 0.08), Vector3(x * 0.6, 1.15, 1.24), Color(0.06, 0.04, 0.03))
    part(Vector3(0.12, 0.12, 1.0), Vector3(0, 0.72, -1.2), fur)

func _physics_process(delta: float) -> void:
    clock += delta
    aggression = maxf(0.0, aggression - delta)
    cooldown = maxf(0.0, cooldown - delta)
    var player := get_tree().get_first_node_in_group("explorer") as CharacterBody3D
    if player == null:
        return
    var toward: Vector3 = player.global_position - global_position
    var height := absf(toward.y)
    toward.y = 0.0
    var distance := toward.length()
    if kind == "spirit" and distance < 9.0 and height < 3.0:
        aggression = 3.0
    if aggression > 0.0 and distance < 1.7 and height < 2.5 and cooldown <= 0.0:
        cooldown = 1.3
        var combat := player.get_node_or_null("Combat")
        if combat:
            combat.receive_damage(1)
    var heading := Vector3.ZERO
    var back := home - position
    back.y = 0.0
    if aggression > 0.0 and distance > 1.5 and distance < 14.0 and back.length() < 16.0:
        heading = toward.normalized()
    elif (aggression <= 0.0 or distance >= 14.0 or back.length() >= 16.0) and back.length() > 0.5:
        heading = back.normalized()
    if heading.length_squared() > 0.01:
        position += heading * speed * delta
        model.rotation.y = lerp_angle(model.rotation.y, atan2(heading.x, heading.z), minf(1.0, 8.0 * delta))
    position.y = get_parent().height_at(position.x, position.z)
    model.position.y = sin(clock * 3.0) * (0.12 if kind == "spirit" else 0.025)

func receive_spear_hit(amount: int) -> void:
    health -= amount
    aggression = 7.0
    if health <= 0:
        queue_free()

func description() -> String:
    return kind.capitalize() + ": keeps its distance unless struck. Give it space."
func add_hurtbox() -> void:
    var area := Area3D.new()
    area.name = "Hurtbox"
    area.collision_layer = 2
    area.collision_mask = 0
    area.position = Vector3(0, 1.0, 0)
    var shape := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.6
    capsule.height = 1.5
    shape.shape = capsule
    area.add_child(shape)
    add_child(area)
