class_name ShadowAbility
extends MonsterAbility

func get_ability_id() -> String:
	return "shadow"

func on_selected(monster: MonsterData, _ctx: Dictionary) -> Dictionary:
	if not monster.revealed:
		monster.revealed = true
		return {"event": "revealed", "notice": "Shadow revealed!"}
	return {}
