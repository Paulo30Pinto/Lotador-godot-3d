extends Camera3D
## Câmera 2.5D: segue o jogador com ângulo elevado (vista de 3/4) e suavização.

@export var offset: Vector3 = Vector3(0, 11.0, 9.0)
@export var follow_speed: float = 5.0

func _ready() -> void:
	top_level = true
	_snap_to_parent()

func _process(delta: float) -> void:
	var parent := get_parent() as Node3D
	if parent == null:
		return
	var target := parent.global_position + offset
	global_position = global_position.lerp(target, 1.0 - exp(-follow_speed * delta))
	look_at(parent.global_position + Vector3(0, 0, -1.5))

func _snap_to_parent() -> void:
	var parent := get_parent() as Node3D
	if parent:
		global_position = parent.global_position + offset
		look_at(parent.global_position + Vector3(0, 0, -1.5))
