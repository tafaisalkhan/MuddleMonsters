class_name GhostAbility
extends MonsterAbility

func get_ability_id() -> String:
	return "ghost"

func can_move(_monster: MonsterData, _ctx: Dictionary) -> Dictionary:
	return {"ok": true, "reason": "", "bypass_restricted": true}
