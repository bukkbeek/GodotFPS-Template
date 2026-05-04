extends Node3D

# ── Layout constants ────────────────────────────────────────────────────────
const LEVEL_LENGTH   := 215.0   # Road runs Z = +5 → -210
const LEVEL_HALF_Z   := 105.0   # Road centre at Z = -LEVEL_HALF_Z + 5

const ROAD_HALF_W    := 7.0     # Half-width of tarmac strip
const SIDEWALK_W     := 2.5     # Each pavement strip

# Building centre sits this far from level centre-line
const BLDG_CENTER_X  := 13.5

# ── Scripts we spawn at runtime ─────────────────────────────────────────────
var BuildingScript   = preload("res://rampage/building.gd")
var MonsterScript    = preload("res://rampage/monster.gd")
var CultistScript    = preload("res://rampage/npc_cultist.gd")
var MilitaryScript   = preload("res://rampage/npc_military.gd")
var CivilianScript   = preload("res://rampage/npc_civilian.gd")
var ExtractionScript = preload("res://rampage/extraction_point.gd")

# ── Runtime state ───────────────────────────────────────────────────────────
var monster_node: Node3D = null
var game_state := "active"      # active | extracted | dead

# HUD elements
var objective_label: Label      = null
var threat_label:    Label      = null
var extract_label:   Label      = null
var status_label:    Label      = null

# ── Entry point ─────────────────────────────────────────────────────────────
func _ready() -> void:
	_build_ground_and_road()
	_build_buildings()
	_build_street_props()
	_build_end_walls()
	_spawn_monster()
	_spawn_cultists()
	_spawn_military()
	_spawn_civilians()
	_create_extraction_point()
	_build_hud_overlay()
	Global.player_dead.connect(_on_player_dead)

func _process(_delta: float) -> void:
	if game_state == "active":
		_update_hud()

# ────────────────────────────────────────────────────────────────────────────
#  WORLD CONSTRUCTION
# ────────────────────────────────────────────────────────────────────────────

func _build_ground_and_road() -> void:
	# Wide dirt/concrete ground beneath everything
	_static_box(
		Vector3(0, -0.25, -LEVEL_HALF_Z + 5),
		Vector3(70.0, 0.5, LEVEL_LENGTH + 20),
		Color(0.28, 0.23, 0.18)
	)

	# Tarmac road
	_static_box(
		Vector3(0, 0.02, -LEVEL_HALF_Z + 5),
		Vector3(ROAD_HALF_W * 2, 0.1, LEVEL_LENGTH + 8),
		Color(0.14, 0.14, 0.14)
	)

	# Centre-line dashes
	for i in range(22):
		var dash = MeshInstance3D.new()
		var db = BoxMesh.new()
		db.size = Vector3(0.28, 0.02, 2.8)
		dash.mesh = db
		var dm = StandardMaterial3D.new()
		dm.albedo_color = Color(0.90, 0.86, 0.12)
		dash.material_override = dm
		dash.position = Vector3(0, 0.12, -(4.0 + i * 9.5))
		add_child(dash)

	# Pavements
	for side in [-1, 1]:
		_static_box(
			Vector3(side * (ROAD_HALF_W + SIDEWALK_W), 0.06, -LEVEL_HALF_Z + 5),
			Vector3(SIDEWALK_W * 2, 0.12, LEVEL_LENGTH + 8),
			Color(0.50, 0.48, 0.44)
		)

func _build_buildings() -> void:
	var z_spots: Array[float] = [
		-18.0, -40.0, -62.0, -84.0, -106.0, -128.0, -150.0, -172.0
	]
	for z in z_spots:
		for side in [-1, 1]:
			var w := randf_range(9.5, 14.0)
			var h := randf_range(8.5, 22.0)
			var d := randf_range(7.0, 11.0)
			var bnode := StaticBody3D.new()
			bnode.set_script(BuildingScript)
			# setup() adds children before entering scene tree — valid in Godot 4
			bnode.setup(w, h, d)
			bnode.position = Vector3(side * BLDG_CENTER_X, 0.0, z)
			add_child(bnode)
			bnode.add_to_group("buildings")

