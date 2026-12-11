extends RefCounted

const BG := Color("16161f")
const PANEL := Color("22222f")
const PANEL_LIGHT := Color("2e2e40")
const PANEL_HOVER := Color("3a3a52")
const ACCENT := Color("e2231a")
const ACCENT_BRIGHT := Color("ff3b2f")
const ACCENT_DARK := Color("9c1810")
const YELLOW := Color("f5c518")
const TEXT := Color("f2f2f5")
const MUTED := Color("9a9ab0")
const GREEN := Color("2ecc71")
const DANGER := Color("ff5b4d")

static func build() -> Theme:
	var t := Theme.new()
	t.default_font_size = 28

	var btn_normal := _box(PANEL_LIGHT, 10)
	var btn_hover := _box(PANEL_HOVER, 10)
	var btn_pressed := _box(Color("1c1c2a"), 10)
	t.set_stylebox("normal", "Button", btn_normal)
	t.set_stylebox("hover", "Button", btn_hover)
	t.set_stylebox("pressed", "Button", btn_pressed)
	t.set_stylebox("disabled", "Button", _box(Color("262633"), 10))
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	t.set_color("font_color", "Button", TEXT)
	t.set_color("font_hover_color", "Button", TEXT)
	t.set_color("font_pressed_color", "Button", MUTED)
	t.set_color("font_disabled_color", "Button", MUTED)

	t.set_type_variation("PrimaryButton", "Button")
	t.set_stylebox("normal", "PrimaryButton", _box(ACCENT, 10))
	t.set_stylebox("hover", "PrimaryButton", _box(ACCENT_BRIGHT, 10))
	t.set_stylebox("pressed", "PrimaryButton", _box(ACCENT_DARK, 10))
	t.set_color("font_color", "PrimaryButton", Color.WHITE)
	t.set_color("font_hover_color", "PrimaryButton", Color.WHITE)
	t.set_color("font_pressed_color", "PrimaryButton", Color("ffd9d5"))
	t.set_color("font_disabled_color", "PrimaryButton", Color("ff9a93"))

	t.set_type_variation("SuccesButton", "Button")
	t.set_stylebox("normal", "SuccesButton", _box(Color("1f7a4d"), 10))
	t.set_stylebox("hover", "SuccesButton", _box(Color("27a062"), 10))
	t.set_stylebox("pressed", "SuccesButton", _box(Color("14563a"), 10))
	t.set_color("font_color", "SuccesButton", Color.WHITE)
	t.set_color("font_hover_color", "SuccesButton", Color.WHITE)

	t.set_type_variation("IconButton", "Button")
	t.set_stylebox("normal", "IconButton", _box(Color(0, 0, 0, 0), 10))
	t.set_stylebox("hover", "IconButton", _box(PANEL_LIGHT, 10))
	t.set_stylebox("pressed", "IconButton", _box(Color("1c1c2a"), 10))
	t.set_color("font_color", "IconButton", MUTED)
	t.set_color("font_hover_color", "IconButton", DANGER)

	t.set_stylebox("panel", "PanelContainer", _box(PANEL, 14))
	t.set_stylebox("panel", "Panel", _box(PANEL, 14))

	t.set_stylebox("normal", "LineEdit", _box(Color("1b1b26"), 10))
	t.set_stylebox("focus", "LineEdit", _box(Color("1b1b26"), 10, 2, YELLOW))
	t.set_color("font_color", "LineEdit", TEXT)
	t.set_color("font_placeholder_color", "LineEdit", Color("6d6d84"))
	t.set_color("caret_color", "LineEdit", YELLOW)

	t.set_stylebox("normal", "TextEdit", _box(Color("1b1b26"), 10))
	t.set_stylebox("focus", "TextEdit", _box(Color("1b1b26"), 10, 2, YELLOW))
	t.set_color("font_color", "TextEdit", TEXT)
	t.set_color("caret_color", "TextEdit", YELLOW)
	t.set_color("font_placeholder_color", "TextEdit", Color("6d6d84"))

	t.set_color("default_color", "RichTextLabel", TEXT)

	t.set_type_variation("Title", "Label")
	t.set_font_size("font_size", "Title", 62)
	t.set_color("font_color", "Title", YELLOW)

	t.set_type_variation("Heading", "Label")
	t.set_font_size("font_size", "Heading", 36)
	t.set_color("font_color", "Heading", TEXT)

	t.set_type_variation("Muted", "Label")
	t.set_font_size("font_size", "Muted", 25)
	t.set_color("font_color", "Muted", MUTED)

	t.set_type_variation("Story", "Label")
	t.set_font_size("font_size", "Story", 31)
	t.set_color("font_color", "Story", TEXT)

	t.set_type_variation("HintLabel", "Label")
	t.set_font_size("font_size", "HintLabel", 27)
	t.set_color("font_color", "HintLabel", YELLOW)

	return t

static func _box(bg: Color, radius: int, border_w: int = 0, border: Color = Color.TRANSPARENT) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 22.0
	sb.content_margin_right = 22.0
	sb.content_margin_top = 14.0
	sb.content_margin_bottom = 14.0
	if border_w > 0:
		sb.set_border_width_all(border_w)
		sb.border_color = border
	return sb
