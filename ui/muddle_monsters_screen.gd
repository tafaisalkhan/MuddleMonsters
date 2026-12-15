extends Control

const PerchActor = preload("res://ui/chicken_perch_actor.gd")
const Specials = preload("res://core/muddle_specials.gd")
const Popups = preload("res://ui/muddle_popups.gd")
const LevelGen = preload("res://levels/muddle_level_generator.gd")

var _top_hud: MuddleTopHud
var _bottom_hud: MuddleBottomHud
var _branch_grid := GridContainer.new()
var _branch_tex: Texture2D
var _bg_tex: Texture2D
var _bg_rect: TextureRect

var _branches: Array[Array] = [] # Array of Array[String] (monster breed IDs)
var _history: Array[Array] = []
var _selected_branch := -1
var _level := 1
var _moves := 0
var _coins := 860
var _extra_unlocked := false
var _undo_count := 1
var _shuffle_count := 1
var _hint_count := 1
var _extra_count := 1
var _group_size := 4
var _broken_branches: Dictionary = {}
var _ice_thaw := 2
var _cage_unlocked := false
var _hidden_revealed := false
var _snooze_woke := false
var _progress: Dictionary = {}

const MONSTERS := ["classic_red", "fluffy_silkie", "polish_crested", "giant_brahma", "tiny_bantam"]
const MAX_BRANCH_SLOTS := 12
const MONSTER_MIN_SPACING := 64.0

func _ready() -> void:
	_bg_tex = _load_image("res://assets/muddle_monsters/forest_bg.jpg", false)
	_branch_tex = _load_image("res://assets/muddle_monsters/branch.jpg", true)

	_bg_rect = TextureRect.new()
	_bg_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_bg_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_bg_rect.texture = _bg_tex
	add_child(_bg_rect)
	_setup_living_background()

	var root := VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 12)
	add_child(root)

	var top_margin := MarginContainer.new()
	top_margin.add_theme_constant_override("margin_top", 38)
	top_margin.add_theme_constant_override("margin_left", 16)
	top_margin.add_theme_constant_override("margin_right", 16)
	_top_hud = MuddleTopHud.new()
	_top_hud.pause_pressed.connect(func() -> void:
		Popups.show_pause(self, func() -> void: pass, _start_level, func() -> void:
			get_tree().change_scene_to_file("res://scenes/menus/muddle_main_menu.tscn")
		)
	)
	_top_hud.auto_pressed.connect(_auto_step)
	top_margin.add_child(_top_hud)
	root.add_child(top_margin)

	var center := CenterContainer.new()
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_branch_grid.columns = 2
	_branch_grid.add_theme_constant_override("h_separation", 16)
	_branch_grid.add_theme_constant_override("v_separation", 18)
	center.add_child(_branch_grid)
	root.add_child(center)

	var bot_margin := MarginContainer.new()
	bot_margin.add_theme_constant_override("margin_bottom", 48)
	bot_margin.add_theme_constant_override("margin_left", 16)
	bot_margin.add_theme_constant_override("margin_right", 16)
	_bottom_hud = MuddleBottomHud.new()
	_bottom_hud.undo_pressed.connect(_on_undo)
	_bottom_hud.shuffle_pressed.connect(_on_shuffle)
	_bottom_hud.hint_pressed.connect(_on_hint)
	_bottom_hud.extra_branch_pressed.connect(_on_extra_branch)
	bot_margin.add_child(_bottom_hud)
	root.add_child(bot_margin)

	_start_level()


func _start_level() -> void:
	_selected_branch = -1
	_moves = 0
	_extra_unlocked = false
	_broken_branches.clear()
	_ice_thaw = 2
	_cage_unlocked = false
	_hidden_revealed = false
	_snooze_woke = false
	_history.clear()
	var cfg := LevelGen.generate_level(_level)
	_group_size = int(cfg.get("group_size", 4))
	_branches = cfg["branches"]
	_update_level_background()
	_refresh_ui()


