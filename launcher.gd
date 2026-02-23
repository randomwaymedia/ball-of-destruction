# Launcher.gd
extends Node2D

@export var dot_length: float = 10.0      # 점선 한 마디 길이
@export var dot_spacing: float = 8.0     # 점선 사이 간격
@export var line_length: float = 300.0   # 점선 총 길이
@export var line_color: Color = Color.WHITE
@onready var arrow_sprite = $ArrowSprite
@onready var line_2d = $Arrow # Line2D 노드를 미리 참조

var ball_scene = preload("res://Ball.tscn")
var is_firing = false
var ball_count = 1
var returned_balls = 0


func _ready():
	add_to_group("launcher") # Main 씬에서 Launcher를 쉽게 찾기 위함
	line_2d.texture_mode = Line2D.LINE_TEXTURE_TILE
	line_2d.width = 1.0 # 점선 두께
	
func _process(delta):
	if is_firing: 
		line_2d.clear_points() # 발사 중에는 조준선 숨김
		arrow_sprite.visible = false
		return
	
	arrow_sprite.visible = true
	# 키보드 이동 로직 (기존 코드)
	var input_dir = Input.get_axis("ui_left", "ui_right")
	global_position.x += input_dir * 500 * delta
	global_position.x = clamp(global_position.x, 20, get_viewport_rect().size.x - 20)

	# 마우스 방향으로 조준선 회전 및 그리기
	var mouse_pos = get_global_mouse_position()
	var fire_direction = (mouse_pos - global_position).normalized()
	
	# [# 추가] 화살표 회전 연동
	# 화살표의 뾰족한 부분이 오른쪽(0도)을 향한 이미지라면 아래 코드가 맞습니다.
	arrow_sprite.rotation = fire_direction.angle()
	
	# 조준선 시각화
	draw_aim_line(fire_direction)
	
	if Input.is_action_just_pressed("ui_accept"):
		print ("pressed!")
		fire(fire_direction)

func fire(fire_direction: Vector2):
	is_firing = true
	returned_balls = 0
	
	for i in range(ball_count):
		var ball = ball_scene.instantiate()
		get_parent().add_child(ball) # Main 씬의 자식으로 공 추가
		ball.global_position = global_position
		ball.launch(fire_direction)
		await get_tree().create_timer(0.1).timeout

# Line2D를 이용해 조준선을 그리는 함수 (시뮬레이션 기반)
func draw_aim_line(direction: Vector2):
	line_2d.clear_points()
	line_2d.add_point(Vector2.ZERO)
	
	var current_pos = global_position
	var current_direction = direction
	var simulation_steps = 15 
	var step_size = 30
	
	for i in range(simulation_steps):
		var next_pos = current_pos + current_direction * step_size
		
		# 쿼리 생성 및 설정
		var query = PhysicsRayQueryParameters2D.create(current_pos, next_pos)
		query.collision_mask = 1 # 충돌 레이어 1번 (벽, 벽돌 등)
		query.exclude = []       # 제외할 대상 없음
		
		var collision_info = get_world_2d().direct_space_state.intersect_ray(query)
		
		if collision_info.is_empty():
			line_2d.add_point(line_2d.to_local(next_pos))
			current_pos = next_pos
		else:
			# 충돌 지점까지만 선을 긋고 종료 (혹은 반사 로직 추가)
			line_2d.add_point(line_2d.to_local(collision_info.position))
			break # 데모 버전에서는 충돌 시 멈추는 게 깔끔합니다.


# 공이 바닥에 닿았을 때 호출됨 (그룹 함수)
func on_ball_returned():
	returned_balls += 1
	if returned_balls >= ball_count:
		is_firing = false
		# Main 씬에 턴 종료 알림
		get_node("/root/Main").start_next_turn() # Main 씬의 경로를 직접 지정
