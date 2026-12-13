class_name MuddleBottomHud
extends HBoxContainer

signal undo_pressed
signal shuffle_pressed
signal hint_pressed
signal extra_branch_pressed

var undo_btn := Button.new()
var shuffle_btn := Button.new()
var hint_btn := Button.new()
var extra_btn := Button.new()
var _badges: Dictionary = {}

func _ready() -> void:
	alignment = BoxContainer.ALIGNMENT_CENTER
	add_theme_constant_override("separation", 14)

	var icon_set_tex := _load_icon_set()
	var iw := float(icon_set_tex.get_width()) if icon_set_tex != null else 0.0
	var ih := float(icon_set_tex.get_height()) if icon_set_tex != null else 0.0
	var bg_tex := _crop(icon_set_tex, Rect2(iw * 0.78, 0, iw * 0.22, ih * 0.5)) if icon_set_tex != null else null

	var undo_tex := _load_tex("res://assets/muddle_monsters/undo_icon.png")
	var shuffle_tex := _load_tex("res://assets/muddle_monsters/shuffle_icon.png")
	var hint_tex := _load_tex("res://assets/muddle_monsters/hint_icon.png")
	var branch_tex := _load_tex("res://assets/muddle_monsters/extra_branch_icon.png")
	_setup_btn(undo_btn, "Undo", "1", bg_tex, undo_tex, func() -> void: undo_pressed.emit())
	_setup_btn(shuffle_btn, "Shuffle", "1", bg_tex, shuffle_tex, func() -> void: shuffle_pressed.emit())
	_setup_btn(hint_btn, "Hint", "1", bg_tex, hint_tex, func() -> void: hint_pressed.emit())
	_setup_btn(extra_btn, "Extra Branch", "1", bg_tex, branch_tex, func() -> void: extra_branch_pressed.emit())


func _setup_btn(btn: Button, label_text: String, badge_text: String, bg_tex: Texture2D, icon_tex: Texture2D, cb: Callable) -> void:
	btn.text = ""
	btn.custom_minimum_size = Vector2(200, 155)
	btn.pressed.connect(cb)

	btn.flat = true
	var empty_sb := StyleBoxEmpty.new()
	btn.add_theme_stylebox_override("normal", empty_sb)
	btn.add_theme_stylebox_override("hover", empty_sb)
	btn.add_theme_stylebox_override("pressed", empty_sb)
	btn.add_theme_stylebox_override("focus", empty_sb)

	var vbox := VBoxContainer.new()
	vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_theme_constant_override("separation", 4)
	if icon_tex != null:
		var icon_rect := TextureRect.new()
		icon_rect.custom_minimum_size = Vector2(155, 155)
		icon_rect.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon_rect.texture = icon_tex
		vbox.add_child(icon_rect)
	btn.add_child(vbox)

	var badge := Label.new()
	badge.text = badge_text
	badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	badge.custom_minimum_size = Vector2(38, 38)
	badge.position = Vector2(154, 4)
	var cartoon_font := load("res://assets/fonts/Fredoka-Bold.ttf") as Font
	if cartoon_font != null:
		badge.add_theme_font_override("font", cartoon_font)
	badge.add_theme_color_override("font_color", Color("4a2508"))
	badge.add_theme_font_size_override("font_size", 24)
	var b_sb := StyleBoxFlat.new()
	b_sb.bg_color = Color("ffd36b")
	b_sb.border_color = Color("8a5324")
	b_sb.set_border_width_all(2)
	b_sb.set_corner_radius_all(19)
	badge.add_theme_stylebox_override("normal", b_sb)
	btn.add_child(badge)
	_badges[btn] = badge

	add_child(btn)


func update_counts(undo_c: int, shuffle_c: int, hint_c: int, extra_c: int) -> void:
	var counts := {undo_btn: undo_c, shuffle_btn: shuffle_c, hint_btn: hint_c, extra_btn: extra_c}
	for b in counts:
		var c: int = counts[b]
		if _badges.has(b):
			(_badges[b] as Label).text = str(c)
		(b as Button).disabled = (c <= 0)
		(b as Button).modulate.a = 1.0 if c > 0 else 0.55


static var _cached_icon_set: Texture2D = null

static func _load_icon_set() -> Texture2D:
	if _cached_icon_set != null:
		return _cached_icon_set
	var res_path := "res://assets/muddle_monsters/ui_icon_set.png"
	if ResourceLoader.exists(res_path):
		_cached_icon_set = load(res_path) as Texture2D
		return _cached_icon_set
	var abs_path := ProjectSettings.globalize_path(res_path)
	if not FileAccess.file_exists(abs_path):
		return null
	var img := Image.load_from_file(abs_path)
	if img == null:
		return null
	_cached_icon_set = ImageTexture.create_from_image(img)
	return _cached_icon_set


static func _load_tex(res_path: String) -> Texture2D:
	if ResourceLoader.exists(res_path):
		return load(res_path) as Texture2D
	var abs_path := ProjectSettings.globalize_path(res_path)
	if not FileAccess.file_exists(abs_path):
		return null
	var img := Image.load_from_file(abs_path)
	if img == null:
		return null
	return ImageTexture.create_from_image(img)


static func _crop(tex: Texture2D, region: Rect2) -> AtlasTexture:
	var at := AtlasTexture.new()
	at.atlas = tex
	at.region = region
	return at
