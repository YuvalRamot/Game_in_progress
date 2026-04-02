extends Node3D

@export var columns: int = 8
@export var rows: int = 7
@export var tile_size: Vector2 = Vector2(1.6, 1.6)
@export var tile_height: float = 0.06
@export var rotation_duration: float = 0.28
@export var camera_height: float = 12.5
@export var camera_distance: float = 11.5

var rotation_step: int = 0
var target_rotation_y: float = 0.0
var rotation_tween: Tween

const HERO_TILE := Vector2i(2, 5)
const ALLY_TILES := [Vector2i(1, 6), Vector2i(3, 6)]
const ENEMY_LEADER_TILE := Vector2i(5, 1)
const ENEMY_TILES := [Vector2i(4, 2), Vector2i(6, 2), Vector2i(5, 3)]
const DEPLOY_TILES := [Vector2i(1, 5), Vector2i(2, 5), Vector2i(3, 5), Vector2i(2, 6)]

@onready var board_pivot: Node3D = $BoardPivot
@onready var tile_layer: Node3D = $BoardPivot/Tiles
@onready var marker_layer: Node3D = $BoardPivot/Markers
@onready var prop_layer: Node3D = $BoardPivot/Props
@onready var camera_rig: Node3D = $CameraRig
@onready var camera: Camera3D = $CameraRig/Camera3D


func _ready() -> void:
	_build_board()
	_build_markers()
	_build_props()
	_center_board()
	_configure_camera()
	target_rotation_y = board_pivot.rotation.y
	DebugLog.info(
		"scene.mock_board_3d",
		"ready",
		{
			"columns": columns,
			"rows": rows,
			"tile_size": {"x": tile_size.x, "y": tile_size.y},
			"props": prop_layer.get_child_count(),
			"markers": marker_layer.get_child_count(),
		}
	)


func rotate_left() -> void:
	rotation_step = posmod(rotation_step - 1, 4)
	target_rotation_y += PI * 0.5
	DebugLog.info("scene.mock_board_3d", "rotate_left", {"rotation_step": rotation_step, "target_rotation_y": target_rotation_y})
	_tween_rotation()


func rotate_right() -> void:
	rotation_step = posmod(rotation_step + 1, 4)
	target_rotation_y -= PI * 0.5
	DebugLog.info("scene.mock_board_3d", "rotate_right", {"rotation_step": rotation_step, "target_rotation_y": target_rotation_y})
	_tween_rotation()


func get_rotation_step() -> int:
	return rotation_step


func resize_viewport(view_size: Vector2) -> void:
	if view_size.y <= 0.0:
		DebugLog.warn("scene.mock_board_3d", "resize_viewport_ignored", {"width": view_size.x, "height": view_size.y})
		return

	camera.size = max(12.0, float(max(columns, rows)) * 1.45)
	camera.near = 0.1
	camera.far = 100.0
	_configure_camera()
	DebugLog.info(
		"scene.mock_board_3d",
		"viewport_resized",
		{
			"width": view_size.x,
			"height": view_size.y,
			"camera_size": camera.size,
		}
	)


func _build_board() -> void:
	for child in tile_layer.get_children():
		child.queue_free()

	var tile_mesh := BoxMesh.new()
	tile_mesh.size = Vector3(tile_size.x * 0.92, tile_height, tile_size.y * 0.92)

	for row in range(rows):
		for column in range(columns):
			var tile := MeshInstance3D.new()
			tile.mesh = tile_mesh
			tile.position = _tile_position(Vector2i(column, row))
			tile.material_override = _tile_material((row + column) % 2 == 0)
			tile.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			tile_layer.add_child(tile)

			if DEPLOY_TILES.has(Vector2i(column, row)):
				var deploy_ring := MeshInstance3D.new()
				var deploy_mesh := CylinderMesh.new()
				deploy_mesh.top_radius = tile_size.x * 0.34
				deploy_mesh.bottom_radius = tile_size.x * 0.34
				deploy_mesh.height = 0.03
				deploy_ring.mesh = deploy_mesh
				deploy_ring.position = tile.position + Vector3(0.0, tile_height * 0.5 + 0.03, 0.0)
				deploy_ring.material_override = _deploy_material()
				deploy_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				tile_layer.add_child(deploy_ring)


func _build_markers() -> void:
	for child in marker_layer.get_children():
		child.queue_free()

	for tile in ALLY_TILES:
		marker_layer.add_child(_piece_marker(tile, Color(0.22, 0.63, 0.93), 0.28, 0.62))

	marker_layer.add_child(_piece_marker(HERO_TILE, Color(0.34, 0.82, 0.98), 0.38, 0.84))

	for tile in ENEMY_TILES:
		marker_layer.add_child(_piece_marker(tile, Color(0.69, 0.31, 0.27), 0.28, 0.62))

	marker_layer.add_child(_piece_marker(ENEMY_LEADER_TILE, Color(0.94, 0.42, 0.35), 0.42, 0.9))


