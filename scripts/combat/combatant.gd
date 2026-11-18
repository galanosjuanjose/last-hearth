class_name Combatant
extends ColorRect
## One fighter in a battle: the player or an enemy.
## For now it is just a colored rectangle that holds some numbers.
## Its HP is set by battle.gd, so all balance numbers live in one place.

# @export makes this show up in the Inspector, so you can rename the fighter
# in the editor without touching code.
@export var display_name: String = "Fighter"

var max_hp: int = 1
var hp: int = 1


func setup(new_max_hp: int) -> void:
	# Called by battle.gd at the start of a fight. Starts at full health.
	max_hp = new_max_hp
	hp = max_hp


func take_damage(amount: int) -> void:
	# maxi() keeps HP from going below 0.
	hp = maxi(hp - amount, 0)
	_flash()


func heal(amount: int) -> void:
	# mini() keeps HP from going above the maximum.
	hp = mini(hp + amount, max_hp)


func is_dead() -> bool:
	return hp <= 0


func _flash() -> void:
	# Quickly fade the rectangle out and back in, so you can see who got hit.
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.2, 0.08)
	tween.tween_property(self, "modulate:a", 1.0, 0.08)
