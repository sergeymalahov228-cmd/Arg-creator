extends Control

signal back
signal open_play(project_id: String)
signal open_export(project_id: String)
signal edit_step(project_id: String, step_index: int)

const ThemeBuilder := preload("res://src/ui_theme.gd")

var project_id := ""
var project := {}

var _name_edit: LineEdit
var _desc_edit: LineEdit
var _steps_box: VBoxContainer

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	project = Data.get_project(project_id)
	if project.is_empty():
		back.emit()
		return
	_build()

func _build() -> void:
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		margin.add_theme_constant_override(side, 28)
	add_child(margin)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 18)
	margin.add_child(root)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 12)
	root.add_child(top)

	var back_btn := Button.new()
	back_btn.text = "←"
	back_btn.custom_minimum_size = Vector2(76, 0)
	back_btn.pressed.connect(func() -> void: back.emit())
	top.add_child(back_btn)

	_name_edit = LineEdit.new()
	_name_edit.text = str(project.get("name", ""))
	_name_edit.placeholder_text = "Название игры"
	_name_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_name_edit.text_changed.connect(_on_name_changed)
	top.add_child(_name_edit)

	var play_btn := Button.new()
	play_btn.text = "▶"
	play_btn.theme_type_variation = "SuccesButton"
	play_btn.custom_minimum_size = Vector2(76, 0)
	play_btn.pressed.connect(func() -> void: open_play.emit(project_id))
	top.add_child(play_btn)

	var export_btn := Button.new()
	export_btn.text = "⇪"
	export_btn.custom_minimum_size = Vector2(76, 0)
	export_btn.pressed.connect(func() -> void: open_export.emit(project_id))
	top.add_child(export_btn)

	_desc_edit = LineEdit.new()
	_desc_edit.text = str(project.get("description", ""))
	_desc_edit.placeholder_text = "Описание / легенда игры"
	_desc_edit.text_changed.connect(_on_desc_changed)
	root.add_child(_desc_edit)

	var steps_title := Label.new()
	steps_title.text = "Главы"
	steps_title.theme_type_variation = "Heading"
	root.add_child(steps_title)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)

	_steps_box = VBoxContainer.new()
	_steps_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_steps_box.add_theme_constant_override("separation", 14)
	scroll.add_child(_steps_box)

	var add_btn := Button.new()
	add_btn.text = "+  ДОБАВИТЬ ГЛАВУ"
	add_btn.theme_type_variation = "PrimaryButton"
	add_btn.custom_minimum_size = Vector2(0, 74)
	add_btn.pressed.connect(func() -> void: edit_step.emit(project_id, -1))
	root.add_child(add_btn)

	_refresh_steps()

func _refresh_steps() -> void:
	for c in _steps_box.get_children():
		c.free()
	var steps: Array = project.get("steps", [])
	if steps.is_empty():
		var empty := Label.new()
		empty.text = "Глав пока нет. Добавь первую главу: история, подсказка и секретный код."
		empty.theme_type_variation = "Muted"
		empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_steps_box.add_child(empty)
		return
	for i in steps.size():
		_steps_box.add_child(_make_step_card(i, steps[i]))

func _make_step_card(index: int, step: Dictionary) -> Control:
	var card := PanelContainer.new()
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	card.add_child(row)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(v)

	var title_label := Label.new()
	title_label.text = "%d. %s" % [index + 1, str(step.get("title", "Без названия"))]
	title_label.theme_type_variation = "Heading"
	title_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	v.add_child(title_label)

	var code_label := Label.new()
	code_label.text = "Код: %s" % str(step.get("code", ""))
	code_label.theme_type_variation = "Muted"
	v.add_child(code_label)

	var edit_btn := Button.new()
	edit_btn.text = "Изменить"
	edit_btn.custom_minimum_size = Vector2(150, 0)
	edit_btn.pressed.connect(func() -> void: edit_step.emit(project_id, index))
	row.add_child(edit_btn)

	var del_btn := Button.new()
	del_btn.text = "✕"
	del_btn.theme_type_variation = "IconButton"
	del_btn.custom_minimum_size = Vector2(64, 0)
	del_btn.pressed.connect(_confirm_delete_step.bind(index))
	row.add_child(del_btn)

	return card

func _confirm_delete_step(index: int) -> void:
	var dlg := ConfirmationDialog.new()
	dlg.title = "Удалить главу?"
	dlg.dialog_text = "Глава будет удалена безвозвратно."
	dlg.ok_button_text = "Удалить"
	dlg.cancel_button_text = "Отмена"
	add_child(dlg)
	dlg.confirmed.connect(func() -> void:
		var steps: Array = project.get("steps", [])
		if index >= 0 and index < steps.size():
			steps.remove_at(index)
			project["steps"] = steps
			var prog := int(project.get("progress", 0))
			if prog > steps.size():
				project["progress"] = steps.size()
			Data.update_project(project)
			_refresh_steps()
	)
	dlg.popup_centered()

func _on_name_changed(text: String) -> void:
	project["name"] = text
	Data.update_project(project)

func _on_desc_changed(text: String) -> void:
	project["description"] = text
	Data.update_project(project)
