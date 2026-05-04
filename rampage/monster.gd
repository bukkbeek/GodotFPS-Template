extends CharacterBody3D

const GRAVITY := -20.0
const MOVE_SPEED := 2.8

# Physical scale
const BODY_HEIGHT := 5.5
const BODY_WIDTH := 2.8

# Attack settings
const BUILDING_ATTACK_RANGE := 11.0
const BUILDING_ATTACK_DAMAGE := 48.0
const BUILDING_ATTACK_INTERVAL := 1.6

const UNIT_SWEEP_RANGE := 6.0
const UNIT_SWEEP_DAMAGE := 52.0
const UNIT_SWEEP_INTERVAL := 3.5

# Monster is highly resistant to player weapons
const PLAYER_DAMAGE_RESIST := 0.07

var max_hp := 5000.0
var current_hp := 5000.0
var is_alive := true

var building_attack_timer := 0.0
var unit_sweep_timer := 1.5
var stomp_timer := 0.0

var body_mat: StandardMaterial3D = null
var health_label: Label3D = null
var attack_flash_active := false

func _ready() -> void:
	_build_visuals()
	_build_collision()
	# Collides with world (layer 1) only so it walks through NPCs
	collision_mask = 1

func _build_visuals() -> void:
	# Legs
	for side in [-0.42, 0.42]:
		var leg = MeshInstance3D.new()
		var leg_box = BoxMesh.new()
		leg_box.size = Vector3(BODY_WIDTH * 0.36, BODY_HEIGHT * 0.28, BODY_WIDTH * 0.38)
		leg.mesh = leg_box
		var leg_mat = StandardMaterial3D.new()
		leg_mat.albedo_color = Color(0.10, 0.03, 0.03)
		leg_mat.roughness = 0.9
		leg.material_override = leg_mat
		leg.position = Vector3(side * BODY_WIDTH, BODY_HEIGHT * 0.13, 0.0)
		add_child(leg)

	# Torso
	var torso = MeshInstance3D.new()
	var torso_box = BoxMesh.new()
	torso_box.size = Vector3(BODY_WIDTH, BODY_HEIGHT * 0.52, BODY_WIDTH * 0.72)
	torso.mesh = torso_box
	body_mat = StandardMaterial3D.new()
	body_mat.albedo_color = Color(0.17, 0.05, 0.05)
	body_mat.roughness = 0.88
	torso.material_override = body_mat
	torso.position.y = BODY_HEIGHT * 0.38
	add_child(torso)

	# Arms
	for side in [-1.0, 1.0]:
		var arm = MeshInstance3D.new()
		var arm_box = BoxMesh.new()
		arm_box.size = Vector3(BODY_WIDTH * 0.27, BODY_HEIGHT * 0.48, BODY_WIDTH * 0.27)
		arm.mesh = arm_box
		var arm_mat = StandardMaterial3D.new()
		arm_mat.albedo_color = Color(0.13, 0.04, 0.04)
		arm.material_override = arm_mat
		arm.position = Vector3(side * (BODY_WIDTH * 0.65), BODY_HEIGHT * 0.32, 0.0)
		add_child(arm)

	# Head
	var head = MeshInstance3D.new()
	var head_box = BoxMesh.new()
	head_box.size = Vector3(BODY_WIDTH * 0.72, BODY_HEIGHT * 0.24, BODY_WIDTH * 0.66)
	head.mesh = head_box
	var head_mat = StandardMaterial3D.new()
	head_mat.albedo_color = Color(0.13, 0.04, 0.04)
	head.material_override = head_mat
	head.position.y = BODY_HEIGHT * 0.70
	add_child(head)

	# Horns
	for side in [-0.28, 0.28]:
		var horn = MeshInstance3D.new()
		var horn_cyl = CylinderMesh.new()
		horn_cyl.top_radius = 0.05
		horn_cyl.bottom_radius = 0.18
		horn_cyl.height = 0.8
		horn.mesh = horn_cyl
		var horn_mat = StandardMaterial3D.new()
		horn_mat.albedo_color = Color(0.05, 0.03, 0.02)
		horn.material_override = horn_mat
		horn.position = Vector3(side * BODY_WIDTH, BODY_HEIGHT * 0.84, 0.0)
		horn.rotation.z = side * 0.3
		add_child(horn)

	# Glowing eyes
	for x_off in [-0.45, 0.45]:
		var eye = MeshInstance3D.new()
		var eye_sphere = SphereMesh.new()
		eye_sphere.radius = 0.20
		eye_sphere.height = 0.40
		eye.mesh = eye_sphere
		var eye_mat = StandardMaterial3D.new()
		eye_mat.albedo_color = Color(1.0, 0.05, 0.0)
		eye_mat.emission_enabled = true
		eye_mat.emission = Color(1.0, 0.0, 0.0)
		eye_mat.emission_energy_multiplier = 5.0
		eye.material_override = eye_mat
		eye.position = Vector3(x_off, BODY_HEIGHT * 0.70, -BODY_WIDTH * 0.30)
		add_child(eye)

	# Health label above head
	health_label = Label3D.new()
	health_label.text = _hp_text()
	health_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	health_label.modulate = Color(1.0, 0.25, 0.25)
	health_label.font_size = 26
	health_label.position.y = BODY_HEIGHT + 1.5
	add_child(health_label)

