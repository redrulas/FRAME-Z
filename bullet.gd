extends Area2D

@export var speed: float = 600.0
var direction: Vector2 = Vector2.ZERO

@onready var anim = $Sprite # Asegúrate de que se llame igual que tu nodo

func _ready():
	# 1. Reproduce la animación
	if anim:
		anim.play("default") 
	
	# 2. ¡ESTO ARREGLA LA ORIENTACIÓN!
	# Hace que la bala "mire" hacia su destino
	if direction != Vector2.ZERO:
		look_at(global_position + direction)

func _physics_process(delta):
	# Movimiento constante
	position += direction * speed * delta

func _on_body_entered(body):
	# Daño al zombi
	if body.has_method("take_damage"):
		body.take_damage(3) 
	
	# Se destruye al chocar
	queue_free()

func _on_visible_on_screen_notifier_2d_screen_exited():
	queue_free()
