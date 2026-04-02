extends Control

const MOCK_COMBAT_SCENE := "res://scenes/mock_combat.tscn"

@onready var start_button: Button = $MenuMargin/MenuPanel/MenuContent/ButtonColumn/StartButton
@onready var options_button: Button = $MenuMargin/MenuPanel/MenuContent/ButtonColumn/OptionsButton
@onready var quit_button: Button = $MenuMargin/MenuPanel/MenuContent/ButtonColumn/QuitButton
@onready var options_dialog: AcceptDialog = $OptionsDialog


func _ready() -> void:
	DebugLog.info("scene.main_menu", "ready", {"scene": get_tree().current_scene.scene_file_path})
	start_button.pressed.connect(_on_start_pressed)
	options_button.pressed.connect(_on_options_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	start_button.grab_focus()


func _on_start_pressed() -> void:
	DebugLog.info("scene.main_menu", "start_pressed", {"target_scene": MOCK_COMBAT_SCENE})
	get_tree().change_scene_to_file(MOCK_COMBAT_SCENE)


func _on_options_pressed() -> void:
	DebugLog.info("scene.main_menu", "options_pressed")
	options_dialog.popup_centered(Vector2i(420, 180))


func _on_quit_pressed() -> void:
	DebugLog.info("scene.main_menu", "quit_pressed")
	get_tree().quit()
