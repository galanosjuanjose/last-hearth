extends Control
## Runs a simple turn-based battle.
## Each round: the enemy secretly picks its next move, the flame may reveal
## a hint about it, the player picks an action, then the enemy does its move.

# ==========================================================================
# BALANCE NUMBERS
# Change these to make the battle easier or harder. Save, then press F5.
# ==========================================================================

# --- Player ---
const PLAYER_MAX_HP := 30        # The player's health at the start of a fight.
const PLAYER_ATTACK_DAMAGE := 6  # Damage dealt by the Attack button.
const DEFEND_MULTIPLIER := 0.5   # Defend multiplies the next hit by this. 0.5 = half damage.

# --- Enemy ---
const ENEMY_MAX_HP := 24         # The enemy's health at the start of a fight.
const LIGHT_HIT_DAMAGE := 4      # Damage of the enemy's Light Hit.
const HEAVY_HIT_DAMAGE := 8      # Damage of the enemy's Heavy Hit.
const CHARGE_MULTIPLIER := 2     # After Charge Up, the next attack's damage is multiplied by this.

# --- Oil ---
const STARTING_OIL := 3          # How many times you can use Oil in one fight.
const OIL_HEAL_AMOUNT := 10      # HP restored by Oil > Heal.
const OIL_FLAME_AMOUNT := 1      # Flame added by Oil > Feed the Flame.

# --- Flame ---
const MAX_FLAME := 3             # The highest the flame can go. At max, you see the exact enemy move.
const STARTING_FLAME := 3        # The flame at the start of a fight.
const FLAME_DECAY_TURNS := 3     # The flame loses 1 every this many turns.

# ==========================================================================
# Display settings (not balance)
# ==========================================================================
const ENEMY_TURN_DELAY := 1.0    # Seconds to wait before the enemy acts, so you can read the log.
const MAX_LOG_LINES := 6         # How many lines the battle log shows.

var oil: int = STARTING_OIL
var flame: int = STARTING_FLAME
var turn_number: int = 0
var is_defending: bool = false
var enemy_next_move: Dictionary = {}
var enemy_is_charged: bool = false
var log_lines: Array[String] = []

# @onready grabs these nodes from the scene once the scene is ready.
# The $ paths must match the node names in battle_test.tscn.
@onready var player: Combatant = $Player
@onready var enemy: Combatant = $Enemy
@onready var player_info: Label = $PlayerInfo
@onready var enemy_info: Label = $EnemyInfo
@onready var player_hp_bar: ProgressBar = $PlayerHPBar
@onready var enemy_hp_bar: ProgressBar = $EnemyHPBar
@onready var flame_meter: FlameMeter = $FlameMeter
@onready var flame_hint: Label = $FlameHint
@onready var action_menu: VBoxContainer = $ActionMenu
@onready var attack_button: Button = $ActionMenu/AttackButton
@onready var defend_button: Button = $ActionMenu/DefendButton
@onready var mercy_button: Button = $ActionMenu/MercyButton
@onready var oil_button: Button = $ActionMenu/OilButton
@onready var oil_menu: VBoxContainer = $OilMenu
@onready var heal_button: Button = $OilMenu/HealButton
@onready var feed_button: Button = $OilMenu/FeedButton
@onready var back_button: Button = $OilMenu/BackButton
@onready var restart_button: Button = $RestartButton
@onready var battle_log: Label = $LogPanel/BattleLog


func _ready() -> void:
	# Connect each button's "pressed" signal to the function that should run.
	attack_button.pressed.connect(_on_attack_pressed)
	defend_button.pressed.connect(_on_defend_pressed)
	mercy_button.pressed.connect(_on_mercy_pressed)
	oil_button.pressed.connect(_on_oil_pressed)
	heal_button.pressed.connect(_on_heal_pressed)
	feed_button.pressed.connect(_on_feed_pressed)
	back_button.pressed.connect(_on_back_pressed)
	restart_button.pressed.connect(_on_restart_pressed)

	# Give both fighters their starting HP from the balance numbers above.
	player.setup(PLAYER_MAX_HP)
	enemy.setup(ENEMY_MAX_HP)

	# Build the oil button labels from the balance numbers, so they always match.
	heal_button.text = "Heal (+%d HP)" % OIL_HEAL_AMOUNT
	feed_button.text = "Feed the Flame (+%d)" % OIL_FLAME_AMOUNT

	restart_button.hide()
	oil_menu.hide()
	add_log("The %s blocks your path!" % enemy.display_name)
	start_player_turn()


# --- Player actions -------------------------------------------------------

func _on_attack_pressed() -> void:
	enemy.take_damage(PLAYER_ATTACK_DAMAGE)
	add_log("You strike the %s for %d damage." % [enemy.display_name, PLAYER_ATTACK_DAMAGE])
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
	# Swap the main menu for the oil choices. Opening it does not use your turn.
	action_menu.hide()
	oil_menu.show()


