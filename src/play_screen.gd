extends Control

signal back

const ThemeBuilder := preload("res://src/ui_theme.gd")

var project_id := ""
var project := {}
var step_index := 0

var _content: VBoxContainer
var _progress_label: Label

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	project = Data.get_project(project_id)
	if project.is_empty():
		back.emit()
		return
	var total: int = project.get("steps", []).size()
	step_index = clampi(int(project.get("progress", 0)), 0, total)
	_build_frame()
	_refresh()

func _build_frame() -> void:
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

	_progress_label = Label.new()
	_progress_label.theme_type_variation = "Heading"
	_progress_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(_progress_label)

	var restart_btn := Button.new()
	restart_btn.text = "⟲"
	restart_btn.custom_minimum_size = Vector2(76, 0)
	restart_btn.pressed.connect(_on_restart)
	top.add_child(restart_btn)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)

	_content = VBoxContainer.new()
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content.add_theme_constant_override("separation", 18)
	scroll.add_child(_content)

func _refresh() -> void:
	for c in _content.get_children():
		c.free()
	var steps: Array = project.get("steps", [])
	var total := steps.size()

	if total == 0:
		_progress_label.text = "Игра пуста"
		var empty := Label.new()
		empty.text = "В этой игре пока нет глав.\nДобавь их в редакторе."
		empty.theme_type_variation = "Muted"
		empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_content.add_child(empty)
		return

	if step_index >= total:
		_show_finished(total)
		return

	_progress_label.text = "%s  •  Глава %d / %d" % [str(project.get("name", "")), step_index + 1, total]
	_show_step(steps[step_index])

func _show_step(step: Dictionary) -> void:
	var chapter := Label.new()
	chapter.text = "ГЛАВА %d" % (step_index + 1)
	chapter.theme_type_variation = "Title"
	chapter.add_theme_font_size_override("font_size", 40)
	_content.add_child(chapter)

	var title := Label.new()
	title.text = str(step.get("title", ""))
	title.theme_type_variation = "Heading"
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_content.add_child(title)

	var story := Label.new()
	story.text = str(step.get("story", ""))
	if story.text.strip_edges().is_empty():
		story.text = "..."
	story.theme_type_variation = "Story"
	story.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_content.add_child(story)

	var link := str(step.get("link", ""))
	if not link.is_empty():
		var link_btn := Button.new()
		link_btn.text = "🔗  Открыть улику"
		link_btn.custom_minimum_size = Vector2(0, 70)
		link_btn.pressed.connect(_open_link.bind(link))
		_content.add_child(link_btn)

	var hint := str(step.get("hint", ""))
	var hint_label := Label.new()
	hint_label.text = "💡 %s" % hint
	hint_label.theme_type_variation = "HintLabel"
	hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint_label.visible = false
	_content.add_child(hint_label)

	if not hint.is_empty():
		var hint_btn := Button.new()
		hint_btn.text = "Подсказка"
		hint_btn.custom_minimum_size = Vector2(0, 64)
		hint_btn.pressed.connect(func() -> void: hint_label.visible = not hint_label.visible)
		_content.add_child(hint_btn)

	var card := PanelContainer.new()
	var code_row := HBoxContainer.new()
	code_row.add_theme_constant_override("separation", 10)
	card.add_child(code_row)

	var code_edit := LineEdit.new()
	code_edit.placeholder_text = "Введи код..."
	code_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	code_row.add_child(code_edit)

	var ok_btn := Button.new()
	ok_btn.text = "OK"
	ok_btn.theme_type_variation = "PrimaryButton"
	ok_btn.custom_minimum_size = Vector2(90, 0)
	code_row.add_child(ok_btn)
	_content.add_child(card)

	var result := Label.new()
	result.theme_type_variation = "HintLabel"
	result.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	result.visible = false
	_content.add_child(result)

	var check := func() -> void:
		var code := str(step.get("code", ""))
		if code_edit.text.strip_edges().to_lower() == code.strip_edges().to_lower():
			result.text = "Верно! Код принят."
			result.add_theme_color_override("font_color", ThemeBuilder.GREEN)
			result.visible = true
			_advance()
		else:
			result.text = "Неверный код. Попробуй ещё раз."
			result.add_theme_color_override("font_color", ThemeBuilder.DANGER)
			result.visible = true
	ok_btn.pressed.connect(check)
	code_edit.text_submitted.connect(func(_t: String) -> void: check.call())

func _advance() -> void:
	var total: int = project.get("steps", []).size()
	step_index += 1
	project["progress"] = clampi(step_index, 0, total)
	Data.update_project(project)
	_refresh()

func _show_finished(total: int) -> void:
	_progress_label.text = "%s  •  Финал" % str(project.get("name", ""))

	var trophy := Label.new()
	trophy.text = "🏆"
	trophy.add_theme_font_size_override("font_size", 90)
	_content.add_child(trophy)

	var done := Label.new()
	done.text = "Игра пройдена!"
	done.theme_type_variation = "Title"
	done.add_theme_font_size_override("font_size", 48)
	_content.add_child(done)

	var info := Label.new()
	info.text = "Ты прошёл все %d глав(ы) игры «%s»." % [total, str(project.get("name", ""))]
	info.theme_type_variation = "Story"
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_content.add_child(info)

	var again_btn := Button.new()
	again_btn.text = "ПРОЙТИ ЗАНОВО"
	again_btn.theme_type_variation = "PrimaryButton"
	again_btn.custom_minimum_size = Vector2(0, 76)
	again_btn.pressed.connect(_on_restart)
	_content.add_child(again_btn)

func _on_restart() -> void:
	step_index = 0
	project["progress"] = 0
	Data.update_project(project)
	_refresh()

func _open_link(link: String) -> void:
	if link.begins_with("http://") or link.begins_with("https://"):
		OS.shell_open(link)
