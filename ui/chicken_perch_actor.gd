extends Control

signal crow_started(breed_id: String)

var sprite := AnimatedSprite2D.new()
var crow_wave := Label.new()
var mood_pop := Label.new()
var base_pos := Vector2.ZERO
var base_flip := false
var walk_distance := 0.0
var selected := false
var breed_id := "classic_red"
var is_rooster := false

enum State { REST, WALK_OUT, PAUSE_OUT, WALK_BACK, CROW, RIVAL_FLARE, HAPPY_FLUTTER }
var _state := State.REST
var _timer := 0.0
var _rest_duration := 3.2
var _phase := 0.0
var _react_time := 0.0
var _react_dir := 1.0
var _base_scale := Vector2.ONE
var _patrol_step := 12.0
var _walk_dir := 1.0
var _crow_cooldown := 8.0
var _crow_emitted := false
var _urgent_impatient := false

func setup(
	p_frames: SpriteFrames,
	p_scale: float,
	p_pos: Vector2,
	p_flip_h: bool,
	p_walk_dist: float,
	p_selected: bool,
	seed_hash: int,
	p_breed_id: String = "classic_red",
	p_is_rooster: bool = false
) -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	base_pos = p_pos
	base_flip = p_flip_h
	walk_distance = p_walk_dist
	selected = p_selected
	breed_id = p_breed_id
	is_rooster = p_is_rooster
	_base_scale = Vector2(p_scale, p_scale)

	sprite.sprite_frames = p_frames
	sprite.scale = _base_scale
	sprite.position = base_pos
	sprite.flip_h = base_flip
	if true:
		var monster_frames := _get_monster_frames(breed_id)
		if monster_frames != null:
			sprite.sprite_frames = monster_frames
			sprite.scale = _base_scale * 0.22
			sprite.position = base_pos + Vector2(0, -34)
			sprite.visible = true
			sprite.play("idle")
		else:
			sprite.visible = false
	add_child(sprite)

	crow_wave.text = "))) ♪"
	crow_wave.visible = false
	crow_wave.mouse_filter = Control.MOUSE_FILTER_IGNORE
	crow_wave.add_theme_font_size_override("font_size", 20)
	crow_wave.add_theme_color_override("font_color", Color("ffe788"))
	crow_wave.add_theme_color_override("font_outline_color", Color("16261d"))
	crow_wave.add_theme_constant_override("outline_size", 4)
	add_child(crow_wave)

	mood_pop.text = "♥"
	mood_pop.visible = false
	mood_pop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mood_pop.add_theme_font_size_override("font_size", 24)
	mood_pop.add_theme_color_override("font_color", Color("ff8ab4"))
	mood_pop.add_theme_color_override("font_outline_color", Color("16261d"))
	mood_pop.add_theme_constant_override("outline_size", 4)
	add_child(mood_pop)

	_rest_duration = 2.4 + float(seed_hash % 11) * 0.22
	_timer = float(seed_hash % 97) / 97.0 * _rest_duration
	_phase = float(seed_hash % 31)
	_patrol_step = walk_distance if walk_distance > 8.0 else 12.0
	_walk_dir = -1.0 if base_flip else 1.0
	_crow_cooldown = 4.5 + float(seed_hash % 9) * 1.1

	if selected:
		sprite.position.y = base_pos.y - 12.0
	_play_if_changed("idle")

func play_crow_pose() -> void:
	if _state == State.RIVAL_FLARE:
		return
	_state = State.CROW
	_timer = 0.0
	_crow_emitted = false
	_crow_cooldown = randf_range(12.0, 19.0)
	crow_started.emit(breed_id)
	_crow_emitted = true

func play_rivalry_flare() -> void:
	_state = State.RIVAL_FLARE
	_timer = 0.0
	crow_wave.visible = false
	_play_if_changed("short_fly")

func play_happy_flutter() -> void:
	if _state == State.RIVAL_FLARE or _state == State.CROW:
		return
	_state = State.HAPPY_FLUTTER
	_timer = 0.0
	mood_pop.text = "♥"
	mood_pop.add_theme_color_override("font_color", Color("ff8ab4"))
	mood_pop.visible = true
	_play_if_changed("jump")

func set_impatient_alert(urgent: bool) -> void:
	_urgent_impatient = urgent
	if urgent:
		mood_pop.text = "!"
		mood_pop.add_theme_color_override("font_color", Color("ff6b52"))
		mood_pop.visible = true
	elif _state != State.HAPPY_FLUTTER:
		mood_pop.visible = false

