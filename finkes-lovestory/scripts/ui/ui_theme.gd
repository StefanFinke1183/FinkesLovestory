class_name UITheme
extends RefCounted
## Einheitliches, warmes UI-Theme (Farbpalette aus dem Character Sheet abgeleitet).

const BG := Color("#1b2030e6")
const BG_SOLID := Color("#1b2030")
const PANEL_LIGHT := Color("#f6efe3")
const TEXT := Color("#f6efe3")
const TEXT_DIM := Color("#c9c0b0")
const ACCENT := Color("#f2b35b")
const ACCENT_2 := Color("#8fb3d9")
const GREEN := Color("#6f8f4a")

static var _theme: Theme
static var body_font: Font
static var title_font: Font
static var mono_font: Font


static func fonts() -> void:
	if body_font:
		return
	var emoji := SystemFont.new()
	emoji.font_names = PackedStringArray(["Segoe UI Emoji", "Noto Color Emoji", "Apple Color Emoji"])
	var sf := SystemFont.new()
	sf.font_names = PackedStringArray(["Segoe UI", "Noto Sans", "Arial"])
	sf.fallbacks = [emoji]
	sf.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
	sf.allow_system_fallback = true
	body_font = sf
	var tf := SystemFont.new()
	tf.font_names = PackedStringArray(["Segoe Script", "Gabriola", "Georgia"])
	tf.fallbacks = [emoji]
	title_font = tf
	var mf := SystemFont.new()
	mf.font_names = PackedStringArray(["Segoe UI Semibold", "Segoe UI", "Arial"])
	mf.fallbacks = [emoji]
	mono_font = mf


static func get_theme() -> Theme:
	if _theme:
		return _theme
	fonts()
	var t := Theme.new()
	t.default_font = body_font
	t.default_font_size = 24
	# Panels
	t.set_stylebox("panel", "PanelContainer", box(BG, 16, 18))
	t.set_stylebox("panel", "Panel", box(BG, 16, 0))
	# Buttons
	t.set_stylebox("normal", "Button", box(Color("#2a3145"), 12, 14, Color("#ffffff22")))
	t.set_stylebox("hover", "Button", box(Color("#3a4360"), 12, 14, ACCENT))
	t.set_stylebox("pressed", "Button", box(Color("#4a3a28"), 12, 14, ACCENT))
	t.set_stylebox("focus", "Button", box(Color(0, 0, 0, 0), 12, 14, Color("#f2b35b88")))
	t.set_stylebox("disabled", "Button", box(Color("#22262f"), 12, 14))
	t.set_color("font_color", "Button", TEXT)
	t.set_color("font_hover_color", "Button", Color("#ffe1b0"))
	t.set_color("font_pressed_color", "Button", ACCENT)
	t.set_color("font_disabled_color", "Button", Color("#7d7a75"))
	t.set_font_size("font_size", "Button", 24)
	t.set_color("font_color", "Label", TEXT)
	t.set_color("default_color", "RichTextLabel", TEXT)
	t.set_font("normal_font", "RichTextLabel", body_font)
	t.set_font_size("normal_font_size", "RichTextLabel", 24)
	t.set_font_size("bold_font_size", "RichTextLabel", 24)
	t.set_font_size("italics_font_size", "RichTextLabel", 24)
	# Slider / Check / Option
	t.set_stylebox("slider", "HSlider", box(Color("#3a4050"), 4, 0))
	t.set_stylebox("grabber_area", "HSlider", box(ACCENT, 4, 0))
	t.set_stylebox("grabber_area_highlight", "HSlider", box(Color("#ffd08a"), 4, 0))
	t.set_color("font_color", "CheckButton", TEXT)
	t.set_color("font_color", "OptionButton", TEXT)
	t.set_stylebox("normal", "OptionButton", box(Color("#2a3145"), 10, 10, Color("#ffffff22")))
	t.set_stylebox("hover", "OptionButton", box(Color("#3a4360"), 10, 10, ACCENT))
	t.set_stylebox("panel", "PopupMenu", box(BG_SOLID, 10, 8))
	t.set_stylebox("panel", "TooltipPanel", box(BG_SOLID, 8, 8))
	t.set_stylebox("scroll", "VScrollBar", box(Color("#00000033"), 6, 0))
	t.set_stylebox("grabber", "VScrollBar", box(Color("#ffffff44"), 6, 0))
	t.set_stylebox("grabber_highlight", "VScrollBar", box(Color("#ffffff77"), 6, 0))
	_theme = t
	return t


static func box(c: Color, radius: int, pad: int, border: Color = Color(0, 0, 0, 0)) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = c
	s.set_corner_radius_all(radius)
	s.content_margin_left = pad
	s.content_margin_right = pad
	s.content_margin_top = pad * 0.6
	s.content_margin_bottom = pad * 0.6
	if border.a > 0.0:
		s.set_border_width_all(2)
		s.border_color = border
	s.anti_aliasing = true
	return s


static func label(text: String, size: int = 24, color: Color = TEXT, font: Font = null) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if font:
		l.add_theme_font_override("font", font)
	return l


static func button(text: String, cb: Callable, min_w: int = 0) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(min_w, 52)
	b.pressed.connect(func():
		Audio.play_sfx("ui_click", -6.0)
		cb.call())
	b.mouse_entered.connect(func(): Audio.play_sfx("ui_hover", -20.0))
	return b


static func full_rect(c: Control) -> void:
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


## Verankert ein Control an einem Ankerpunkt (0..1) mit Offset; wächst bei Bedarf nach oben/links.
static func pin(c: Control, anchor: Vector2, offset: Vector2, sz: Vector2 = Vector2.ZERO, grow_up: bool = false, grow_left: bool = false) -> void:
	c.anchor_left = anchor.x
	c.anchor_right = anchor.x
	c.anchor_top = anchor.y
	c.anchor_bottom = anchor.y
	c.grow_horizontal = Control.GROW_DIRECTION_BEGIN if grow_left else Control.GROW_DIRECTION_END
	c.grow_vertical = Control.GROW_DIRECTION_BEGIN if grow_up else Control.GROW_DIRECTION_END
	if grow_left:
		c.offset_right = offset.x
		c.offset_left = offset.x - sz.x
	else:
		c.offset_left = offset.x
		c.offset_right = offset.x + sz.x
	if grow_up:
		c.offset_bottom = offset.y
		c.offset_top = offset.y - sz.y
	else:
		c.offset_top = offset.y
		c.offset_bottom = offset.y + sz.y
