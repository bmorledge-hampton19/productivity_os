class_name WindowData extends Resource

@export var id: GE.WindowID
@export var category: GE.WindowCategory
@export var upgrade_descriptor: String

@export var tier: int
@export var cost: float
@export var required_rank: int 
@export var permanent: bool

@export var upgrades: Array[GE.WindowID]
@export var icon: Texture2D