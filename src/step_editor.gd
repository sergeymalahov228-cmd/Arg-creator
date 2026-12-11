extends Control

signal saved
signal cancelled

const ThemeBuilder := preload("res://src/ui_theme.gd")

var project_id := ""
var step_index := -1

var _title: LineEdit
var _story: TextEdit
var _code: LineEdit
var _hint: LineEdit
var _link: LineEdit
var _error: Label

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build()

func _build() -> void:
	var step := {}
	var project := Data.get_project(project_id)
	if project.is_empty():
		cancelled.emit()
		return
	var steps: Array = project.get("steps", [])
	if step_index >= 0 and step_index < steps.size():
		step = steps[step_index]

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		margin.add_theme_constant_override(side, 28)
	add_child(margin)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 16)
	margin.add_child(root)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 12)
	root.add_child(top)

	var back_btn := Button.new()
	back_btn.text = "←"
	back_btn.custom_minimum_size = Vector2(76, 0)
	back_btn.pressed.connect(func() -> void: cancelled.emit())
	top.add_child(back_btn)

	var heading := Label.new()
	if step_index >= 0:
		heading.text = "Глава %d" % (step_index + 1)
	else:
		heading.text = "Новая глава"
	heading.theme_type_variation = "Heading"
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(heading)

	_title = LineEdit.new()
	_title.text = str(step.get("title", ""))
	_title.placeholder_text = "Название главы"
	root.add_child(_title)

	var story_label := Label.new()
	story_label.text = "История / текст главы:"
	story_label.theme_type_variation = "Muted"
	root.add_child(story_label)

	_story = TextEdit.new()
	_story.text = str(step.get("story", ""))
	_story.placeholder_text = "Что происходит в этой части истории..."
	_story.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_story.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	root.add_child(_story)

	var code_label := Label.new()
	code_label.text = "Секретный код (его вводит игрок):"
	code_label.theme_type_variation = "Muted"
	root.add_child(code_label)

	_code = LineEdit.new()
	_code.text = str(step.get("code", ""))
	_code.placeholder_text = "Например: RUNE42"
	root.add_child(_code)

	_hint = LineEdit.new()
	_hint.text = str(step.get("hint", ""))
	_hint.placeholder_text = "Подсказка (необязательно)"
	root.add_child(_hint)

	_link = LineEdit.new()
	_link.text = str(step.get("link", ""))
	_link.placeholder_text = "Ссылка-улика (видео, картинка, пост)"
	root.add_child(_link)

	_error = Label.new()
	_error.theme_type_variation = "HintLabel"
	_error.visible = false
	root.add_child(_error)

	var save_btn := Button.new()
	save_btn.text = "СОХРАНИТЬ ГЛАВУ"
	save_btn.theme_type_variation = "PrimaryButton"
	save_btn.custom_minimum_size = Vector2(0, 76)
	save_btn.pressed.connect(_on_save)
	root.add_child(save_btn)

func _on_save() -> void:
	var title := _title.text.strip_edges()
	var code := _code.text.strip_edges()
	if title.is_empty() or code.is_empty():
		_error.text = "Заполни название и секретный код"
		_error.visible = true
		return
	var project := Data.get_project(project_id)
	if project.is_empty():
		cancelled.emit()
		return
	var steps: Array = project.get("steps", [])
	var step := {
		"title": title,
		"story": _story.text,
		"code": code,
		"hint": _hint.text.strip_edges(),
		"link": _link.text.strip_edges(),
	}
	if step_index >= 0 and step_index < steps.size():
		steps[step_index] = step
	else:
		steps.append(step)
	project["steps"] = steps
	Data.update_project(project)
	saved.emit()
