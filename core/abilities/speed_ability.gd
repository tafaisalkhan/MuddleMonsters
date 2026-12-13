class_name SpeedAbility
extends MonsterAbility

func get_ability_id() -> String:
	return "speed"

func on_turn_end(monster: MonsterData, _ctx: Dictionary) -> Dictionary:
	if monster.countdown > 0:
		monster.countdown -= 1
		if monster.countdown == 0:
			return {"event": "speed_move", "notice": "Speed Monster zoomed!"}
	return {}
