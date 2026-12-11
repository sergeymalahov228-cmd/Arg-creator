extends Control

const HomeScreen := preload("res://src/home_screen.gd")
const EditorScreen := preload("res://src/editor_screen.gd")
const StepEditor := preload("res://src/step_editor.gd")
const PlayScreen := preload("res://src/play_screen.gd")
const ExportScreen := preload("res://src/export_screen.gd")
const ThemeBuilder := preload("res://src/ui_theme.gd")

var _current: Control

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	theme = ThemeBuilder.build()
	show_home()

func _switch(screen: Control) -> void:
	if is_instance_valid(_current):
		_current.queue_free()
	_current = screen
	add_child(screen)

func show_home() -> void:
	var s: Control = HomeScreen.new()
	s.open_editor.connect(show_editor)
	s.open_play.connect(show_play)
	s.open_export.connect(show_export)
	_switch(s)

func show_editor(target_project_id: String) -> void:
	var s: Control = EditorScreen.new()
	s.project_id = target_project_id
	s.back.connect(show_home)
	s.open_play.connect(show_play)
	s.open_export.connect(show_export)
	s.edit_step.connect(show_step_editor)
	_switch(s)

func show_step_editor(target_project_id: String, step_index: int) -> void:
	var s: Control = StepEditor.new()
	s.project_id = target_project_id
	s.step_index = step_index
	s.saved.connect(show_editor.bind(target_project_id))
	s.cancelled.connect(show_editor.bind(target_project_id))
	_switch(s)

func show_play(target_project_id: String) -> void:
	var s: Control = PlayScreen.new()
	s.project_id = target_project_id
	s.back.connect(show_home)
	_switch(s)

func show_export(target_project_id: String) -> void:
	var s: Control = ExportScreen.new()
	s.project_id = target_project_id
	s.back.connect(show_home)
	_switch(s)
