extends Control
@onready var tab_container : TabContainer = $TabContainer
@onready var map_tab : Control = $TabContainer/Map
@onready var inventory_tab : Control = $TabContainer/Inventory
@onready var stats : PanelContainer = $TabContainer/Stats
@onready var menu_container : VBoxContainer = $TabContainer/Stats/StatsMenu/VBoxContainer
@onready var health_label : RichTextLabel = $TabContainer/Stats/StatsMenu/VBoxContainer/Health
@onready var stamina_label : RichTextLabel = $TabContainer/Stats/StatsMenu/VBoxContainer/Stamina
@onready var experience_label : RichTextLabel = $TabContainer/Stats/StatsMenu/VBoxContainer/Experience


var player: Player

var current_tab_index : int = 0
func _unhandled_input(event: InputEvent) -> void:
	if Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
		return # Don't rotate the camera if the menu is open!
		
func _ready() -> void: 
	# Assign the value here once the game has started (Line 16-ish)
	player = get_tree().get_first_node_in_group('player')
	
	if not player:
		print_debug("PlayerMenu: Could not find a node in group 'player'!")
	
	current_tab_index = tab_container.current_tab
	self.hide()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("open_player_menu"):
		toggle_menu()
	if event.is_action_pressed("open_player_map"):
		toggle_map()
	if event.is_action_pressed("open_player_inventory"):
		toggle_inventory()
	if event.is_action_pressed("cycle_player_menu_tab"):
		cycle_menu_tab()
	if event.is_action_pressed("quit_game"):
		get_tree().quit()

func cycle_menu_tab() -> void:
	if visible:
		var tab_count := tab_container.get_tab_count()
		if tab_count > 0:
			tab_container.current_tab = (tab_container.current_tab + 1) % tab_count

func toggle_tab(index: int) -> void:
	if visible and tab_container.current_tab == index:
		visible = false
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	else:
		visible = true
		tab_container.current_tab = index
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		

func toggle_inventory() -> void:
	var inventory_tab_index := tab_container.get_tab_idx_from_control(inventory_tab)
	toggle_tab(inventory_tab_index)
		

func toggle_map() -> void:
	var map_tab_index := tab_container.get_tab_idx_from_control(map_tab)
	toggle_tab(map_tab_index)

func toggle_menu() -> void:
	visible = !visible
	if visible:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		update_stats_display()
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func update_stats_display() -> void:
	if player:
		# Using BBCode format since you are using RichTextLabels
		health_label.text = "Health: [color=red]%s[/color]" % str(player.current_health)
		stamina_label.text = "Base Stamina: %s" % str(player.base_stamina)
		experience_label.text = "Experience: %s" % str(player.experience)
		
func _on_exit_pressed() -> void:
	get_tree().quit()


func _on_tab_container_tab_changed(tab: int) -> void:
	current_tab_index = tab
	if tab == 0: # Assuming 0 is Stats
		update_stats_display()
