extends Node
# Prototype combat: timed thrust and recoverable health.
@export var reach := 2.8
@export var damage := 1
@export var max_health := 5
var health := 5
var phase := 0.0
var struck := false
var invulnerable := 0.0
var spawn := Vector3.ZERO
var spear: Node3D
var status: Label

var heavy := false
var buffered := false
var active_start := 0.43
var active_end := 0.25
var dodge_time := 0.0
var dodge_cooldown := 0.0
var dodge_dir := Vector3.ZERO
var hit_ids := {}
func _ready() -> void:
    spawn = get_parent().global_position
    health = max_health
    spear = Node3D.new()
    spear.position = Vector3(0.36, 1.0, 0.32)
    get_parent().visual.attach_spear(spear)
    var shaft := MeshInstance3D.new()
    var stick := CylinderMesh.new()
    stick.top_radius = 0.035
    stick.bottom_radius = 0.045
    stick.height = 2.2
    shaft.mesh = stick
    shaft.rotation.x = PI / 2.0
    var wood := StandardMaterial3D.new()
    wood.albedo_color = Color(0.30, 0.16, 0.08)
    shaft.material_override = wood
    spear.add_child(shaft)
    var tip := MeshInstance3D.new()
    var blade := CylinderMesh.new()
    blade.top_radius = 0.0
    blade.bottom_radius = 0.10
    blade.height = 0.36
    tip.mesh = blade
    tip.rotation.x = -PI / 2.0
    tip.position.z = 1.22
    spear.add_child(tip)
    var layer := CanvasLayer.new()
    add_child(layer)
    status = Label.new()
    status.position = Vector2(16, 140)
    status.add_theme_font_size_override("font_size", 20)
    layer.add_child(status)
    update_status()

func update_status() -> void:
    status.text = "Health %d/%d  |  F: light  R: heavy  Q: dodge" % [health, max_health]
func begin_attack(is_heavy: bool) -> void:
    heavy = is_heavy
    phase = 1.0 if heavy else 0.65
    active_start = 0.63 if heavy else 0.43
    active_end = 0.36 if heavy else 0.25
    damage = 2 if heavy else 1
    hit_ids.clear()
    struck = false
func _unhandled_input(event: InputEvent) -> void:
    if not (event is InputEventKey) or not event.pressed or event.echo:
        return
    if event.keycode == KEY_Q and dodge_cooldown <= 0.0:
        phase = 0.0
        buffered = false
        dodge_time = 0.36
        dodge_cooldown = 0.9
        invulnerable = maxf(invulnerable, 0.22)
        var actor := get_parent() as CharacterBody3D
        var x := float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A))
        var z := float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W))
        dodge_dir = (Basis(Vector3.UP, actor.yaw) * Vector3(x, 0, z)).normalized()
        if dodge_dir.length_squared() < 0.01:
            dodge_dir = -actor.visual.global_basis.z.normalized()
    elif event.keycode == KEY_F or event.keycode == KEY_R:
        if phase <= 0.0 and dodge_time <= 0.0:
            begin_attack(event.keycode == KEY_R)
        elif event.keycode == KEY_F and phase < 0.25:
            buffered = true
func _physics_process(delta: float) -> void:
    invulnerable = maxf(0.0, invulnerable - delta)
    dodge_time = maxf(0.0, dodge_time - delta)
    dodge_cooldown = maxf(0.0, dodge_cooldown - delta)
    var before := phase
    phase = maxf(0.0, phase - delta)
    if before > active_end and phase <= active_start and before > 0.0:
        struck = true
        strike()
    if before > 0.0 and phase <= 0.0 and buffered:
        buffered = false
        begin_attack(false)
func strike() -> void:
    var actor := get_parent() as CharacterBody3D
    var forward: Vector3 = actor.visual.global_basis.z
    forward.y = 0.0
    forward = forward.normalized()
    var origin := actor.global_position + Vector3.UP
    var space := actor.get_world_3d().direct_space_state
    var ball := SphereShape3D.new()
    ball.radius = 0.38
    var query := PhysicsShapeQueryParameters3D.new()
    query.shape = ball
    query.collision_mask = 2
    query.collide_with_areas = true
    query.collide_with_bodies = false
    var progress := clampf((active_start - phase) / (active_start - active_end), 0.0, 1.0)
    var tip_distance := lerpf(1.4, 2.2, progress)
    for i in 5:
        var distance := lerpf(0.75, tip_distance, float(i) / 4.0)
        query.transform = Transform3D(Basis.IDENTITY, origin + forward * distance)
        for hit in space.intersect_shape(query, 32):
            var target: Node3D = hit.collider.get_parent()
            if not target.is_in_group("combat_targets") or hit_ids.has(target.get_instance_id()):
                continue
            var ray := PhysicsRayQueryParameters3D.create(origin, target.global_position + Vector3.UP, 1, [actor.get_rid()])
            if not space.intersect_ray(ray).is_empty():
                continue
            hit_ids[target.get_instance_id()] = true
            target.receive_spear_hit(damage)
func receive_damage(amount: int) -> void:
    if invulnerable > 0.0:
        return
    invulnerable = 1.0
    phase = 0.0
    buffered = false
    health -= amount
    if health <= 0:
        health = max_health
        get_parent().global_position = spawn
        get_parent().velocity = Vector3.ZERO
    update_status()