func _build_street_props() -> void:
	# Lamp posts every ~18 units on both pavements
	var lamp_zs: Array[float] = [
		-10.0, -28.0, -46.0, -64.0, -82.0,
		-100.0, -118.0, -136.0, -154.0, -172.0, -190.0
	]
	for z in lamp_zs:
		for side in [-1, 1]:
			_make_lamp_post(Vector3(side * (ROAD_HALF_W + SIDEWALK_W * 1.6), 0, z))

	# Abandoned cars blocking parts of the road
	var car_spots := [
		Vector3(-4.0, 0, -58.0),
		Vector3( 4.5, 0, -102.0),
		Vector3(-4.0, 0, -145.0),
		Vector3( 3.5, 0, -170.0),
	]
	for pos in car_spots:
		_make_car(pos)

	# Entry traffic cones
	for x in [-5.5, -2.5, 2.5, 5.5]:
		_make_cone(Vector3(x, 0, 4.0))

func _build_end_walls() -> void:
	# Invisible boundary walls at the sides so the player stays on the street
	for side in [-1, 1]:
		var wall := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = Vector3(1.0, 20.0, LEVEL_LENGTH + 20)
		cs.shape = shape
		wall.add_child(cs)
		wall.position = Vector3(side * (BLDG_CENTER_X + 10.0), 5.0, -LEVEL_HALF_Z + 5)
		add_child(wall)

# ────────────────────────────────────────────────────────────────────────────
#  PROP HELPERS
# ────────────────────────────────────────────────────────────────────────────

func _make_lamp_post(pos: Vector3) -> void:
	var root := StaticBody3D.new()

	# Pole
	var pole := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius    = 0.08
	cyl.bottom_radius = 0.10
	cyl.height        = 5.5
	pole.mesh = cyl
	var pm := StandardMaterial3D.new()
	pm.albedo_color = Color(0.28, 0.28, 0.30)
	pole.material_override = pm
	pole.position.y = 2.75
	root.add_child(pole)

	var pole_cs := CollisionShape3D.new()
	var pcyl := CylinderShape3D.new()
	pcyl.radius = 0.10
	pcyl.height = 5.5
	pole_cs.shape = pcyl
	pole_cs.position.y = 2.75
	root.add_child(pole_cs)

	# Globe
	var globe := MeshInstance3D.new()
	var gsphere := SphereMesh.new()
	gsphere.radius = 0.28
	gsphere.height  = 0.56
	globe.mesh = gsphere
	var gm := StandardMaterial3D.new()
	gm.albedo_color         = Color(1.0, 0.95, 0.78)
	gm.emission_enabled     = true
	gm.emission             = Color(1.0, 0.92, 0.72)
	gm.emission_energy_multiplier = 2.5
	globe.material_override = gm
	globe.position.y        = 5.7
	root.add_child(globe)

	root.position = pos
	add_child(root)

func _make_car(pos: Vector3) -> void:
	var root := StaticBody3D.new()
	var mi := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(1.85, 1.15, 4.0)
	mi.mesh = box
	var mat := StandardMaterial3D.new()
	var palette := [
		Color(0.55, 0.10, 0.10),
		Color(0.10, 0.18, 0.55),
		Color(0.12, 0.12, 0.12),
		Color(0.65, 0.60, 0.12),
		Color(0.22, 0.22, 0.22),
	]
	mat.albedo_color = palette[randi() % palette.size()]
	mat.roughness = 0.5
	mi.material_override = mat
	mi.position.y = 0.58
	root.add_child(mi)

	var cs := CollisionShape3D.new()
	var bshape := BoxShape3D.new()
	bshape.size = Vector3(1.85, 1.15, 4.0)
	cs.shape = bshape
	cs.position.y = 0.58
	root.add_child(cs)

	# Slightly random rotation so they look abandoned
	root.rotation.y = randf_range(-0.25, 0.25)
	root.position   = pos
	add_child(root)

func _make_cone(pos: Vector3) -> void:
	var root := StaticBody3D.new()
	var mi := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius    = 0.0
	cyl.bottom_radius = 0.18
	cyl.height        = 0.65
	mi.mesh = cyl
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.38, 0.0)
	mi.material_override = mat
	mi.position.y = 0.32
	root.add_child(mi)
	var cs := CollisionShape3D.new()
	var cshape := CylinderShape3D.new()
	cshape.radius = 0.18
	cshape.height = 0.65
	cs.shape = cshape
	cs.position.y = 0.32
	root.add_child(cs)
	root.position = pos
	add_child(root)

