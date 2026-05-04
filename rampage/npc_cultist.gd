extends CharacterBody3D

# Cultists follow the monster loyally and attack the player on sight.

const GRAVITY := -20.0
const FOLLOW_SPEED := 3.5
const CHASE_SPEED := 3.0
const FLEE_SPEED := 4.5

const FOLLOW_DIST_MAX := 14.0   # Start catching up when farther than this
const FOLLOW_DIST_MIN := 6.0    # Slow down when this close to monster

const VISION_RANGE := 10.0
const ATTACK_RANGE := 2.2
const ATTACK_DAMAGE := 12.0
const ATTACK_INTERVAL := 1.6
const MAX_HP := 40.0

var current_hp := MAX_HP
var is_alive := true
var attack_timer := 0.0
var monster_ref: Node3D = null

var body_mat: StandardMaterial3D = null

func _ready() -> void:
	_build_visuals()
	_build_collision()
	collision_layer = 2
	collision_mask = 1

func _build_visuals() -> void:
	# Robed body
	var body = MeshInstance3D.new()
	var cap = CapsuleMesh.new()
	cap.radius = 0.30
	cap.height = 1.55
	body.mesh = cap
	body_mat = StandardMaterial3D.new()
	body_mat.albedo_color = Color(0.30, 0.04, 0.40)  # Deep purple robe
	body.material_override = body_mat
	body.position.y = 0.78
	add_child(body)

	# Hood
	var hood = MeshInstance3D.new()
	var hood_sphere = SphereMesh.new()
	hood_sphere.radius = 0.22
	hood_sphere.height = 0.38
	hood.mesh = hood_sphere
	var hood_mat = StandardMaterial3D.new()
	hood_mat.albedo_color = Color(0.18, 0.02, 0.25)
	hood.material_override = hood_mat
	hood.position.y = 1.72
	add_child(hood)

	# Faction label above head
	var label = Label3D.new()
	label.text = "CULTIST"
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.modulate = Color(0.75, 0.2, 1.0)
	label.font_size = 18
	label.position.y = 2.2
	add_child(label)

func _build_collision() -> void:
	var cs = CollisionShape3D.new()
	var capsule = CapsuleShape3D.new()
	capsule.radius = 0.30
	capsule.height = 1.55
	cs.shape = capsule
	cs.position.y = 0.78
	add_child(cs)

func _physics_process(delta: float) -> void:
	if not is_alive:
		return

	if not is_on_floor():
		velocity.y += GRAVITY * delta

	attack_timer -= delta

	_resolve_monster_ref()

	var player := Global.player
	var player_dist := INF
	if player and is_instance_valid(player):
		player_dist = global_position.distance_to(player.global_position)

	if player and player_dist < ATTACK_RANGE:
		# Melee player
		velocity.x = 0.0
		velocity.z = 0.0
		_face_toward(player.global_position, delta)
		if attack_timer <= 0.0:
			var dir = (player.global_position - global_position).normalized()
			player.get_damage(ATTACK_DAMAGE, dir, true)
			attack_timer = ATTACK_INTERVAL
			_flash_attack()
	elif player and player_dist < VISION_RANGE:
		# Chase player
		_move_toward(player.global_position, CHASE_SPEED, delta)
	elif monster_ref and is_instance_valid(monster_ref):
		# Follow monster at a loose pack distance
		var mdist = global_position.distance_to(monster_ref.global_position)
		if mdist > FOLLOW_DIST_MAX:
			_move_toward(monster_ref.global_position, FOLLOW_SPEED, delta)
		elif mdist > FOLLOW_DIST_MIN:
			# Walk at monster speed
			_move_toward(monster_ref.global_position, FOLLOW_SPEED * 0.6, delta)
		else:
			velocity.x = 0.0
			velocity.z = 0.0
	else:
		velocity.x = 0.0
		velocity.z = 0.0

	move_and_slide()

func _resolve_monster_ref() -> void:
	if monster_ref and is_instance_valid(monster_ref):
		return
	var monsters := get_tree().get_nodes_in_group("monster")
	if monsters.size() > 0:
		monster_ref = monsters[0]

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
		var target_y := atan2(-dir.x, -dir.z)
		rotation.y = lerp_angle(rotation.y, target_y, delta * 9.0)

func _flash_attack() -> void:
	if not body_mat:
		return
	var orig := body_mat.albedo_color
	body_mat.albedo_color = Color(1.0, 0.15, 0.15)
	await get_tree().create_timer(0.1).timeout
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
