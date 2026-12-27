extends Node3D
## Rótulo 2.5D (billboard) para personagens em mundo 3D.
## Mostra o destino numa "pílula" com texto (Label3D) e barra de
## progresso opcional por baixo (usada no táxi). Vira sempre para a câmera.

@export var text: String = "":
	set(value):
		text = value
		_refresh_label()
@export var font_size: int = 64:
	set(value):
		font_size = value
		_refresh_label()
@export var text_color: Color = Color.WHITE
@export var bg_color: Color = Color(0.09, 0.11, 0.15, 0.88)
## Distância do rótulo em relação ao nó pai (positivo = acima)
@export var offset: Vector3 = Vector3(0, 2.3, 0)

@export_group("Barra")
@export var show_bar: bool = false:
	set(value):
		show_bar = value
		_refresh_bar()
@export_range(0.0, 1.0, 0.01) var bar_value: float = 0.0:
	set(value):
		bar_value = clampf(value, 0.0, 1.0)
		_refresh_bar()
@export var bar_color: Color = Color(0.30, 0.85, 0.40)

const BAR_WIDTH := 1.1
const BAR_HEIGHT := 0.09
const BAR_Y := -0.36

var _label: Label3D
var _pill: MeshInstance3D
var _bar_bg: MeshInstance3D
var _bar_fill: MeshInstance3D

func _ready() -> void:
	position = offset

	_label = Label3D.new()
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label.no_depth_test = true
	_label.font_size = font_size
	_label.pixel_size = 0.006
	_label.outline_size = 16
	_label.outline_modulate = Color(0.12, 0.08, 0.04)
	_label.modulate = text_color
	add_child(_label)

	# Fundo da pílula, atrás do texto
	_pill = MeshInstance3D.new()
	var pill_mesh := QuadMesh.new()
	pill_mesh.size = Vector2(1.0, 0.42)
	var pill_mat := StandardMaterial3D.new()
	pill_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pill_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pill_mat.albedo_color = bg_color
	pill_mat.render_priority = -1
	_pill.mesh = pill_mesh
	_pill.material_override = pill_mat
	_pill.position = Vector3(0, 0, -0.02)
	_label.add_child(_pill)

	_bar_bg = _make_bar_quad(Color(0, 0, 0, 0.55))
	_bar_fill = _make_bar_quad(bar_color)
	_refresh_label()
	_refresh_bar()

func _make_bar_quad(color: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(BAR_WIDTH, BAR_HEIGHT)
	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = color
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.billboard_keep_scale = true
	mat.no_depth_test = true
	mat.render_priority = 1
	mi.mesh = quad
	mi.material_override = mat
	mi.position = Vector3(0, BAR_Y, 0)
	add_child(mi)
	return mi

func _refresh_label() -> void:
	if _label == null:
		return
	_label.text = text
	var width := maxf(1.0, text.length() * 0.115)
	if _pill and _pill.mesh is QuadMesh:
		(_pill.mesh as QuadMesh).size = Vector2(width + 0.25, 0.42)

func _refresh_bar() -> void:
	if _bar_bg == null or _bar_fill == null:
		return
	_bar_bg.visible = show_bar
	_bar_fill.visible = show_bar and bar_value > 0.001
	_bar_fill.scale = Vector3(maxf(bar_value, 0.001), 1.0, 1.0)
	_bar_fill.position.x = -BAR_WIDTH / 2.0 + BAR_WIDTH * bar_value / 2.0
