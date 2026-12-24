extends Node3D

# A shared ink-and-print treatment for the entire habitat.
var outline: ShaderMaterial
var seen := {}

func _ready() -> void:
    Engine.max_fps = 30
    outline = ShaderMaterial.new()
    outline.shader = preload("res://scripts/ink_outline.gdshader")
    add_child(preload("res://scripts/undergrowth.gd").new())
    style_tree(self)
    var layer := CanvasLayer.new()
    layer.layer = 0
    add_child(layer)
    var screen := ColorRect.new()
    screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
    var post := ShaderMaterial.new()
    post.shader = preload("res://scripts/comic_post.gdshader")
    screen.material = post
    layer.add_child(screen)
    screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var panel := Polygon2D.new()
    panel.polygon = PackedVector2Array([Vector2(6, 6), Vector2(835, 6), Vector2(816, 78), Vector2(6, 78)])
    panel.color = Color(0.055, 0.055, 0.10, 0.84)
    layer.add_child(panel)
    var stripe := Polygon2D.new()
    stripe.polygon = PackedVector2Array([Vector2(6, 6), Vector2(12, 6), Vector2(12, 78), Vector2(6, 78)])
    stripe.color = Color(1.0, 0.56, 0.30, 1.0)
    layer.add_child(stripe)

func style_tree(node: Node) -> void:
    if node is MeshInstance3D:
        var instance := node as MeshInstance3D
        if instance.mesh:
            for i in range(instance.mesh.get_surface_count()):
                var mat := instance.get_active_material(i)
                if mat is BaseMaterial3D and not seen.has(mat):
                    seen[mat] = true
                    mat.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
                    mat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
                    if not instance.mesh is ArrayMesh:
                        mat.next_pass = outline
    if node is Label:
        node.add_theme_color_override("font_color", Color(1.0, 0.94, 0.80))
        node.add_theme_color_override("font_outline_color", Color(0.04, 0.035, 0.08))
        node.add_theme_constant_override("outline_size", 3)
    for child in node.get_children():
        style_tree(child)
