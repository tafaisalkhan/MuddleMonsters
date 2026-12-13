class_name MuddleSpecials
extends RefCounted

## Modular definitions for special monsters, branch obstacles, level objectives,
## and persistent progression/rewards (no duplicate rewards).

const SAVE_PATH := "user://muddle_progress.json"

const SPECIAL_TYPES := [
	"hidden", "key", "rainbow", "golden", "frozen",
	"sleeping", "locked", "bomb", "magic", "joker",
	"baby", "mother", "shadow", "chameleon", "stone",
	"ghost", "speed", "treasure", "king",
]

const BRANCH_TYPES := [
	"normal", "locked", "hidden", "frozen", "narrow", "nest",
]


static func can_match(moving_id: String, target_id: String, moving_special: String, target_special: String) -> bool:
	if moving_special == "rainbow" or target_special == "rainbow":
		return true
	if moving_special == "joker" or target_special == "joker":
		return true
	return moving_id == target_id


static func can_move_monster(special: String) -> Dictionary:
	match special:
		"frozen":
			return {"ok": false, "reason": "Frozen! Melt ice first."}
		"sleeping":
			return {"ok": false, "reason": "Sleeping! Tap to wake up."}
		"locked":
			return {"ok": false, "reason": "Locked! Collect a Key first."}
		"stone":
			return {"ok": false, "reason": "Blocked by Stone! Clear obstacle."}
	return {"ok": true, "reason": ""}


static func badge_for_special(special: String) -> String:
	match special:
		"hidden": return "?"
		"key": return "🔑"
		"rainbow": return "🌈"
		"golden": return "🪙"
		"frozen": return "❄️"
		"sleeping": return "💤"
		"locked": return "🔒"
		"bomb": return "💣"
		"magic": return "✨"
		"joker": return "🃏"
		"baby": return "🐣"
		"mother": return "👑"
		"shadow": return "👤"
		"chameleon": return "🦎"
		"stone": return "🪨"
		"ghost": return "👻"
		"speed": return "⚡"
		"treasure": return "💎"
		"king": return "👑"
	return ""


static func load_progress() -> Dictionary:
	var defaults := {
		"coins": 860,
		"unlocked_level": 1,
		"stars": {},
		"claimed_rewards": {},
		"discovered_monsters": [],
		"achievements": [],
	}
	if not FileAccess.file_exists(SAVE_PATH):
		return defaults
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return defaults
	var parsed = JSON.parse_string(f.get_as_text())
	if parsed is Dictionary:
		for k in defaults:
			if not parsed.has(k):
				parsed[k] = defaults[k]
		return parsed
	return defaults


static func save_progress(data: Dictionary) -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(data))
