extends Node2D

@export var musicPlayer: AudioStreamPlayer2D
@export var soundEffectsNode: Node2D

@export var oneShotAudioPrefab: PackedScene

enum SoundEffect {
	NEW_EMAIL, DELETE_EMAIL,
	BUY, SELL, LEVEL_UP, UPGRADE, RANK_UP,
	SMALL_INCOME, SMALL_DEDUCTION,
	BUTTON_DOWN, BUTTON_UP,
	LEVER_1, LEVER_2
}

const SOUND_EFFECT_DIR := "res://audio/sound_effects/"
var sound_effects: Dictionary[SoundEffect, AudioStream] = {
	SoundEffect.NEW_EMAIL : preload(SOUND_EFFECT_DIR + "new_email.mp3"),
	SoundEffect.DELETE_EMAIL : preload(SOUND_EFFECT_DIR + "delete_email.wav"),

	SoundEffect.BUY : preload(SOUND_EFFECT_DIR + "buy.mp3"),
	SoundEffect.SELL : preload(SOUND_EFFECT_DIR + "sell.mp3"),
	SoundEffect.LEVEL_UP : preload(SOUND_EFFECT_DIR + "level_up.mp3"),
	SoundEffect.UPGRADE : preload(SOUND_EFFECT_DIR + "upgrade.mp3"),
	SoundEffect.RANK_UP : preload(SOUND_EFFECT_DIR + "rank_up.mp3"),

	SoundEffect.SMALL_INCOME : preload(SOUND_EFFECT_DIR + "small_income.mp3"),
	SoundEffect.SMALL_DEDUCTION : preload(SOUND_EFFECT_DIR + "small_deduction.wav"),

	SoundEffect.BUTTON_DOWN : preload(SOUND_EFFECT_DIR + "button_down.wav"),
	SoundEffect.BUTTON_UP : preload(SOUND_EFFECT_DIR + "button_up.wav"),

	SoundEffect.LEVER_1 : preload(SOUND_EFFECT_DIR + "lever_1.wav"),
	SoundEffect.LEVER_2 : preload(SOUND_EFFECT_DIR + "lever_2.wav"),
}

var sound_effect_volume: Dictionary[SoundEffect, float] = {

}

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	pass


func play_sound_effect(sound_effect: SoundEffect):
	var one_shot_audio: OneShotAudio = oneShotAudioPrefab.instantiate()
	var volume: float = sound_effect_volume[sound_effect] if sound_effect in sound_effect_volume else 1.0
	soundEffectsNode.add_child(one_shot_audio)
	one_shot_audio.init(sound_effects[sound_effect], volume)