extends Node
@export var mob_scene: PackedScene

const MOB_DIRECTION_RANDOMNESS = PI /4
const MOB_TIMER_DEFAULT = 1.5
const DIFFICULTY_TIMER_DEFAULT = 1.5
var score

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$BackgroundMusic.play()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_mob_timer_timeout() -> void:
	var mob = mob_scene.instantiate()
	
	# Choose a random location on Path2D
	var mob_spawn_location = $MobPath/MobSpawnLocation
	mob_spawn_location.progress_ratio = randf()
	
	mob.position = mob_spawn_location.position
	
	# Set the mob's direction perpendicular to the path direction
	var direction = mob_spawn_location.rotation + PI / 2
	
	# add some randomness
	direction += randf_range(-MOB_DIRECTION_RANDOMNESS, MOB_DIRECTION_RANDOMNESS )
	
	mob.rotation = direction
	
	var velocity = Vector2(randf_range(150, 250), 0.0)
	mob.linear_velocity = velocity.rotated(direction)
	
	#Spawn by adding it to the scene
	add_child(mob)


func _on_score_timer_timeout() -> void:
	score += 1
	$HUD.update_score(score)


func _on_start_timer_timeout() -> void:
	$MobTimer.start()
	$ScoreTimer.start()
	$DifficultyTimer.start()

func _on_difficulty_timer_timeout() -> void:
	if $MobTimer.wait_time > 0.2:
		$MobTimer.wait_time -= 0.2
		
		$HUD.show_timed_message("Difficulty Increased!", 1.0)
	else:
		$DifficultyTimer.stop()
	
	if $ScoreTimer.wait_time > 0.5:
			$ScoreTimer.wait_time -= 0.2
	
	

func game_over() -> void:
	$ScoreTimer.stop()
	$MobTimer.stop()
	$DifficultyTimer.stop()
	$BackgroundMusic.stop()
	$DeathNoise.play()
	$HUD.show_game_over()
	
func new_game():
	#Reset Score
	score = 0
	$HUD.update_score(score)
	$HUD.show_timed_message("Get Ready!")
	
	#Reset Player and Mobs
	$Player.start($StartPosition.position)
	get_tree().call_group("mobs_group", "queue_free")
	
	if !$BackgroundMusic.playing:
		$BackgroundMusic.play()
	
	$StartTimer.start()
