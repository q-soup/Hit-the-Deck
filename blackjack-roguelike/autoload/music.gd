extends Node
#music autoload, plays the right song for each screen and fades between them
const TRACKS := {
	"main_menu": preload("res://audio/main_menu.ogg"),
	"casino": preload("res://audio/casino.ogg"),
	"fodder": preload("res://audio/fodder.ogg"),
	"boss": preload("res://audio/boss.ogg"),
	"bar": preload("res://audio/bar.ogg"),
	"shop": preload("res://audio/shop.ogg"),
	"pause": preload("res://audio/pause.ogg"),
	"win": preload("res://audio/win.ogg"),
	"lose": preload("res://audio/lose.ogg"),
}
const FADE := 0.4
const VOLUME := -6.0

var playback_enabled := true
var player := AudioStreamPlayer.new()
var current := ""
var stack: Array = [] #what to go back to, like casino under a battle
var fade: Tween

#sets up the player so music keeps going between scenes
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS #keeps playing while paused
	add_child(player)

func play(track: String) -> void: #new screen, forget whats underneath
	stack.clear()
	_switch(track)

func push(track: String) -> void: #temporary song on top (battle, shop, bar, pause)
	stack.append([current, player.get_playback_position()])
	_switch(track)

func pop() -> void: #back to the last song, same spot
	if stack.is_empty():
		return
	var prev = stack.pop_back()
	if prev[0] != "":
		_switch(prev[0], prev[1])

#fades out the old song and fades in the new one
func _switch(track: String, from := 0.0) -> void:
	if track == current and player.playing:
		return
	current = track
	if not playback_enabled:
		return
	if fade:
		fade.kill()
	fade = create_tween()
	if player.playing:
		fade.tween_property(player, "volume_db", -40.0, FADE)
	fade.tween_callback(func():
		player.stream = TRACKS[track]
		player.volume_db = -40.0
		player.play(from))
	fade.tween_property(player, "volume_db", VOLUME, FADE)