func _update_level_background() -> void:
	var bgs := [
		"res://assets/muddle_monsters/forest_bg.jpg",
		"res://assets/backgrounds/spring.png",
		"res://assets/backgrounds/cherry_blossom.png",
		"res://assets/backgrounds/autumn.png",
		"res://assets/backgrounds/sunset.png",
		"res://assets/backgrounds/tropical.png",
		"res://assets/backgrounds/winter.png",
		"res://assets/backgrounds/magical_night.png",
	]
	var theme_idx: int = ((_level - 1) / 2) % bgs.size()
	var bg_path: String = bgs[theme_idx]
	var tex := _load_image(bg_path, false)
	if tex != null and _bg_rect != null:
		_bg_rect.texture = tex
	MuddleAudio.set_bgm_for_theme(theme_idx)


func _setup_living_background() -> void:
	var leaves := CPUParticles2D.new()
	leaves.position = Vector2(540, -20)
	leaves.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	leaves.emission_rect_extents = Vector2(540, 10)
	leaves.amount = 14
	leaves.lifetime = 8.0
	leaves.gravity = Vector2(18.0, 28.0)
	leaves.initial_velocity_min = 15.0
	leaves.initial_velocity_max = 35.0
	leaves.angular_velocity_min = -45.0
	leaves.angular_velocity_max = 45.0
	leaves.scale_amount_min = 5.0
	leaves.scale_amount_max = 11.0
	leaves.color = Color(0.55, 0.88, 0.35, 0.8)
	add_child(leaves)
	_spawn_bg_bird()


func _spawn_bg_bird() -> void:
	var bird := Label.new()
	bird.text = "🕊️"
	bird.add_theme_font_size_override("font_size", 32)
	bird.modulate = Color(1, 1, 1, 0.72)
	var start_y := randf_range(220.0, 560.0)
	bird.position = Vector2(-60.0, start_y)
	add_child(bird)
	var tw := create_tween()
	tw.tween_property(bird, "position", Vector2(1140.0, start_y + randf_range(-60.0, 60.0)), randf_range(6.0, 9.0))
	tw.tween_callback(bird.queue_free)
	get_tree().create_timer(randf_range(5.0, 9.0)).timeout.connect(_spawn_bg_bird)