func _build_props() -> void:
	for child in prop_layer.get_children():
		child.queue_free()

	prop_layer.add_child(_tree_cluster(Vector2i(0, 1)))
	prop_layer.add_child(_tree_cluster(Vector2i(6, 6)))
	prop_layer.add_child(_rock_group(Vector2i(7, 0)))


func _piece_marker(tile: Vector2i, color: Color, radius: float, height: float) -> Node3D:
	var root := Node3D.new()
	root.position = _tile_position(tile)

	var shadow := MeshInstance3D.new()
	var shadow_mesh := CylinderMesh.new()
	shadow_mesh.top_radius = radius * 1.05
	shadow_mesh.bottom_radius = radius * 1.15
	shadow_mesh.height = 0.03
	shadow.mesh = shadow_mesh
	shadow.position = Vector3(0.0, tile_height * 0.5 + 0.015, 0.0)
	shadow.material_override = _shadow_material()
	shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(shadow)

	var body := MeshInstance3D.new()
	var body_mesh := CylinderMesh.new()
	body_mesh.top_radius = radius
	body_mesh.bottom_radius = radius * 1.04
	body_mesh.height = height
	body.mesh = body_mesh
	body.position = Vector3(0.0, height * 0.5 + tile_height, 0.0)
	body.material_override = _unit_material(color)
	root.add_child(body)

	var cap := MeshInstance3D.new()
	var cap_mesh := SphereMesh.new()
	cap_mesh.radius = radius * 0.52
	cap_mesh.height = radius * 1.05
	cap.mesh = cap_mesh
	cap.position = body.position + Vector3(0.0, height * 0.42, 0.0)
	cap.material_override = _unit_material(color.lightened(0.08))
	root.add_child(cap)

	return root


func _tree_cluster(tile: Vector2i) -> Node3D:
	var cluster := Node3D.new()
	cluster.position = _tile_position(tile)

	for offset in [Vector3(-0.22, 0.0, -0.18), Vector3(0.18, 0.0, 0.12)]:
		var trunk := MeshInstance3D.new()
		var trunk_mesh := CylinderMesh.new()
		trunk_mesh.top_radius = 0.08
		trunk_mesh.bottom_radius = 0.1
		trunk_mesh.height = 0.6
		trunk.mesh = trunk_mesh
		trunk.position = offset + Vector3(0.0, 0.4, 0.0)
		trunk.material_override = _solid_material(Color(0.34, 0.22, 0.14))
		cluster.add_child(trunk)

		var crown := MeshInstance3D.new()
		var crown_mesh := SphereMesh.new()
		crown_mesh.radius = 0.34
		crown_mesh.height = 0.72
		crown.mesh = crown_mesh
		crown.position = offset + Vector3(0.0, 0.94, 0.0)
		crown.material_override = _solid_material(Color(0.24, 0.41, 0.27))
		cluster.add_child(crown)

	return cluster


func _rock_group(tile: Vector2i) -> Node3D:
	var group := Node3D.new()
	group.position = _tile_position(tile)

	for offset in [Vector3(-0.16, 0.0, 0.1), Vector3(0.18, 0.0, -0.12), Vector3(0.02, 0.0, -0.22)]:
		var rock := MeshInstance3D.new()
		var rock_mesh := SphereMesh.new()
		rock_mesh.radius = 0.18
		rock_mesh.height = 0.28
		rock.mesh = rock_mesh
		rock.position = offset + Vector3(0.0, 0.14, 0.0)
		rock.scale = Vector3(1.2, 0.75, 0.9)
		rock.material_override = _solid_material(Color(0.37, 0.39, 0.42))
		group.add_child(rock)

	return group


func _tile_position(tile: Vector2i) -> Vector3:
	return Vector3(
		(tile.x - (columns - 1) * 0.5) * tile_size.x,
		0.0,
		(tile.y - (rows - 1) * 0.5) * tile_size.y
	)


func _center_board() -> void:
	board_pivot.position = Vector3.ZERO


func _configure_camera() -> void:
	camera_rig.position = Vector3.ZERO
	camera_rig.rotation = Vector3(0,0,0.3)
	camera.position = Vector3(0.0, camera_height, camera_distance)
	camera.look_at(Vector3(0,0,0), Vector3(0,1,0))


func _tween_rotation() -> void:
	if rotation_tween and rotation_tween.is_valid():
		rotation_tween.kill()

	rotation_tween = create_tween()
	rotation_tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	rotation_tween.tween_property(board_pivot, "rotation:y", target_rotation_y, rotation_duration)


func _tile_material(is_even: bool) -> StandardMaterial3D:
	if is_even:
		return _solid_material(Color(0.16, 0.21, 0.19))
	return _solid_material(Color(0.20, 0.25, 0.22))


func _deploy_material() -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.90, 0.75, 0.35, 0.78)
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return material


func _unit_material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.55
	return material


func _shadow_material() -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.0, 0.0, 0.0, 0.22)
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return material


func _solid_material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.92
	return material
