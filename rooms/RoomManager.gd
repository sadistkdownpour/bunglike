extends Node
class_name RoomManager

@export var RoomTypes: Array = ["Empty", "Trap", "Combat", "Puzzle"]

# Enemy definitions: name and spawn weight
@export var EnemyDefinitions: Array = [
	{"name": "Rat", "weight": 50},
	{"name": "Bat", "weight": 30},
	{"name": "Goblin", "weight": 15},
	{"name": "Wizard", "weight": 5}
]

@export var BaseEnemiesPerRoom: int = 5
@export var MinEnemiesPerRoomIncrease: int = 5
@export var MaxEnemiesPerRoomIncrease: int = 10
@export var MinibossInterval: int = 5

var CurrentRunRoom: int = 0
var CombatRoomsCleared: int = 0

signal RoomGenerated(room_data: Dictionary)


func GenerateRoom() -> void:
	var room_data := {}
	CurrentRunRoom += 1

	var is_miniboss_room = (CombatRoomsCleared > 0 and CombatRoomsCleared % MinibossInterval == 0)
	room_data.is_miniboss = is_miniboss_room

	# Pick room type
	room_data.type = _PickRoomType(is_miniboss_room)

	# Spawn enemies if combat room
	if room_data.type == "Combat" or is_miniboss_room:
		room_data.enemies = _SpawnEnemies(is_miniboss_room)
		CombatRoomsCleared += 1
	else:
		room_data.enemies = []

	# Generate branching options
	room_data.branches = _GenerateBranches(is_miniboss_room)

	emit_signal("RoomGenerated", room_data)


# --- Pick room type ---
func _PickRoomType(is_miniboss: bool) -> String:
	if is_miniboss:
		return "Combat"
	return RoomTypes[randi() % RoomTypes.size()]


# --- Spawn enemies intelligently ---
func _SpawnEnemies(is_miniboss: bool) -> Array:
	var enemies := []

	if is_miniboss:
		enemies.append("Miniboss")
		return enemies

	# Determine total enemies for this room
	var total_enemies = BaseEnemiesPerRoom
	if CombatRoomsCleared > 0:
		total_enemies += randi_range(MinEnemiesPerRoomIncrease, MaxEnemiesPerRoomIncrease)

	# Choose enemy types based on weights
	for i in range(total_enemies):
		var enemy_name = _WeightedRandomEnemy()
		enemies.append(enemy_name)

	return enemies


# --- Weighted random enemy selection ---
func _WeightedRandomEnemy() -> String:
	var total_weight = 0
	for enemy in EnemyDefinitions:
		total_weight += enemy.weight

	var roll = randi() % total_weight
	var current = 0
	for enemy in EnemyDefinitions:
		current += enemy.weight
		if roll < current:
			return enemy.name
	return EnemyDefinitions[0].name  # fallback


# --- Generate branches after the room ---
func _GenerateBranches(is_miniboss: bool) -> Array:
	var options = ["Power", "Item", "Shop", "Elite"]
	var branches := []

	for i in range(2):
		if is_miniboss:
			branches.append(null)
		elif CombatRoomsCleared == MinibossInterval - 1:
			if i == 0:
				branches.append("Shop")
			else:
				branches.append(_PickRandomOption(["Power", "Item", "Elite"]))
		else:
			branches.append(_PickRandomOption(options))
	return branches


func _PickRandomOption(options: Array) -> String:
	return options[randi() % options.size()]
