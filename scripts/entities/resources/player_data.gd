@tool
class_name PlayerData
extends CharacterGame

enum PlayerGenderID{MALE, FEMALE}

@export var bag: Dictionary
@export var PlayerGender: PlayerGenderID = PlayerGenderID.MALE
