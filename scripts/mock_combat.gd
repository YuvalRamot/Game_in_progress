extends Control

const MAIN_MENU_SCENE := "res://scenes/main.tscn"
const MOCK_BOARD_SCENE := preload("res://scenes/mock_board_3d.tscn")
const ROTATION_LABELS := ["Facing NE", "Facing SE", "Facing SW", "Facing NW"]

@onready var return_button: Button = $RootMargin/Layout/TopBar/ReturnButton
@onready var rotation_label: Label = $RootMargin/Layout/ContentRow/StagePanel/StageVBox/StageHeader/RotationLabel
@onready var rotate_left_button: Button = $RootMargin/Layout/ContentRow/StagePanel/StageVBox/StageHeader/RotateLeftButton
@onready var rotate_right_button: Button = $RootMargin/Layout/ContentRow/StagePanel/StageVBox/StageHeader/RotateRightButton
@onready var combat_viewport: SubViewportContainer = $RootMargin/Layout/ContentRow/StagePanel/StageVBox/CombatView
@onready var sub_viewport: SubViewport = $RootMargin/Layout/ContentRow/StagePanel/StageVBox/CombatView/SubViewport

var combat_view: Node = null


func _ready() -> void:
	DebugLog.info("scene.mock_combat", "ready", {"scene": get_tree().current_scene.scene_file_path})
	return_button.pressed.connect(_on_return_pressed)
	rotate_left_button.pressed.connect(_on_rotate_left_pressed)
	rotate_right_button.pressed.connect(_on_rotate_right_pressed)
	combat_viewport.resized.connect(_sync_viewport_size)
	call_deferred("_bind_combat_view")
	return_button.grab_focus()


func _on_return_pressed() -> void:
	DebugLog.info("scene.mock_combat", "return_to_menu_pressed", {"target_scene": MAIN_MENU_SCENE})
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)


func _on_rotate_left_pressed() -> void:
	if combat_view == null:
		DebugLog.warn("scene.mock_combat", "rotate_left_pressed_without_board")
		return
	combat_view.rotate_left()
	DebugLog.info("scene.mock_combat", "rotate_left_pressed", {"rotation_step": combat_view.get_rotation_step()})
	_update_rotation_label()


func _on_rotate_right_pressed() -> void:
	if combat_view == null:
		DebugLog.warn("scene.mock_combat", "rotate_right_pressed_without_board")
		return
	combat_view.rotate_right()
	DebugLog.info("scene.mock_combat", "rotate_right_pressed", {"rotation_step": combat_view.get_rotation_step()})
	_update_rotation_label()


func _update_rotation_label() -> void:
	if combat_view == null:
		rotation_label.text = "Facing --"
		return
	rotation_label.text = ROTATION_LABELS[combat_view.get_rotation_step()]


func _sync_viewport_size() -> void:
	var size := combat_viewport.size
	if size.x <= 0.0 or size.y <= 0.0:
		return

	if combat_view != null:
		combat_view.resize_viewport(size)


func _bind_combat_view() -> void:
	combat_view = sub_viewport.get_node_or_null("MockBoard3D")
	if combat_view == null:
		var board_instance := MOCK_BOARD_SCENE.instantiate()
		board_instance.name = "MockBoard3D"
		sub_viewport.add_child(board_instance)
		combat_view = board_instance
		DebugLog.warn("scene.mock_combat", "board_was_missing_and_was_instantiated")

	if combat_view == null:
		DebugLog.error("scene.mock_combat", "board_bind_failed")
	else:
		DebugLog.info("scene.mock_combat", "board_bound", {"node_name": combat_view.name})
	_sync_viewport_size()
	_update_rotation_label()