func _on_heal_pressed() -> void:
	oil -= 1
	var hp_before := player.hp
	player.heal(OIL_HEAL_AMOUNT)
	add_log("You burn oil and recover %d HP." % (player.hp - hp_before))
	close_oil_menu()
	end_player_turn()


func _on_feed_pressed() -> void:
	oil -= 1
	# mini() keeps the flame from going above the maximum.
	flame = mini(flame + OIL_FLAME_AMOUNT, MAX_FLAME)
	add_log("You feed the flame. It burns brighter.")
	close_oil_menu()
	end_player_turn()


func _on_back_pressed() -> void:
	close_oil_menu()


func close_oil_menu() -> void:
	oil_menu.hide()
	action_menu.show()


# --- Turn flow ------------------------------------------------------------

func start_player_turn() -> void:
	turn_number += 1

	# Every few turns, the flame burns lower on its own.
	if turn_number > 1 and (turn_number - 1) % FLAME_DECAY_TURNS == 0 and flame > 0:
		flame -= 1
		add_log("Your flame burns lower.")

	# The enemy decides its next move now, so the flame can hint at it.
	enemy_next_move = EnemyMoves.pick_next(enemy_is_charged)
	update_flame_hint()
	update_ui()
	set_menu_enabled(true)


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
	var move_name: String = enemy_next_move["name"]

	if enemy_next_move["charges"]:
		enemy_is_charged = true
		add_log("The %s uses %s. Its power is building!" % [enemy.display_name, move_name])
	else:
		var damage := get_enemy_damage()
		enemy_is_charged = false  # This attack uses up the charge.
		if is_defending:
			# Defend shrinks the hit. ceili() rounds up, so a hit is never 0.
			damage = ceili(damage * DEFEND_MULTIPLIER)
			add_log("Your guard softens the blow.")
		player.take_damage(damage)
		add_log("The %s uses %s! You take %d damage." % [enemy.display_name, move_name, damage])

	# Defend only protects you during one enemy turn.
	is_defending = false
	update_ui()

	if player.is_dead():
		add_log("You collapse. Defeat...")
		end_battle()
		return

	start_player_turn()


func get_enemy_damage() -> int:
	# Look up the damage for the move the enemy picked.
	var damage := 0
	if enemy_next_move == EnemyMoves.LIGHT_HIT:
		damage = LIGHT_HIT_DAMAGE
	elif enemy_next_move == EnemyMoves.HEAVY_HIT:
		damage = HEAVY_HIT_DAMAGE

	if enemy_is_charged:
		damage *= CHARGE_MULTIPLIER
	return damage


func end_battle() -> void:
	set_menu_enabled(false)
	close_oil_menu()
	flame_hint.text = ""
	restart_button.show()


func _on_restart_pressed() -> void:
	# Reloading the scene resets everything back to the start.
	get_tree().reload_current_scene()


# --- Screen updates -------------------------------------------------------

func update_flame_hint() -> void:
	if flame >= MAX_FLAME:
		# Full flame: you see exactly what is coming.
		var move_name: String = enemy_next_move["name"]
		if enemy_next_move["charges"]:
			flame_hint.text = "Next move: %s (its next attack will deal %dx damage)" % [move_name, CHARGE_MULTIPLIER]
		else:
			flame_hint.text = "Next move: %s (%d damage)" % [move_name, get_enemy_damage()]
	elif flame > 0:
		# Dim flame: only a vague hint.
		flame_hint.text = enemy_next_move["vague_hint"]
	else:
		# No flame: you see nothing.
		flame_hint.text = ""


func update_ui() -> void:
	player_info.text = "%s   %d / %d HP" % [player.display_name, player.hp, player.max_hp]
	enemy_info.text = "%s   %d / %d HP" % [enemy.display_name, enemy.hp, enemy.max_hp]
	player_hp_bar.max_value = player.max_hp
	player_hp_bar.value = player.hp
	enemy_hp_bar.max_value = enemy.max_hp
	enemy_hp_bar.value = enemy.hp
	oil_button.text = "Oil (%d left)" % oil
	flame_meter.set_flame(flame)


func set_menu_enabled(enabled: bool) -> void:
	attack_button.disabled = not enabled
	defend_button.disabled = not enabled
	mercy_button.disabled = not enabled
	# The Oil button also stays off when you have no oil left.
	oil_button.disabled = not enabled or oil <= 0
	# No point healing at full HP, or feeding a flame that is already full.
	heal_button.disabled = not enabled or player.hp >= player.max_hp
	feed_button.disabled = not enabled or flame >= MAX_FLAME


func add_log(message: String) -> void:
	log_lines.append(message)
	# Only keep the newest lines, so the log never overflows its box.
	if log_lines.size() > MAX_LOG_LINES:
		log_lines.pop_front()
	battle_log.text = "\n".join(log_lines)
