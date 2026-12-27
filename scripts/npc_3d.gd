extends CharacterBody3D
## Peões de cenário em 2.5D: passeiam pela calçada e mudam de direção.

@export var speed: float = 0.6
@export var change_direction_time: float = 2.0
## Corredor da calçada onde os peões passeiam (eixo Z)
@export var walk_min_z: float = -3.4
@export var walk_max_z: float = -1.4

var direction := Vector3.RIGHT
var timer: float = 0.0

@onready var animated_sprite: AnimatedSprite3D = $AnimatedSprite3D

func _ready() -> void:
	_change_direction()

func _physics_process(delta: float) -> void:
	timer += delta
	if timer >= change_direction_time:
		timer = 0.0
		_change_direction()
	velocity = direction * speed
	move_and_slide()
	if global_position.z > walk_max_z or global_position.z < walk_min_z:
		global_position.z = clampf(global_position.z, walk_min_z, walk_max_z)
		direction.z = -direction.z
	_update_animation()

func _change_direction() -> void:
	var dirs := [Vector3.RIGHT, Vector3.LEFT, Vector3(0, 0, 1), Vector3(0, 0, -1)]
	direction = dirs[randi() % dirs.size()]

func _update_animation() -> void:
	if absf(direction.x) > 0.0:
		animated_sprite.flip_h = direction.x > 0
		animated_sprite.play("npc_rivel_left")
	elif direction.z < 0:
		animated_sprite.play("npc_rival_up")
	else:
		animated_sprite.play("npc_rivel_down")
