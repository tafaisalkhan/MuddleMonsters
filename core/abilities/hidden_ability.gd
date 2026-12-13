class_name HiddenAbility
extends MonsterAbility

func get_ability_id() -> String:
	return "hidden"

func can_move(monster: MonsterData, _ctx: Dictionary) -> Dictionary:
	if not monster.revealed:
		return {"ok": false, "reason": "Hidden! Move a nearby monster to reveal."}
	return {"ok": true, "reason": ""}

func on_neighbor_moved(monster: MonsterData, _ctx: Dictionary) -> Dictionary:
	if not monster.revealed:
		monster.revealed = true
		return {"event": "revealed", "notice": "Hidden monster discovered!"}
	return {}
