extends Control

signal back

const ThemeBuilder := preload("res://src/ui_theme.gd")

var project_id := ""
var project := {}

var _status: Label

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
	root.add_theme_constant_override("separation", 16)
	margin.add_child(root)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 12)
	root.add_child(top)

	var back_btn := Button.new()
	back_btn.text = "←"
	back_btn.custom_minimum_size = Vector2(76, 0)
	back_btn.pressed.connect(func() -> void: back.emit())
	top.add_child(back_btn)

	var heading := Label.new()
	heading.text = "Экспорт игры"
	heading.theme_type_variation = "Heading"
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(heading)

	var info := Label.new()
	info.text = "JSON-файл игры «%s». Его можно передать другу — он откроет его в своём ARG Creator или использовать в боте/на сервере Roblox." % str(project.get("name", ""))
	info.theme_type_variation = "Muted"
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(info)

	var json_edit := TextEdit.new()
	json_edit.text = JSON.stringify(project, "\t")
	json_edit.size_flags_vertical = Control.SIZE_EXPAND_FILL
	json_edit.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	root.add_child(json_edit)

	var copy_btn := Button.new()
	copy_btn.text = "КОПИРОВАТЬ JSON"
	copy_btn.custom_minimum_size = Vector2(0, 74)
	copy_btn.pressed.connect(func() -> void:
		DisplayServer.clipboard_set(json_edit.text)
		_set_status("Скопировано в буфер обмена")
	)
	root.add_child(copy_btn)

	var save_btn := Button.new()
	save_btn.text = "СОХРАНИТЬ В ФАЙЛ"
	save_btn.theme_type_variation = "PrimaryButton"
	save_btn.custom_minimum_size = Vector2(0, 74)
	save_btn.pressed.connect(_on_save_file)
	root.add_child(save_btn)

	_status = Label.new()
	_status.theme_type_variation = "HintLabel"
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(_status)

func _set_status(text: String) -> void:
	if _status != null:
		_status.text = text

func _on_save_file() -> void:
	var dir := DirAccess.open("user://")
	if dir == null:
		_set_status("Ошибка: недоступна память приложения")
		return
	if not dir.dir_exists("exports"):
		dir.make_dir("exports")

	var safe := ""
	for ch in str(project.get("name", "arg")).to_lower():
		if (ch >= "a" and ch <= "z") or (ch >= "0" and ch <= "9"):
			safe += ch
	if safe.is_empty():
		safe = "arg"

	var path := "user://exports/%s_%d.json" % [safe, int(Time.get_unix_time_from_system())]
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		_set_status("Ошибка: не удалось записать файл")
		return
	f.store_string(JSON.stringify(project, "\t"))
	f.close()
	_set_status("Файл сохранён: %s" % ProjectSettings.globalize_path(path))
