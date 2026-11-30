extends RefCounted

const FILE := "user://vale_mastery.cfg"
const NAMES := ["Twin Blades", "Ash Spear", "Iron Maul"]
const TECHNIQUES := ["Blade Dance", "Driving Thrust", "Groundbreaker"]
const NOTES := ["Two quick cuts at close range.", "A long thrust with a forward step.", "A slow, heavy overhead swing."]
const COST := [14.0, 20.0, 28.0]
const REACH := [43.0, 77.0, 54.0]
const DAMAGE := [6, 14, 24]
const DURATION := [0.45, 0.56, 0.83]
const IMPACT := [0.12, 0.26, 0.44]
const THRESHOLDS := [0, 20, 55, 105, 175]

var equipped := 0
var experience: Array[int] = [0, 0, 0]

func read_save() -> void:
	var config := ConfigFile.new()
	if config.load(FILE) != OK:
		return
	equipped = clampi(int(config.get_value("loadout", "weapon", 0)), 0, 2)
	for slot in 3:
		experience[slot] = clampi(int(config.get_value("mastery", NAMES[slot], 0)), 0, THRESHOLDS.back())

func save() -> void:
	var config := ConfigFile.new()
	config.set_value("loadout", "weapon", equipped)
	for slot in 3:
		config.set_value("mastery", NAMES[slot], experience[slot])
	if config.save(FILE) != OK:
		push_warning("Could not save weapon mastery.")

func rank_for(slot: int) -> int:
	var rank := 1
	for level in range(1, THRESHOLDS.size()):
		if experience[slot] >= THRESHOLDS[level]:
			rank = level + 1
	return rank

func award(points: int) -> bool:
	var previous := rank_for(equipped)
	experience[equipped] = mini(experience[equipped] + points, THRESHOLDS.back())
	save()
	return rank_for(equipped) > previous

func progress_text() -> String:
	var rank := rank_for(equipped)
	if rank == THRESHOLDS.size():
		return "MASTERED"
	return "%d / %d XP" % [experience[equipped], THRESHOLDS[rank]]
