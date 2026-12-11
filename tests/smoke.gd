extends Node

func _ready() -> void:
	var tree := get_tree()
	tree.root.theme = load("res://src/ui_theme.gd").build()

	Data.projects.clear()
	Data.save_projects()
	Data.add_project(Data.new_project("Тестовая игра", "smoke test"))

	var main: Control = load("res://src/main.gd").new()
	await tree.process_frame
	tree.root.add_child(main)
	await tree.process_frame
	await tree.process_frame
	_assert(main.get_child_count() > 0, "home screen created")
	var project_id: String = str(Data.projects[0]["id"])

	main.show_editor(project_id)
	await tree.process_frame
	await tree.process_frame
	_assert(main._current != null and main._current.get("project") != null, "editor screen")

	main.show_step_editor(project_id, -1)
	await tree.process_frame
	await tree.process_frame
	_assert(main._current != null, "step editor screen")

	main.show_play(project_id)
	await tree.process_frame
	await tree.process_frame
	_assert(main._current != null, "play screen (empty game)")

	main.show_export(project_id)
	await tree.process_frame
	await tree.process_frame
	_assert(main._current != null, "export screen")

	main.show_editor(project_id)
	await tree.process_frame
	await tree.process_frame
	var editor: Control = main._current
	editor.edit_step.emit(project_id, -1)
	await tree.process_frame
	var step_screen: Control = main._current
	step_screen._title.text = "Глава 1"
	step_screen._story.text = "Ты получил странное сообщение..."
	step_screen._code.text = "RUNE42"
	step_screen._hint.text = "Подсказка"
	step_screen._link.text = "https://example.com"
	step_screen._on_save()
	await tree.process_frame
	_assert(not Data.get_project(project_id).get("steps", []).is_empty(), "step saved")

	main.show_play(project_id)
	await tree.process_frame
	await tree.process_frame
	var play: Control = main._current
	_assert(play._progress_label.text.contains("Глава 1"), "play shows chapter 1")

	Data.projects.clear()
	Data.save_projects()
	_assert(Data.projects.is_empty(), "cleanup")
	print("SMOKE OK")
	get_tree().quit(0)

var _failed := false

func _assert(cond: bool, label: String) -> void:
	if not cond:
		_failed = true
		push_error("SMOKE FAILED: " + label)
		return
	print("OK: " + label)
