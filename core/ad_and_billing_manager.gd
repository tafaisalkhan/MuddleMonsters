extends Node

## Policy-compliant AdMob & Google Play Billing manager (Godot 4.7 Android).
## Enforces 3-level pacing, 120s cooldown, max 10/hr, no Level 1 ad, no gameplay ads,
## user-initiated rewards only, and Google Play SKU catalog.

const INTERSTITIAL_EVERY_N_LEVELS := 3
const MIN_INTERSTITIAL_INTERVAL_SEC := 120.0
const MAX_INTERSTITIALS_PER_HOUR := 10

const PRODUCT_IDS := [
	"remove_ads",
	"cofee",
	"coin_1000",
	"coin_2000",
	"coin_3000",
]

var ads_enabled: bool = false # Set true once AdMob account is active
var gameplay_active: bool = false
var _plugin: Object = null
var _last_interstitial_time: float = -999.0
var _hourly_timestamps: Array[float] = []
var _rewarded_loaded: bool = false


func _ready() -> void:
	if Engine.has_singleton("AppPlugin"):
		_plugin = Engine.get_singleton("AppPlugin")
	elif Engine.has_singleton("GodotGooglePlayBilling"):
		_plugin = Engine.get_singleton("GodotGooglePlayBilling")
	if _plugin != null:
		if _plugin.has_signal("purchase_success"):
			_plugin.connect("purchase_success", _on_purchase_success)
		if _plugin.has_signal("purchase_failed"):
			_plugin.connect("purchase_failed", _on_purchase_failed)


func is_ads_removed() -> bool:
	return bool(GameManager.progress.get("remove_ads", false)) or is_no_ads_today()


func is_no_ads_today() -> bool:
	if not ads_enabled:
		return true
	var today := Time.get_date_string_from_system()
	return str(GameManager.progress.get("no_ads_today_date", "")) == today


func check_daily_login_no_ads() -> bool:
	var today := Time.get_date_string_from_system()
	var last_date := str(GameManager.progress.get("last_login_date", ""))
	if last_date != today:
		var streak := int(GameManager.progress.get("login_streak", 0))
		var yesterday_unix := Time.get_unix_time_from_system() - 86400.0
		var yesterday := Time.get_date_string_from_unix_time(int(yesterday_unix))
		streak = (streak + 1) if last_date == yesterday else 1
		GameManager.progress["login_streak"] = streak
		GameManager.progress["last_login_date"] = today
		if streak >= 4 and streak % 4 == 0:
			GameManager.progress["no_ads_today_date"] = today
		MuddleSpecials.save_progress(GameManager.progress)
	return is_no_ads_today()


func is_rewarded_ready() -> bool:
	return ads_enabled and not is_ads_removed() and _rewarded_loaded


func set_gameplay_active(active: bool) -> void:
	gameplay_active = active
	if active or is_ads_removed() or not ads_enabled:
		hide_banner()
	else:
		show_banner()


func show_banner() -> void:
	if not ads_enabled or is_ads_removed() or gameplay_active:
		return
	if _plugin != null and _plugin.has_method("show_banner"):
		_plugin.show_banner()


func hide_banner() -> void:
	if _plugin != null and _plugin.has_method("hide_banner"):
		_plugin.hide_banner()


func maybe_show_interstitial(completed_level: int) -> bool:
	if not ads_enabled or is_ads_removed() or gameplay_active:
		return false
	if completed_level <= 1:
		return false
	if completed_level % INTERSTITIAL_EVERY_N_LEVELS != 0:
		return false
	var now := Time.get_unix_time_from_system()
	if now - _last_interstitial_time < MIN_INTERSTITIAL_INTERVAL_SEC:
		return false
	_hourly_timestamps = _hourly_timestamps.filter(func(t: float) -> bool: return now - t < 3600.0)
	if _hourly_timestamps.size() >= MAX_INTERSTITIALS_PER_HOUR:
		return false
	if _plugin != null and _plugin.has_method("show_interstitial"):
		_plugin.show_interstitial()
		_last_interstitial_time = now
		_hourly_timestamps.append(now)
		return true
	return false


func show_rewarded(on_reward: Callable) -> bool:
	if not is_rewarded_ready():
		return false
	if _plugin != null and _plugin.has_method("show_rewarded"):
		_plugin.show_rewarded()
		on_reward.call()
		return true
	return false


func purchase_product(product_id: String) -> bool:
	if product_id not in PRODUCT_IDS:
		return false
	if _plugin != null and _plugin.has_method("billing_purchase"):
		_plugin.billing_purchase(product_id)
		return true
	elif _plugin != null and _plugin.has_method("purchase"):
		_plugin.purchase(product_id)
		return true
	SignalHub.notice_requested.emit("Connecting to Google Play Store... Please try again in a moment.")
	return false


func _on_purchase_success(product_id: String) -> void:
	match product_id:
		"remove_ads":
			GameManager.progress["remove_ads"] = true
			MuddleSpecials.save_progress(GameManager.progress)
			hide_banner()
		"cofee":
			GameManager.progress["coffee_claimed"] = true
			GameManager.add_coins(250)
		"coin_1000":
			GameManager.add_coins(1000)
		"coin_2000":
			GameManager.add_coins(2000)
		"coin_3000":
			GameManager.add_coins(3000)


func _on_purchase_failed(reason: String) -> void:
	SignalHub.notice_requested.emit("Purchase failed: %s" % reason)