# Convenience: make a static body from a box
func _static_box(centre: Vector3, size: Vector3, color: Color) -> StaticBody3D:
	var body := StaticBody3D.new()
	var mi := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mi.mesh = box
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mi.material_override = mat
	body.add_child(mi)
	var cs := CollisionShape3D.new()
	var bshape := BoxShape3D.new()
	bshape.size = size
	cs.shape = bshape
	body.add_child(cs)
	body.position = centre
	add_child(body)
	return body

# ────────────────────────────────────────────────────────────────────────────
#  ENTITY SPAWNING
# ────────────────────────────────────────────────────────────────────────────

func _spawn_monster() -> void:
	monster_node = CharacterBody3D.new()
	monster_node.set_script(MonsterScript)
	monster_node.position = Vector3(0, 0, -32)
	add_child(monster_node)
	monster_node.add_to_group("monster")

func _spawn_cultists() -> void:
	# Pack of cultists staggered behind the monster at level start
	var offsets := [
		Vector3(-2.5, 0,  8.0),
		Vector3( 2.5, 0,  9.5),
		Vector3(-1.5, 0, 13.0),
		Vector3( 3.0, 0, 14.5),
		Vector3( 0.0, 0, 18.0),
	]
	for off in offsets:
		var node := CharacterBody3D.new()
		node.set_script(CultistScript)
		node.position = monster_node.position + off
		add_child(node)
		node.add_to_group("cultists")

func _spawn_military() -> void:
	var positions := [
		Vector3(-5.0, 0, -75.0),
		Vector3( 5.5, 0, -77.0),
		Vector3(-4.0, 0, -92.0),
		Vector3( 5.0, 0, -95.0),
		Vector3( 0.0, 0, -108.0),
		Vector3(-5.5, 0, -122.0),
		Vector3( 4.5, 0, -124.0),
	]
	for pos in positions:
		var node := CharacterBody3D.new()
		node.set_script(MilitaryScript)
		node.position = pos
		add_child(node)
		node.add_to_group("military")

func _spawn_civilians() -> void:
	var positions := [
		Vector3(-3.0, 0, -44.0),
		Vector3( 4.0, 0, -49.0),
		Vector3(-5.5, 0, -60.0),
		Vector3( 5.5, 0, -63.0),
		Vector3(-2.0, 0, -72.0),
		Vector3( 3.0, 0, -84.0),
		Vector3(-5.0, 0, -98.0),
		Vector3( 5.0, 0, -103.0),
		Vector3(-2.5, 0, -114.0),
		Vector3( 4.0, 0, -128.0),
	]
	for pos in positions:
		var node := CharacterBody3D.new()
		node.set_script(CivilianScript)
		node.position = pos
		add_child(node)
		node.add_to_group("civilians")

func _create_extraction_point() -> void:
	var ep := Area3D.new()
	ep.set_script(ExtractionScript)
	ep.position = Vector3(0, 0.5, -198.0)
	add_child(ep)
	ep.extraction_reached.connect(_on_extraction_reached)

# ────────────────────────────────────────────────────────────────────────────
#  HUD OVERLAY
# ────────────────────────────────────────────────────────────────────────────

