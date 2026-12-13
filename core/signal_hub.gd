extends Node

## Global SignalHub for decoupled communication between HUD, Gameplay, and Managers.

signal level_started(level_num: int)
signal level_completed(level_num: int, stars: int, coins_earned: int)
signal coins_changed(new_coins: int)
signal monster_moved(from_branch: int, to_branch: int, monster_id: String)
signal booster_used(booster_name: String, remaining: int)
signal notice_requested(message: String)
