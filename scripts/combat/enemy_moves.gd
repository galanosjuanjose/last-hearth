class_name EnemyMoves
## The enemy's list of moves, and the vague hint a dim flame shows for each.
## Each move is a Dictionary: a simple bundle of named values.
## Damage numbers are NOT here. They are at the top of battle.gd.

const LIGHT_HIT := {
	"name": "Light Hit",
	"charges": false,
	"vague_hint": "It sways, ready to lash out quickly.",
}

const HEAVY_HIT := {
	"name": "Heavy Hit",
	"charges": false,
	"vague_hint": "It draws itself up for something big.",
}

# Charge Up deals no damage. Instead, it makes the enemy's NEXT attack stronger.
const CHARGE_UP := {
	"name": "Charge Up",
	"charges": true,
	"vague_hint": "Ash swirls around it. Something is building.",
}


static func pick_next(is_charged: bool) -> Dictionary:
	# A charged enemy always attacks next, so it never charges twice in a row.
	if is_charged:
		return [LIGHT_HIT, HEAVY_HIT].pick_random()
	# Light Hit is listed twice, so it is picked more often than the others.
	return [LIGHT_HIT, LIGHT_HIT, HEAVY_HIT, CHARGE_UP].pick_random()