func _refresh_ui() -> void:
	_top_hud.update_stats(_level, 3 if _moves <= 12 else 2, _coins)
	_bottom_hud.update_counts(_undo_count, _shuffle_count, _hint_count, _extra_count)
	for child in _branch_grid.get_children():
		_branch_grid.remove_child(child)
		child.queue_free()

	for i in range(_branches.size()):
		var branch_slot := Control.new()
		branch_slot.custom_minimum_size = Vector2(480, 165)
		if _broken_branches.has(i):
			_branch_grid.add_child(branch_slot)
			continue

		if _branch_tex != null:
			var b_spr := Sprite2D.new()
			b_spr.texture = _branch_tex
			var target_w := 430.0 if _group_size <= 4 else (520.0 if _group_size == 5 else 620.0)
			var bx := (480.0 - (target_w * 0.5 - 50.0)) if (i % 2 == 1) else (target_w * 0.5 - 50.0)
			b_spr.position = Vector2(bx, 122.0)
			var tw := float(_branch_tex.get_width())
			var th := float(_branch_tex.get_height())
			if tw > 0.0 and th > 0.0:
				b_spr.scale = Vector2(target_w / tw, 170.0 / th)
			b_spr.flip_h = (i % 2 == 1)
			b_spr.modulate = Color(0.95, 1.0, 0.92)
			branch_slot.add_child(b_spr)

		var list: Array = _branches[i]
		if not list.is_empty():
			var walls := StaticBody2D.new()
			for wx in [28.0, 452.0]:
				var wcol := CollisionShape2D.new()
				var wrect := RectangleShape2D.new()
				wrect.size = Vector2(16.0, 120.0)
				wcol.shape = wrect
				wcol.position = Vector2(wx, 68.0)
				walls.add_child(wcol)
			for fy in [30.0, 102.0]:
				var fcol := CollisionShape2D.new()
				var frect := RectangleShape2D.new()
				frect.size = Vector2(440.0, 12.0)
				fcol.shape = frect
				fcol.position = Vector2(240.0, fy)
				walls.add_child(fcol)
			branch_slot.add_child(walls)

		var pmat := PhysicsMaterial.new()
		pmat.bounce = 0.0
		pmat.friction = 0.1
		var face_step := 340.0 / float(maxi(1, list.size() - 1))
		var use_side := list.size() > 1 and face_step < 72.0

		for slot in range(list.size()):
			var bid: String = list[slot]
			var frames := PerchActor._get_monster_frames(bid)
			if frames != null:
				var body := RigidBody2D.new()
				body.lock_rotation = true
				body.gravity_scale = 0.0
				body.linear_damp = 2.0
				body.physics_material_override = pmat
				body.position = Vector2(_slot_x(i, slot, list.size()), 56.0 if use_side else 68.0)

				var col := CollisionShape2D.new()
				var circle := CircleShape2D.new()
				circle.radius = 30.0 if use_side else 38.0
				col.shape = circle
				body.add_child(col)

				var spr := AnimatedSprite2D.new()
				spr.sprite_frames = frames
				spr.scale = Vector2(0.60, 0.60) if use_side else Vector2(0.48, 0.48)
				if bid == "tiny_bantam":
					spr.scale *= 1.45
				if i == _selected_branch and slot == list.size() - 1:
					spr.modulate = Color(1.3, 1.3, 1.15)
				spr.flip_h = (i % 2 == 1)
				if bid == "ember":
					spr.offset.x = -18.0
				elif bid == "puff":
					spr.offset.x = 18.0
				if list.size() >= 4 and not (i == _selected_branch and slot == list.size() - 1):
					spr.speed_scale = randf_range(1.1, 1.5)
				spr.play("side_idle" if use_side else "idle")
				spr.frame = randi() % 4
				body.add_child(spr)
				if i == 0 and slot == 0:
					if slot == list.size() - 1:
						_hidden_revealed = true
					elif not _hidden_revealed:
						spr.modulate = Color(0.15, 0.15, 0.2, 1.0)
						var h_lbl := Label.new()
						h_lbl.text = "?"
						h_lbl.position = Vector2(-14, -68)
						h_lbl.add_theme_font_size_override("font_size", 44)
						body.add_child(h_lbl)
				elif i == 1 and slot == 0:
					if slot == list.size() - 1:
						_snooze_woke = true
					elif not _snooze_woke:
						var z_lbl := Label.new()
						z_lbl.text = "💤"
						z_lbl.position = Vector2(-18, -68)
						z_lbl.add_theme_font_size_override("font_size", 40)
						body.add_child(z_lbl)
				branch_slot.add_child(body)
				get_tree().create_timer(0.25).timeout.connect(func() -> void:
					if is_instance_valid(body):
						body.freeze = true
				)

		var tap_btn := Button.new()
		tap_btn.flat = true
		tap_btn.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		tap_btn.offset_top = -50.0
		tap_btn.offset_bottom = 24.0
		tap_btn.offset_left = -24.0
		tap_btn.offset_right = 24.0
		tap_btn.pressed.connect(func() -> void: _on_branch_tap(i))
		branch_slot.add_child(tap_btn)

		_branch_grid.add_child(branch_slot)


func _show_notice(msg: String) -> void:
	var lbl := Label.new()
	lbl.text = msg
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var cartoon_font := load("res://assets/fonts/Fredoka-Bold.ttf") as Font
	if cartoon_font != null:
		lbl.add_theme_font_override("font", cartoon_font)
	lbl.add_theme_font_size_override("font_size", 46)
	lbl.add_theme_color_override("font_color", Color("fff7dc"))
	lbl.add_theme_color_override("font_outline_color", Color("4a2508"))
	lbl.add_theme_constant_override("outline_size", 8)
	lbl.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	lbl.position.y += 170.0
	add_child(lbl)
	var tw := create_tween()
	tw.tween_interval(1.6)
	tw.tween_property(lbl, "position:y", lbl.position.y - 25.0, 0.6)
	tw.parallel().tween_property(lbl, "modulate:a", 0.0, 0.6)
	tw.tween_callback(lbl.queue_free)


func _physics_process(_delta: float) -> void:
	for i in range(_branch_grid.get_child_count()):
		var branch_slot: Control = _branch_grid.get_child(i)
		for c in branch_slot.get_children():
			if c is RigidBody2D:
				c.linear_velocity.y = 0.0


