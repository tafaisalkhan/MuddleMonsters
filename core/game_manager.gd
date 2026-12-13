extends Node

## Global GameManager owning persistent progress, coins, and level state.

const Specials = preload("res://core/muddle_specials.gd")

var progress: Dictionary = {}
var current_level: int = 1


func _ready() -> void:
	progress = Specials.load_progress()
	current_level = int(progress.get("unlocked_level", 1))


func get_coins() -> int:
	return int(progress.get("coins", 860))


func add_coins(amount: int) -> void:
	progress["coins"] = maxi(0, get_coins() + amount)
	Specials.save_progress(progress)
	SignalHub.coins_changed.emit(get_coins())


func complete_level(level_num: int, stars: int, reward_coins: int) -> void:
	var stars_map: Dictionary = progress.get("stars", {})
	var key := str(level_num)
	stars_map[key] = maxi(int(stars_map.get(key, 0)), stars)
	progress["stars"] = stars_map
	if level_num >= int(progress.get("unlocked_level", 1)):
		progress["unlocked_level"] = level_num + 1
	add_coins(reward_coins)
	SignalHub.level_completed.emit(level_num, stars, reward_coins)
