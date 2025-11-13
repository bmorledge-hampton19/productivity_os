class_name EmailPreview extends Button

@export var read_icon: TextureRect
@export var subject: Label
@export var trash_button: Button
@export var trash_icon: TextureRect

var message: EmailMessage
var opened: bool

func _ready():
	pass


func init(p_message: EmailMessage, tier: int):
	message = p_message
	subject.text = message.subject
	(trash_icon.texture as AtlasTexture).region.position.x = 32*tier


func open() -> EmailMessage:
	(read_icon.texture as AtlasTexture).region.position.x = 32
	opened = true
	return message
