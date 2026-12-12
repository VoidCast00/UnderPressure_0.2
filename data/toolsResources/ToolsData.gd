extends Resource

class_name ToolsData

@export var toolName: String
@export var icon: Texture2D
@export var tool: PackedScene
@export var toolType: Inventory.MINING_TOOL
@export var spawnPoint: String #name of the Marker2D in Player/SpawnPoints (empty = Player/Tool)
