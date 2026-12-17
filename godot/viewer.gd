extends Node3D
# usage: godot --path godot --write-movie OUT.png --fixed-fps 10 --quit-after 4 -- DIR [LODS] [WIND] [square]
# Loads every NAME.glb, NAME.lod1.glb and NAME.lod2.glb in DIR at run time. Models stand in a row; with LODS > 1 each model is followed by its coarser levels.
# bocage.gdshader reads the vertex colours as albedo; WIND (the third argument, metres) sways each vertex by its TEXCOORD_0.x weight.

const SPACING := 1.25

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var dir := args[0] if args.size() > 0 else "."
	var lods := int(args[1]) if args.size() > 1 else 1
	var wind := float(args[2]) if args.size() > 2 else 0.0
	var names: Array = []
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".glb") and ".lod" not in f:
			names.append(f.get_basename())
	names.sort()
	# one cell per model; its levels of detail stand next to each other
	var x := 0.0
	var maxh := 0.1
	var cells: Array = []
	for n in names:
		var variants: Array = []
		var cw := 0.0
		for lod in range(lods):
			var p: String = dir + "/" + n + (".glb" if lod == 0 else ".lod%d.glb" % lod)
			if not FileAccess.file_exists(p):
				continue
			var doc := GLTFDocument.new()
			var st := GLTFState.new()
			if doc.append_from_file(p, st) != OK:
				push_error("cannot load " + p)
				continue
			var node: Node3D = doc.generate_scene(st)
			add_child(node)
			_skin(node, wind)
			var aabb := _aabb(node)
			if lod == 0:
				cw = max(aabb.size.x, aabb.size.z) * 1.12 + 0.5
				maxh = max(maxh, aabb.size.y)
			variants.append(node)
		for node in variants:
			(node as Node3D).position = Vector3(x + cw * 0.5, 0, 0)
			x += cw
		cells.append(n)
	var total := x
	var depth_step := 0.0
	# a ground, a sky and a sun
	var ground := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(total + 40.0, 80.0)
	ground.mesh = pm
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.25, 0.30, 0.17)
	gm.roughness = 1.0
	ground.material_override = gm
	ground.position = Vector3(total * 0.5, -0.01, 0.0)
	add_child(ground)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.62, 0.74, 0.88)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.72, 0.78, 0.9)
	env.ambient_light_energy = 0.4
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -35, 0)
	sun.light_energy = 1.0
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 80.0
	add_child(sun)
	var cam := Camera3D.new()
	var cx := total * 0.5
	cam.fov = 20.0
	# distance that fits both the width and the height (vertical fov 20 degrees); SQUARE frames for a square crop
	var vp := get_viewport().get_visible_rect().size
	var aspect: float = 1.0 if (args.size() > 3 and args[3] == "square") else vp.x / vp.y
	var seen := 2.0 * tan(deg_to_rad(10.0))
	var dist: float = max(total * 1.15 / aspect, maxh * 1.3) / seen + 0.4
	cam.position = Vector3(cx, maxh * 0.5, dist)
	add_child(cam)
	cam.look_at(Vector3(cx, maxh * 0.46, 0.0))
	cam.current = true

func _aabb(n: Node) -> AABB:
	var out := AABB()
	var first := true
	for c in n.find_children("*", "MeshInstance3D", true, false):
		var m := c as MeshInstance3D
		var a := m.global_transform * m.get_aabb()
		if first:
			out = a
			first = false
		else:
			out = out.merge(a)
	return out

func _tint(_n: Node, _lod: int) -> void:
	pass

func _skin(n: Node, wind: float) -> void:
	var mat := ShaderMaterial.new()
	mat.shader = load("res://bocage.gdshader")
	mat.set_shader_parameter("wind_strength", wind)
	for c in n.find_children("*", "MeshInstance3D", true, false):
		(c as MeshInstance3D).material_override = mat
