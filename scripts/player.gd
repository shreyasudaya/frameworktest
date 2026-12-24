extends CharacterBody3D

@export var walk_speed := 5.0
@export var run_speed := 8.5
@export var jump_speed := 8.0
var yaw := 0.0
var pitch := -0.32
var rig: Node3D
var arm: SpringArm3D
var visual: Node3D

func _ready() -> void:
    visual = preload("res://scripts/explorer_rig.gd").new()
    visual.name = "ExplorerVisual"
    add_child(visual)
    add_to_group("explorer")
    add_child(preload("res://scripts/interaction.gd").new())
    var combat = preload("res://scripts/combat.gd").new()
    combat.name = "Combat"
    add_child(combat)
    rig = Node3D.new()
    rig.name = "SmoothCameraRig"
    add_child(rig)
    rig.top_level = true
    rig.global_position = global_position + Vector3.UP * 1.4
    arm = SpringArm3D.new()
    arm.name = "CollisionSpringArm"
    arm.spring_length = 5.0
    arm.margin = 0.25
    rig.add_child(arm)
    arm.add_excluded_object(get_rid())
    var camera := Camera3D.new()
    camera.current = true
    camera.fov = 65.0
    arm.add_child(camera)
    var layer := CanvasLayer.new()
    add_child(layer)
    var hint := Label.new()
    hint.add_theme_font_size_override("font_size", 20)
    hint.text = "WASD move   |   Shift run   |   Space jump   |   Mouse look   |   Esc release mouse"
    hint.position = Vector2(16, 14)
    layer.add_child(hint)
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func make_part(mesh: Mesh, pos: Vector3, color: Color) -> void:
    var instance := MeshInstance3D.new()
    instance.mesh = mesh
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    instance.material_override = material
    instance.position = pos
    visual.add_child(instance)

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        yaw -= event.relative.x * 0.003
        pitch = clampf(pitch - event.relative.y * 0.003, -1.0, 0.45)
    if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    if event is InputEventMouseButton and event.pressed:
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _process(delta: float) -> void:
    rig.global_position = rig.global_position.lerp(global_position + Vector3.UP * 1.4, 1.0 - exp(-10.0 * delta))
    arm.rotation = Vector3(pitch, yaw, 0)

@export var ground_acceleration := 22.0
@export var air_acceleration := 7.0
@export var coyote_time := 0.12
@export var jump_buffer_time := 0.12
var coyote_remaining := 0.0
var jump_buffer_remaining := 0.0
func _physics_process(delta: float) -> void:
    var x := float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A))
    var z := float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W))
    var direction := (Basis(Vector3.UP, yaw) * Vector3(x, 0, z)).normalized()
    var speed := run_speed if Input.is_physical_key_pressed(KEY_SHIFT) else walk_speed
    var acceleration := ground_acceleration if is_on_floor() else air_acceleration
    velocity.x = move_toward(velocity.x, direction.x * speed, acceleration * delta)
    velocity.z = move_toward(velocity.z, direction.z * speed, acceleration * delta)
    coyote_remaining = coyote_time if is_on_floor() else maxf(0.0, coyote_remaining - delta)
    jump_buffer_remaining = jump_buffer_time if Input.is_action_just_pressed("ui_accept") else maxf(0.0, jump_buffer_remaining - delta)
    if not is_on_floor():
        velocity.y -= 22.0 * delta
    if coyote_remaining > 0.0 and jump_buffer_remaining > 0.0:
        velocity.y = jump_speed
        coyote_remaining = 0.0
        jump_buffer_remaining = 0.0
    if direction.length_squared() > 0.01:
        visual.rotation.y = lerp_angle(visual.rotation.y, atan2(direction.x, direction.z), 10.0 * delta)
    var fight := get_node_or_null("Combat")
    if fight != null and fight.get("dodge_time") > 0.0:
        var evade: Vector3 = fight.get("dodge_dir")
        velocity.x = evade.x * 7.5
        velocity.z = evade.z * 7.5
    elif fight != null and fight.get("phase") > 0.0:
        velocity.x *= 0.55
        velocity.z *= 0.55
    move_and_slide()

