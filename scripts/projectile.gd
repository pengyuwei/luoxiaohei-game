extends Area2D

var speed = 600.0
var direction = 1
var lifetime = 2.0

func _ready():
	# Delete after 2 seconds to save memory
	await get_tree().create_timer(lifetime).timeout
	queue_free()

func _physics_process(delta):
	position.x += speed * direction * delta

func _on_body_entered(body):
	if body.name != "Background" and not body.is_in_group("shooter"):
		# Hit something
		if body.has_method("take_damage"):
			body.take_damage(10)
		queue_free()
