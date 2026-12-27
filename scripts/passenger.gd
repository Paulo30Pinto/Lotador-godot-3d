extends CharacterBody3D

signal boarded

enum State { WAITING, WALKING_TO_TAXI, BOARDED }

const DestinationLabelScript := preload("res://scripts/destination_label.gd")

@export var walk_speed: float = 80.0
@export var boarding_target_path: NodePath

@export_group("Destino")
@export var destination: String = "CAMAMA"
@export var label_offset: Vector3 = Vector3(0, 2.5, 0)

var state: State = State.WAITING
var player_in_range: bool = false
var boarding_target: Node3D

@onready var sprite: Sprite3D = $Sprite3D
@onready var call_range: Area3D = $CallRange

# Regiões do atlas walk.png (64x64 frames)
const ATLAS_REGIONS := {
	"npc_rival_up": [
		Rect2(0, 0, 64, 64), Rect2(64, 0, 64, 64), Rect2(128, 0, 64, 64), Rect2(192, 0, 64, 64),
		Rect2(256, 0, 64, 64), Rect2(320, 0, 64, 64), Rect2(384, 0, 64, 64), Rect2(448, 0, 64, 64),
	],
	"npc_rivel_down": [
		Rect2(0, 128, 64, 64), Rect2(64, 128, 64, 64), Rect2(128, 128, 64, 64), Rect2(192, 128, 64, 64),
		Rect2(256, 128, 64, 64), Rect2(320, 128, 64, 64), Rect2(384, 128, 64, 64), Rect2(448, 128, 64, 64),
	],
	"npc_rivel_left": [
		Rect2(0, 64, 64, 64), Rect2(64, 64, 64, 64), Rect2(128, 64, 64, 64), Rect2(192, 64, 64, 64),
		Rect2(256, 64, 64, 64), Rect2(320, 64, 64, 64), Rect2(384, 64, 64, 64), Rect2(448, 64, 64, 64),
	],
}

var _current_anim := ""
var _frame_index := 0
var _anim_timer := 0.0
const ANIM_SPEED := 10.0

func _ready() -> void:
	add_to_group("passenger")
	_setup_label()
	_resolve_boarding_target()
	if call_range:
		call_range.monitoring = true
		if not call_range.body_entered.is_connected(_on_call_range_body_entered):
			call_range.body_entered.connect(_on_call_range_body_entered)
		if not call_range.body_exited.is_connected(_on_call_range_body_exited):
			call_range.body_exited.connect(_on_call_range_body_exited)
	_apply_animation("npc_rivel_down")

func _setup_label() -> void:
	var label := DestinationLabelScript.new()
	label.text = destination
	label.offset = label_offset
	add_child(label)

func _resolve_boarding_target() -> void:
	if boarding_target_path != NodePath():
		boarding_target = get_node_or_null(boarding_target_path)
	if boarding_target == null:
		var taxi := get_tree().get_first_node_in_group("taxi")
		if taxi:
			boarding_target = taxi.get_node_or_null("BoardingZone")
			if boarding_target == null:
				boarding_target = taxi
	if boarding_target == null:
		push_warning("Passenger: boarding_target não encontrado.")

func _physics_process(delta: float) -> void:
	match state:
		State.WAITING:
			velocity = Vector3.ZERO
			if player_in_range and Input.is_action_just_pressed("chamar"):
				_resolve_boarding_target()
				if boarding_target:
					state = State.WALKING_TO_TAXI
		State.WALKING_TO_TAXI:
			if boarding_target == null:
				_resolve_boarding_target()
				if boarding_target == null:
					return
			var to_target := boarding_target.global_position - global_position
			to_target.y = 0 # Manter no plano XZ
			if to_target.length() < 0.5:
				velocity = Vector3.ZERO
			else:
				velocity = to_target.normalized() * walk_speed
				_update_walk_animation(to_target, delta)
		State.BOARDED:
			velocity = Vector3.ZERO
	move_and_slide()

func _update_walk_animation(to_target: Vector3, delta: float) -> void:
	var anim_name := "npc_rivel_down"
	if abs(to_target.x) > abs(to_target.z):
		anim_name = "npc_rivel_left"
		sprite.flip_h = to_target.x > 0
	elif to_target.z < 0:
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
	atlas.atlas = load("res://assets/sprites/walk.png")
	atlas.region = region
	sprite.texture = atlas

func board() -> void:
	if state == State.BOARDED:
		return
	state = State.BOARDED
	hide()
	set_physics_process(false)
	if call_range:
		call_range.set_deferred("monitoring", false)
	boarded.emit()

func _on_call_range_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		player_in_range = true

func _on_call_range_body_exited(body: Node) -> void:
	if body.is_in_group("player"):
		player_in_range = false
