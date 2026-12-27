extends CharacterBody3D
## Passageiro em 2.5D: espera na paragem com o destino em cima,
## e caminha até ao BoardingZone do táxi quando o Nelo o chama.

signal boarded

enum State { WAITING, WALKING_TO_TAXI, BOARDED }

const DestinationLabel := preload("res://scripts/destination_label_3d.gd")

@export var walk_speed: float = 0.9
## Aponte para o BoardingZone (Area3D) do táxi no Inspector
@export var boarding_target_path: NodePath

@export_group("Destino")
## Nome do destino mostrado no rótulo em cima do passageiro
@export var destination: String = "CAMAMA"
## Posição do rótulo em relação ao centro do passageiro
@export var label_offset: Vector3 = Vector3(0, 1.9, 0)

var state: State = State.WAITING
var player_in_range: bool = false
var boarding_target: Node3D

@onready var sprite: AnimatedSprite3D = $AnimatedSprite3D
@onready var call_range: Area3D = $CallRange

func _ready() -> void:
	add_to_group("passenger")
	_setup_label()
	_resolve_boarding_target()
	if call_range:
		call_range.monitoring = true
		call_range.monitorable = true
		if not call_range.body_entered.is_connected(_on_call_range_body_entered):
			call_range.body_entered.connect(_on_call_range_body_entered)
		if not call_range.body_exited.is_connected(_on_call_range_body_exited):
			call_range.body_exited.connect(_on_call_range_body_exited)

func _setup_label() -> void:
	var label := DestinationLabel.new()
	label.text = destination
	label.offset = label_offset
	add_child(label)

func _resolve_boarding_target() -> void:
	if boarding_target_path != NodePath():
		boarding_target = get_node_or_null(boarding_target_path)
	# Fallback: procura automaticamente o BoardingZone do táxi na cena
	if boarding_target == null:
		var taxi := get_tree().get_first_node_in_group("taxi")
		if taxi:
			boarding_target = taxi.get_node_or_null("BoardingZone")
			if boarding_target == null:
				boarding_target = taxi
	if boarding_target == null:
		push_warning("Passenger3D: boarding_target não encontrado. Atribua boarding_target_path no Inspector.")

func _physics_process(_delta: float) -> void:
	match state:
		State.WAITING:
			velocity = Vector3.ZERO
			if player_in_range and Input.is_action_just_pressed("chamar"):
				_resolve_boarding_target()
				if boarding_target:
					state = State.WALKING_TO_TAXI
					print("Passageiro a caminho do táxi!")
				else:
					print("Passageiro: sem alvo de embarque!")
		State.WALKING_TO_TAXI:
			if boarding_target == null:
				_resolve_boarding_target()
				if boarding_target == null:
					return
			var to_target: Vector3 = boarding_target.global_position - global_position
			if to_target.length() < 0.35:
				velocity = Vector3.ZERO
				# Fica à espera que a BoardingZone do táxi chame board()
			else:
				velocity = to_target.normalized() * walk_speed
				_update_walk_animation(to_target)
		State.BOARDED:
			velocity = Vector3.ZERO
	move_and_slide()

func _update_walk_animation(to_target: Vector3) -> void:
	if abs(to_target.x) > abs(to_target.z):
		sprite.flip_h = to_target.x > 0
		sprite.play("npc_rivel_left")
	elif to_target.z < 0:
		sprite.play("npc_rival_up")
	else:
		sprite.play("npc_rivel_down")

func board() -> void:
	if state == State.BOARDED:
		return
	state = State.BOARDED
	hide()  # esconde também o rótulo (é filho do passageiro)
	set_physics_process(false)
	if call_range:
		call_range.set_deferred("monitoring", false)
	boarded.emit()

func _on_call_range_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		player_in_range = true
		print("Lotador perto do passageiro — pressione ESPAÇO para chamar")

func _on_call_range_body_exited(body: Node) -> void:
	if body.is_in_group("player"):
		player_in_range = false