func _build_hud_overlay() -> void:
	var overlay := CanvasLayer.new()
	overlay.layer = 10          # Sits above the existing ammo/health HUD
	add_child(overlay)

	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(root)

	# ── Objective banner (top-centre) ──
	objective_label = _make_label(
		root,
		"OBJECTIVE: Reach the extraction point at the far end of the street",
		17, Color(0.95, 0.92, 0.85),
		Control.PRESET_CENTER_TOP,
		Vector2(-360, 14), Vector2(720, 36)
	)
	_apply_bg(objective_label, Color(0, 0, 0, 0.55))
	objective_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	# ── Monster threat (bottom-left) ──
	threat_label = _make_label(
		root,
		"MONSTER: DISTANT",
		15, Color(0.6, 1.0, 0.6),
		Control.PRESET_BOTTOM_LEFT,
		Vector2(18, -88), Vector2(260, 34)
	)
	_apply_bg(threat_label, Color(0.40, 0, 0, 0.65))

	# ── Extraction distance (bottom-right) ──
	extract_label = _make_label(
		root,
		"EXTRACTION: 200 m",
		15, Color(0.5, 1.0, 0.6),
		Control.PRESET_BOTTOM_RIGHT,
		Vector2(-278, -88), Vector2(260, 34)
	)
	extract_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_apply_bg(extract_label, Color(0, 0.25, 0, 0.65))

	# ── Big status message (centre screen) ──
	status_label = _make_label(
		root,
		"",
		34, Color(1, 1, 1),
		Control.PRESET_CENTER,
		Vector2(-380, -80), Vector2(760, 160)
	)
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	# ── Colour legend (top-left corner) ──
	var legend := _make_label(
		root,
		"  PURPLE = Cultist   GREEN = Military   YELLOW = Civilian   [GREEN ZONE] = Extraction",
		12, Color(0.88, 0.88, 0.88),
		Control.PRESET_TOP_LEFT,
		Vector2(8, 8), Vector2(820, 26)
	)
	_apply_bg(legend, Color(0, 0, 0, 0.40))

func _make_label(parent: Control, text: String, font_size: int, color: Color,
		preset: int, offset: Vector2, sz: Vector2) -> Label:
	var lbl := Label.new()
	lbl.text = text
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", color)
	lbl.set_anchors_preset(preset)
	lbl.position = offset
	lbl.size     = sz
	parent.add_child(lbl)
	return lbl

func _apply_bg(lbl: Label, color: Color) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = color
	sb.corner_radius_top_left     = 4
	sb.corner_radius_top_right    = 4
	sb.corner_radius_bottom_left  = 4
	sb.corner_radius_bottom_right = 4
	sb.content_margin_left   = 10
	sb.content_margin_right  = 10
	sb.content_margin_top    = 5
	sb.content_margin_bottom = 5
	lbl.add_theme_stylebox_override("normal", sb)

# ────────────────────────────────────────────────────────────────────────────
#  HUD UPDATE
# ────────────────────────────────────────────────────────────────────────────

func _update_hud() -> void:
	var player := Global.player
	if not player:
		return

	# Extraction distance
	var ext_dist := abs(player.global_position.z - (-198.0))
	extract_label.text = "EXTRACTION: %.0f m" % ext_dist

	# Monster threat
	if monster_node and is_instance_valid(monster_node):
		var mdist := player.global_position.distance_to(monster_node.global_position)
		if mdist < 8.0:
			threat_label.text = "MONSTER: !!!DANGER!!!"
			threat_label.add_theme_color_override("font_color", Color(1.0, 0.1, 0.1))
		elif mdist < 22.0:
			threat_label.text = "MONSTER: VERY CLOSE"
			threat_label.add_theme_color_override("font_color", Color(1.0, 0.5, 0.1))
		elif mdist < 45.0:
			threat_label.text = "MONSTER: NEARBY"
			threat_label.add_theme_color_override("font_color", Color(1.0, 0.92, 0.1))
		else:
			threat_label.text = "MONSTER: DISTANT"
			threat_label.add_theme_color_override("font_color", Color(0.55, 1.0, 0.55))
	else:
		threat_label.text = "MONSTER: NEUTRALIZED"
		threat_label.add_theme_color_override("font_color", Color(0.4, 1.0, 0.4))

# ────────────────────────────────────────────────────────────────────────────
#  GAME EVENTS
# ────────────────────────────────────────────────────────────────────────────

func _on_extraction_reached() -> void:
	if game_state != "active":
		return
	game_state = "extracted"
	status_label.text = "EXTRACTION SUCCESSFUL!\nMISSION COMPLETE"
	status_label.add_theme_color_override("font_color", Color(0.2, 1.0, 0.5))
	objective_label.text = "YOU ESCAPED THE RAMPAGE!"
	await get_tree().create_timer(6.0).timeout
	get_tree().paused = true

func _on_player_dead() -> void:
	if game_state != "active":
		return
	game_state = "dead"
	status_label.text = "YOU DIED\n\nPress ESC to quit"
	status_label.add_theme_color_override("font_color", Color(1.0, 0.1, 0.1))
