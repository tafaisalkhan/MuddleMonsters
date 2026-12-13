class_name BabyAbility
extends MonsterAbility

func get_ability_id() -> String:
	return "baby"

func on_matched(monster: MonsterData, ctx: Dictionary) -> Dictionary:
	if not monster.rescued and bool(ctx.get("has_mother", false)):
		monster.rescued = true
		return {"event": "baby_rescued", "notice": "Baby Monster rescued!"}
	return {}
