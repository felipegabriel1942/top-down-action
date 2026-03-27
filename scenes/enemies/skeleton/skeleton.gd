extends CharacterBody2D

class_name Skeleton

@onready var navigation = $NavigationAgent2D
@onready var animated_sprite = $AnimatedSprite2D

@export var speed: float = 40.0
@export var health: int = 4

var is_pursuing = false
var is_hurt = false
var player: Player
var facing_direction: String = "left"
var current_health: int

func  _ready() -> void:
	player = get_tree().get_first_node_in_group("player")
	current_health = health

func _physics_process(delta: float) -> void:
	if is_hurt:
		animated_sprite.play("hurt")
		return

	if is_pursuing:
		navigation.target_position = player.global_position

		if navigation.is_navigation_finished():
			velocity = Vector2.ZERO;
		else:
			var next_path_position: Vector2 = navigation.get_next_path_position()
			var new_velocity: Vector2 = global_position.direction_to(next_path_position) * speed
			velocity = new_velocity
			
		if velocity == Vector2.ZERO:
			animated_sprite.play("idle_side")
		else:
			animated_sprite.flip_h = velocity.x < 0
			animated_sprite.play("move_side")

	move_and_slide()

func _on_detection_area_entered(body: CharacterBody2D) -> void:
	if body is Player:
		is_pursuing = true
		
func take_damage(damage: int) -> void:
	current_health -= damage
	
	if current_health <= 0:
		die()
	else:
		is_hurt = true

func die() -> void:
	queue_free()


func _on_animated_sprite_2d_animation_finished() -> void:
	if animated_sprite.animation == "hurt":
		is_hurt = false
