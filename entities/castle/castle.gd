class_name Castle
extends StaticBody2D


@export var unit_scene: PackedScene

var arena: Arena

var angle_shift: float = randf_range(0, PI * 2)
var health: int:
	set(value_):
		health = value_
		
		if health == 0:
			destroy()
			return
		
		%HealthLabel.text = str(health)
var spawn_offset: float = 64
var unit_speed: float = 150

var color: String:
	set(value_):
		color = value_
		
		%ColorRect.color = Color.from_string(color, Color.WHITE)


func _ready() -> void:
	await get_tree().process_frame
	add_unit()
	
func spawn_unit_banch() -> void:
	var unit_counter = randi_range(3, 7)
	for _i in unit_counter:
		add_unit()

func add_unit():
	var unit = unit_scene.instantiate()
	unit.castle = self
	unit.health = randi_range(1, 25)
	#if arena.units.get_child_count() == 0:
	#	unit.health = 100
	
	#var start_angle = randf_range(0, PI * 2)
	var time_sign = (get_index() % 2) * 2 -1
	var time = Time.get_unix_time_from_system() * 0.1#snapped(Time.get_unix_time_from_system(), 0.001)
	var start_angle = time_sign * (time - int(time)) * PI * 2 + angle_shift
	#print(start_angle)
	var start_rotation = Vector2.ONE.rotated(start_angle)
	unit.position = global_position + spawn_offset * start_rotation
	unit.velocity = start_rotation
	unit.origin_speed = unit_speed
	arena.units.add_child(unit)
	
func consumption(unit_: Unit) -> void:
	if self == unit_.castle: return
	
	var damage = min(health, unit_.health)
	health -= damage
	unit_.health -= damage
	
func destroy() -> void:
	Engine.time_scale = 0.0 
	arena.castles.remove_child(self)
	queue_free()
	
func _on_spawn_timer_timeout() -> void:
	add_unit()
