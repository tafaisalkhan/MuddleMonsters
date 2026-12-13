class_name AbilityManager
extends RefCounted

## Central registry and dispatcher for all 19 modular MonsterAbility classes.

var _abilities: Dictionary = {}


func _init() -> void:
	var all_abilities: Array[MonsterAbility] = [
		HiddenAbility.new(),
		KeyAbility.new(),
		RainbowAbility.new(),
		GoldenAbility.new(),
		FrozenAbility.new(),
		SleepingAbility.new(),
		LockedAbility.new(),
		BombAbility.new(),
		MagicAbility.new(),
		JokerAbility.new(),
		BabyAbility.new(),
		MotherAbility.new(),
		ShadowAbility.new(),
		ChameleonAbility.new(),
		StoneAbility.new(),
		GhostAbility.new(),
		SpeedAbility.new(),
		TreasureAbility.new(),
		KingAbility.new(),
	]
	for ab in all_abilities:
		_abilities[ab.get_ability_id()] = ab


func get_ability(special: String) -> MonsterAbility:
	return _abilities.get(special, null)


func can_move(monster: MonsterData, ctx: Dictionary = {}) -> Dictionary:
	var ab := get_ability(monster.special)
	if ab != null:
		return ab.can_move(monster, ctx)
	return {"ok": true, "reason": ""}


func can_match(moving: MonsterData, target: MonsterData, ctx: Dictionary = {}) -> bool:
	var ab_m := get_ability(moving.special)
	if ab_m != null and ab_m.can_match(moving, target, ctx):
		return true
	var ab_t := get_ability(target.special)
	if ab_t != null and ab_t.can_match(moving, target, ctx):
		return true
	return moving.id == target.id


func on_selected(monster: MonsterData, ctx: Dictionary = {}) -> Dictionary:
	var ab := get_ability(monster.special)
	return ab.on_selected(monster, ctx) if ab != null else {}


func on_neighbor_moved(monster: MonsterData, ctx: Dictionary = {}) -> Dictionary:
	var ab := get_ability(monster.special)
	return ab.on_neighbor_moved(monster, ctx) if ab != null else {}


func on_matched(monster: MonsterData, ctx: Dictionary = {}) -> Dictionary:
	var ab := get_ability(monster.special)
	return ab.on_matched(monster, ctx) if ab != null else {}


func on_turn_end(monster: MonsterData, ctx: Dictionary = {}) -> Dictionary:
	var ab := get_ability(monster.special)
	return ab.on_turn_end(monster, ctx) if ab != null else {}
