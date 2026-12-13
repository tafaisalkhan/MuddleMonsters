class_name MonsterAbility
extends RefCounted

## Base interface for all 19 special monster abilities.

func get_ability_id() -> String:
	return ""


func can_move(_monster: MonsterData, _ctx: Dictionary) -> Dictionary:
	return {"ok": true, "reason": ""}


func can_match(moving: MonsterData, target: MonsterData, _ctx: Dictionary) -> bool:
	return moving.id == target.id


func on_selected(_monster: MonsterData, _ctx: Dictionary) -> Dictionary:
	return {}


func on_neighbor_moved(_monster: MonsterData, _ctx: Dictionary) -> Dictionary:
	return {}


func on_matched(_monster: MonsterData, _ctx: Dictionary) -> Dictionary:
	return {}


func on_turn_end(_monster: MonsterData, _ctx: Dictionary) -> Dictionary:
	return {}
