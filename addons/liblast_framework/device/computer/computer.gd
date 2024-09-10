class_name Computer
extends Device

@export var powered := false

@export var displays : Array[Display]
@export var application : PackedScene #the scene to play
@export var feeds : Array[Display]

func interact(who : Character):
	print(who, " interacted with ", self.name)
