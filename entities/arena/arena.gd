class_name Arena
extends StaticBody2D


const castle_offset: float = 200
const castle_health: int = 100

@onready var castles = %Castles
@onready var units = %Units

@export var castle_scene: PackedScene

var center: Vector2


func _ready() -> void:
	calc_center()
	init_castles()
	
func calc_center() -> void:
	center = Vector2.ZERO
	var points = $CollisionPolygon2D.polygon
	for point in points:
		center += point / points.size()
	center = Vector2(576, 324)
	
func init_castles() -> void:
	var colors = ["red", "blue"]
	
	for _i in colors.size():
		var angle = PI * 2 / colors.size() * _i
		var castle = castle_scene.instantiate()
		castle.arena = self
		castle.health = castle_health
		castle.position = center + Vector2.RIGHT.rotated(angle) * castle_offset
		castle.color = colors[_i]
		castles.add_child(castle)
	
func _input(event) -> void:
	if event.is_action_pressed("spawn"):
		var castle = castles.get_child(0)
		castle.shoot()
