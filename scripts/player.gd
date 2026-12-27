extends CharacterBody3D

@onready var sprite: Sprite3D = $Sprite3D
const SPEED := 120.0
const RUN_MULTIPLIER := 1.65

enum Direction { DOWN, UP, LEFT, RIGHT }
var facing_direction: Direction = Direction.DOWN
var energy: float = 100.0
var sprint_enabled: bool = true

# Texturas dos frames de animação
const TEXTURES := {
	"idle_down": [preload("res://assets/sprites/player_sheet.png")],
	"idle_up": [preload("res://assets/sprites/player_sheet.png")],
	"idle_left": [preload("res://assets/sprites/player_sheet.png")],
	"run_down": [preload("res://assets/sprites/player_sheet.png")],
	"run_up": [preload("res://assets/sprites/player_sheet.png")],
	"run_left": [preload("res://assets/sprites/player_sheet.png")],
}

# Regiões do atlas para cada direção/animação
const ATLAS_REGIONS := {
	"idle_down": [Rect2(0, 0, 89, 116), Rect2(89, 0, 89, 116)],
	"idle_left": [Rect2(0, 232, 89, 116), Rect2(89, 232, 89, 116)],
	"idle_up": [Rect2(0, 116, 89, 116), Rect2(89, 116, 89, 116)],
	"run_down": [Rect2(178, 0, 89, 116), Rect2(267, 0, 89, 116), Rect2(356, 0, 89, 116), Rect2(445, 0, 89, 116)],
	"run_left": [Rect2(178, 232, 89, 116), Rect2(267, 232, 89, 116), Rect2(356, 232, 89, 116), Rect2(445, 232, 89, 116)],
	"run_up": [Rect2(178, 116, 89, 116), Rect2(267, 116, 89, 116), Rect2(356, 116, 89, 116), Rect2(445, 116, 89, 116)],
}

var _current_anim := ""
var _frame_index := 0
var _anim_timer := 0.0
const ANIM_SPEED := 8.0

func _ready() -> void:
	add_to_group("player")
	_apply_animation("idle_down")

func _physics_process(delta: float) -> void:
	var input_vector := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var speed := SPEED
	if Input.is_action_pressed("correr") and sprint_enabled and energy > 0.0:
		speed *= RUN_MULTIPLIER
	# Converter input 2D para movimento no plano XZ (3D)
	velocity = Vector3(input_vector.x * speed, 0, input_vector.y * speed)
	move_and_slide()
	_update_animation(input_vector, delta)

func _update_animation(input_vector: Vector2, delta: float) -> void:
	var is_moving := input_vector.length() > 0.1

	if is_moving:
		if abs(input_vector.x) > abs(input_vector.y):
			facing_direction = Direction.RIGHT if input_vector.x > 0 else Direction.LEFT
		else:
			facing_direction = Direction.DOWN if input_vector.y > 0 else Direction.UP

	var anim_name := ""
	match facing_direction:
		Direction.LEFT, Direction.RIGHT:
			anim_name = "run_left" if is_moving else "idle_left"
			sprite.flip_h = facing_direction == Direction.RIGHT
		Direction.UP:
			anim_name = "run_up" if is_moving else "idle_up"
		Direction.DOWN:
			anim_name = "run_down" if is_moving else "idle_down"

	if anim_name != _current_anim:
		_apply_animation(anim_name)
	elif is_moving:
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
	atlas.atlas = load("res://assets/sprites/player_sheet.png")
	atlas.region = region
	sprite.texture = atlas

func set_energy(value: float) -> void:
	energy = clampf(value, 0.0, 100.0)

func set_sprint_enabled(enabled: bool) -> void:
	sprint_enabled = enabled
