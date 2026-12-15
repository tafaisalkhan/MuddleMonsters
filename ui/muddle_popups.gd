class_name MuddlePopups
extends RefCounted

## Reusable wooden popups for Level Complete (animated stars + coins),
## Level Failed, and Booster Shop.

const FONT_PATH := "res://assets/fonts/Fredoka-Bold.ttf"


static func _make_overlay(parent: Control) -> Control:
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.58)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	parent.add_child(dim)
	return dim


static func _make_panel(dim: Control, size: Vector2) -> PanelContainer:
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = size
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("f4d7a7")
	sb.border_color = Color("7a4419")
	sb.set_border_width_all(6)
	sb.border_width_bottom = 12
	sb.set_corner_radius_all(28)
	sb.content_margin_left = 28
	sb.content_margin_right = 28
	sb.content_margin_top = 24
	sb.content_margin_bottom = 24
	panel.add_theme_stylebox_override("panel", sb)
	center.add_child(panel)
	return panel


static func _styled_label(text: String, font_size: int, color: Color = Color("4a2508")) -> Label:
	var lbl := Label.new()
	lbl.text = text
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var f := load(FONT_PATH) as Font
	if f != null:
		lbl.add_theme_font_override("font", f)
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", color)
	return lbl


static func _styled_btn(text: String, bg: Color, cb: Callable) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(200, 68)
	var f := load(FONT_PATH) as Font
	if f != null:
		btn.add_theme_font_override("font", f)
	btn.add_theme_font_size_override("font_size", 28)
	btn.add_theme_color_override("font_color", Color("fff7dc"))
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = Color("4a2508")
	sb.set_border_width_all(3)
	sb.border_width_bottom = 7
	sb.set_corner_radius_all(18)
	btn.add_theme_stylebox_override("normal", sb)
	btn.pressed.connect(cb)
	return btn


static func show_level_complete(parent: Control, level_num: int, stars: int, coins_earned: int, on_next: Callable, on_replay: Callable) -> void:
	var dim := _make_overlay(parent)
	var panel := _make_panel(dim, Vector2(560, 460))
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 18)
	panel.add_child(col)

	col.add_child(_styled_label("Level %d Complete!" % level_num, 44))

	var star_row := HBoxContainer.new()
	star_row.alignment = BoxContainer.ALIGNMENT_CENTER
	star_row.add_theme_constant_override("separation", 18)
	col.add_child(star_row)

	var single_star := load("res://ui/star.png") as Texture2D

	for i in range(3):
		var s_node: Control
		if single_star != null:
			var tr := TextureRect.new()
			tr.texture = single_star
			tr.custom_minimum_size = Vector2(84, 84)
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			tr.pivot_offset = Vector2(42, 42)
			tr.modulate = Color(0.35, 0.3, 0.25, 0.45)
			s_node = tr
		else:
			s_node = _styled_label("★", 72, Color("b09878"))
		star_row.add_child(s_node)
		if i < stars:
			var tw := parent.create_tween()
			tw.tween_interval(0.25 * float(i) + 0.15)
			tw.tween_property(s_node, "modulate", Color.WHITE if single_star != null else Color("ffd028"), 0.18)
			tw.parallel().tween_property(s_node, "scale", Vector2(1.3, 1.3), 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			tw.tween_property(s_node, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)

	var coin_lbl := _styled_label("+0 Coins", 36, Color("8a5324"))
	col.add_child(coin_lbl)
	var ctw := parent.create_tween()
	ctw.tween_method(func(v: int) -> void: coin_lbl.text = "+%d Coins" % v, 0, coins_earned, 0.7)

	var coin_tex := load("res://ui/coin.png") as Texture2D
	for c_idx in range(6):
		var c_fly: Control
		if coin_tex != null:
			var ctr := TextureRect.new()
			ctr.texture = coin_tex
			ctr.custom_minimum_size = Vector2(48, 48)
			ctr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			ctr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			c_fly = ctr
		else:
			c_fly = _styled_label("🪙", 42, Color("ffd028"))
		c_fly.global_position = Vector2(540 + randf_range(-60, 60), 960)
		dim.add_child(c_fly)
		var ftw := parent.create_tween()
		ftw.tween_interval(0.1 * float(c_idx))
		ftw.tween_property(c_fly, "global_position", Vector2(920, 75), 0.65).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
		ftw.parallel().tween_property(c_fly, "modulate:a", 0.0, 0.65)
		ftw.tween_callback(c_fly.queue_free)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 20)
	col.add_child(btn_row)
	btn_row.add_child(_styled_btn("Replay", Color("b87333"), func() -> void:
		dim.queue_free()
		on_replay.call()
	))
	btn_row.add_child(_styled_btn("Next", Color("4ca626"), func() -> void:
		dim.queue_free()
		on_next.call()
	))


