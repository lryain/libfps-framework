extends TextureProgressBar


var direction = true

func _process(delta):
	if direction:
		if value < 100:
			value += 0.5
		else:
			value = 0