func look_toward(target_world_x: float) -> void:
	if selected or _state == State.CROW or _state == State.RIVAL_FLARE:
		return
	sprite.flip_h = target_world_x < global_position.x + size.x * 0.5

func play_landing_react(dir: float) -> void:
	_react_time = 0.28
	_react_dir = dir

func _play_if_changed(anim_name: String) -> void:
	if sprite.sprite_frames != null and sprite.sprite_frames.has_animation(anim_name):
		if sprite.animation != anim_name or not sprite.is_playing():
			sprite.play(anim_name)

func _process(delta: float) -> void:
	_phase += delta
	if sprite.visible:
		var breath := 1.0 + sin(_phase * 2.8) * 0.025
		var blink_t := fmod(_phase, 3.6)
		var blink_squash := 0.88 if blink_t > 3.48 else 1.0
		sprite.scale = Vector2(_base_scale.x * 0.22, _base_scale.y * 0.22 * breath * blink_squash)
	queue_redraw()
	_phase += delta
	if _react_time > 0.0:
		_react_time = maxf(0.0, _react_time - delta)
	if is_rooster and _state != State.CROW:
		_crow_cooldown = maxf(0.0, _crow_cooldown - delta)

	var recoil := sin((_react_time / 0.28) * PI) if _react_time > 0.0 else 0.0

	if _state == State.RIVAL_FLARE:
		_timer += delta
		var p := _timer / 0.50
		if p >= 1.0:
			_state = State.REST
			_timer = 0.0
			sprite.position = base_pos - Vector2(0, 12.0 if selected else 0.0)
			sprite.flip_h = base_flip
			sprite.rotation = 0.0
			sprite.scale = _base_scale
			_play_if_changed("idle")
			return
		var hop := absf(sin(p * TAU)) * 18.0
		var shake := sin(p * TAU * 4.0) * 6.0
		sprite.position = base_pos + Vector2(shake, -hop)
		sprite.rotation = sin(p * TAU * 3.0) * 0.14
		_play_if_changed("short_fly")
		return

	if _state == State.HAPPY_FLUTTER:
		_timer += delta
		var p := _timer / 0.65
		if p >= 1.0:
			_state = State.REST
			_timer = 0.0
			mood_pop.visible = _urgent_impatient
			sprite.position = base_pos - Vector2(0, 12.0 if selected else 0.0)
			sprite.scale = _base_scale
			_play_if_changed("idle")
			return
		var hop := absf(sin(p * TAU * 1.5)) * 16.0
		sprite.position = base_pos + Vector2(0.0, -hop)
		sprite.scale = _base_scale * Vector2(1.06, 0.96 + 0.1 * sin(p * PI))
		mood_pop.visible = true
		mood_pop.position = base_pos + Vector2(-8.0, -76.0 - p * 26.0)
		mood_pop.modulate.a = 1.0 - smoothstep(0.55, 1.0, p)
		_play_if_changed("short_fly")
		return

	if _state == State.CROW:
		_timer += delta
		var dur := 1.55
		var p := _timer / dur
		if p >= 1.0:
			_state = State.REST
			_timer = 0.0
			crow_wave.visible = false
			sprite.position = base_pos - Vector2(0, 12.0 if selected else 0.0)
			sprite.flip_h = base_flip
			sprite.rotation_degrees = 0.0
			sprite.scale = _base_scale
			_play_if_changed("idle")
			return
		var facing := -1.0 if base_flip else 1.0
		sprite.flip_h = base_flip
		if p < 0.16:
			# Stage 1: proud pre-crow wing flap
			var u := sin((p / 0.16) * PI)
			sprite.position = base_pos + Vector2(0.0, -4.0 * u)
			sprite.scale = _base_scale * Vector2(1.0 + 0.05 * u, 1.0 + 0.04 * u)
			sprite.rotation_degrees = 0.0
			crow_wave.visible = false
			_play_if_changed("short_fly")
		elif p < 0.85:
			# Stage 2: skyward azan crowing stretch + throat quiver + sound wave
			var u := smoothstep(0.16, 0.28, p) * (1.0 - smoothstep(0.74, 0.85, p))
			var quiver := sin(_timer * 42.0) * 1.4 * u
			sprite.position = base_pos + Vector2(0.0, -7.0 * u + quiver * 0.4)
			sprite.scale = _base_scale * Vector2(1.0 - 0.07 * u, 1.0 + 0.15 * u)
			sprite.rotation_degrees = facing * (-15.0 * u) + quiver
			_play_if_changed("idle")
			crow_wave.visible = u > 0.25
			var wave_push := fmod(_timer * 2.4, 1.0)
			crow_wave.position = base_pos + Vector2(facing * (28.0 + wave_push * 18.0) - (16.0 if base_flip else 0.0), -72.0 - wave_push * 14.0)
			crow_wave.modulate.a = clampf((1.0 - wave_push * 0.7) * u, 0.0, 1.0)
		else:
			# Stage 3: smooth settle
			crow_wave.visible = false
			sprite.position = base_pos - Vector2(0, 12.0 if selected else 0.0)
			sprite.scale = _base_scale
			sprite.rotation_degrees = 0.0
			_play_if_changed("idle")
		return

	if selected:
		var pulse := 1.0 + sin(_phase * 4.2) * 0.03
		sprite.position = base_pos + Vector2(0.0, -12.0 + sin(_phase * 3.0) * 2.0)
		sprite.scale = _base_scale * pulse
		sprite.flip_h = base_flip
		sprite.rotation = 0.0
		_play_if_changed("idle")
		return

	sprite.scale = _base_scale
	var puff_tremble := sin(_phase * 28.0) * 1.8 if _urgent_impatient else 0.0
	if _urgent_impatient:
		sprite.scale = _base_scale * Vector2(1.08, 1.05)
		mood_pop.visible = true
		mood_pop.position = base_pos + Vector2(-4.0, -78.0 + absf(sin(_phase * 6.0)) * -6.0)
		mood_pop.modulate.a = 1.0
	var react_y := -recoil * 5.0
	sprite.rotation_degrees = _react_dir * recoil * 5.0
	var walk_duration := 0.72 if walk_distance > 8.0 else 0.52

	match _state:
		State.REST:
			sprite.position = base_pos + Vector2(puff_tremble, react_y + sin(_phase * 2.8) * 1.2)
			sprite.flip_h = base_flip
			_play_if_changed("idle")
			_timer += delta
			if is_rooster and _crow_cooldown <= 0.0:
				play_crow_pose()
				return
			if _timer >= _rest_duration:
				_timer = 0.0
				_state = State.WALK_OUT
		State.WALK_OUT:
			_timer += delta
			var t := minf(1.0, _timer / walk_duration)
			sprite.position = base_pos + Vector2(_walk_dir * _patrol_step * smoothstep(0.0, 1.0, t), react_y)
			sprite.flip_h = _walk_dir < 0.0
			_play_if_changed("walk")
			if t >= 1.0:
				_timer = 0.0
				_state = State.PAUSE_OUT
		State.PAUSE_OUT:
			_timer += delta
			sprite.position = base_pos + Vector2(_walk_dir * _patrol_step, react_y)
			_play_if_changed("idle")
			if _timer >= 0.45:
				_timer = 0.0
				_state = State.WALK_BACK
		State.WALK_BACK:
			_timer += delta
			var t := minf(1.0, _timer / walk_duration)
			sprite.position = base_pos + Vector2(_walk_dir * _patrol_step * (1.0 - smoothstep(0.0, 1.0, t)), react_y)
			sprite.flip_h = _walk_dir > 0.0
			_play_if_changed("walk")
			if t >= 1.0:
				_timer = 0.0
				_state = State.REST
				sprite.flip_h = base_flip


