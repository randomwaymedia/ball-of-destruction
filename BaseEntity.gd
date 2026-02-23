# BaseEntity.gd
extends StaticBody2D
class_name BaseEntity # 다른 스크립트에서 상속받을 수 있도록 이름 지정

var final_scale = Vector2.ONE
@export var hp: int = 1:
	set(value):
		hp = value
		update_ui()

@onready var label = $Label
@onready var hit_sound_player = $HitSoundPlayer


func _ready():
	add_to_group("bricks") # 모든 엔티티를 bricks 그룹에 넣어 Main에서 일괄 제어 
	update_ui()

func hit():
	print("Hit! 소리 재생 시도")
	print("연결된 사운드 파일: ", hit_sound_player.stream)
	hit_sound_player.play()
	print("소리 성공?")
	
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
	# 충돌 레이어를 꺼서 공이 더 이상 부딪히지 않게 합니다.
	collision_layer = 0 
	collision_mask = 0

	# 2. 소리가 재생 중이라면 끝날 때까지 기다립니다.
	if hit_sound_player and hit_sound_player.playing:
		await hit_sound_player.finished	
	queue_free()

func move_down():
	var target_y = position.y + 64 # 이동 간격 [cite: 11]
	var tween = create_tween()
	# [cite_start]위치 이동 및 크기 연출 [cite: 11]
	tween.tween_property(self, "position:y", target_y, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	self.scale = final_scale * 0.9
	tween.parallel().tween_property(self, "scale", final_scale, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func apply_auto_scale(target_size_px: int):
	# 1. 현재 스프라이트의 텍스처 크기를 가져옵니다.
	var sprite = $Sprite2D
	if sprite and sprite.texture:
		var current_width = sprite.texture.get_size().x * sprite.scale.x
		print (current_width)
		
		# 2. 목표 크기(예: 50px) 대비 현재 크기의 비율을 계산합니다.
		# 만약 이미지가 100px인데 목표가 50px라면 비율은 0.5가 됩니다.
		var new_scale = target_size_px / current_width
		print ("new_scale: ", new_scale)
		
		# 3. 계산된 비율을 적용합니다.
		final_scale = Vector2(new_scale, new_scale) # 계산된 비율 저장
		self.scale = final_scale # 즉시 적용
