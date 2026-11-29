extends Weapon
## Slashes a box in front of the player (the last move direction), only when an
## enemy is inside it. Box length is data.area; its width is 60% of that.

const FLASH_TIME := 0.12

var _flash_left := 0.0

@onready var _hitbox: Area2D = $Hitbox
@onready var _shape: RectangleShape2D = $Hitbox/CollisionShape2D.shape


func _physics_process(delta: float) -> void:
	var reach := data.area_at(level())
	_shape.size = Vector2(reach, reach * 0.6)
	_hitbox.position = run.player.facing * reach * 0.5
	_hitbox.rotation = run.player.facing.angle()
	if _flash_left > 0.0:
		_flash_left -= delta
		queue_redraw()
	super(delta)


func _has_target() -> bool:
	return _hitbox.has_overlapping_areas()


func _fire(_lvl: int) -> void:
	for area in _hitbox.get_overlapping_areas():
		if area is Enemy:
			hit(area as Enemy)
	_flash_left = FLASH_TIME
	queue_redraw()


func _draw() -> void:
	if _flash_left <= 0.0:
		return
	draw_set_transform(_hitbox.position, _hitbox.rotation)
	draw_rect(Rect2(-_shape.size / 2.0, _shape.size), Color(data.color, 0.6))
