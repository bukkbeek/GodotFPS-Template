extends StaticBody3D

var building_width: float = 10.0
var building_height: float = 12.0
var building_depth: float = 8.0

const MAX_HP := 200.0
var current_hp: float = MAX_HP
var is_collapsed: bool = false

var body_mat: StandardMaterial3D = null
var hp_label: Label3D = null

func setup(w: float, h: float, d: float) -> void:
	building_width = w
	building_height = h
	building_depth = d
	_build_structure()

func _build_structure() -> void:
	var mi = MeshInstance3D.new()
	var box = BoxMesh.new()
	box.size = Vector3(building_width, building_height, building_depth)
	mi.mesh = box
	body_mat = StandardMaterial3D.new()
	var gray = randf_range(0.52, 0.78)
	body_mat.albedo_color = Color(gray, gray * 0.96, gray * 0.92)
	body_mat.roughness = 0.85
	mi.material_override = body_mat
	mi.position.y = building_height * 0.5
	add_child(mi)

	var cs = CollisionShape3D.new()
	var shape = BoxShape3D.new()
	shape.size = Vector3(building_width, building_height, building_depth)
	cs.shape = shape
	cs.position.y = building_height * 0.5
	add_child(cs)

	_add_windows(mi)

	hp_label = Label3D.new()
	hp_label.text = _hp_text()
	hp_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	hp_label.modulate = Color(1.0, 0.85, 0.25)
	hp_label.font_size = 22
	hp_label.position.y = building_height + 1.2
	add_child(hp_label)

	# Roof edge detail
	var roof = MeshInstance3D.new()
	var roof_box = BoxMesh.new()
	roof_box.size = Vector3(building_width + 0.3, 0.4, building_depth + 0.3)
	roof.mesh = roof_box
	var roof_mat = StandardMaterial3D.new()
	roof_mat.albedo_color = Color(0.25, 0.25, 0.3)
	roof.material_override = roof_mat
	roof.position.y = building_height + 0.2
	add_child(roof)

func _add_windows(parent_node: MeshInstance3D) -> void:
	var win_mat = StandardMaterial3D.new()
	win_mat.albedo_color = Color(0.35, 0.52, 0.72)
	win_mat.emission_enabled = true
	win_mat.emission = Color(0.3, 0.5, 0.7)
	win_mat.emission_energy_multiplier = 0.6

	var floors = max(1, int(building_height / 3.2))
	var cols = max(1, int(building_width / 2.8))

	for floor_i in range(floors):
		for col_i in range(cols):
			var win = MeshInstance3D.new()
			var win_box = BoxMesh.new()
			win_box.size = Vector3(0.75, 0.9, 0.06)
			win.mesh = win_box
			win.material_override = win_mat
			var x_step = building_width / float(cols)
			win.position = Vector3(
				-building_width * 0.5 + x_step * 0.5 + col_i * x_step,
				1.4 + floor_i * 3.0,
				building_depth * 0.5 + 0.04
			)
			parent_node.add_child(win)
			# Back face windows
			var win_back = win.duplicate()
			win_back.position.z = -building_depth * 0.5 - 0.04
			parent_node.add_child(win_back)

func take_damage(amount: float) -> void:
	if is_collapsed:
		return
	current_hp -= amount
	if hp_label:
		hp_label.text = _hp_text()
	_update_damage_visual()
	if current_hp <= 0:
		collapse()

# Called by weapon raycast (collider.get_damage)
func get_damage(damage: float, _direction: Vector3) -> void:
	take_damage(damage * 0.5)

func _update_damage_visual() -> void:
	if not body_mat:
		return
	var ratio = clamp(current_hp / MAX_HP, 0.0, 1.0)
	body_mat.albedo_color = body_mat.albedo_color.lerp(Color(0.32, 0.18, 0.1), 1.0 - ratio)

func collapse() -> void:
	if is_collapsed:
		return
	is_collapsed = true

	if hp_label:
		hp_label.visible = false

	# Disable collision so player can flee through rubble
	for child in get_children():
		if child is CollisionShape3D:
			child.set_deferred("disabled", true)

	# Warn player if nearby
	var player = Global.player
	if player and global_position.distance_to(player.global_position) < building_width * 0.85:
		player.get_damage(80.0, (player.global_position - global_position).normalized(), false)

	# Animated collapse: tilt and sink
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "position:y", position.y - building_height * 0.85, 3.2).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(self, "rotation:z", randf_range(-0.35, 0.35), 3.0).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_SINE)
	tween.set_parallel(false)
	tween.tween_callback(queue_free)

func _hp_text() -> String:
	return "HP %d/%d" % [max(0, int(current_hp)), int(MAX_HP)]