func _update_selection_highlight() -> void:
	for i in range(_branch_grid.get_child_count()):
		var branch_slot: Control = _branch_grid.get_child(i)
		var bodies: Array = []
		for c in branch_slot.get_children():
			if c is RigidBody2D:
				bodies.append(c)
		for slot in range(bodies.size()):
			var body: RigidBody2D = bodies[slot]
			var is_sel := (i == _selected_branch and slot == bodies.size() - 1)
			var old_ptr := body.get_node_or_null("SelPointer")
			if old_ptr != null:
				old_ptr.queue_free()
			for child in body.get_children():
				if child is AnimatedSprite2D:
					child.modulate = Color(1.45, 1.35, 0.75) if is_sel else Color(1, 1, 1)
			if is_sel:
				var ptr := Label.new()
				ptr.name = "SelPointer"
				ptr.text = "▼"
				ptr.position = Vector2(-14, -84)
				ptr.add_theme_font_size_override("font_size", 32)
				ptr.add_theme_color_override("font_color", Color("ffd028"))
				ptr.add_theme_color_override("font_outline_color", Color("4a2508"))
				ptr.add_theme_constant_override("outline_size", 6)
				body.add_child(ptr)


var _is_animating := false

func _on_branch_tap(idx: int) -> void:
	if _is_animating:
		return
	if _selected_branch == -1:
		if not _branches[idx].is_empty():
			_selected_branch = idx
			_update_selection_highlight()
		return

	if _selected_branch == idx:
		_selected_branch = -1
		_update_selection_highlight()
		return

	var src: Array = _branches[_selected_branch]
	var dst: Array = _branches[idx]
	if src.is_empty() or dst.size() >= _group_size:
		if dst.size() >= _group_size:
			MuddleAudio.play_sfx("wrong")
			_show_notice("Branch is full!")
			var full_node: Control = _branch_grid.get_child(idx)
			var base_x := full_node.position.x
			var shake := create_tween()
			shake.tween_property(full_node, "position:x", base_x - 8.0, 0.05)
			shake.tween_property(full_node, "position:x", base_x + 8.0, 0.05)
			shake.tween_property(full_node, "position:x", base_x, 0.05)
		_selected_branch = -1
		_refresh_ui()
		return

	var moving_id: String = src.back()
	if not dst.is_empty() and dst.back() != moving_id:
		MuddleAudio.play_sfx("wrong")
		_show_notice("Must match the front monster!")
		_selected_branch = -1
		_update_selection_highlight()
		return

	if dst.is_empty() or dst.back() == moving_id:
		_history.append(_branches.duplicate(true))
		var move_count := 0
		var free_slots := _group_size - dst.size()
		while move_count < free_slots and (src.size() - 1 - move_count) >= 0 and src[src.size() - 1 - move_count] == moving_id:
			move_count += 1
		var src_slot_node: Control = _branch_grid.get_child(_selected_branch)
		var dst_slot_node: Control = _branch_grid.get_child(idx)
		var start_pos := src_slot_node.global_position + Vector2(_slot_x(_selected_branch, src.size() - 1, src.size()), 68.0)
		var end_pos := dst_slot_node.global_position + Vector2(_slot_x(idx, dst.size(), dst.size() + move_count), 68.0)

		for _k in range(move_count):
			src.pop_back()
		_moves += 1
		_selected_branch = -1
		_refresh_ui()

		var frames := PerchActor._get_monster_frames(moving_id)
		if frames != null:
			var fly_spr := AnimatedSprite2D.new()
			fly_spr.sprite_frames = frames
			fly_spr.scale = Vector2(0.60, 0.60)
			if moving_id == "tiny_bantam":
				fly_spr.scale *= 1.45
			fly_spr.global_position = start_pos
			fly_spr.play("jump")
			add_child(fly_spr)
			_is_animating = true
			MuddleAudio.play_sfx("fly")
			MuddleAudio.play_monster_voice(moving_id)
			var tw := create_tween()
			tw.tween_property(fly_spr, "global_position", end_pos, 0.62).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			tw.tween_callback(func() -> void:
				_is_animating = false
				fly_spr.queue_free()
				for _k in range(move_count):
					dst.append(moving_id)
				if _ice_thaw > 0:
					_ice_thaw -= 1
					if _ice_thaw == 0:
						MuddleAudio.play_sfx("branch_break")
						_show_notice("❄️ Ice shattered! Monster freed!")
				_refresh_ui()
				_check_branch_match(idx)
			)
		else:
			for _k in range(move_count):
				dst.append(moving_id)
			_refresh_ui()
			_check_branch_match(idx)
			_check_branch_match(idx)
	else:
		_selected_branch = idx
		_refresh_ui()


