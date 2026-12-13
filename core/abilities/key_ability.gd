class_name KeyAbility
extends MonsterAbility

func get_ability_id() -> String:
	return "key"

func on_matched(monster: MonsterData, _ctx: Dictionary) -> Dictionary:
	if not monster.reward_claimed:
		monster.reward_claimed = true
		return {"event": "unlock", "target_lock_id": monster.target_lock_id, "notice": "Key unlocked a branch!"}
	return {}
