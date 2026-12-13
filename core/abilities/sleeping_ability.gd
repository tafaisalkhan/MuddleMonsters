class_name SleepingAbility
extends MonsterAbility

func get_ability_id() -> String:
	return "sleeping"

func can_move(monster: MonsterData, _ctx: Dictionary) -> Dictionary:
	if monster.sleeping:
		return {"ok": false, "reason": "Sleeping! Tap once to wake up."}
	return {"ok": true, "reason": ""}

func on_selected(monster: MonsterData, _ctx: Dictionary) -> Dictionary:
	if monster.sleeping:
		monster.sleeping = false
		return {"event": "woke_up", "notice": "Monster woke up!"}
	return {}