func _build_collision() -> void:
	var cs = CollisionShape3D.new()
	var capsule = CapsuleShape3D.new()
	capsule.radius = BODY_WIDTH * 0.46
	capsule.height = BODY_HEIGHT * 0.88
	cs.shape = capsule
	cs.position.y = BODY_HEIGHT * 0.44
	add_child(cs)

func _physics_process(delta: float) -> void:
	if not is_alive:
		return

	if not is_on_floor():
		velocity.y += GRAVITY * delta

	building_attack_timer -= delta
	unit_sweep_timer -= delta
	stomp_timer -= delta

	# March steadily toward level end (-Z)
	velocity.x = 0.0
	velocity.z = -MOVE_SPEED

	# Bob slightly up/down for a weighty feel
	if stomp_timer <= 0.0:
		stomp_timer = 0.5

	# Attack nearby buildings
	if building_attack_timer <= 0.0:
		_attack_nearby_buildings()
		building_attack_timer = BUILDING_ATTACK_INTERVAL

	# Sweep nearby units
	if unit_sweep_timer <= 0.0:
		_sweep_nearby_units()
		unit_sweep_timer = UNIT_SWEEP_INTERVAL

	move_and_slide()

	if health_label:
		health_label.text = _hp_text()

func _attack_nearby_buildings() -> void:
	var hit_any := false
	for b in get_tree().get_nodes_in_group("buildings"):
		if not is_instance_valid(b):
			continue
		if b.get("is_collapsed"):
			continue
		if global_position.distance_to(b.global_position) < BUILDING_ATTACK_RANGE:
			b.take_damage(BUILDING_ATTACK_DAMAGE)
			hit_any = true
	if hit_any:
		_flash_attack()

func _sweep_nearby_units() -> void:
	var hit_any := false
	var target_groups := ["military", "civilians"]
	for g in target_groups:
		for unit in get_tree().get_nodes_in_group(g):
			if not is_instance_valid(unit):
				continue
			if global_position.distance_to(unit.global_position) < UNIT_SWEEP_RANGE:
				if unit.has_method("take_damage"):
					unit.take_damage(UNIT_SWEEP_DAMAGE)
					hit_any = true

	# Also swipe the player if standing too close
	var player = Global.player
	if player and is_instance_valid(player):
		if global_position.distance_to(player.global_position) < UNIT_SWEEP_RANGE:
			var push_dir = (player.global_position - global_position).normalized()
			player.get_damage(UNIT_SWEEP_DAMAGE, push_dir, true)
			hit_any = true

	if hit_any:
		_flash_attack()

func _flash_attack() -> void:
	if attack_flash_active or not body_mat:
		return
	attack_flash_active = true
	var orig := body_mat.albedo_color
	body_mat.albedo_color = Color(0.85, 0.08, 0.08)
	await get_tree().create_timer(0.14).timeout
	if is_instance_valid(self) and body_mat:
		body_mat.albedo_color = orig
	attack_flash_active = false

# Called by weapon raycast hits
func get_damage(damage: float, _direction: Vector3) -> void:
	if not is_alive:
		return
	current_hp -= damage * PLAYER_DAMAGE_RESIST
	if current_hp <= 0.0:
		current_hp = 0.0
		_die()

func _die() -> void:
	is_alive = false
	visible = false
	queue_free()

func _hp_text() -> String:
	return "THE MONSTER  %d / %d" % [int(max(0, current_hp)), int(max_hp)]
