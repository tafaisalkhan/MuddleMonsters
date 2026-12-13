class_name RainbowAbility
extends MonsterAbility

func get_ability_id() -> String:
	return "rainbow"

func can_match(_moving: MonsterData, _target: MonsterData, _ctx: Dictionary) -> bool:
	return true
