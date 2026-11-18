class_name Combatant
extends ColorRect
## One fighter in a battle: the player or an enemy.
## For now it is just a colored rectangle that holds some numbers.

# @export makes these show up in the Inspector, so you can change them
# in the editor without touching code.
@export var display_name: String = "Fighter"
@export var max_hp: int = 20
@export var attack_power: int = 5

var hp: int


func _ready() -> void:
	# Every fighter starts the battle at full health.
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
