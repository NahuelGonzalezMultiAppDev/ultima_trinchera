extends Node2D

func _ready() -> void:
	# Fondo negro primero (abajo de todo)
	var fondo = ColorRect.new()
	fondo.color = Color(0, 0, 0, 1)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	$CanvasLayer.add_child(fondo)

	# Texto GAME OVER
	var label = Label.new()
	label.text = "GAME OVER"
	label.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	label.position = Vector2(-200, -150)
	label.add_theme_font_size_override("font_size", 72)
	label.add_theme_color_override("font_color", Color(1, 0, 0, 1))
	$CanvasLayer.add_child(label)

	# Botón reintentar (se agrega al final = encima del fondo)
	var boton = Button.new()
	boton.text = "Reintentar"
	boton.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	boton.position = Vector2(-80, 50)
	boton.size = Vector2(160, 50)
	boton.add_theme_font_size_override("font_size", 28)
	boton.pressed.connect(_on_button_pressed)
	$CanvasLayer.add_child(boton)

func _on_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main.tscn")
