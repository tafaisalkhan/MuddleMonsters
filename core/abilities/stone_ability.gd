class_name StoneAbility
extends MonsterAbility

func get_ability_id() -> String:
	return "stone"

func can_move(monster: MonsterData, _ctx: Dictionary) -> Dictionary:
	if monster.locked:
		return {"ok": false, "reason": "Blocked by Stone! Clear obstacle first."}
	return {"ok": true, "reason": ""}
