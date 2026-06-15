extends CharacterBody2D

@export var speed: float = 300.0
@export var max_hp: float = 100.0

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var health_bar: ProgressBar = $CanvasLayer/HealthBar

var hp: float = 100.0
var can_shoot := true
var shoot_cooldown := 0.3
var is_shooting := false
var is_dead := false
var is_damaged := false

func _ready() -> void:
	health_bar.max_value = max_hp
	health_bar.value = hp
	_actualizar_color_barra()

func _physics_process(_delta: float) -> void:
	if is_dead:
		return
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * speed
	move_and_slide()
	_actualizar_animacion(direction)

func _input(event: InputEvent) -> void:
	if is_dead:
		return
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			if can_shoot:
				shoot()

func shoot() -> void:
	can_shoot = false
	is_shooting = true
	anim.play("shoot")

	var mouse_pos = get_global_mouse_position()
	var direction = (mouse_pos - global_position).normalized()

	if direction.x < 0:
		anim.flip_h = true
	else:
		anim.flip_h = false

	var space = get_world_2d().direct_space_state
	var query = PhysicsRayQueryParameters2D.create(
		global_position,
		global_position + direction * 1000
	)
	query.exclude = [self]

	var result = space.intersect_ray(query)
	if result:
		var hit = result.collider
		if hit.is_in_group("zombies"):
			hit.queue_free()

	await get_tree().create_timer(shoot_cooldown).timeout
	is_shooting = false
	can_shoot = true

func recibir_danio(cantidad: float) -> void:
	if is_dead:
		return
	hp -= cantidad
	hp = max(hp, 0)
	health_bar.value = hp
	_actualizar_color_barra()

	if hp <= 0:
		morir()
	else:
		if not is_shooting and not is_damaged:
			is_damaged = true
			anim.play("damage")
			await get_tree().create_timer(0.5).timeout
			is_damaged = false
			if not is_shooting and not is_dead:
				anim.play("static")

func morir() -> void:
	is_dead = true
	velocity = Vector2.ZERO
	anim.play("death")
	await anim.animation_finished
	get_tree().change_scene_to_file("res://scenes/GameOver.tscn")

func _actualizar_color_barra() -> void:
	var porcentaje = hp / max_hp
	if porcentaje > 0.5:
		health_bar.modulate = Color(0, 1, 0)    # verde
	elif porcentaje > 0.25:
		health_bar.modulate = Color(1, 0.5, 0)  # naranja
	else:
		health_bar.modulate = Color(1, 0, 0)    # rojo

func _actualizar_animacion(direction: Vector2) -> void:
	if is_shooting or is_dead or is_damaged:
		return
	if direction == Vector2.ZERO:
		anim.play("static")
	else:
		anim.play("walk")
		if direction.x < 0:
			anim.flip_h = true
		elif direction.x > 0:
			anim.flip_h = false
