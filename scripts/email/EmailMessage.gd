class_name EmailMessage extends RefCounted

var subject: String
var contents: String
var options: Dictionary[String,Callable]
var option_selected: bool

# Called when the node enters the scene tree for the first time.
func _init(p_subject: String, p_contents: String, p_options: Dictionary[String,Callable] = {}):
	subject = p_subject
	contents = p_contents
	options = p_options
