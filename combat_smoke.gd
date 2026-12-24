extends SceneTree

var failures := 0
func check(ok: bool, label: String) -> void:
    if not ok:
        failures += 1
        printerr("FAIL: " + label)
func _initialize() -> void:
    call_deferred("_run")
func _run() -> void:
    var scene = load("res://scenes/main.tscn").instantiate()
    root.add_child(scene)
    var player = scene.get_node("Player")
    var combat = player.get_node("Combat")
    var predator = null
    var spirit = null
    for actor in get_nodes_in_group("combat_targets"):
        if actor.kind == "lion":
            predator = actor
        if actor.kind == "spirit":
            spirit = actor
    if predator == null or spirit == null:
        printerr("FAIL: encounter spawns missing")
        quit(1)
        return
    var forward = player.get_node("ExplorerVisual").global_basis.z.normalized()
    predator.global_position = player.global_position + forward * 1.2
    var initial_health = combat.health
    predator._physics_process(0.016)
    check(combat.health == initial_health and predator.aggression == 0.0, "predator passive")
    predator.global_position = player.global_position + forward * 1.2
    var hp = predator.health
    var key = InputEventKey.new()
    key.keycode = KEY_F
    key.pressed = (true)
    combat._unhandled_input(key)
    check(combat.phase > 0.0, "attack started")
    combat._physics_process(0.23)
    check(predator.health == hp - combat.damage and predator.aggression > 0.0, "hit and threat response")
    var old_phase = combat.phase
    combat._unhandled_input(key)
    check(combat.phase == old_phase, "attack cooldown")
    predator.global_position = player.global_position - forward * 1.2
    hp = predator.health
    combat.strike()
    check(predator.health == hp, "behind target missed")
    spirit.global_position = player.global_position + forward * 1.0
    combat.invulnerable = 0.0
    initial_health = combat.health
    spirit._physics_process(0.016)
    check(combat.health == initial_health - 1, "spirit attack")
    combat.receive_damage(1)
    check(combat.health == initial_health - 1, "invulnerability")
    combat.invulnerable = 0.0
    combat.receive_damage(combat.health)
    check(combat.health == combat.max_health and player.global_position == combat.spawn, "respawn")
    print("Combat smoke failures: ", failures)
    scene.free()
    quit(0 if failures == 0 else 1)