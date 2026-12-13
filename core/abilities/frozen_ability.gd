class_name FrozenAbility
extends MonsterAbility

func get_ability_id() -> String:
	return "frozen"

func can_move(monster: MonsterData, _ctx: Dictionary) -> Dictionary:
	if monster.thaw_steps > 0:
		return {"ok": false, "reason": "Frozen! %d moves left to thaw." % monster.thaw_steps}
	return {"ok": true, "reason": ""}

func on_neighbor_moved(monster: MonsterData, _ctx: Dictionary) -> Dictionary:
	if monster.thaw_steps > 0:
		monster.thaw_steps -= 1
		if monster.thaw_steps == 0:
			return {"event": "thawed", "notice": "Ice broken!"}
	return {}
