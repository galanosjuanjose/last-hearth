extends Control
## Runs a simple turn-based battle.
## The player picks an action from the menu, then the enemy attacks.
## This repeats until someone reaches 0 HP.

const OIL_HEAL_AMOUNT := 10
const STARTING_OIL := 3
const ENEMY_TURN_DELAY := 1.0  # Seconds to wait, so you can read what happened.
const MAX_LOG_LINES := 6

var oil: int = STARTING_OIL
var is_defending: bool = false
var log_lines: Array[String] = []

# @onready grabs these nodes from the scene once the scene is ready.
# The $ paths must match the node names in battle_test.tscn.
@onready var player: Combatant = $Player
@onready var enemy: Combatant = $Enemy
@onready var player_info: Label = $PlayerInfo
@onready var enemy_info: Label = $EnemyInfo
@onready var player_hp_bar: ProgressBar = $PlayerHPBar
@onready var enemy_hp_bar: ProgressBar = $EnemyHPBar
@onready var attack_button: Button = $ActionMenu/AttackButton
@onready var defend_button: Button = $ActionMenu/DefendButton
@onready var mercy_button: Button = $ActionMenu/MercyButton
@onready var oil_button: Button = $ActionMenu/OilButton
@onready var restart_button: Button = $RestartButton
@onready var battle_log: Label = $LogPanel/BattleLog


func _ready() -> void:
	# Connect each button's "pressed" signal to the function that should run.
	attack_button.pressed.connect(_on_attack_pressed)
	defend_button.pressed.connect(_on_defend_pressed)
	mercy_button.pressed.connect(_on_mercy_pressed)
	oil_button.pressed.connect(_on_oil_pressed)
	restart_button.pressed.connect(_on_restart_pressed)

	restart_button.hide()
	add_log("The %s blocks your path!" % enemy.display_name)
	update_ui()
	set_menu_enabled(true)


# --- Player actions -------------------------------------------------------

func _on_attack_pressed() -> void:
	enemy.take_damage(player.attack_power)
	add_log("You strike the %s for %d damage." % [enemy.display_name, player.attack_power])
	end_player_turn()


func _on_defend_pressed() -> void:
	is_defending = true
	add_log("You raise your guard.")
	end_player_turn()


func _on_mercy_pressed() -> void:
	# Mercy is not built yet. It just uses up your turn.
	add_log("You offer mercy... nothing happens yet.")
	end_player_turn()


func _on_oil_pressed() -> void:
	oil -= 1
	var hp_before := player.hp
	player.heal(OIL_HEAL_AMOUNT)
	add_log("You burn oil and recover %d HP." % (player.hp - hp_before))
	end_player_turn()


# --- Turn flow ------------------------------------------------------------

func end_player_turn() -> void:
	update_ui()
	set_menu_enabled(false)

	if enemy.is_dead():
		add_log("The %s falls. You win!" % enemy.display_name)
		end_battle()
		return

	# Wait a moment before the enemy acts. "await" pauses this function
	# until the timer finishes, without freezing the game.
	await get_tree().create_timer(ENEMY_TURN_DELAY).timeout
	enemy_turn()


func enemy_turn() -> void:
	var damage := enemy.attack_power
	if is_defending:
		# Defend halves the hit. ceili() rounds up, so a hit is never 0.
		damage = ceili(damage / 2.0)
		is_defending = false
		add_log("Your guard softens the blow.")

	player.take_damage(damage)
	add_log("The %s hits you for %d damage." % [enemy.display_name, damage])
	update_ui()

	if player.is_dead():
		add_log("You collapse. Defeat...")
		end_battle()
		return

	set_menu_enabled(true)


func end_battle() -> void:
	set_menu_enabled(false)
	restart_button.show()


func _on_restart_pressed() -> void:
	# Reloading the scene resets everything back to the start.
	get_tree().reload_current_scene()


# --- Screen updates -------------------------------------------------------

func update_ui() -> void:
	player_info.text = "%s   %d / %d HP" % [player.display_name, player.hp, player.max_hp]
	enemy_info.text = "%s   %d / %d HP" % [enemy.display_name, enemy.hp, enemy.max_hp]
	player_hp_bar.max_value = player.max_hp
	player_hp_bar.value = player.hp
	enemy_hp_bar.max_value = enemy.max_hp
	enemy_hp_bar.value = enemy.hp
	oil_button.text = "Oil (%d left)" % oil


func set_menu_enabled(enabled: bool) -> void:
	attack_button.disabled = not enabled
	defend_button.disabled = not enabled
	mercy_button.disabled = not enabled
	# The Oil button also stays off when you have no oil left.
	oil_button.disabled = not enabled or oil <= 0


func add_log(message: String) -> void:
	log_lines.append(message)
	# Only keep the newest lines, so the log never overflows its box.
	if log_lines.size() > MAX_LOG_LINES:
		log_lines.pop_front()
	battle_log.text = "\n".join(log_lines)
