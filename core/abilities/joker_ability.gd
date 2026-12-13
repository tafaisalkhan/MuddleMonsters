class_name JokerAbility
extends MonsterAbility

func get_ability_id() -> String:
	return "joker"

func can_match(moving: MonsterData, _target: MonsterData, _ctx: Dictionary) -> bool:
	return moving.countdown >= 0
