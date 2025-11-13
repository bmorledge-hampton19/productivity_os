class_name OneShotAudio extends AudioStreamPlayer2D

func init(p_stream: AudioStream, p_volume_linear: float = 1):
	stream = p_stream
	volume_linear = p_volume_linear
	finished.connect(selfDestruct)
	play()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func selfDestruct():
	queue_free()