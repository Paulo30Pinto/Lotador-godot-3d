extends CharacterBody3D

signal tutorial_completed

enum State { DRIVING_IN, STOPPED, DEPARTING }

const DestinationLabelScript := preload("res://scripts/destination_label.gd")

@export var drive_speed: float = 150.0
@export var start_point: Vector3 = Vector3(-622, 0, 340)
@export var stop_point: Vector3 = Vector3(120, 0, 340)
@export var exit_point: Vector3 = Vector3(1873, 0, 338)

@export_group("Destino")
@export var destination: String = "CAMAMA"
@export var capacity: int = 4
@export var label_offset: Vector3 = Vector3(0, 3.0, 0)

var state: State = State.DRIVING_IN
var passenger_boarded: bool = false
var passengers_aboard: int = 0

var _label

@onready var boarding_zone: Area3D = $BoardingZone
@onready var van_model: Node3D = $VanModel

func _ready() -> void:
	global_position = start_point
	_setup_label()
	if boarding_zone == null:
		push_error("Taxi: BoardingZone não encontrada!")
		return
	boarding_zone.monitoring = true
	boarding_zone.monitorable = true
	if not boarding_zone.body_entered.is_connected(_on_boarding_zone_body_entered):
		boarding_zone.body_entered.connect(_on_boarding_zone_body_entered)
	add_to_group("taxi")

func _setup_label() -> void:
	_label = DestinationLabelScript.new()
	_label.text = destination
	_label.offset = label_offset
	_label.show_bar = true
	_label.bar_value = 0.0
	add_child(_label)

func _physics_process(_delta: float) -> void:
	match state:
		State.DRIVING_IN:
			_move_towards(stop_point)
			if global_position.distance_to(stop_point) < 4.0:
				global_position = stop_point
				velocity = Vector3.ZERO
				state = State.STOPPED
		State.STOPPED:
			velocity = Vector3.ZERO
		State.DEPARTING:
			_move_towards(exit_point)
			if global_position.distance_to(exit_point) < 4.0:
				_finish_tutorial()
	move_and_slide()

func _move_towards(target: Vector3) -> void:
	var to_target := target - global_position
	to_target.y = 0
	if to_target.length() > 2.0:
		velocity = to_target.normalized() * drive_speed
	else:
		velocity = Vector3.ZERO

func _on_boarding_zone_body_entered(body: Node) -> void:
	if state != State.STOPPED or passenger_boarded:
		return
	if body.is_in_group("passenger"):
		passenger_boarded = true
		if body.has_method("board"):
			body.board()
		passengers_aboard += 1
		if _label:
			_label.bar_value = float(passengers_aboard) / float(maxi(capacity, 1))
		await get_tree().create_timer(0.6).timeout
		state = State.DEPARTING

func _finish_tutorial() -> void:
	velocity = Vector3.ZERO
	set_physics_process(false)
	tutorial_completed.emit()
