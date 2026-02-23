extends Node2D

# --- 설정값 ---
# 인스펙터 창에서 이 배열에 brick_1.tscn, brick_2.tscn, enemy_1.tscn 등 최종 자식들만 드래그해서 넣으세요. [cite: 8]
@export var entity_scenes: Array[PackedScene] = [] 

@export var columns: int = 7              # 가로 칸 수 [cite: 9]
@export var brick_size: int = 50          # 엔티티(벽돌/적) 크기 [cite: 9]
@export var spacing: int = 4              # 간격 [cite: 9]
@export var margin_top: int = 100         # 첫 줄 생성 Y 위치 [cite: 9]
@export var viewport_width: int = 450     # 게임 영역 가로폭 [cite: 9]

# --- 노드 참조 ---
@onready var bricks_container = $GameContainer/GameViewport/GameWorld/BricksContainer 
@onready var launcher = $GameContainer/GameViewport/GameWorld/Launcher 

# 현재 게임의 레벨(턴) 관리
var current_level = 1 

func _ready():
	# 게임 시작 시 첫 줄 생성 [cite: 10]
	spawn_new_row()

# 새로운 줄을 생성하는 핵심 함수
func spawn_new_row():
	# 1. 기존 엔티티들을 아래로 이동 (BaseEntity.gd의 move_down 호출) 
	get_tree().call_group("bricks", "move_down") 
	print ()
	
	# 2. 배치 너비 및 시작 X 좌표 계산 
	var total_bricks_width = (columns * brick_size) + (spacing * (columns - 1)) 
	var start_x = (viewport_width - total_bricks_width) / 2 
	
	# 3. 가로 칸수만큼 루프를 돌며 생성 
	for i in range(columns):
		if randf() > 0.5: # 50% 확률 
			if entity_scenes.size() == 0:
				print("경고: entity_scenes 배열이 비어있습니다.")
				return
				
			var random_scene = entity_scenes.pick_random() 
			var entity = random_scene.instantiate() as BaseEntity
			if entity == null:
				continue

			# 4. 컨테이너에 먼저 추가 (노드 준비/Onready 완료를 위해) 
			bricks_container.add_child(entity)
			
			# 5. 크기 자동 조절 (BaseEntity의 개선된 함수 호출) 
			if entity.has_method("apply_auto_scale"):
				entity.apply_auto_scale(brick_size) 

			# 6. 위치 설정 [cite: 12]
			var x_pos = start_x + (i * (brick_size + spacing)) + (brick_size / 2) 
			var y_pos = margin_top + (brick_size / 2) 
			entity.position = Vector2(x_pos, y_pos) 
			
			# 7. HP 설정 (BaseEntity의 setter 기능을 사용하여 직접 할당)
			if "hp" in entity:
				entity.hp = current_level
			
			# 8. 생성 애니메이션 연출 [cite: 12]
			var tween = create_tween()
			var target_s = entity.final_scale # BaseEntity가 계산한 스케일 값 사용
			
			entity.scale = target_s * 0.1
			tween.tween_property(entity, "scale", target_s, 0.4)\
				.set_trans(Tween.TRANS_BACK)\
				.set_ease(Tween.EASE_OUT)

# 턴 종료 시 호출 [cite: 12]
func start_next_turn():
	current_level += 1 
	spawn_new_row() 
	
	# 게임 오버 체크 [cite: 12]
	for entity in bricks_container.get_children():
		if entity.position.y > 600:
			game_over()

func game_over():
	print("Game Over! 현재 레벨: ", current_level) 
