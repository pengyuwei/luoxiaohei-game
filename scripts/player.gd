extends CharacterBody2D

signal projectile_thrown(pos, direction)

@export var player_id: int = 1
@export var move_speed: float = 300.0
@export var jump_force: float = -600.0
@export var gravity: float = 1200.0

# Input mapping (default is WASD + F/G/H/J for P1, Arrows + 1/2/3/0 for P2)
var input_left = KEY_A
var input_right = KEY_D
var input_jump = KEY_W
var input_punch = KEY_F
var input_kick = KEY_G
var input_block = KEY_H
var input_throw = KEY_J

enum State {
	IDLE,
	MOVE,
	JUMP,
	PUNCH,
	KICK,
	BLOCK,
	THROW,
	HIT
}

var current_state = State.IDLE
var anim_sprite: AnimatedSprite2D
var facing_right = true
var state_timer = 0.0

func _ready():
	anim_sprite = $AnimatedSprite2D
	
	if player_id == 2:
		input_left = KEY_LEFT
		input_right = KEY_RIGHT
		input_jump = KEY_UP
		input_punch = KEY_KP_1 # Numpad 1
		input_kick = KEY_KP_2 # Numpad 2
		input_block = KEY_KP_3 # Numpad 3
		input_throw = KEY_KP_0 # Numpad 0
		facing_right = false
		anim_sprite.flip_h = true
		modulate = Color(0.8, 0.8, 1.0) # Tint P2 slightly blue to distinguish if same sprites

func _physics_process(delta):
	# Apply gravity
	if not is_on_floor():
		velocity.y += gravity * delta
	
	handle_state(delta)
	move_and_slide()

func handle_state(delta):
	# State transition logic
	match current_state:
		State.IDLE:
			handle_movement()
			check_attacks()
			if velocity.x != 0:
				current_state = State.MOVE
			if not is_on_floor():
				current_state = State.JUMP
				
		State.MOVE:
			handle_movement()
			check_attacks()
			if velocity.x == 0:
				current_state = State.IDLE
			if not is_on_floor():
				current_state = State.JUMP
				
		State.JUMP:
			handle_movement() # Allow air control? Yes.
			if is_on_floor():
				current_state = State.IDLE
			# Jumping attacks could be added here
			
		State.PUNCH:
			velocity.x = move_toward(velocity.x, 0, move_speed) # Friction
			state_timer -= delta
			if state_timer <= 0:
				current_state = State.IDLE
				
		State.KICK:
			velocity.x = move_toward(velocity.x, 0, move_speed)
			state_timer -= delta
			if state_timer <= 0:
				current_state = State.IDLE
				
		State.BLOCK:
			velocity.x = move_toward(velocity.x, 0, move_speed)
			if not Input.is_key_pressed(input_block):
				current_state = State.IDLE
				
		State.THROW:
			velocity.x = 0
			state_timer -= delta
			if state_timer <= 0:
				current_state = State.IDLE

	update_animation()

func handle_movement():
	var direction = 0
	if Input.is_key_pressed(input_left):
		direction -= 1
	if Input.is_key_pressed(input_right):
		direction += 1
	
	if Input.is_key_pressed(input_jump) and is_on_floor():
		velocity.y = jump_force
		
	velocity.x = direction * move_speed
	
	# Face opponent or movement direction? Usually movement in simple games, or opponent in fighting.
	# Let's stick to movement direction for now, or fixed facing if we want 1v1 always facing each other.
	# Simplest is movement direction sets facing.
	if direction != 0:
		facing_right = direction > 0
		anim_sprite.flip_h = not facing_right

func check_attacks():
	if Input.is_key_pressed(input_punch):
		enter_state(State.PUNCH)
	elif Input.is_key_pressed(input_kick):
		enter_state(State.KICK)
	elif Input.is_key_pressed(input_block):
		enter_state(State.BLOCK)
	elif Input.is_key_pressed(input_throw):
		enter_state(State.THROW)

func enter_state(new_state):
	current_state = new_state
	state_timer = 0.0
	
	match new_state:
		State.PUNCH:
			anim_sprite.play("punch")
			state_timer = 0.4 # Duration of punch
		State.KICK:
			anim_sprite.play("kick")
			state_timer = 0.5
		State.BLOCK:
			anim_sprite.play("defend")
		State.THROW:
			anim_sprite.play("throw")
			state_timer = 0.3
			call_deferred("spawn_projectile")
		State.IDLE:
			anim_sprite.play("idle")
		State.MOVE:
			anim_sprite.play("idle") # Or walk if available, reusing idle for now
		State.JUMP:
			anim_sprite.play("idle") # Or jump frame

func update_animation():
	# Animation is mostly handled in enter_state, but looped states need care
	if current_state == State.MOVE:
		if not anim_sprite.is_playing() or anim_sprite.animation != "idle":
			anim_sprite.play("idle")
	elif current_state == State.IDLE:
		if not anim_sprite.is_playing() or anim_sprite.animation != "idle":
			anim_sprite.play("idle")
	elif current_state == State.JUMP:
		pass # Keep current frame or idle

func spawn_projectile():
	var dir = 1 if facing_right else -1
	emit_signal("projectile_thrown", global_position + Vector2(50 * dir, 0), dir)
