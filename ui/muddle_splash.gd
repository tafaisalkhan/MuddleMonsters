extends Control

## Animated Splash Screen (Boot -> Main Menu).

func _ready() -> void:
	var bg := TextureRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	var bg_tex := load("res://assets/muddle_monsters/forest_bg.jpg") as Texture2D
	if bg_tex != null:
		bg.texture = bg_tex
	add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 32)
	center.add_child(col)

	var logo_sheet := load("res://assets/muddle_monsters/ui_pause_and_logo.png") as Texture2D
	if logo_sheet != null:
		var at := AtlasTexture.new()
		at.atlas = logo_sheet
		at.region = Rect2(logo_sheet.get_width() * 0.35, 0, logo_sheet.get_width() * 0.65, logo_sheet.get_height())
		var logo := TextureRect.new()
		logo.texture = at
		logo.custom_minimum_size = Vector2(640, 260)
		logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		logo.modulate.a = 0.0
		col.add_child(logo)
		create_tween().tween_property(logo, "modulate:a", 1.0, 0.6)

	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(520, 44)
	bar.max_value = 100.0
	bar.value = 0.0
	bar.show_percentage = false
	var bg_sb := StyleBoxFlat.new()
	bg_sb.bg_color = Color("5c3214")
	bg_sb.border_color = Color("3b1d08")
	bg_sb.set_border_width_all(4)
	bg_sb.border_width_bottom = 9
	bg_sb.set_corner_radius_all(22)
	bg_sb.shadow_color = Color(0, 0, 0, 0.35)
	bg_sb.shadow_size = 8
	bg_sb.shadow_offset = Vector2(0, 4)
	var fill_sb := StyleBoxFlat.new()
	fill_sb.bg_color = Color("52cf28")
	fill_sb.border_color = Color("9ef567")
	fill_sb.border_width_top = 4
	fill_sb.border_width_bottom = 4
	fill_sb.set_corner_radius_all(18)
	bar.add_theme_stylebox_override("background", bg_sb)
	bar.add_theme_stylebox_override("fill", fill_sb)
	col.add_child(bar)

	var tw := create_tween()
	tw.tween_property(bar, "value", 100.0, 1.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_callback(func() -> void:
		get_tree().change_scene_to_file("res://scenes/menus/muddle_main_menu.tscn")
	)
