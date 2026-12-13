class_name MotherAbility
extends MonsterAbility

func get_ability_id() -> String:
	return "mother"

func can_match(moving: MonsterData, target: MonsterData, _ctx: Dictionary) -> bool:
	if moving.special == "baby" or target.special == "baby":
		return moving.id == target.id
	return moving.id == target.id
