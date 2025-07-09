extends Resource
class_name GameConfig

@export var game_name: String = "default game"
@export var map_path: String
@export var map_uuid: UUID
@export var player_limit: int = 16
@export var game_mode_name: String = "default game mode"
@export var game_mode: GameMode
@export var time_limit_seconds: int = 600 # 10 minutes
@export var score_limit: int = 30 # this will probably varyu between game modes
@export var password_protected: bool = false # low security
@export var password_hash: int  # low security
@export var developer_mode: bool = false # allows players to execute development commands, do live balancing, A/B testing etc.
