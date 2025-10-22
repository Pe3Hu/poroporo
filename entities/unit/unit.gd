class_name Unit
extends CharacterBody2D


const fusion_chance: float = 0.9
const origin_size: Vector2 = Vector2(32, 32)

var castle: Castle:
	set(value_):
		castle = value_
		
		%ColorRect.color = Color.from_string(castle.color, Color.WHITE)
		
		match castle.color:
			"blue":
				set_collision_layer_value(6, true)
				#set_collision_mask_value(4, true)
			"red":
				set_collision_layer_value(4, true)
				#set_collision_mask_value(6, true)
var origin_speed: float:
	set(value_):
		origin_speed = value_
		speed = origin_speed * bounce_power
var speed: float = 300:
	set(value_):
		speed = value_
		velocity = velocity.normalized() * speed

var health: int = 1:
	set(value_):
		health = value_
		
		if health == 0:
			destroy()
			return
		
		%HealthLabel.text = str(health)
		health_scale = 0.5 + floor(sqrt(health)) * 0.5
var health_scale: float = 1.0:
	set(value_):
		health_scale = value_
		
		%ColorRect.size = origin_size * health_scale
		%ColorRect.position = -%ColorRect.size / 2
		%CollisionShape2D.shape.radius = origin_size.x * health_scale / 2

var bounce_power: float = 1.0
var bounce_shift: float = 0.05
var bounce_max: float = 1.25
var bounce_min: float = 0.75


func _physics_process(delta_: float) -> void:
	var collision = move_and_collide(velocity * delta_)
	
	if collision:
		var collided_unit = bounce(collision)
		
		if collided_unit != null and collided_unit.health > 0:
			collided_unit._physics_process(delta_)
	
func bounce(collision_) -> Variant:
	var normal = collision_.get_normal()
	var collider = collision_.get_collider()
	
	if collider is Castle:
		collider.consumption(self)
	
	if collider is Unit:
		fusion(collider)
		consumption(collider)
		
		if change_bounce(collider):
			velocity = velocity.bounce(normal) * bounce_power
			global_position += normal * 2
			return collider
	else:
		velocity = velocity.bounce(normal) * bounce_power
	
	#if collider is Unit:
		#change_bounce(collider)
		#collider.change_bounce(self)
	#else:
		#change_bounce()
	
	return null
	
func change_bounce(unit_: Unit = null) -> bool:
	#var bounce_factor = 1.0
	
	if unit_ != null:
		var bounce_chance = randf_range(0, 1)
		if bounce_chance < float(health) / (health + unit_.health): return false
		
		#bounce_factor = 1 + float(unit_.health) / (health + unit_.health)
	
	bounce_power = bounce_power + bounce_shift * randi_range(-1, 1)
	bounce_power = min(bounce_power, bounce_max)
	bounce_power = max(bounce_power, bounce_min)
	#bounce_power *= bounce_factor
	speed = origin_speed * bounce_power
	#bounce_power /= bounce_factor
	return true
	
func consumption(unit_: Unit) -> void:
	if castle == unit_.castle: return
	
	var damage = min(health, unit_.health)
	health -= damage
	unit_.health -= damage
	
func fusion(unit_: Unit) -> void:
	if castle != unit_.castle: return
	var fusion_chance_rnd = randf()
	if fusion_chance > fusion_chance_rnd: return
	
	var units = [self, unit_]
	units.sort_custom(func(a,b): return a.health < b.health)
	
	units.front().health += units.back().health
	units.back().health = 0
	
func destroy() -> void:
	castle.arena.units.remove_child(self)
	queue_free()
