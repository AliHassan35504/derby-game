extends SceneTree
# Screenshots of every map a few seconds into the fight, for visual checks.
# Needs a real renderer (not --headless), e.g.:
#   xvfb-run -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 \
#     --path . -s tests/shots.gd -- --out /tmp/shots [--maps 7,8] [--settle 4]

var game: Node
var out := "/tmp/shots"
var maps: Array = []
var settle := 4.0
var index := 0
var phase := 0
var wait := 0.0


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	for i in args.size():
		if args[i] == "--out" and i + 1 < args.size():
			out = args[i + 1]
		elif args[i] == "--maps" and i + 1 < args.size():
			for s in args[i + 1].split(","):
				maps.append(int(s))
		elif args[i] == "--settle" and i + 1 < args.size():
			settle = float(args[i + 1])
	DirAccess.make_dir_recursive_absolute(out)
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	if maps.is_empty():
		maps = range(game.MAPS.size())


func _process(delta: float) -> bool:
	wait -= delta
	if wait > 0.0:
		return false
	match phase:
		0:
			if index >= maps.size():
				quit(0)
				return true
			game.start_quick_race(maps[index])
			phase = 1
			wait = 3.0
		1:
			_save("intro")
			phase = 2
			wait = 6.0 + settle
		2:
			_save("fight")
			phase = 0
			index += 1
			wait = 0.2
	return false


func _save(tag: String) -> void:
	var img := root.get_texture().get_image()
	var path := "%s/%02d_%s_%s.png" % [out, maps[index], str(game.map.map_name).to_snake_case(), tag]
	img.save_png(path)
	print("saved ", path)