static var _cached_monster_frames: Dictionary = {}

static func _get_monster_frames(p_breed_id: String) -> SpriteFrames:
	if _cached_monster_frames.has(p_breed_id):
		return _cached_monster_frames[p_breed_id]
	var file_map := {
		"classic_red": "res://assets/muddle_monsters/Ember Side Sprite Sheet.jpg",
		"fluffy_silkie": "res://assets/muddle_monsters/Moss Side Sprite Sheet.jpg",
		"polish_crested": "res://assets/muddle_monsters/Puff Side Sprite Sheet.jpg",
		"giant_brahma": "res://assets/muddle_monsters/Glimmer Side Sprite Sheet.jpg",
		"tiny_bantam": "res://assets/muddle_monsters/Ripple Side Sprite Sheet.jpg",
	}
	var path: String = file_map.get(p_breed_id, "")
	if p_breed_id == "classic_red" and not ResourceLoader.exists(path) and not FileAccess.file_exists(ProjectSettings.globalize_path(path)):
		path = "res://assets/muddle_monsters/Ember Fire Monster Sprite Sheet.png"
	if p_breed_id == "tiny_bantam" and not ResourceLoader.exists(path) and not FileAccess.file_exists(ProjectSettings.globalize_path(path)):
		path = "res://assets/muddle_monsters/blue_two_eye_sheet.jpg"
	if path.is_empty():
		return null
	var img: Image = null
	if ResourceLoader.exists(path):
		var tex: Texture2D = load(path)
		if tex != null:
			img = tex.get_image()
	if img == null:
		var abs_path := ProjectSettings.globalize_path(path)
		if FileAccess.file_exists(abs_path):
			img = Image.load_from_file(abs_path)
	if img == null:
		return null
	img.convert(Image.FORMAT_RGBA8)
	var w := img.get_width()
	var h := img.get_height()
	for y in range(h):
		for x in range(w):
			var c := img.get_pixel(x, y)
			if c.r > 0.94 and c.g > 0.94 and c.b > 0.94:
				img.set_pixel(x, y, Color(c.r, c.g, c.b, 0.0))
	var clean_tex := ImageTexture.create_from_image(img)
	var fw := w / 4
	var fh := h / 3
	var sf := SpriteFrames.new()
	var anims := ["side_idle", "jump", "run"]
	for row in range(3):
		var anim_name: String = anims[row]
		sf.add_animation(anim_name)
		sf.set_animation_loop(anim_name, true)
		sf.set_animation_speed(anim_name, 3.0 if anim_name == "idle" else 7.0)
		for col in range(4):
			var atlas := AtlasTexture.new()
			atlas.atlas = clean_tex
			atlas.region = Rect2(col * fw, row * fh, fw, fh)
			sf.add_frame(anim_name, atlas)
	var face_map := {
		"classic_red": "res://assets/muddle_monsters/Ember Fire Monster Sprite Sheet.png",
		"fluffy_silkie": "res://assets/muddle_monsters/Cute Moss Monster Animation Sprite Sheet-1.png",
		"polish_crested": "res://assets/muddle_monsters/Puff’s Purple Monster Animation Sheet-2.png",
		"giant_brahma": "res://assets/muddle_monsters/Glimmer’s Golden Monster Animation Sheet-3.png",
		"tiny_bantam": "res://assets/muddle_monsters/blue_two_eye_sheet.jpg",
	}
	var face_path: String = face_map.get(p_breed_id, "")
	if not face_path.is_empty():
		var f_img: Image = null
		if ResourceLoader.exists(face_path):
			var f_tex: Texture2D = load(face_path)
			if f_tex != null:
				f_img = f_tex.get_image()
		if f_img == null:
			var abs_face := ProjectSettings.globalize_path(face_path)
			if FileAccess.file_exists(abs_face):
				f_img = Image.load_from_file(abs_face)
		if f_img != null:
				f_img.convert(Image.FORMAT_RGBA8)
				for y in range(f_img.get_height()):
					for x in range(f_img.get_width()):
						var c := f_img.get_pixel(x, y)
						if c.r > 0.94 and c.g > 0.94 and c.b > 0.94:
							f_img.set_pixel(x, y, Color(c.r, c.g, c.b, 0.0))
				var f_tex := ImageTexture.create_from_image(f_img)
				var f_w := f_img.get_width() / 4
				var f_h := f_img.get_height() / 3
				sf.add_animation("idle")
				sf.set_animation_loop("idle", true)
				sf.set_animation_speed("idle", 3.0)
				for col in range(4):
					var atlas := AtlasTexture.new()
					atlas.atlas = f_tex
					atlas.region = Rect2(col * f_w, 0, f_w, f_h)
					sf.add_frame("idle", atlas)
	_cached_monster_frames[p_breed_id] = sf
	return sf

