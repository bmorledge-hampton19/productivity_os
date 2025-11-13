extends Node

enum Scene {
	SPLASH_SCREEN,
	MAIN,
	GAME_OVER,
}

const PACKED_SCENES := {
	Scene.SPLASH_SCREEN : preload("res://splash_screen/splash_screen.tscn"),
	Scene.MAIN : preload("res://scenes/productivity_os.tscn")
}

func transitionToScene(scene: Scene):
	get_tree().change_scene_to_packed(PACKED_SCENES[scene])