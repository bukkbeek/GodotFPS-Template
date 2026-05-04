extends CharacterBody3D

# Civilians wander aimlessly and panic-flee from the monster.
# They are neutral to the player but will be harmed by collateral damage.

const GRAVITY := -20.0
const WANDER_SPEED := 1.1
const FLEE_SPEED := 5.0
const FLEE_RANGE := 20.0
const MAX_HP := 20.0

var current_hp := MAX_HP
var is_alive := true
var wander_timer := 0.0
var wander_dir := Vector3.ZERO

func _ready() -> void:
	_build_visuals()
	_build_collision()
	collision_layer = 2
	collision_mask = 1
	wander_dir = _random_flat_dir()
	wander_timer = randf_range(1.5, 4.0)

func _build_visuals() -> void:
	# Civilian body - softer, tan colours
	var body = MeshInstance3D.new()
	var cap = CapsuleMesh.new()
	cap.radius = 0.26
	cap.height = 1.45
	body.mesh = cap
	var body_mat = StandardMaterial3D.new()
	body_mat.albedo_color = Color(0.82, 0.72, 0.52)
	body.material_override = body_mat
	body.position.y = 0.72
	add_child(body)

	var head = MeshInstance3D.new()
	var head_sphere = SphereMesh.new()
	head_sphere.radius = 0.19
	head_sphere.height = 0.38
	head.mesh = head_sphere
	var head_mat = StandardMaterial3D.new()
	head_mat.albedo_color = Color(0.78, 0.62, 0.48)
	head.material_override = head_mat
	head.position.y = 1.55
	add_child(head)

	var label = Label3D.new()
	label.text = "CIVILIAN"
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.modulate = Color(1.0, 0.95, 0.4)
	label.font_size = 18
	label.position.y = 2.05
	add_child(label)

func _build_collision() -> void:
	var cs = CollisionShape3D.new()
	var capsule = CapsuleShape3D.new()
	capsule.radius = 0.26
	capsule.height = 1.45
	cs.shape = capsule
	cs.position.y = 0.72
	add_child(cs)

func _physics_process(delta: float) -> void:
	if not is_alive:
		return

	if not is_on_floor():
		velocity.y += GRAVITY * delta

	var monsters := get_tree().get_nodes_in_group("monster")
	var fleeing := false

	for m in monsters:
		if not is_instance_valid(m):
			continue
		var dist := global_position.distance_to(m.global_position)
		if dist < FLEE_RANGE:
			# Panic: run directly away from monster
			var flee_dir := (global_position - m.global_position)
			flee_dir.y = 0.0
			if flee_dir.length() > 0.05:
				flee_dir = flee_dir.normalized()
				velocity.x = flee_dir.x * FLEE_SPEED
				velocity.z = flee_dir.z * FLEE_SPEED
				rotation.y = lerp_angle(rotation.y, atan2(-flee_dir.x, -flee_dir.z), delta * 10.0)
			fleeing = true
			break

	if not fleeing:
		wander_timer -= delta
		if wander_timer <= 0.0:
			wander_dir = _random_flat_dir()
			wander_timer = randf_range(2.0, 6.0)
		velocity.x = wander_dir.x * WANDER_SPEED
		velocity.z = wander_dir.z * WANDER_SPEED
		if wander_dir.length() > 0.05:
			rotation.y = lerp_angle(rotation.y, atan2(-wander_dir.x, -wander_dir.z), delta * 4.0)

	move_and_slide()

func _random_flat_dir() -> Vector3:
	return Vector3(randf_range(-1.0, 1.0), 0.0, randf_range(-1.0, 1.0)).normalized()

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
