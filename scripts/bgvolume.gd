extends RichTextLabel

var music_volume

func _ready():
	var slider = get_node("slider")
	music_volume = AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music"))
	slider.value = music_volume
	slider.value_changed.connect(change_value)

func change_value(value: float):
	music_volume = value
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Music"), music_volume)
