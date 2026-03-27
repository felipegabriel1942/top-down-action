extends CharacterBody2D

class_name Player

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var hitbox: Area2D = $Hitbox
@onready var hitbox_collision: CollisionShape2D = $Hitbox/CollisionShape2D

@export var speed: float = 50.0

var is_attacking = false
var facing_direction: String = "right";

func _ready() -> void:
	add_to_group("player")

func _physics_process(delta: float) -> void:
	var direction = Vector2.ZERO
	
	if Input.is_action_just_pressed("attack"):
		is_attacking = true
		
		if facing_direction == "right" or facing_direction == "left":
			animation_player.play("attack_side")
		elif facing_direction == "up":
			animation_player.play("attack_up")
		elif facing_direction == "down":
			animation_player.play("attack_down")
	elif !is_attacking:
		direction = Input.get_vector("move_left", "move_right", "move_up", "move_down").normalized()
	
		if direction.x == 1:
			facing_direction = "right"
			animated_sprite_2d.play("move_side")
			animated_sprite_2d.flip_h = false
			hitbox_collision.position = Vector2(-4, 4)
			hitbox.position = Vector2(16, 8)
		elif direction.x == -1:
			facing_direction = "left"
			hitbox.position = Vector2(-8, 8)
			hitbox_collision.position = Vector2(-4, 4)
			animated_sprite_2d.play("move_side")
			animated_sprite_2d.flip_h = true
		elif direction.y == -1:
			facing_direction = "up"
			hitbox_collision.position = Vector2(0, 8)
			hitbox.position = Vector2(0, -8)
			animated_sprite_2d.play("move_up")
		elif direction.y == 1:
			facing_direction = "down"
			hitbox.position = Vector2(0, 16)
			hitbox_collision.position = Vector2(0, 4)
			animated_sprite_2d.play("move_down")
		elif direction == Vector2.ZERO:
			if facing_direction == "right" or facing_direction == "left":
				animated_sprite_2d.play("idle_side")
			elif facing_direction == "up":
				animated_sprite_2d.play("idle_up")
			elif facing_direction == "down":
				animated_sprite_2d.play("idle_down")

	velocity = direction * speed

	move_and_slide()

func _on_animated_sprite_2d_animation_finished() -> void:
	if animated_sprite_2d.animation.contains("attack"):
		is_attacking = false

func _on_hitbox_area_entered(area: Area2D) -> void:
	var enemy = area.get_parent()

	if enemy is Skeleton:
		enemy.take_damage(1)

func start_attack() -> void:
	hitbox.monitorable = true
	hitbox.monitoring = true

func end_attack() -> void:
	hitbox.monitorable = false
	hitbox.monitoring = false

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name.contains("attack"):
		is_attacking = false
