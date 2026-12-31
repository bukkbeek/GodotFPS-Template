extends Node3D


@onready var animation_player: AnimationPlayer = $AnimationPlayer

var bodies_in_range: int = 0

func _ready() -> void:
	# Start closed, without the door sound
	animation_player.play("door_close")
	animation_player.advance(animation_player.current_animation_length)

func open_door() -> void:
	animation_player.play("door_open")
	$DoorSFX.play()

func close_door() -> void:
	animation_player.play("door_close")
	$DoorSFX.play()


func _on_area_3d_body_entered(body: Node3D) -> void:
	if body.is_in_group("door_access"):
		bodies_in_range += 1
		if bodies_in_range == 1:
			open_door()


func _on_area_3d_body_exited(body: Node3D) -> void:
	if body.is_in_group("door_access"):
		bodies_in_range -= 1
		if bodies_in_range == 0:
			close_door()
