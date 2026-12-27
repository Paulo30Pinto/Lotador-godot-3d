extends CharacterBody3D
## O candongueiro em 2.5D: entra pela esquerda, para na paragem, lota e parte.

signal tutorial_completed

enum State { DRIVING_IN, STOPPED, DEPARTING }

const DestinationLabel := preload("res://scripts/destination_label_3d.gd")

@export var drive_speed: float = 3.2
## Ponto de entrada (fora do ecrã, à esquerda)
@export var start_point: Vector3 = Vector3(-26, 0, 0.6)
## Paragem no meio da estrada
@export var stop_point: Vector3 = Vector3(0, 0, 0.6)
## Saída à direita
@export var exit_point: Vector3 = Vector3(26, 0, 0.6)

@export_group("Destino")
## Nome do destino mostrado no rótulo em cima do táxi
@export var destination: String = "CAMAMA"
## Lugares do táxi (a barra verde do rótulo mostra quantos já estão ocupados)
@export var capacity: int = 4
## Posição do rótulo em relação ao centro do táxi
@export var label_offset: Vector3 = Vector3(0, 2.8, 0)

var state: State = State.DRIVING_IN
var passenger_boarded: bool = false
var passengers_aboard: int = 0
var _label: Node3D

@onready var boarding_zone: Area3D = $BoardingZone
@onready var taxi_sprite: Sprite3D = $TaxiSprite

func _ready() -> void:
	global_position = start_point
	_setup_label()
	if boarding_zone == null:
		push_error("Taxi3D: BoardingZone (Area3D) não encontrada! Adicione um Area3D chamado 'BoardingZone' como filho do táxi.")
		return
	boarding_zone.monitoring = true
	boarding_zone.monitorable = true
	if not boarding_zone.body_entered.is_connected(_on_boarding_zone_body_entered):
		boarding_zone.body_entered.connect(_on_boarding_zone_body_entered)
	add_to_group("taxi")

func _setup_label() -> void:
	_label = DestinationLabel.new()
	_label.text = destination
	_label.offset = label_offset
	_label.show_bar = true
	_label.bar_value = 0.0
	add_child(_label)

func _physics_process(_delta: float) -> void:
	match state:
		State.DRIVING_IN:
			_move_towards(stop_point)
			if global_position.distance_to(stop_point) < 0.12:
				global_position = stop_point
				velocity = Vector3.ZERO
				state = State.STOPPED
				print("Taxi parou na paragem. Lotador pode chamar o passageiro (Espaço).")
		State.STOPPED:
			velocity = Vector3.ZERO
		State.DEPARTING:
			_move_towards(exit_point)
			if global_position.distance_to(exit_point) < 0.12:
				_finish_tutorial()
	move_and_slide()
	if absf(velocity.x) > 0.05:
		taxi_sprite.flip_h = velocity.x > 0.0

func _move_towards(target: Vector3) -> void:
	var to_target := target - global_position
	if to_target.length() > 0.1:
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
		print("Passageiro subiu no táxi!")
		await get_tree().create_timer(0.6).timeout
		state = State.DEPARTING
		print("Taxi a partir...")

func _finish_tutorial() -> void:
	velocity = Vector3.ZERO
	set_physics_process(false)
	print("Táxi lotado, viagem concluída!")
	tutorial_completed.emit()
