extends Node2D

# --- CONFIGURACIÓN ---
@export var zombie_scene: PackedScene = preload("res://zombie.tscn") # Tu escena de zombi
@export var spawn_radius: float = 100.0 # Radio de aparición aleatoria
@export var max_zombies: int = 15       # Límite de zombis en pantalla

@onready var timer = $Timer

func _ready():
	# Conectamos la señal del Timer
	timer.timeout.connect(_on_timer_timeout)

func _on_timer_timeout():
	# 1. Contamos cuántos zombis hay vivos para no saturar el juego
	var zombis_vivos = get_tree().get_nodes_in_group("enemies").size()
	
	if zombis_vivos < max_zombies:
		spawn_zombie()

func spawn_zombie():
	if zombie_scene == null: 
		print("ERROR: No asignaste la escena del zombi al Spawner")
		return
		
	# 2. Creamos el zombi
	var nuevo_zombi = zombie_scene.instantiate()
	
	# 3. Lo metemos en un grupo llamado "enemies" para poder contarlos
	nuevo_zombi.add_to_group("enemies")
	
	# 4. Posición aleatoria alrededor del spawner
	var offset = Vector2(randf_range(-spawn_radius, spawn_radius), randf_range(-spawn_radius, spawn_radius))
	nuevo_zombi.global_position = global_position + offset
	
	# 5. Lo añadimos a la escena (lo ideal es que sea hijo de la escena principal)
	get_tree().current_scene.add_child(nuevo_zombi)
	
	print("Zombi spawneado. Total en pantalla: ", get_tree().get_nodes_in_group("enemies").size())
