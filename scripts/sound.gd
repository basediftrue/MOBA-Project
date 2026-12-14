extends Node
## Short, original synthesized cues. No audio files or external plugins.
var pool = []
var clips = {}
var index = 0

func _ready():
	for i in 8:
		var voice = AudioStreamPlayer.new()
		voice.volume_db = -10
		add_child(voice)
		pool.append(voice)
	clips.attack = tone([650,380],0.055,0.22)
	clips.burst = tone([277,196,131],0.09,0.5)
	clips.blink = tone([550,830],0.08,0.3)
	clips.warn = tone([311,311],0.14,0.55)
	clips.loot = tone([659,988],0.115,0.42)
	clips.prize = tone([392,494,587,784,988,1175],0.125,0.5)
	clips.down = tone([330,277,220,165],0.15,0.45)

func tone(notes,duration,volume):
	var sound = AudioStreamWAV.new()
	sound.format = AudioStreamWAV.FORMAT_16_BITS
	sound.mix_rate = 22050
	var frames = int(sound.mix_rate * duration)
	var data = PackedByteArray()
	data.resize(frames * 2 * notes.size())
	for j in notes.size():
		for i in frames:
			var phase = TAU * notes[j] * i / sound.mix_rate
			var envelope = sin(PI * i / frames)
			var v = (sin(phase)*0.76+sin(phase*2)*0.19) * volume * envelope
			data.encode_s16((j*frames+i)*2,int(v*32767))
	sound.data = data
	return sound

func play_effect(key):
	pool[index].stream = clips[key]
	pool[index].play()
	index = (index+1) % pool.size()
