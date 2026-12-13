class_name MonsterData
extends RefCounted

## Data model for a single monster slot, supporting special abilities and full undo snapshots.

var id: String = "classic_red"
var special: String = ""
var revealed: bool = true
var thaw_steps: int = 0
var sleeping: bool = false
var locked: bool = false
var reward_claimed: bool = false
var reward_coins: int = 50
var countdown: int = 0
var target_lock_id: String = ""
var color_cycle: Array[String] = []
var cycle_index: int = 0
var rescued: bool = false


static func create(p_id: String, p_special: String = "") -> MonsterData:
	var m := MonsterData.new()
	m.id = p_id
	m.special = p_special
	match p_special:
		"hidden", "shadow":
			m.revealed = false
		"frozen":
			m.thaw_steps = 2
		"sleeping":
			m.sleeping = true
		"locked", "stone":
			m.locked = true
		"speed":
			m.countdown = 3
	return m


func duplicate_data() -> MonsterData:
	var copy := MonsterData.new()
	copy.id = id
	copy.special = special
	copy.revealed = revealed
	copy.thaw_steps = thaw_steps
	copy.sleeping = sleeping
	copy.locked = locked
	copy.reward_claimed = reward_claimed
	copy.reward_coins = reward_coins
	copy.countdown = countdown
	copy.target_lock_id = target_lock_id
	copy.color_cycle = color_cycle.duplicate()
	copy.cycle_index = cycle_index
	copy.rescued = rescued
	return copy
