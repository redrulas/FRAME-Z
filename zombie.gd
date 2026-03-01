extends CharacterBody2D

# --- CONFIGURACIÓN ---
@export var speed: float = 80.0
@export var health: int = 6 

var player: CharacterBody2D = null
var is_dead = false
var can_attack = true

@onready var anim = $sprite 


# ----------------------------------
# BUSCAR JUGADOR (VERSIÓN ULTRA SEGURA)
# ----------------------------------
func _ready():
	find_player()

func find_player():
	# Busca cualquier CharacterBody2D que NO sea este zombi
	for node in get_tree().current_scene.get_children():
		if node is CharacterBody2D and node != self:
			player = node
			break


# ----------------------------------
# MOVIMIENTO Y ATAQUE
# ----------------------------------
func _physics_process(_delta):
	if is_dead:
		return

	# Si por alguna razón perdió referencia, lo vuelve a buscar
	if player == null:
		find_player()
		return

	# Dirección hacia el jugador
	var direction = (player.global_position - global_position).normalized()
	velocity = direction * speed
	move_and_slide()

	# Animación
	if anim:
		anim.play("run_zombi")
		anim.flip_h = direction.x < 0

	# Detectar colisión con el jugador
	for i in range(get_slide_collision_count()):
		var collision = get_slide_collision(i)

		if collision:
			var collider = collision.get_collider()

			if collider == player and can_attack:
				if collider.has_method("take_damage"):
					collider.take_damage(1)

					can_attack = false
					await get_tree().create_timer(1.0).timeout
					can_attack = true


# ----------------------------------
# RECIBIR DAÑO
# ----------------------------------
func take_damage(amount):
	if is_dead:
		return
		
	health -= amount
	
	if anim:
		anim.modulate = Color(1, 0, 0)
		await get_tree().create_timer(0.1).timeout
		anim.modulate = Color(1, 1, 1)

	if health <= 0:
		die()


# ----------------------------------
# MORIR
# ----------------------------------
func die():
	if is_dead:
		return
		
	is_dead = true
	queue_free()
