class_name MuddleTopHud
extends HBoxContainer

signal pause_pressed
signal auto_pressed

var level_label := Label.new()
var stars_label := Label.new()
var coins_label := Label.new()

func _ready() -> void:
	alignment = BoxContainer.ALIGNMENT_CENTER
	add_theme_constant_override("separation", 12)

	var pause_logo_tex := _load_png("res://assets/muddle_monsters/ui_pause_and_logo.png")
	var icon_set_tex := _load_png("res://assets/muddle_monsters/ui_icon_set.png")

	var pause_btn := TextureButton.new()
	pause_btn.custom_minimum_size = Vector2(110, 110)
	pause_btn.ignore_texture_size = true
	pause_btn.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	if pause_logo_tex != null:
		var pw := pause_logo_tex.get_width()
		var ph := pause_logo_tex.get_height()
		pause_btn.texture_normal = _crop(pause_logo_tex, Rect2(0, 0, pw * 0.35, ph))
	pause_btn.pressed.connect(func() -> void: pause_pressed.emit())
	add_child(pause_btn)

	var spacer_l := Control.new()
	spacer_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(spacer_l)

	var level_box := PanelContainer.new()
	if icon_set_tex != null:
		var iw := icon_set_tex.get_width()
		var ih := icon_set_tex.get_height()
		var sb_lvl := StyleBoxTexture.new()
		sb_lvl.texture = _crop(icon_set_tex, Rect2(iw * 0.41, 0, iw * 0.37, ih * 0.5))
		sb_lvl.content_margin_left = 34
		sb_lvl.content_margin_right = 34
		sb_lvl.content_margin_top = 12
		sb_lvl.content_margin_bottom = 12
		level_box.add_theme_stylebox_override("panel", sb_lvl)
	else:
		_style_wood_panel(level_box, Color("e6b87d"), Color("7a4419"))
	var lv_col := VBoxContainer.new()
	var cartoon_font := load("res://assets/fonts/Fredoka-Bold.ttf") as Font
	if cartoon_font != null:
		level_label.add_theme_font_override("font", cartoon_font)
	level_label.text = "Level 1"
	level_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	level_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	level_label.add_theme_font_size_override("font_size", 52)
	level_label.add_theme_color_override("font_color", Color("4a2508"))
	level_label.add_theme_color_override("font_outline_color", Color("4a2508"))
	level_label.add_theme_constant_override("outline_size", 4)
	lv_col.alignment = BoxContainer.ALIGNMENT_CENTER
	lv_col.add_child(level_label)
	level_box.add_child(lv_col)
	add_child(level_box)

	var spacer_r := Control.new()
	spacer_r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(spacer_r)

	var coin_box := PanelContainer.new()
	_style_wood_panel(coin_box, Color("8a5324"), Color("4a2508"))
	var coin_row := HBoxContainer.new()
	coin_row.add_theme_constant_override("separation", 6)
	if icon_set_tex != null:
		var iw := icon_set_tex.get_width()
		var ih := icon_set_tex.get_height()
		var coin_icon := TextureRect.new()
		coin_icon.custom_minimum_size = Vector2(50, 50)
		coin_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		coin_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		coin_icon.texture = _crop(icon_set_tex, Rect2(0, 0, iw * 0.21, ih * 0.5))
		coin_row.add_child(coin_icon)
	if cartoon_font != null:
		coins_label.add_theme_font_override("font", cartoon_font)
	coins_label.text = "860"
	coins_label.add_theme_font_size_override("font_size", 42)
	coins_label.add_theme_color_override("font_color", Color("fff7dc"))
	coin_row.add_child(coins_label)
	if icon_set_tex != null:
		var iw := icon_set_tex.get_width()
		var ih := icon_set_tex.get_height()
		var plus_icon := TextureRect.new()
		plus_icon.custom_minimum_size = Vector2(48, 48)
		plus_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		plus_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		plus_icon.texture = _crop(icon_set_tex, Rect2(iw * 0.21, 0, iw * 0.20, ih * 0.5))
		coin_row.add_child(plus_icon)
	coin_box.add_child(coin_row)
	add_child(coin_box)


func update_stats(level_num: int, stars: int, coins: int) -> void:
	level_label.text = "Level %d" % level_num
	var s := ""
	for i in range(3):
		s += "★ " if i < stars else "☆ "
	stars_label.text = s.strip_edges()
	coins_label.text = "%d" % coins


static func _style_wood_panel(panel: PanelContainer, bg: Color, border: Color) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(3)
	sb.border_width_bottom = 6
	sb.shadow_color = Color(0, 0, 0, 0.32)
	sb.shadow_size = 6
	sb.shadow_offset = Vector2(0, 4)
	sb.set_corner_radius_all(16)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	panel.add_theme_stylebox_override("panel", sb)


static func _style_wood_pill(btn: Button, bg: Color, border: Color) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(3)
	sb.border_width_bottom = 6
	sb.shadow_color = Color(0, 0, 0, 0.32)
	sb.shadow_size = 6
	sb.shadow_offset = Vector2(0, 4)
	sb.set_corner_radius_all(26)
	btn.add_theme_stylebox_override("normal", sb)
	btn.add_theme_color_override("font_color", Color("4a2508"))


static func _load_png(res_path: String) -> Texture2D:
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
