extends Node

var samples: Dictionary = {}
var voices: Array[AudioStreamPlayer] = []
var next := 0

func _ready() -> void:
	for i in 5:
		var player := AudioStreamPlayer.new()
		add_child(player)
		voices.append(player)
	var specs := {
		"attack":[290,70,0.12,0.45], "roll":[170,75,0.19,0.55],
		"parry":[620,330,0.1,0.12], "deflect":[1080,690,0.31,0.10],
		"impact":[145,42,0.13,0.50], "hurt":[125,45,0.24,0.40],
		"tell":[320,480,0.12,0.02], "rest":[392,784,0.46,0.01],
		"rank":[520,1040,0.6,0.0]
	}
	for key: String in specs:
		var spec: Array = specs[key]
		samples[key] = make_sample(spec[0],spec[1],spec[2],spec[3])

func make_sample(start: float, finish: float, seconds: float, noise: float) -> AudioStreamWAV:
	var rate := 22050
	var frames := int(seconds*rate)
	var bytes := PackedByteArray()
	bytes.resize(frames*2)
	var angle := 0.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 109
	for i in frames:
		var t := float(i)/frames
		angle += TAU * lerpf(start,finish,t)/rate
		var tone := sin(angle) * 0.8 + sin(angle*2.03)*0.2
		var amplitude := lerpf(tone,rng.randf_range(-1,1),noise)
		var volume := minf(t*35,1)*pow(1-t,2.2)
		bytes.encode_s16(i*2,int(5500*amplitude*volume))
	var sample := AudioStreamWAV.new()
	sample.format = AudioStreamWAV.FORMAT_16_BITS
	sample.mix_rate = rate
	sample.data = bytes
	return sample

func play(cue: String) -> void:
	if samples.has(cue):
		voices[next].stream = samples[cue]
		voices[next].play()
		next = (next+1)%voices.size()
