extends CharacterBody2D

# --- CONFIGURACIÓN DE MOVIMIENTO ---
@export var speed: float = 200.0
var is_dead = false 
var is_punching = false

# --- SISTEMA DE VIDA Y MUNICIÓN ---
var max_health = 5
var current_health = 5
var ammo = 8
var max_ammo = 8
var reloading = false

# --- ESCENAS ---
@export var bullet_scene: PackedScene = preload("res://bullet.tscn") 

# --- REFERENCIAS A NODOS (Ajustado a tus nombres reales) ---
@onready var anim = $body_whithands
@onready var contenedor_corazones = $HUD/ContenedorCorazones2
@onready var contenedor_balas = $HUD/Contenedorb     # Nombre exacto de tu escena
@onready var weapon_pivot = $WeaponPivot

enum WeaponMode { GUN, PUNCH }
var current_weapon = WeaponMode.GUN

func _ready():
	# Inicializar estado
	ammo = max_ammo
	current_health = max_health
	update_weapon()
	update_ui() 

func _physics_process(_delta):
	if is_dead: return 
	
	# MOVIMIENTO BÁSICO
	var input_dir = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = input_dir * speed
	move_and_slide()
	
	# Solo animar caminar si no está golpeando
	if not is_punching:
		update_movement_animation(input_dir)

func _process(_delta):
	if is_dead: return 
	if current_weapon == WeaponMode.GUN:
		rotate_gun()

func _unhandled_input(event):
	if is_dead: return 
	
	# ATACAR (Disparar o Golpear)
	if event.is_action_pressed("attack"):
		if current_weapon == WeaponMode.GUN:
			shoot()
		else:
			punch()
	
	# CAMBIAR ARMA
	if event.is_action_pressed("switch_weapon"):
		current_weapon = WeaponMode.PUNCH if current_weapon == WeaponMode.GUN else WeaponMode.GUN
		update_weapon()

# --- MECÁNICAS DE COMBATE ---

func shoot():
	if reloading or ammo <= 0:
		if ammo <= 0: reload()
		return
	
	ammo -= 1
	update_ui() # Actualiza las balas en el HUD inmediatamente
	
	var bullet = bullet_scene.instantiate()
	get_tree().current_scene.add_child(bullet)
	
	# La bala sale desde el nodo "muzzle" dentro del arma
	bullet.global_position = $WeaponPivot/muzzle.global_position
	bullet.direction = (get_global_mouse_position() - bullet.global_position).normalized()

func reload():
	if reloading: return
	reloading = true
	# Simulación de tiempo de recarga
	await get_tree().create_timer(1.0).timeout
	ammo = max_ammo
	reloading = false
	update_ui()

func punch():
	if is_dead or is_punching: return
	is_punching = true
	
	# Lógica de dirección del golpe basada en el ratón
	var mouse_pos = get_local_mouse_position()
	if abs(mouse_pos.x) > abs(mouse_pos.y):
		anim.play("punch_right") 
		anim.flip_h = mouse_pos.x < 0
	elif mouse_pos.y > 0:
		anim.play("punch_down")
	else:
		anim.play("punch_up")

	# Activa la hitbox del puño si existe el nodo
	if has_node("PunchHitbox"):
		$PunchHitbox.monitoring = true
		await anim.animation_finished
		$PunchHitbox.monitoring = false
	else:
		await get_tree().create_timer(0.3).timeout # Tiempo de espera si no hay anim
		
	is_punching = false

# --- SISTEMAS VISUALES Y UI ---

func rotate_gun():
	var mouse_pos = get_global_mouse_position()
	var dir = mouse_pos - weapon_pivot.global_position
	weapon_pivot.rotation = dir.angle()
	# Voltear el arma para que no se vea boca abajo al apuntar a la izquierda
	$WeaponPivot/Arms.flip_v = abs(weapon_pivot.rotation) > PI/2

func update_weapon():
	weapon_pivot.visible = (current_weapon == WeaponMode.GUN)

func update_ui():
	# Actualizar Corazones (Visibilidad de los hijos de ContenedorCorazones)
	if contenedor_corazones:
		var corazones = contenedor_corazones.get_children()
		for i in range(corazones.size()):
			corazones[i].visible = (i < current_health)
	
	# Actualizar Balas (Visibilidad de los 8 hijos de Contenedorb)
	if contenedor_balas:
		var iconos = contenedor_balas.get_children()
		for i in range(iconos.size()):
			# Si tienes menos de 8 iconos en la escena, esto evitará errores
			if i < iconos.size():
				iconos[i].visible = (i < ammo)

func take_damage(amount: int = 1):
	if is_dead: return 
	current_health -= amount
	update_ui()
	
	if current_health <= 0:
		die()
	else:
		# Efecto visual de daño (parpadeo rojo)
		anim.modulate = Color(1, 0, 0)
		await get_tree().create_timer(0.2).timeout
		anim.modulate = Color(1, 1, 1)

func die():
	is_dead = true
	velocity = Vector2.ZERO
	weapon_pivot.visible = false
	$HUD.visible = false 
	if anim.sprite_frames.has_animation("death"):
		anim.play("death")

func update_movement_animation(input_dir):
	if input_dir != Vector2.ZERO:
		if input_dir.x > 0 or input_dir.y < 0: anim.play("run_rightbody")
		elif input_dir.x < 0: anim.play("run_leftbody")
		elif input_dir.y > 0: anim.play("run_downbody")
	else:
		anim.play("idle_downbody")


func _on_punch_hitbox_body_entered(body: Node2D) -> void:
	pass 