static func show_level_failed(parent: Control, on_retry: Callable) -> void:
	MuddleAudio.play_sfx("fail")
	var dim := _make_overlay(parent)
	var panel := _make_panel(dim, Vector2(520, 340))
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 24)
	panel.add_child(col)

	col.add_child(_styled_label("Out of Moves!", 44, Color("a82020")))
	col.add_child(_styled_label("Try again to sort all monsters!", 26))
	col.add_child(_styled_btn("Retry", Color("4ca626"), func() -> void:
		dim.queue_free()
		on_retry.call()
	))


static func show_shop(parent: Control, on_bought: Callable) -> void:
	var dim := _make_overlay(parent)
	var panel := _make_panel(dim, Vector2(580, 520))
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 14)
	panel.add_child(col)

	col.add_child(_styled_label("Booster Shop", 42))
	var items := [
		{"name": "Undo +3", "key": "undo", "amt": 3, "cost": 100},
		{"name": "Shuffle +3", "key": "shuffle", "amt": 3, "cost": 120},
		{"name": "Hint +3", "key": "hint", "amt": 3, "cost": 100},
		{"name": "Extra Branch +1", "key": "extra", "amt": 1, "cost": 200},
	]
	for item in items:
		var row := HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 20)
		var lbl := _styled_label(item["name"], 28)
		lbl.custom_minimum_size = Vector2(240, 0)
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		row.add_child(lbl)
		row.add_child(_styled_btn("%d 🪙" % item["cost"], Color("4ca626"), func() -> void:
			if GameManager.get_coins() >= item["cost"]:
				GameManager.add_coins(-item["cost"])
				on_bought.call(item["key"], item["amt"])
		))
		col.add_child(row)

	col.add_child(_styled_btn("Close", Color("b87333"), func() -> void: dim.queue_free()))


static func show_rate(parent: Control) -> void:
	if bool(GameManager.progress.get("rated", false)):
		return
	var dim := _make_overlay(parent)
	var panel := _make_panel(dim, Vector2(540, 420))
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 18)
	panel.add_child(col)

	col.add_child(_styled_label("Enjoying Muddle Monsters?", 36))
	col.add_child(_styled_label("Tap a star to rate us!", 24))
	var star_row := HBoxContainer.new()
	star_row.alignment = BoxContainer.ALIGNMENT_CENTER
	star_row.add_theme_constant_override("separation", 10)
	col.add_child(star_row)
	for i in range(5):
		var sb := _styled_btn("★", Color("ffd028"), func() -> void:
			GameManager.progress["rated"] = true
			MuddleSpecials.save_progress(GameManager.progress)
			if i >= 3:
				OS.shell_open("https://play.google.com/store/apps")
			dim.queue_free()
		)
		sb.custom_minimum_size = Vector2(76, 76)
		star_row.add_child(sb)
	col.add_child(_styled_btn("Later", Color("b87333"), func() -> void: dim.queue_free()))


static func show_coffee(parent: Control) -> void:
	if bool(GameManager.progress.get("coffee_claimed", false)):
		return
	var dim := _make_overlay(parent)
	var panel := _make_panel(dim, Vector2(540, 380))
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 18)
	panel.add_child(col)

	col.add_child(_styled_label("Buy Us a Coffee! ☕", 38))
	col.add_child(_styled_label("Support indie development &\nget +250 bonus coins!", 24))
	col.add_child(_styled_btn("Support ☕", Color("4ca626"), func() -> void:
		if not bool(GameManager.progress.get("coffee_claimed", false)):
			GameManager.progress["coffee_claimed"] = true
			GameManager.add_coins(250)
		dim.queue_free()
	))
	col.add_child(_styled_btn("Close", Color("b87333"), func() -> void: dim.queue_free()))


