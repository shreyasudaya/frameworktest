extends Node

# Non-combat observations and environmental interaction.
var actor: CharacterBody3D
var prompt: Label
var note: Label
var timer := 0.0
var gesture := 0.0

func _ready() -> void:
    actor = get_parent() as CharacterBody3D
    var layer = CanvasLayer.new()
    add_child(layer)
    prompt = Label.new()
    prompt.add_theme_font_size_override("font_size", 22)
    prompt.position = Vector2(16, 48)
    prompt.add_theme_constant_override("outline_size", 4)
    prompt.add_theme_color_override("font_outline_color", Color.BLACK)
    layer.add_child(prompt)
    note = Label.new()
    note.add_theme_font_size_override("font_size", 22)
    note.position = Vector2(16, 84)
    note.size = Vector2(1100, 80)
    note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    note.add_theme_constant_override("outline_size", 4)
    note.add_theme_color_override("font_outline_color", Color.BLACK)
    layer.add_child(note)

func nearest() -> Node3D:
    var best: Node3D = null
    var distance := 8.0
    for animal in get_tree().get_nodes_in_group("wildlife"):
        var d = actor.global_position.distance_to(animal.global_position)
        if d < distance:
            distance = d
            best = animal
    return best

func at_water() -> bool:
    return Vector2(actor.global_position.x + 23.0, actor.global_position.z - 18.0).length() < 10.0

func _process(delta: float) -> void:
    gesture = maxf(gesture - delta, 0.0)
    var visual = actor.get_node("ExplorerVisual") as Node3D
    visual.position.y = lerpf(visual.position.y, -0.12 if gesture > 0.0 else 0.0, minf(delta * 12.0, 1.0))
    var animal = nearest()
    if animal:
        prompt.text = "E  observe " + animal.kind + "  |  Give wildlife space"
    elif at_water():
        prompt.text = "E  inspect the waterhole"
    else:
        prompt.text = "E  observe this habitat"
    if timer > 0.0:
        timer -= delta
        if timer <= 0.0:
            note.text = ""

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E:
        var animal = nearest()
        if animal:
            note.text = animal.description()
        elif at_water():
            note.text = "Seasonal water gathers here. Reeds fringe the damp margin; large animals visit the shore."
        elif actor.global_position.x > 25.0:
            note.text = "Foothills: exposed rock, sparse shrubs and hardy grasses climb toward higher ground."
        elif actor.global_position.z < -18.0:
            note.text = "Rainforest: broadleaf canopy shades ferns, vines, damp soil and fallen wood."
        else:
            note.text = "Savanna: grasses and scattered trees open toward a seasonal waterhole."
        timer = 6.0
        gesture = 0.7
