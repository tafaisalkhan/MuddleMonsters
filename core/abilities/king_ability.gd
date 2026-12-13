class_name KingAbility
extends MonsterAbility

func get_ability_id() -> String:
	return "king"

func on_matched(monster: MonsterData, _ctx: Dictionary) -> Dictionary:
	if not monster.reward_claimed:
		monster.reward_claimed = true
		return {"event": "king_reward", "coins": monster.reward_coins * 2, "notice": "King's Royal Chest unlocked!"}
	return {}
