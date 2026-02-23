extends Node2D

# --- 설정값 ---
@export var brick_scene: PackedScene = preload("res://Brick.tscn") # 벽돌 씬 경로 확인
@export var columns: int = 7              # 가로 벽돌 개수
@export var brick_size: int = 50          # 벽돌 크기
@export var spacing: int = 4              # 벽돌 사이 간격
@export var margin_top: int = 100         # 첫 줄이 생길 Y 위치
@export var viewport_width: int = 450     # SubViewport 가로 크기

# --- 노드 참조 ---
# 실제 게임 요소들이 들어있는 GameWorld 내부의 Bricks 노드
@onready var bricks_container = $GameContainer/GameViewport/GameWorld/BricksContainer
@onready var launcher = $GameContainer/GameViewport/GameWorld/Launcher

func _ready():
	# 게임 시작 시 첫 번째 줄 생성
	spawn_new_row()

# 새로운 벽돌 줄을 생성하는 함수
func spawn_new_row():
	# 1. 기존 벽돌들을 한 칸씩 아래로 내림
	get_tree().call_group("bricks", "move_down")
	
	# 2. 전체 벽돌 그룹의 너비 계산 (60*7 + 4*6 = 444)
	var total_bricks_width = (columns * brick_size) + (spacing * (columns - 1))
	
	# 3. 450 너비 안에서 중앙 정렬을 위한 시작 X 좌표 (약 3px)
	var start_x = (viewport_width - total_bricks_width) / 2
	
	# 4. 벽돌 생성 루프
	for i in range(columns):
		# 약 50% 확률로 벽돌 생성 (원하는 대로 조절 가능)
		if randf() > 0.5:
			var brick = brick_scene.instantiate()
			bricks_container.add_child(brick)
			
			# 벽돌의 X 위치 계산: 시작점 + (인덱스 * (크기+간격)) + (중심점 보정)
			var x_pos = start_x + (i * (brick_size + spacing)) + (brick_size / 2)
			# 새로운 줄은 항상 margin_top 위치에 생성
			var y_pos = margin_top + (brick_size / 2)
			
			brick.position = Vector2(x_pos, y_pos)
			
			# Brick.gd에 있는 함수를 호출하여 크기 설정 (이미 만들어둔 경우)
			if brick.has_method("apply_auto_scale"):
				brick.apply_auto_scale(brick_size)
			
			# 현재 레벨에 맞는 체력 설정 (예: 현재 턴 수)
			if brick.has_method("set_hp"):
				brick.set_hp(current_level)
			var tween = create_tween()
			brick.scale = Vector2(0.1, 0.1)
			tween.parallel().tween_property(brick, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

# 게임 오버 및 턴 관리 로직 (필요 시 추가)
var current_level = 1
func start_next_turn():
	current_level += 1
	spawn_new_row()
	
	# 게임 오버 체크 (가장 아래 벽돌 위치 확인)
	for brick in bricks_container.get_children():
		if brick.position.y > 600: # 발사대 근처까지 내려왔다면
			game_over()

func game_over():
	print("Game Over!")
	# get_tree().reload_current_scene() # 임시 재시작
