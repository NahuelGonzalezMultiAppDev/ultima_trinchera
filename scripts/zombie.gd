extends CharacterBody2D

@export var speed: float = 120.0
@export var danio_por_segundo: float = 10.0

var player: Node2D
var esta_tocando_player := false

func _ready() -> void:
	add_to_group("zombies")
	await get_tree().process_frame
	player = get_tree().get_first_node_in_group("player")
	$AnimatedSprite2D.play("walk")

func _physics_process(delta: float) -> void:
	if player == null:
		player = get_tree().get_first_node_in_group("player")
		return

	var direction := (player.global_position - global_position).normalized()

	var separacion := Vector2.ZERO
	for zombie in get_tree().get_nodes_in_group("zombies"):
		if zombie == self:
			continue
		var dist = global_position.distance_to(zombie.global_position)
		if dist < 60:
			var fuerza = (60.0 - dist) / 60.0
			separacion += (global_position - zombie.global_position).normalized() * fuerza

	velocity = (direction + separacion * 1.5).normalized() * speed
	move_and_slide()

	if abs(direction.x) > 0.1:
		$AnimatedSprite2D.flip_h = direction.x < 0.0

	# Daño continuo si está tocando al player
	var dist_player = global_position.distance_to(player.global_position)
	if dist_player < 40:
		player.recibir_danio(danio_por_segundo * delta)
