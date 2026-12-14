extends CanvasLayer

@onready var player_menu : Control = $PlayerMenu
@onready var hud : Control = $HUD

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	player_menu.visibility_changed.connect(_on_player_menu_visibility_changed)
	hud.visible = not player_menu.visible

func _on_player_menu_visibility_changed() -> void:
	hud.visible = not player_menu.visible

#func _input(event: InputEvent) -> void:
	#if event.is_action_pressed("open_player_menu"):
		#if hud.visible == true:
			#hud.visible = false
		#else:
			#hud.visible = true

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