func _draw() -> void:
	if sprite.visible:
		if selected:
			draw_circle(sprite.position, 32.0, Color(1.0, 0.9, 0.35, 0.45))
		return
	var pos := sprite.position
	var bob := sin(_phase * 3.2) * 2.5
	var center := pos + Vector2(0, -24.0 + bob)
	var r := 24.0 * clampf(_base_scale.x * 2.2, 0.85, 1.35)

	var body_color := Color("e94b48")
	var dark_color := Color("a82422")
	var highlight_color := Color("ff8c7a")
	match breed_id:
		"fluffy_silkie":
			body_color = Color("52d645")
			dark_color = Color("2d8c24")
			highlight_color = Color("99f285")
		"polish_crested":
			body_color = Color("9b5de5")
			dark_color = Color("622ca8")
			highlight_color = Color("c79bff")
		"giant_brahma":
			body_color = Color("f5b700")
			dark_color = Color("b57b00")
			highlight_color = Color("ffe066")
		"tiny_bantam":
			body_color = Color("2ea8ff")
			dark_color = Color("1268b3")
			highlight_color = Color("85d1ff")

	# Selection glow
	if selected:
		draw_circle(center, r + 6.0, Color(1.0, 0.9, 0.35, 0.45))

	# Drop shadow on branch
	draw_circle(pos + Vector2(0, 2.0), r * 0.72, Color(0, 0, 0, 0.22))

	# Ears / Horns / Crest per monster
	match breed_id:
		"classic_red": # Ember: golden horns + flame
			draw_colored_polygon(PackedVector2Array([center + Vector2(-r * 0.65, -r * 0.4), center + Vector2(-r * 0.95, -r * 1.1), center + Vector2(-r * 0.25, -r * 0.75)]), Color("f5a623"))
			draw_colored_polygon(PackedVector2Array([center + Vector2(r * 0.65, -r * 0.4), center + Vector2(r * 0.95, -r * 1.1), center + Vector2(r * 0.25, -r * 0.75)]), Color("f5a623"))
			draw_circle(center + Vector2(0, -r * 0.95), r * 0.28, Color("ffcf40"))
		"fluffy_silkie": # Moss: leaf sprout ears
			draw_circle(center + Vector2(-r * 0.65, -r * 0.75), r * 0.32, Color("3bb82e"))
			draw_circle(center + Vector2(r * 0.65, -r * 0.75), r * 0.32, Color("3bb82e"))
			draw_circle(center + Vector2(0, -r * 1.0), r * 0.24, Color("7ee868"))
		"polish_crested": # Puff: tiny purple horns
			draw_circle(center + Vector2(-r * 0.55, -r * 0.8), r * 0.22, Color("c79bff"))
			draw_circle(center + Vector2(r * 0.55, -r * 0.8), r * 0.22, Color("c79bff"))
		"giant_brahma": # Glimmer: forehead crystal
			draw_colored_polygon(PackedVector2Array([center + Vector2(0, -r * 1.25), center + Vector2(-r * 0.25, -r * 0.75), center + Vector2(r * 0.25, -r * 0.75)]), Color("fff08a"))
		"tiny_bantam": # Ripple: fin ears
			draw_colored_polygon(PackedVector2Array([center + Vector2(-r * 0.75, -r * 0.1), center + Vector2(-r * 1.2, -r * 0.5), center + Vector2(-r * 0.65, -r * 0.55)]), Color("1d84d6"))
			draw_colored_polygon(PackedVector2Array([center + Vector2(r * 0.75, -r * 0.1), center + Vector2(r * 1.2, -r * 0.5), center + Vector2(r * 0.65, -r * 0.55)]), Color("1d84d6"))

	# Body with dimensional shading
	draw_circle(center, r, dark_color)
	draw_circle(center + Vector2(0, -1.5), r * 0.92, body_color)
	draw_circle(center + Vector2(-r * 0.28, -r * 0.32), r * 0.42, highlight_color)

	# Blinking check
	var blink := fmod(_phase, 3.8) > 3.65

	# Eyes
	if breed_id == "polish_crested": # Puff: 1 big cyclops eye
		var eye_pos := center + Vector2(0, -r * 0.08)
		draw_circle(eye_pos, r * 0.36, Color.WHITE)
		if blink:
			draw_line(eye_pos + Vector2(-r * 0.25, 0), eye_pos + Vector2(r * 0.25, 0), Color("24123b"), 3.0)
		else:
			draw_circle(eye_pos, r * 0.20, Color("24123b"))
			draw_circle(eye_pos + Vector2(-r * 0.07, -r * 0.07), r * 0.07, Color.WHITE)
	else:
		for side in [-1.0, 1.0]:
			var eye_pos := center + Vector2(side * r * 0.30, -r * 0.08)
			draw_circle(eye_pos, r * 0.22, Color.WHITE)
			if blink:
				draw_line(eye_pos + Vector2(-r * 0.15, 0), eye_pos + Vector2(r * 0.15, 0), Color("1a1412"), 2.5)
			else:
				draw_circle(eye_pos, r * 0.13, Color("1a1412"))
				draw_circle(eye_pos + Vector2(-r * 0.05, -r * 0.05), r * 0.045, Color.WHITE)

	# Rosy cheeks & smile
	draw_circle(center + Vector2(-r * 0.48, r * 0.16), r * 0.14, Color(1.0, 0.45, 0.55, 0.45))
	draw_circle(center + Vector2(r * 0.48, r * 0.16), r * 0.14, Color(1.0, 0.45, 0.55, 0.45))
	draw_arc(center + Vector2(0, r * 0.18), r * 0.22, 0.15, PI - 0.15, 10, Color("2b1510"), 2.2)
