@tool
class_name PlayerData
extends CharacterGame

enum PlayerGenderID{MALE = 0, FEMALE = 1}

@export var PlayerID: int = 0
@export var bag: Dictionary
@export var PlayerGender: PlayerGenderID = PlayerGenderID.MALE
