extends Node

const SAVE_PATH := "user://projects.json"

var projects: Array = []

func _ready() -> void:
	randomize()
	load_projects()

func load_projects() -> void:
	projects = []
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return
	var parsed = JSON.parse_string(f.get_as_text())
	if parsed is Array:
		projects = parsed

func save_projects() -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		push_error("ARG Creator: не удалось сохранить проекты")
		return
	f.store_string(JSON.stringify(projects, "\t"))

func new_project(project_name: String, description: String) -> Dictionary:
	return {
		"id": _gen_id(),
		"name": project_name,
		"description": description,
		"created": Time.get_datetime_string_from_system(),
		"progress": 0,
		"steps": [],
	}

func add_project(project: Dictionary) -> void:
	projects.append(project)
	save_projects()

func get_project(id: String) -> Dictionary:
	for p in projects:
		if typeof(p) == TYPE_DICTIONARY and str(p.get("id", "")) == id:
			return p
	return {}

func update_project(project: Dictionary) -> void:
	var id := str(project.get("id", ""))
	for i in projects.size():
		if typeof(projects[i]) == TYPE_DICTIONARY and str(projects[i].get("id", "")) == id:
			projects[i] = project
			break
	save_projects()

func delete_project(id: String) -> void:
	for i in projects.size():
		if typeof(projects[i]) == TYPE_DICTIONARY and str(projects[i].get("id", "")) == id:
			projects.remove_at(i)
			break
	save_projects()

func _gen_id() -> String:
	return "%d_%d" % [Time.get_unix_time_from_system() * 1000.0, randi() % 100000]
