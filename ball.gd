extends CharacterBody2D

var speed = 800.0
var direction = Vector2.ZERO
var is_active = false

func launch(start_direction: Vector2):
	direction = start_direction.normalized()
	is_active = true

func _physics_process(delta):
	if not is_active: return
	
	# 이동 및 충돌 감지
	var collision = move_and_collide(direction * speed * delta)
	if collision:
		# 반사각 계산
		direction = direction.bounce(collision.get_normal())
		
		# 부딪힌 대상이 hit 함수를 가지고 있다면 실행 (벽돌 파괴)
		if collision.get_collider().has_method("hit"):
			collision.get_collider().hit()

	# 화면 밖(아래)으로 나가면 제거
	if global_position.y > 1000: # 설정한 해상도에 맞춰 조절
		# Main에 알림을 주거나 Launcher로 복귀하는 신호
		get_tree().call_group("launcher", "on_ball_returned")
		queue_free()
