extends CharacterBody3D

@export var speed: float = 60.0
@export var change_direction_time: float = 2.0

var direction: Vector3 = Vector3.RIGHT
var timer: float = 0.0

@onready var sprite: Sprite3D = $Sprite3D

# Regiões do atlas character-spritesheet.png (64x64 frames)
const ATLAS_REGIONS := {
	"npc_rival_up": [
		Rect2(64, 512, 64, 64), Rect2(128, 512, 64, 64), Rect2(192, 512, 64, 64), Rect2(256, 512, 64, 64),
		Rect2(320, 512, 64, 64), Rect2(384, 512, 64, 64), Rect2(448, 512, 64, 64), Rect2(512, 512, 64, 64),
	],
	"npc_rivel_down": [
		Rect2(64, 640, 64, 64), Rect2(128, 640, 64, 64), Rect2(192, 640, 64, 64), Rect2(256, 640, 64, 64),
		Rect2(320, 640, 64, 64), Rect2(384, 640, 64, 64), Rect2(448, 640, 64, 64), Rect2(512, 640, 64, 64),
	],
	"npc_rivel_left": [
		Rect2(64, 576, 64, 64), Rect2(128, 576, 64, 64), Rect2(192, 576, 64, 64), Rect2(256, 576, 64, 64),
		Rect2(320, 576, 64, 64), Rect2(384, 576, 64, 64), Rect2(448, 576, 64, 64), Rect2(512, 576, 64, 64),
	],
}

var _current_anim := ""
var _frame_index := 0
var _anim_timer := 0.0
const ANIM_SPEED := 10.0

func _ready():
	_change_direction()
	_apply_animation("npc_rivel_down")

func _physics_process(delta):
	timer += delta
	
	if timer >= change_direction_time:
		timer = 0.0
		_change_direction()
	
	velocity = direction * speed
	move_and_slide()
	_update_animation(delta)

func _change_direction():
	var directions = [
		Vector3.RIGHT,
		Vector3.LEFT,
		Vector3.FORWARD,
		Vector3.BACK
	]
	direction = directions[randi() % directions.size()]

func _update_animation(delta: float):
	var anim_name := "npc_rivel_down"
	if direction.x > 0:
		anim_name = "npc_rivel_left"
		sprite.flip_h = true
	elif direction.x < 0:
		anim_name = "npc_rivel_left"
		sprite.flip_h = false
	elif direction.z < 0:
		anim_name = "npc_rival_up"
	else:
		anim_name = "npc_rivel_down"

	if anim_name != _current_anim:
		_apply_animation(anim_name)
	else:
		_anim_timer += delta
		if _anim_timer >= 1.0 / ANIM_SPEED:
			_anim_timer = 0.0
			_frame_index = (_frame_index + 1) % ATLAS_REGIONS[anim_name].size()
			_apply_frame(anim_name, _frame_index)

func _apply_animation(anim_name: String) -> void:
	_current_anim = anim_name
	_frame_index = 0
	_apply_frame(anim_name, 0)

func _apply_frame(anim_name: String, frame: int) -> void:
	var regions: Array = ATLAS_REGIONS[anim_name]
	if frame >= regions.size():
		return
	var region: Rect2 = regions[frame]
	var atlas := AtlasTexture.new()
	atlas.atlas = load("res://assets/sprites/character-spritesheet.png")
	atlas.region = region
	sprite.texture = atlas
