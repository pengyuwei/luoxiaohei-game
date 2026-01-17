extends Node2D

var projectile_scene = preload("res://scenes/projectile.tscn")

func _ready():
	$Player1.connect("projectile_thrown", _on_projectile_thrown)
	$Player2.connect("projectile_thrown", _on_projectile_thrown)

func _on_projectile_thrown(pos, direction):
	var proj = projectile_scene.instantiate()
	proj.position = pos
	proj.direction = direction
	add_child(proj)
