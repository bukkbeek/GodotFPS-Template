extends CharacterBody3D

# Military soldiers: patrol, engage the player on sight, and futilely
# shoot at the monster when it gets close.

const GRAVITY := -20.0
const PATROL_SPEED := 1.4
const CHASE_SPEED := 3.2

const VISION_RANGE := 20.0
const ATTACK_RANGE := 16.0       # Ranged combat
const ATTACK_DAMAGE := 18.0
const ATTACK_INTERVAL := 1.1
const MONSTER_FIRE_RANGE := 28.0
const MONSTER_FIRE_DAMAGE := 4.0  # Nearly useless against monster

const MAX_HP := 60.0
const PATROL_RADIUS := 6.0

var current_hp := MAX_HP
var is_alive := true
var attack_timer := 0.0
var patrol_timer := 0.0
var patrol_dir := Vector3.ZERO
var home_pos := Vector3.ZERO
var has_home := false

var body_mat: StandardMaterial3D = null

func _ready() -> void:
	_build_visuals()
	_build_collision()
	collision_layer = 2
	collision_mask = 1
	patrol_dir = _random_flat_dir()
	patrol_timer = randf_range(1.5, 4.0)

func _build_visuals() -> void:
	# Torso (blocky military uniform)
	var torso = MeshInstance3D.new()
	var torso_box = BoxMesh.new()
	torso_box.size = Vector3(0.52, 1.0, 0.32)
	torso.mesh = torso_box
	body_mat = StandardMaterial3D.new()
	body_mat.albedo_color = Color(0.14, 0.32, 0.14)  # Olive drab
	torso.material_override = body_mat
	torso.position.y = 0.88
	add_child(torso)

	# Legs
	for side in [-0.14, 0.14]:
		var leg = MeshInstance3D.new()
		var leg_box = BoxMesh.new()
		leg_box.size = Vector3(0.20, 0.55, 0.20)
		leg.mesh = leg_box
		var leg_mat = StandardMaterial3D.new()
		leg_mat.albedo_color = Color(0.10, 0.22, 0.10)
		leg.material_override = leg_mat
		leg.position = Vector3(side, 0.28, 0.0)
		add_child(leg)

	# Helmet
	var helmet = MeshInstance3D.new()
	var helmet_box = BoxMesh.new()
	helmet_box.size = Vector3(0.36, 0.28, 0.36)
	helmet.mesh = helmet_box
	var helmet_mat = StandardMaterial3D.new()
	helmet_mat.albedo_color = Color(0.08, 0.20, 0.08)
	helmet.material_override = helmet_mat
	helmet.position.y = 1.58
	add_child(helmet)

	# Rifle (simple box)
	var rifle = MeshInstance3D.new()
	var rifle_box = BoxMesh.new()
	rifle_box.size = Vector3(0.07, 0.07, 0.55)
	rifle.mesh = rifle_box
	var rifle_mat = StandardMaterial3D.new()
	rifle_mat.albedo_color = Color(0.08, 0.08, 0.08)
	rifle.material_override = rifle_mat
	rifle.position = Vector3(0.28, 1.05, -0.28)
	add_child(rifle)

	var label = Label3D.new()
	label.text = "MILITARY"
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.modulate = Color(0.3, 1.0, 0.3)
	label.font_size = 18
	label.position.y = 2.1
	add_child(label)

func _build_collision() -> void:
	var cs = CollisionShape3D.new()
	var capsule = CapsuleShape3D.new()
	capsule.radius = 0.28
	capsule.height = 1.65
	cs.shape = capsule
	cs.position.y = 0.82
	add_child(cs)

func _physics_process(delta: float) -> void:
	if not is_alive:
		return

	if not has_home:
		home_pos = global_position
		has_home = true

	if not is_on_floor():
		velocity.y += GRAVITY * delta

	attack_timer -= delta
	patrol_timer -= delta

	var player := Global.player
	var monsters := get_tree().get_nodes_in_group("monster")
	var monster: Node3D = monsters[0] if monsters.size() > 0 else null

	var player_dist := global_position.distance_to(player.global_position) if player else INF
	var monster_dist := global_position.distance_to(monster.global_position) if monster and is_instance_valid(monster) else INF

	if player and player_dist < VISION_RANGE:
		# Engage player first
		_face_toward(player.global_position, delta)
		if player_dist > ATTACK_RANGE * 0.65:
			_move_toward(player.global_position, CHASE_SPEED, delta)
		else:
			velocity.x = 0.0
			velocity.z = 0.0
		if attack_timer <= 0.0 and player_dist < ATTACK_RANGE:
			var dir := (player.global_position - global_position).normalized()
			player.get_damage(ATTACK_DAMAGE, dir, true)
			attack_timer = ATTACK_INTERVAL
			_flash_fire()
	elif monster and is_instance_valid(monster) and monster_dist < MONSTER_FIRE_RANGE:
		# Stand and futilely fire at monster
		velocity.x = 0.0
		velocity.z = 0.0
		_face_toward(monster.global_position, delta)
		if attack_timer <= 0.0:
			monster.get_damage(MONSTER_FIRE_DAMAGE, Vector3.ZERO)
			attack_timer = ATTACK_INTERVAL * 1.4
			_flash_fire()
	else:
		# Patrol near home
		if patrol_timer <= 0.0:
			patrol_dir = _random_flat_dir()
			patrol_timer = randf_range(2.0, 5.0)

		var to_home := (home_pos - global_position)
		to_home.y = 0.0
		if to_home.length() > PATROL_RADIUS:
			_move_toward(home_pos, PATROL_SPEED, delta)
		else:
			velocity.x = patrol_dir.x * PATROL_SPEED * 0.5
			velocity.z = patrol_dir.z * PATROL_SPEED * 0.5

	move_and_slide()

func _random_flat_dir() -> Vector3:
	return Vector3(randf_range(-1.0, 1.0), 0.0, randf_range(-1.0, 1.0)).normalized()

func _move_toward(target: Vector3, speed: float, delta: float) -> void:
	var dir := (target - global_position)
	dir.y = 0.0
	if dir.length() < 0.1:
		velocity.x = 0.0
		velocity.z = 0.0
		return
	dir = dir.normalized()
	velocity.x = dir.x * speed
	velocity.z = dir.z * speed
	_face_direction(dir, delta)

func _face_toward(target: Vector3, delta: float) -> void:
	var dir := (target - global_position)
	dir.y = 0.0
	_face_direction(dir.normalized(), delta)

func _face_direction(dir: Vector3, delta: float) -> void:
	if dir.length() > 0.05:
		rotation.y = lerp_angle(rotation.y, atan2(-dir.x, -dir.z), delta * 9.0)

func _flash_fire() -> void:
	if not body_mat:
		return
	var orig := body_mat.albedo_color
	body_mat.albedo_color = Color(0.9, 0.9, 0.5)
	await get_tree().create_timer(0.08).timeout
	if is_instance_valid(self) and body_mat:
		body_mat.albedo_color = orig

func take_damage(amount: float) -> void:
	current_hp -= amount
	if current_hp <= 0.0 and is_alive:
		_die()

func get_damage(damage: float, _direction: Vector3) -> void:
	take_damage(damage)

func _die() -> void:
	is_alive = false
	visible = false
	queue_free()
