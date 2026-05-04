extends Area3D

signal extraction_reached

const ZONE_WIDTH := 14.0
const ZONE_DEPTH := 10.0
const PULSE_SPEED := 2.0

var pulse_t := 0.0
var emissive_mat: StandardMaterial3D = null
var zone_label: Label3D = null

func _ready() -> void:
	_build_visuals()
	_build_trigger()
	body_entered.connect(_on_body_entered)

func _build_visuals() -> void:
	# Glowing floor pad
	var pad = MeshInstance3D.new()
	var pad_box = BoxMesh.new()
	pad_box.size = Vector3(ZONE_WIDTH, 0.06, ZONE_DEPTH)
	pad.mesh = pad_box
	emissive_mat = StandardMaterial3D.new()
	emissive_mat.albedo_color = Color(0.1, 0.9, 0.35, 0.75)
	emissive_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	emissive_mat.emission_enabled = true
	emissive_mat.emission = Color(0.1, 0.9, 0.35)
	emissive_mat.emission_energy_multiplier = 2.0
	pad.material_override = emissive_mat
	add_child(pad)

	# Corner beacons
	var corners := [
		Vector3(-ZONE_WIDTH * 0.46, 0.0, -ZONE_DEPTH * 0.46),
		Vector3( ZONE_WIDTH * 0.46, 0.0, -ZONE_DEPTH * 0.46),
		Vector3(-ZONE_WIDTH * 0.46, 0.0,  ZONE_DEPTH * 0.46),
		Vector3( ZONE_WIDTH * 0.46, 0.0,  ZONE_DEPTH * 0.46),
	]
	for corner in corners:
		var beacon = MeshInstance3D.new()
		var cyl = CylinderMesh.new()
		cyl.top_radius = 0.06
		cyl.bottom_radius = 0.06
		cyl.height = 7.0
		beacon.mesh = cyl
		var bmat = StandardMaterial3D.new()
		bmat.albedo_color = Color(0.15, 1.0, 0.4)
		bmat.emission_enabled = true
		bmat.emission = Color(0.15, 1.0, 0.4)
		bmat.emission_energy_multiplier = 4.0
		beacon.material_override = bmat
		beacon.position = corner + Vector3(0, 3.5, 0)
		add_child(beacon)

	# Floating label
	zone_label = Label3D.new()
	zone_label.text = "EXTRACTION POINT\n>>> ENTER TO ESCAPE <<<"
	zone_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	zone_label.modulate = Color(0.2, 1.0, 0.45)
	zone_label.font_size = 32
	zone_label.position.y = 5.0
	add_child(zone_label)

func _build_trigger() -> void:
	var cs = CollisionShape3D.new()
	var box_shape = BoxShape3D.new()
	box_shape.size = Vector3(ZONE_WIDTH, 3.5, ZONE_DEPTH)
	cs.shape = box_shape
	cs.position.y = 1.75
	add_child(cs)

func _process(delta: float) -> void:
	# Pulse the emissive energy for a beacon effect
	pulse_t += delta * PULSE_SPEED
	if emissive_mat:
		emissive_mat.emission_energy_multiplier = 1.5 + sin(pulse_t) * 0.8
	if zone_label:
		zone_label.modulate.a = 0.7 + sin(pulse_t * 1.3) * 0.3

func _on_body_entered(body: Node3D) -> void:
	if body == Global.player:
		extraction_reached.emit()
