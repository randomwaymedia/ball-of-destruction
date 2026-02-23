extends BaseEntity

@export var hp: int = 5:
	set(value):
		hp = value
		update_ui()
@onready var label = $Label

func _ready():
	add_to_group("bricks")
	update_ui()

func hit():
	hp -= 1
	if hp <= 0:
		queue_free()
	else:
		update_ui()

func update_ui():
	label.text = str(hp)

func move_down():
	# brick_size(60) + spacing(4) 만큼 아래로 이동
	var target_y = position.y + 64 
	var tween = create_tween()
	tween.tween_property(self, "position:y", target_y, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	self.scale = Vector2(0.9, 0.9)
	tween.parallel().tween_property(self, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