func _check_win() -> void:
	for b in _branches:
		if b.is_empty():
			continue
		if b.size() != _group_size:
			return
		var first: String = b[0]
		for m in b:
			if m != first:
				return
	var stars := 3 if _moves <= 12 else (2 if _moves <= 20 else 1)
	var reward := 20 if stars == 3 else (10 if stars == 2 else 5)
	_coins += reward
	MuddleAudio.play_sfx("win")
	GameManager.complete_level(_level, stars, reward)
	Popups.show_level_complete(self, _level, stars, reward, func() -> void:
		_level += 1
		_start_level()
	, func() -> void:
		_start_level()
	)


func _on_undo() -> void:
	if _undo_count <= 0 or _history.is_empty():
		return
	_undo_count -= 1
	_branches = _history.pop_back()
	_selected_branch = -1
	_refresh_ui()


func _on_shuffle() -> void:
	if _shuffle_count <= 0:
		return
	_shuffle_count -= 1
	_start_level()


func _on_hint() -> void:
	if _hint_count <= 0:
		return
	for i in range(_branches.size()):
		if _branches[i].is_empty():
			continue
		var m: String = _branches[i].back()
		for j in range(_branches.size()):
			if i != j and _branches[j].size() < 4 and (_branches[j].is_empty() or _branches[j].back() == m):
				_hint_count -= 1
				_selected_branch = i
				_refresh_ui()
				return


func _on_extra_branch() -> void:
	if _extra_count <= 0 or _extra_unlocked:
		return
	_extra_count -= 1
	_extra_unlocked = true
	_branches.append([])
	_refresh_ui()


func _load_image(path: String, key_white: bool) -> Texture2D:
	var img: Image = null
	if ResourceLoader.exists(path):
		var tex := load(path) as Texture2D
		if tex != null:
			if not key_white:
				return tex
			img = tex.get_image()
	if img == null:
		var abs_path := ProjectSettings.globalize_path(path)
		if not FileAccess.file_exists(abs_path):
			return null
		img = Image.load_from_file(abs_path)
		if img == null:
			return null
	if key_white:
		img.convert(Image.FORMAT_RGBA8)
		for y in range(img.get_height()):
			for x in range(img.get_width()):
				var c := img.get_pixel(x, y)
				if c.r > 0.92 and c.g > 0.92 and c.b > 0.92:
					img.set_pixel(x, y, Color(c.r, c.g, c.b, 0.0))
	return ImageTexture.create_from_image(img)


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_A:
			_auto_step()
		elif event.keycode == KEY_2:
			_load_25_monster_demo()
		elif event.keycode == KEY_3:
			_level = 3
			_start_level()


var _demo_count := 0

func _load_25_monster_demo() -> void:
	_selected_branch = -1
	_auto_path.clear()
	if _demo_count >= MAX_BRANCH_SLOTS:
		var full_node: Control = _branch_grid.get_child(0)
		var base_x := full_node.position.x
		var shake := create_tween()
		shake.tween_property(full_node, "position:x", base_x - 8.0, 0.05)
		shake.tween_property(full_node, "position:x", base_x + 8.0, 0.05)
		shake.tween_property(full_node, "position:x", base_x, 0.05)
		return
	_demo_count = 4 if _demo_count == 0 else mini(MAX_BRANCH_SLOTS, _demo_count + 1)
	var valid_monsters: Array = []
	for m in MONSTERS:
		if PerchActor._get_monster_frames(m) != null:
			valid_monsters.append(m)
	var big_branch: Array = []
	for k in range(_demo_count):
		big_branch.append(valid_monsters[k % valid_monsters.size()])
	_branches = [big_branch, [], [], [], [], []]
	_refresh_ui()


var _auto_path: Array[Vector2i] = []

func _auto_step() -> void:
	if _auto_path.is_empty():
		var visited := {}
		_dfs_solve(_branches, visited, _auto_path, 0)
	if _auto_path.is_empty():
		return
	var move: Vector2i = _auto_path.pop_front()
	_selected_branch = move.x
	_on_branch_tap(move.y)
	if not _auto_path.is_empty():
		get_tree().create_timer(0.65).timeout.connect(_auto_step)


func _find_winning_move(state: Array) -> Vector2i:
	var visited := {}
	var path: Array[Vector2i] = []
	if _dfs_solve(state, visited, path, 0):
		if not path.is_empty():
			return path[0]
	return Vector2i(-1, -1)


