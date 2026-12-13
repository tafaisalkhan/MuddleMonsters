class_name BombAbility
extends MonsterAbility

func get_ability_id() -> String:
	return "bomb"

func on_matched(monster: MonsterData, _ctx: Dictionary) -> Dictionary:
	if not monster.reward_claimed:
		monster.reward_claimed = true
		return {"event": "bomb_blast", "range": 1, "notice": "Boom! Nearby obstacles cleared!"}
	return {}
