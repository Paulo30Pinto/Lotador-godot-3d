extends Node3D
## Rótulo flutuante 3D estilo "pílula" que sempre olha para a camera.

@export var text: String = "":
	set(value):
		text = value
		_update_label()
@export var font_size: int = 48:
	set(value):
		font_size = value
		_update_label()
@export var text_color: Color = Color.WHITE
@export var bg_color: Color = Color(0.09, 0.11, 0.15, 0.88)
@export var offset: Vector3 = Vector3(0, 2.5, 0)

@export_group("Barra")
@export var show_bar: bool = false:
	set(value):
		show_bar = value
		_update_label()
@export_range(0.0, 1.0, 0.01) var bar_value: float = 0.0:
	set(value):
		bar_value = clampf(value, 0.0, 1.0)
		_update_label()
@export var bar_color: Color = Color(0.30, 0.85, 0.40)

var _label_3d: Label3D
var _bar_mesh: MeshInstance3D
var _bg_panel: MeshInstance3D

func _ready() -> void:
	_build_label()
	_update_label()

func _process(_delta: float) -> void:
	# Manter o rótulo na posição do pai + offset
	var parent_node := get_parent() as Node3D
	if parent_node:
		global_position = parent_node.global_position + offset
	# Billboarding: fazer o rótulo olhar para a camera
	var camera := get_viewport().get_camera_3d()
	if camera:
		look_at(camera.global_position, Vector3.UP)

func _build_label() -> void:
	# Background panel
	var panel_mesh := QuadMesh.new()
	panel_mesh.size = Vector2(4, 1.2)
	var panel_mat := StandardMaterial3D.new()
	panel_mat.albedo_color = bg_color
	panel_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	panel_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	panel_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	_bg_panel = MeshInstance3D.new()
	_bg_panel.mesh = panel_mesh
	_bg_panel.material_override = panel_mat
	_bg_panel.position = Vector3(0, 0, 0.01)
	add_child(_bg_panel)

	# Label text
	_label_3d = Label3D.new()
	_label_3d.font_size = font_size
	_label_3d.modulate = text_color
	_label_3d.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label_3d.no_depth_test = true
	_label_3d.pixel_size = 0.005
	_label_3d.position = Vector3(0, 0, 0.02)
	add_child(_label_3d)

	# Progress bar (opcional)
	if show_bar:
		var bar_bg_mesh := QuadMesh.new()
		bar_bg_mesh.size = Vector2(4, 0.15)
		var bar_bg_mat := StandardMaterial3D.new()
		bar_bg_mat.albedo_color = Color(0, 0, 0, 0.55)
		bar_bg_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		bar_bg_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		var bar_bg := MeshInstance3D.new()
		bar_bg.mesh = bar_bg_mesh
		bar_bg.material_override = bar_bg_mat
		bar_bg.position = Vector3(0, -0.7, 0.02)
		add_child(bar_bg)
		
		var bar_mesh := QuadMesh.new()
		bar_mesh.size = Vector2(4 * bar_value, 0.15)
		var bar_mat := StandardMaterial3D.new()
		bar_mat.albedo_color = bar_color
		bar_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		bar_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		_bar_mesh = MeshInstance3D.new()
		_bar_mesh.mesh = bar_mesh
		_bar_mesh.material_override = bar_mat
		_bar_mesh.position = Vector3(-2 + 2 * bar_value, -0.7, 0.03)
		add_child(_bar_mesh)

func _update_label() -> void:
	if _label_3d:
		_label_3d.text = text
		_label_3d.font_size = font_size
		_label_3d.modulate = text_color
	if _bg_panel:
		var mat := _bg_panel.material_override as StandardMaterial3D
		if mat:
			mat.albedo_color = bg_color
	if _bar_mesh and show_bar:
		var bar_mesh := _bar_mesh.mesh as QuadMesh
		if bar_mesh:
			bar_mesh.size = Vector2(4 * bar_value, 0.15)
		_bar_mesh.position = Vector3(-2 + 2 * bar_value, -0.7, 0.03)
