extends Node
class_name BaseSkill

@export var Cooldown: float = 5.0
var IsOnCooldown: bool = false

signal SkillUsed
signal SkillReady

func Activate(user: Node) -> void:
	if IsOnCooldown:
		print("Skill on cooldown.")
		return

	_Use(user)
	_StartCooldown()

func _Use(_user: Node) -> void:
	pass

func _StartCooldown() -> void:
	IsOnCooldown = true
	emit_signal("SkillUsed")
	await get_tree().create_timer(Cooldown).timeout
	IsOnCooldown = false
	emit_signal("SkillReady")
