extends Control

signal open_editor(project_id: String)
signal open_play(project_id: String)
signal open_export(project_id: String)

const ThemeBuilder := preload("res://src/ui_theme.gd")

var _list_box: VBoxContainer

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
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

	var title := Label.new()
	title.text = "ARG CREATOR"
	title.theme_type_variation = "Title"
	root.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "Создавай ARG-игры для Roblox прямо с телефона"
	subtitle.theme_type_variation = "Muted"
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	subtitle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_child(subtitle)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)

	_list_box = VBoxContainer.new()
	_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_box.add_theme_constant_override("separation", 16)
	scroll.add_child(_list_box)

	var add_btn := Button.new()
	add_btn.text = "+  НОВАЯ ИГРА"
	add_btn.theme_type_variation = "PrimaryButton"
	add_btn.custom_minimum_size = Vector2(0, 78)
	add_btn.pressed.connect(_on_new_project)
	root.add_child(add_btn)

	_refresh()

func _refresh() -> void:
	for c in _list_box.get_children():
		c.free()
	if Data.projects.is_empty():
		var empty := Label.new()
		empty.text = "Пока нет ни одной игры.\nНажми «Новая игра», чтобы начать."
		empty.theme_type_variation = "Muted"
		empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		empty.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_list_box.add_child(empty)
		return
	for p in Data.projects:
		if typeof(p) == TYPE_DICTIONARY:
			_list_box.add_child(_make_card(p))

func _make_card(p: Dictionary) -> Control:
	var id := str(p.get("id", ""))
	var card := PanelContainer.new()
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	card.add_child(v)

	var name_label := Label.new()
	name_label.text = str(p.get("name", "Без названия"))
	name_label.theme_type_variation = "Heading"
	name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	v.add_child(name_label)

	var desc := Label.new()
	desc.text = str(p.get("description", ""))
	if desc.text.strip_edges().is_empty():
		desc.text = "Без описания"
	desc.theme_type_variation = "Muted"
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(desc)

	var steps: Array = p.get("steps", [])
	var info := Label.new()
	info.text = "Глав: %d   •   Пройдено: %d" % [steps.size(), clampi(int(p.get("progress", 0)), 0, steps.size())]
	info.theme_type_variation = "Muted"
	v.add_child(info)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	v.add_child(row)

	var edit_btn := Button.new()
	edit_btn.text = "Редактор"
	edit_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	edit_btn.pressed.connect(func() -> void: open_editor.emit(id))
	row.add_child(edit_btn)

	var play_btn := Button.new()
	play_btn.text = "Играть"
	play_btn.theme_type_variation = "SuccesButton"
	play_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	play_btn.pressed.connect(func() -> void: open_play.emit(id))
	row.add_child(play_btn)

	var export_btn := Button.new()
	export_btn.text = "Экспорт"
	export_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	export_btn.pressed.connect(func() -> void: open_export.emit(id))
	row.add_child(export_btn)

	var del_btn := Button.new()
	del_btn.text = "✕"
	del_btn.theme_type_variation = "IconButton"
	del_btn.custom_minimum_size = Vector2(64, 0)
	del_btn.pressed.connect(_confirm_delete.bind(id))
	row.add_child(del_btn)

	return card

func _confirm_delete(id: String) -> void:
	var dlg := ConfirmationDialog.new()
	dlg.title = "Удалить игру?"
	dlg.dialog_text = "Игра и все её главы будут удалены безвозвратно."
	dlg.ok_button_text = "Удалить"
	dlg.cancel_button_text = "Отмена"
	add_child(dlg)
	dlg.confirmed.connect(func() -> void:
		Data.delete_project(id)
		_refresh()
	)
	dlg.popup_centered()

func _on_new_project() -> void:
	var dlg := AcceptDialog.new()
	dlg.title = "Новая ARG-игра"
	dlg.ok_button_text = "Создать"
	dlg.cancel_button_text = "Отмена"

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	v.custom_minimum_size = Vector2(560, 0)

	var name_edit := LineEdit.new()
	name_edit.placeholder_text = "Название игры"
	v.add_child(name_edit)

	var desc_edit := LineEdit.new()
	desc_edit.placeholder_text = "Короткое описание"
	v.add_child(desc_edit)

	dlg.add_child(v)
	add_child(dlg)
	dlg.confirmed.connect(func() -> void:
		var n := name_edit.text.strip_edges()
		if n.is_empty():
			n = "Новая игра"
		Data.add_project(Data.new_project(n, desc_edit.text.strip_edges()))
		_refresh()
	)
	dlg.popup_centered()
