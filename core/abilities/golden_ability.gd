class_name GoldenAbility
extends MonsterAbility

func get_ability_id() -> String:
	return "golden"

func on_matched(monster: MonsterData, _ctx: Dictionary) -> Dictionary:
	if not monster.reward_claimed:
		monster.reward_claimed = true
		return {"event": "bonus_coins", "coins": monster.reward_coins, "notice": "+%d Golden Coins!" % monster.reward_coins}
	return {}
