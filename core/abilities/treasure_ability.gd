class_name TreasureAbility
extends MonsterAbility

func get_ability_id() -> String:
	return "treasure"

func on_matched(monster: MonsterData, _ctx: Dictionary) -> Dictionary:
	if not monster.reward_claimed:
		monster.reward_claimed = true
		return {"event": "treasure_collected", "coins": monster.reward_coins, "notice": "Treasure collected! +%d Coins" % monster.reward_coins}
	return {}
