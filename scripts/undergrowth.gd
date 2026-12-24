extends Node3D

# Shared low-cost brushlike tufts, distributed by habitat.
func _ready() -> void:
    var world = get_parent().get_node("World")
    var rng := RandomNumberGenerator.new()
    rng.seed = 9137
    var dry: Array[Transform3D] = []
    var green: Array[Transform3D] = []
    for i in range(2200):
        var x := rng.randf_range(-58.0, 58.0)
        var z := rng.randf_range(-58.0, 58.0)
        if Vector2(x + 23.0, z - 18.0).length() < 8.5:
            continue
        if x > 25.0 and rng.randf() < 0.6:
            continue
        var forest := z < -20.0 and x < 20.0
        var scale_factor := rng.randf_range(0.40, 0.80)
        var basis := Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3.ONE * scale_factor)
        var y := float(world.call("height_at", x, z)) - 0.03
        var transform := Transform3D(basis, Vector3(x, y, z))
        if forest:
            green.append(transform)
        else:
            dry.append(transform)
    add_patch(dry, Color(0.52, 0.40, 0.14))
    add_patch(green, Color(0.12, 0.29, 0.12))

func add_patch(transforms: Array[Transform3D], color: Color) -> void:
    var st := SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    for i in range(3):
        var a := TAU * float(i) / 3.0
        var side := Vector3(cos(a), 0.0, sin(a))
        st.add_vertex(-side * 0.12)
        st.add_vertex(side * 0.12)
        st.add_vertex(side * 0.13 + Vector3.UP * (0.48 + 0.09 * i))
    st.generate_normals()
    var mesh := st.commit()
    var multi := MultiMesh.new()
    multi.transform_format = MultiMesh.TRANSFORM_3D
    multi.mesh = mesh
    multi.instance_count = transforms.size()
    for i in range(transforms.size()):
        multi.set_instance_transform(i, transforms[i])
    var holder := MultiMeshInstance3D.new()
    holder.multimesh = multi
    holder.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.cull_mode = BaseMaterial3D.CULL_DISABLED
    mat.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
    mat.roughness = 1.0
    holder.material_override = mat
    add_child(holder)
