extends Node2D

@export var zombie_scene: PackedScene
@export var cantidad: int = 5

func _ready() -> void:
	for i in cantidad:
		var zombie = zombie_scene.instantiate()
		zombie.global_position = _posicion_valida()
		add_child(zombie)

func _posicion_valida() -> Vector2:
	var intentos := 20
	while intentos > 0:
		var pos = Vector2(
			randf_range(100, 1000),
			randf_range(100, 500)
		)
		# Que no spawnee cerca del player
		var player = get_node("Player")
		if pos.distance_to(player.global_position) < 200:
			intentos -= 1
			continue
		
		# Que no spawnee cerca de otro zombie
		var muy_cerca := false
		for zombie in get_tree().get_nodes_in_group("zombies"):
			if pos.distance_to(zombie.global_position) < 100:
				muy_cerca = true
				break
		
		if not muy_cerca:
			return pos
		intentos -= 1
	
	return Vector2(randf_range(100, 1000), randf_range(100, 500))