func _is_solved_state(state: Array) -> bool:
	for b in state:
		if b.is_empty():
			continue
		if b.size() != _group_size:
			return false
		var first: String = b[0]
		for m in b:
			if m != first:
				return false
	return true


func _state_key(state: Array) -> String:
	var parts: PackedStringArray = []
	for b in state:
		parts.append(",".join(b))
	parts.sort()
	return "|".join(parts)


func _dfs_solve(state: Array, visited: Dictionary, path: Array[Vector2i], depth: int) -> bool:
	if _is_solved_state(state):
		return true
	if depth > 60 or visited.size() > 25000:
		return false
	var key := _state_key(state)
	if visited.has(key):
		return false
	visited[key] = true

	for i in range(state.size()):
		var src: Array = state[i]
		if src.is_empty():
			continue
		var m: String = src.back()
		var all_same := true
		for x in src:
			if x != m:
				all_same = false
				break
		if all_same and src.size() == 4:
			continue

		for j in range(state.size()):
			if i == j:
				continue
			var dst: Array = state[j]
			if dst.size() >= 4:
				continue
			if not dst.is_empty() and dst.back() != m:
				continue
			if all_same and dst.is_empty():
				continue

			var next_state := state.duplicate(true)
			var moved: String = next_state[i].pop_back()
			next_state[j].append(moved)
			path.append(Vector2i(i, j))
			if _dfs_solve(next_state, visited, path, depth + 1):
				return true
			path.pop_back()
	return false


func _check_branch_match(idx: int) -> void:
	var b: Array = _branches[idx]
	if b.size() == _group_size:
		var first: String = b[0]
		var all_same := true
		for m in b:
			if m != first:
				all_same = false
				break
		if all_same:
			var matched_idx := idx
			var slot_node: Control = _branch_grid.get_child(matched_idx)
			MuddleAudio.play_sfx("fly")
			MuddleAudio.play_sfx("branch_break")
			var fly_delay := 0.0
			for c in slot_node.get_children():
				if c is RigidBody2D:
					c.freeze = true
					for child in c.get_children():
						if child is AnimatedSprite2D:
							if child.animation != "side_idle":
								child.scale *= 1.25
							child.play("jump")
					var ftw := create_tween()
					ftw.tween_interval(fly_delay)
					ftw.tween_property(c, "position:y", c.position.y - 520.0, 0.85).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
					ftw.parallel().tween_property(c, "modulate:a", 0.0, 0.85)
					fly_delay += 0.06
				elif c is Sprite2D:
					MuddleAudio.play_sfx("branch_break")
					var btw := create_tween()
					btw.tween_interval(0.18)
					btw.tween_property(c, "rotation", 0.32 if (matched_idx % 2 == 0) else -0.32, 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
					btw.parallel().tween_property(c, "position:y", c.position.y + 140.0, 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
					btw.parallel().tween_property(c, "modulate:a", 0.0, 0.42)
			get_tree().create_timer(0.65).timeout.connect(func() -> void:
				var puff := CPUParticles2D.new()
				puff.global_position = slot_node.global_position + Vector2(240, 80)
				puff.emitting = true
				puff.one_shot = true
				puff.amount = 24
				puff.lifetime = 0.55
				puff.explosiveness = 0.9
				puff.spread = 180.0
				puff.initial_velocity_min = 60.0
				puff.initial_velocity_max = 160.0
				puff.scale_amount_min = 6.0
				puff.scale_amount_max = 14.0
				puff.color = Color(1.0, 0.96, 0.82, 0.9)
				add_child(puff)
				get_tree().create_timer(0.6).timeout.connect(puff.queue_free)
				_branches[matched_idx] = []
				_broken_branches[matched_idx] = true
				if not _cage_unlocked:
					_cage_unlocked = true
					MuddleAudio.play_sfx("monster")
					_show_notice("🔑 Key collected! Cage unlocked!")
				_refresh_ui()
				_check_win()
			)
			return
	_check_win()


func _slot_x(branch_idx: int, slot: int, total_count: int = 4) -> float:
	var face_step := 340.0 / float(maxi(1, total_count - 1))
	var use_side := total_count > 1 and face_step < 72.0
	var max_step := 48.0 if use_side else 72.0
	var step := minf(max_step, face_step)
	if branch_idx % 2 == 1:
		return 456.0 - slot * step
	return 24.0 + slot * step
