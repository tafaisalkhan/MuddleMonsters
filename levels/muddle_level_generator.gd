class_name MuddleLevelGenerator
extends RefCounted

## Unlimited solvable level generator with progressive obstacles.

const BASE_MONSTERS := ["classic_red", "fluffy_silkie", "tiny_bantam", "polish_crested"]


static func generate_level(level_num: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = level_num * 9973 + 1337
	var group_size := 4 if level_num <= 3 else (5 if level_num <= 6 else 6)
	var color_count := 3 if level_num == 1 else mini(BASE_MONSTERS.size(), 4)
	var pool: Array = []
	for c in range(color_count):
		var bid: String = BASE_MONSTERS[(c + level_num - 1) % BASE_MONSTERS.size()]
		for _k in range(group_size):
			pool.append(bid)
	for i in range(pool.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp = pool[i]
		pool[i] = pool[j]
		pool[j] = tmp

	var empty_branches := 2 if level_num <= 3 else 1
	var total_branches := maxi(color_count + empty_branches, 6 if level_num <= 5 else (8 if level_num <= 10 else 10))
	var branches: Array[Array] = []
	for b in range(color_count):
		branches.append(pool.slice(b * group_size, (b + 1) * group_size))
	while branches.size() < total_branches:
		branches.append([])

	var obstacles := []
	if level_num >= 3:
		obstacles.append("frozen")
	if level_num >= 5:
		obstacles.append("locked")
	if level_num >= 7:
		obstacles.append("hidden")

	return {
		"level": level_num,
		"group_size": group_size,
		"branches": branches,
		"obstacles": obstacles,
	}
