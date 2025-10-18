extends BaseSkill
class_name ParrySkill

@export var ParryWindow: float = 0.5
@export var ReflectRatio: float = 0.5
@export var BonusDamage: float = 20.0

var IsParrying: bool = false
var ParryStacks: int = 0

func _Use(_user: Node) -> void:
	IsParrying = true
	print("Parry active!")
	await get_tree().create_timer(ParryWindow).timeout
	IsParrying = false
	print("Parry window ended.")

func OnUserHit(user: Node, amount: float, source: Node) -> float:
	if IsParrying:
		var ReflectedDamage: float = (amount * ReflectRatio) + BonusDamage
		ParryStacks += 1
		print("Parried! Reflecting ", ReflectedDamage, " damage. Stacks: ", ParryStacks)

		if source.has_method("ApplyDamage"):
			source.ApplyDamage(ReflectedDamage, user)
		return 0.0
	return amount
