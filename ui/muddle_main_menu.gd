extends Control

## Muddle Monsters Main Menu with Play, Daily Challenge, Store, Rate, Share, and Coffee.

const Popups = preload("res://ui/muddle_popups.gd")
const FONT_PATH := "res://assets/fonts/Fredoka-Bold.ttf"

var _coins_lbl: Label


func _ready() -> void:
	var bg := TextureRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	var bg_tex := load("res://assets/muddle_monsters/forest_bg.jpg") as Texture2D
	if bg_tex != null:
		bg.texture = bg_tex
	add_child(bg)

	var root := VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.alignment = BoxContainer.ALIGNMENT_CENTER
	root.add_theme_constant_override("separation", 26)
	add_child(root)

	var logo_sheet := load("res://assets/muddle_monsters/ui_pause_and_logo.png") as Texture2D
	if logo_sheet != null:
		var at := AtlasTexture.new()
		at.atlas = logo_sheet
		at.region = Rect2(logo_sheet.get_width() * 0.35, 0, logo_sheet.get_width() * 0.65, logo_sheet.get_height())
		var logo := TextureRect.new()
		logo.texture = at
		logo.custom_minimum_size = Vector2(660, 260)
		logo.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		root.add_child(logo)

	_coins_lbl = _make_label("Level %d   |   %d Coins" % [GameManager.current_level, GameManager.get_coins()], 34)
	root.add_child(_coins_lbl)
	SignalHub.coins_changed.connect(func(c: int) -> void:
		_coins_lbl.text = "Level %d   |   %d Coins" % [GameManager.current_level, c]
	)

	root.add_child(_make_btn("PLAY", Vector2(420, 104), Color("4ca626"), 44, func() -> void:
		get_tree().change_scene_to_file("res://scenes/muddle_monsters.tscn")
	))
	root.add_child(_make_btn("Daily Challenge", Vector2(380, 82), Color("e68a00"), 32, func() -> void:
		Popups.show_daily_challenge(self, func() -> void:
			get_tree().change_scene_to_file("res://scenes/muddle_monsters.tscn")
		)
	))
	root.add_child(_make_btn("Store", Vector2(380, 82), Color("3b82f6"), 32, func() -> void:
		Popups.show_shop(self, func(_key: String, _amt: int) -> void: pass)
	))

	var util_row := HBoxContainer.new()
	util_row.alignment = BoxContainer.ALIGNMENT_CENTER
	util_row.add_theme_constant_override("separation", 18)
	root.add_child(util_row)
	util_row.add_child(_make_btn("Rate ★", Vector2(180, 72), Color("b87333"), 26, func() -> void: Popups.show_rate(self)))
	util_row.add_child(_make_btn("Share", Vector2(180, 72), Color("b87333"), 26, func() -> void: Popups.show_share(self)))
	if bool(GameManager.progress.get("coffee_claimed", false)):
		var coffee_tex := load("res://assets/muddle_monsters/menus/coffee.png") as Texture2D
		if coffee_tex != null:
			var c_icon := TextureRect.new()
			c_icon.texture = coffee_tex
			c_icon.custom_minimum_size = Vector2(56, 56)
			c_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			c_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			util_row.add_child(c_icon)
		else:
			util_row.add_child(_make_label("☕", 40))
	else:
		util_row.add_child(_make_btn("Coffee ☕", Vector2(180, 72), Color("b87333"), 26, func() -> void: Popups.show_coffee(self)))

	if AdManager.check_daily_login_no_ads() and not bool(GameManager.progress.get("remove_ads", false)):
		Popups.show_no_ads_today(self)


func _make_label(text: String, font_size: int) -> Label:
	var lbl := Label.new()
	lbl.text = text
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var f := load(FONT_PATH) as Font
	if f != null:
		lbl.add_theme_font_override("font", f)
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", Color("fff7dc"))
	lbl.add_theme_color_override("font_outline_color", Color("4a2508"))
	lbl.add_theme_constant_override("outline_size", 6)
	return lbl


func _make_btn(text: String, min_size: Vector2, bg: Color, font_size: int, cb: Callable) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = min_size
	btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var f := load(FONT_PATH) as Font
	if f != null:
		btn.add_theme_font_override("font", f)
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", Color("fff7dc"))
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = Color("4a2508")
	sb.set_border_width_all(4)
	sb.border_width_bottom = 9
	sb.set_corner_radius_all(22)
	btn.add_theme_stylebox_override("normal", sb)
	btn.pressed.connect(cb)
	return btn
