extends Node2D

# --- 설정값 ---
# 이제 단일 씬이 아니라 여러 종류의 벽돌/적 씬을 배열로 관리합니다.
# 인스펙터 창에서 이 배열에 Brick.tscn, Enemy.tscn 등을 드래그해서 넣어주세요.
@export var entity_scenes: Array[PackedScene] = [] 

@export var columns: int = 7              # 가로 칸 수
@export var brick_size: int = 50          # 엔티티(벽돌/적) 크기
@export var spacing: int = 4              # 간격
@export var margin_top: int = 100         # 첫 줄 생성 Y 위치
@export var viewport_width: int = 450     # 게임 영역 가로폭

# --- 노드 참조 ---
# 게임 요소들이 담길 컨테이너와 발사대 참조
@onready var bricks_container = $GameContainer/GameViewport/GameWorld/BricksContainer
@onready var launcher = $GameContainer/GameViewport/GameWorld/Launcher

# 현재 게임의 레벨(턴) 관리
var current_level = 1

func _ready():
	# 게임 시작 시 첫 줄 생성
	spawn_new_row()

# 새로운 줄을 생성하는 핵심 함수
func spawn_new_row():
	# 1. 기존에 있던 모든 엔티티(bricks 그룹)를 한 칸 아래로 이동
	# 이 함수는 각 엔티티(Brick.gd 또는 BaseEntity.gd)에 정의되어 있어야 합니다.
	get_tree().call_group("bricks", "move_down")
	
	# 2. 전체 배치를 위한 너비 계산
	var total_bricks_width = (columns * brick_size) + (spacing * (columns - 1))
	
	# 3. 중앙 정렬을 위한 시작 X 좌표 계산
	var start_x = (viewport_width - total_bricks_width) / 2
	
	# 4. 가로 칸수만큼 루프를 돌며 생성 여부 결정
	for i in range(columns):
		# 약 50% 확률로 생성 (원하는 확률로 조정 가능)
		if randf() > 0.5:
			# 배열에 등록된 씬 중 하나를 랜덤하게 선택 (상속 구조 활용)
			if entity_scenes.size() == 0:
				print("경고: entity_scenes 배열이 비어있습니다. 인스펙터에서 씬을 추가하세요.")
				return
				
			var random_scene = entity_scenes.pick_random()
			var entity = random_scene.instantiate()
			if entity.has_method("apply_auto_scale"):
				entity.apply_auto_scale(brick_size)	
			# 생성된 엔티티를 컨테이너의 자식으로 추가
			bricks_container.add_child(entity)
			

			# X, Y 좌표 계산 (중심점 보정 포함)
			var x_pos = start_x + (i * (brick_size + spacing)) + (brick_size / 2)
			var y_pos = margin_top + (brick_size / 2)
			
			# 초기 위치 설정
			entity.position = Vector2(x_pos, y_pos)
			
			# --- 초기 설정 및 애니메이션 ---
			
			# 1. HP 설정 (현재 레벨을 체력으로 부여)
			if entity.has_method("set_hp"):
				entity.set_hp(current_level)
			
			# 2. 생성 연출 (작은 크기에서 원래 크기로 커지는 효과)

			var tween = create_tween()
			var target_s = entity.final_scale
			
			entity.scale = target_s * 0.1
			
			tween.tween_property(entity, "scale", target_s, 0.4)\
				.set_trans(Tween.TRANS_BACK)\
				.set_ease(Tween.EASE_OUT)

# 턴이 종료될 때 Launcher에서 호출하는 함수
func start_next_turn():
	current_level += 1
	spawn_new_row()
	
	# 게임 오버 체크: 어떤 엔티티라도 일정 높이 아래로 내려왔는지 확인
	for entity in bricks_container.get_children():
		if entity.position.y > 600: # 발사대 근처 데드라인 좌표
			game_over()

# 게임 오버 처리
func game_over():
	print("Game Over! 현재 레벨: ", current_level)
	# 필요 시 씬 재시작 또는 결과 화면 표시 로직 추가
	# get_tree().reload_current_scene()
