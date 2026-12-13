class_name LockedAbility
extends MonsterAbility

func get_ability_id() -> String:
	return "locked"

func can_move(monster: MonsterData, _ctx: Dictionary) -> Dictionary:
	if monster.locked:
		return {"ok": false, "reason": "Locked! Match a Key Monster to unlock."}
	return {"ok": true, "reason": ""}