static func show_share(parent: Control) -> void:
	var dim := _make_overlay(parent)
	var panel := _make_panel(dim, Vector2(540, 360))
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 18)
	panel.add_child(col)

	var share_txt := "I reached Level %d in Muddle Monsters! Can you beat my score?" % GameManager.current_level
	col.add_child(_styled_label("Share With Friends", 38))
	col.add_child(_styled_label(share_txt, 22))
	col.add_child(_styled_btn("Copy & Share", Color("3b82f6"), func() -> void:
		DisplayServer.clipboard_set(share_txt)
		dim.queue_free()
	))
	col.add_child(_styled_btn("Close", Color("b87333"), func() -> void: dim.queue_free()))


static func show_daily_challenge(parent: Control, on_play_daily: Callable) -> void:
	var dim := _make_overlay(parent)
	var panel := _make_panel(dim, Vector2(560, 400))
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 18)
	panel.add_child(col)

	var today := Time.get_date_string_from_system()
	var done := str(GameManager.progress.get("last_daily_date", "")) == today
	col.add_child(_styled_label("Daily Challenge", 42))
	col.add_child(_styled_label("Date: %s\nReward: +150 Coins" % today, 26))
	if done:
		col.add_child(_styled_label("Completed Today! ★", 28, Color("4ca626")))
	else:
		col.add_child(_styled_btn("Play Daily!", Color("4ca626"), func() -> void:
			dim.queue_free()
			on_play_daily.call()
		))
	col.add_child(_styled_btn("Close", Color("b87333"), func() -> void: dim.queue_free()))


static func show_pause(parent: Control, on_resume: Callable, on_restart: Callable, on_main_menu: Callable) -> void:
	parent.get_tree().paused = true
	var dim := _make_overlay(parent)
	dim.process_mode = Node.PROCESS_MODE_ALWAYS
	var panel := _make_panel(dim, Vector2(520, 420))
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 18)
	panel.add_child(col)

	col.add_child(_styled_label("Paused", 46))
	col.add_child(_styled_btn("Resume", Color("4ca626"), func() -> void:
		parent.get_tree().paused = false
		dim.queue_free()
		on_resume.call()
	))
	col.add_child(_styled_btn("Restart", Color("e68a00"), func() -> void:
		parent.get_tree().paused = false
		dim.queue_free()
		on_restart.call()
	))
	col.add_child(_styled_btn("Main Menu", Color("b87333"), func() -> void:
		parent.get_tree().paused = false
		dim.queue_free()
		on_main_menu.call()
	))


static func show_update_available(parent: Control, new_version: String = "1.1.0", store_url: String = "https://play.google.com/store/apps") -> void:
	var dim := _make_overlay(parent)
	var panel := _make_panel(dim, Vector2(540, 380))
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 18)
	panel.add_child(col)

	col.add_child(_styled_label("Update Available!", 40))
	col.add_child(_styled_label("Version %s is ready with\nnew levels & improvements!" % new_version, 24))
	col.add_child(_styled_btn("Update Now", Color("4ca626"), func() -> void:
		OS.shell_open(store_url)
		dim.queue_free()
	))
	col.add_child(_styled_btn("Later", Color("b87333"), func() -> void: dim.queue_free()))


static func show_no_ads_today(parent: Control) -> void:
	var dim := _make_overlay(parent)
	var panel := _make_panel(dim, Vector2(540, 340))
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 18)
	panel.add_child(col)

	col.add_child(_styled_label("No Ads Today!", 42, Color("4ca626")))
	col.add_child(_styled_label("Enjoy uninterrupted play!", 26))
	col.add_child(_styled_btn("Enjoy!", Color("4ca626"), func() -> void: dim.queue_free()))
