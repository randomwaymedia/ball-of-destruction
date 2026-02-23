# base_entity.gd
extends StaticBody2D
class_name BaseEntity

var final_scale = Vector2.ONE
@export var hp: int = 1:
	set(value):
		hp = value
		update_ui()

@onready var label = $Label
@onready var hit_sound_player = $HitSoundPlayer

func _ready():
	add_to_group("bricks") 
	update_ui()

func hit():
	if hit_sound_player:
		hit_sound_player.play() 
	
	hp -= 1
	if hp <= 0:
		on_destroyed() 
	else:
		update_ui() 

func update_ui():
	if label:
		label.text = str(hp) 

func on_destroyed():
	visible = false 
	collision_layer = 0 
	collision_mask = 0 
	if hit_sound_player and hit_sound_player.playing:
		await hit_sound_player.finished 
	queue_free() 

func move_down():
	var target_y = position.y + 64 
	var tween = create_tween()
	tween.tween_property(self, "position:y", target_y, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT) 
	self.scale = final_scale * 0.9 
	tween.parallel().tween_property(self, "scale", final_scale, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT) 

# 자식 클래스들이 각자의 노드에 맞춰 크기를 조절할 수 있도록 개선
func apply_auto_scale(target_size_px: int):
	# 자식 씬에서 $Sprite2D나 $AnimatedSprite2D 중 있는 것을 찾음
	var visual_node = get_node_or_null("Sprite2D")
	if not visual_node:
		visual_node = get_node_or_null("AnimatedSprite2D")
	
	if visual_node:
		var raw_width = 0.0
		if visual_node is Sprite2D and visual_node.texture:
			raw_width = visual_node.texture.get_size().x 
		elif visual_node is AnimatedSprite2D and visual_node.sprite_frames:
			var frame0 = visual_node.sprite_frames.get_frame_texture(visual_node.animation, 0)
			if frame0: raw_width = frame0.get_size().x
		
		if raw_width > 0:
			var new_scale = float(target_size_px) / raw_width 
			final_scale = Vector2(new_scale, new_scale) 
			self.scale = final_scale 
