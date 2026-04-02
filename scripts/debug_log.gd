extends Node

const LOG_DIR_PATH := "res://.godot/codex_logs"
const LATEST_LOG_NAME := "latest.jsonl"

var log_dir_path: String = ""
var session_log_path: String = ""
var latest_log_path: String = ""
var session_id: String = ""


func _ready() -> void:
	_initialize_paths()
	_reset_latest_log()
	info(
		"debug_log",
		"session_started",
		{
			"session_id": session_id,
			"latest_log_path": latest_log_path,
			"session_log_path": session_log_path,
		}
	)
	print("[DebugLog] latest log: %s" % latest_log_path)
	print("[DebugLog] session log: %s" % session_log_path)


func info(tag: String, message: String, data: Dictionary = {}) -> void:
	_write_entry("INFO", tag, message, data)


func warn(tag: String, message: String, data: Dictionary = {}) -> void:
	_write_entry("WARN", tag, message, data)


func error(tag: String, message: String, data: Dictionary = {}) -> void:
	_write_entry("ERROR", tag, message, data)


func get_latest_log_path() -> String:
	return latest_log_path


func get_session_log_path() -> String:
	return session_log_path


func _initialize_paths() -> void:
	var timestamp := Time.get_datetime_string_from_system().replace(":", "-").replace("T", "_")
	session_id = timestamp
	log_dir_path = ProjectSettings.globalize_path(LOG_DIR_PATH)
	latest_log_path = log_dir_path.path_join(LATEST_LOG_NAME)
	session_log_path = log_dir_path.path_join("session-%s.jsonl" % session_id)
	DirAccess.make_dir_recursive_absolute(log_dir_path)


func _reset_latest_log() -> void:
	var latest_file := FileAccess.open(latest_log_path, FileAccess.WRITE)
	if latest_file != null:
		latest_file.store_string("")
		latest_file.close()


func _write_entry(level: String, tag: String, message: String, data: Dictionary = {}) -> void:
	var entry := {
		"ts": Time.get_datetime_string_from_system(true),
		"level": level,
		"tag": tag,
		"message": message,
		"data": data,
	}
	var line := JSON.stringify(entry)
	_append_line(latest_log_path, line)
	_append_line(session_log_path, line)


func _append_line(path: String, line: String) -> void:
	if not FileAccess.file_exists(path):
		var create_file := FileAccess.open(path, FileAccess.WRITE)
		if create_file == null:
			push_warning("DebugLog failed to create log file: %s" % path)
			return
		create_file.close()

	var file := FileAccess.open(path, FileAccess.READ_WRITE)
	if file == null:
		push_warning("DebugLog failed to open log file: %s" % path)
		return

	file.seek_end()
	file.store_line(line)
	file.flush()
	file.close()
