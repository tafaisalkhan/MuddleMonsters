class_name ChameleonAbility
extends MonsterAbility

func get_ability_id() -> String:
	return "chameleon"

func on_turn_end(monster: MonsterData, _ctx: Dictionary) -> Dictionary:
	if not monster.color_cycle.is_empty():
		monster.cycle_index = (monster.cycle_index + 1) % monster.color_cycle.size()
		monster.id = monster.color_cycle[monster.cycle_index]
		return {"event": "color_shift", "new_id": monster.id}
	return {}
