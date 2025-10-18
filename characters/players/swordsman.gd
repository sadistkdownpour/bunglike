extends CharacterBody2D

@export var MaxSpeed: float = 150.0
@export var Acceleration: float = 600.0
@export var Friction: float = 800.0
@export var BaseAttackDamage: float = 20.0

@onready var Skill: Node = $ParrySkill

var InputVector: Vector2 = Vector2.ZERO
var IsAttacking: bool = false

func _physics_process(delta: float) -> void:
	HandleMovement(delta)
	HandleActions()


func HandleMovement(delta: float) -> void:
	InputVector = Input.get_vector("MoveLeft", "MoveRight", "MoveUp", "MoveDown")

	var TargetVelocity: Vector2 = Vector2.ZERO
	if InputVector.length() > 0:
		TargetVelocity = InputVector.normalized() * MaxSpeed
		velocity = velocity.move_toward(TargetVelocity, Acceleration * delta)
	else:
		velocity = velocity.move_toward(Vector2.ZERO, Friction * delta)

	move_and_slide()

	if velocity.length() > 10:
		rotation = velocity.angle()


func HandleActions() -> void:
	if Input.is_action_just_pressed("Attack"):
		PerformAttack()

	if Input.is_action_just_pressed("Skill"):
		if Skill and Skill.has_method("Activate"):
			Skill.Activate(self)


func PerformAttack() -> void:
	IsAttacking = true
	print("Swordsman attacks for ", BaseAttackDamage, " damage.")
	await get_tree().create_timer(0.4).timeout
	IsAttacking = false


func ApplyDamage(amount: float, source: Node) -> void:
	if Skill and Skill.has_method("OnUserHit"):
		amount = Skill.OnUserHit(self, amount, source)

	if amount > 0:
		print("Took ", amount, " damage.")
		# TODO: Apply health reduction here
