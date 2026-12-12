class_name MusicID
extends RefCounted

# ============================================================
# BATTLE BGM
# ============================================================
enum BattleMusicID {
	BGM_BATTLE_CHAMPION = 0,
	BGM_BATTLE_ELITE = 1,
	BGM_BATTLE_FRONTIER = 2,
	BGM_BATTLE_GYM_LEADER = 3,
	BGM_BATTLE_LOW_HP = 4,
	BGM_BATTLE_ROAMING = 5,
	BGM_BATTLE_TRAINER = 6,
	BGM_BATTLE_VICTORY_LEADER = 7,
	BGM_BATTLE_VICTORY_TRAINER = 8,
	BGM_BATTLE_VICTORY_WILD = 9,
	BGM_BATTLE_VICTORY = 10,
	BGM_BATTLE_WILD = 11,

	BGM_RAID_BASIC_ADVENTURE = 12,
	BGM_RAID_BASIC_BATTLE_1 = 13,
	BGM_RAID_BASIC_BATTLE_2 = 14,
	BGM_RAID_BASIC_CAPTURE = 15,

	BGM_RAID_MAX_ADVENTURE = 16,
	BGM_RAID_MAX_BATTLE_1 = 17,
	BGM_RAID_MAX_BATTLE_2 = 18,
	BGM_RAID_MAX_BATTLE_3 = 19,
	BGM_RAID_MAX_CAPTURE = 20,

	BGM_RAID_TERA_ADVENTURE = 21,
	BGM_RAID_TERA_BATTLE_1 = 22,
	BGM_RAID_TERA_BATTLE_2 = 23,
	BGM_RAID_TERA_BATTLE_3 = 24,
	BGM_RAID_TERA_CAPTURE = 25,

	BGM_RAID_ULTRA_ADVENTURE = 26,
	BGM_RAID_ULTRA_BATTLE_1 = 27,
	BGM_RAID_ULTRA_BATTLE_2 = 28,
	BGM_RAID_ULTRA_BATTLE_3 = 29,
	BGM_RAID_ULTRA_CAPTURE = 30,

	BGM_TRIPLE_TRIAD = 31,
}

const BATTLE_MUSIC_PATH: Dictionary = {
	BattleMusicID.BGM_BATTLE_CHAMPION: "res://sfx/bgm/Battle Champion.ogg",
	BattleMusicID.BGM_BATTLE_ELITE: "res://sfx/bgm/Battle Elite.ogg",
	BattleMusicID.BGM_BATTLE_FRONTIER: "res://sfx/bgm/Battle Frontier.ogg",
	BattleMusicID.BGM_BATTLE_GYM_LEADER: "res://sfx/bgm/Battle Gym Leader.ogg",
	BattleMusicID.BGM_BATTLE_LOW_HP: "res://sfx/bgm/Battle low HP.ogg",
	BattleMusicID.BGM_BATTLE_ROAMING: "res://sfx/bgm/Battle roaming.ogg",
	BattleMusicID.BGM_BATTLE_TRAINER: "res://sfx/bgm/Battle trainer.ogg",
	BattleMusicID.BGM_BATTLE_VICTORY_LEADER: "res://sfx/bgm/Battle victory leader.ogg",
	BattleMusicID.BGM_BATTLE_VICTORY_TRAINER: "res://sfx/bgm/Battle victory trainer.ogg",
	BattleMusicID.BGM_BATTLE_VICTORY_WILD: "res://sfx/bgm/Battle victory wild.ogg",
	BattleMusicID.BGM_BATTLE_VICTORY: "res://sfx/bgm/Battle victory.ogg",
	BattleMusicID.BGM_BATTLE_WILD: "res://sfx/bgm/Battle wild.ogg",

	BattleMusicID.BGM_RAID_BASIC_ADVENTURE: "res://sfx/bgm/Raid (Basic) adventure.ogg",
	BattleMusicID.BGM_RAID_BASIC_BATTLE_1: "res://sfx/bgm/Raid (Basic) battle v1.ogg",
	BattleMusicID.BGM_RAID_BASIC_BATTLE_2: "res://sfx/bgm/Raid (Basic) battle v2.ogg",
	BattleMusicID.BGM_RAID_BASIC_CAPTURE: "res://sfx/bgm/Raid (Basic) capture.ogg",

	BattleMusicID.BGM_RAID_MAX_ADVENTURE: "res://sfx/bgm/Raid (Max) adventure.ogg",
	BattleMusicID.BGM_RAID_MAX_BATTLE_1: "res://sfx/bgm/Raid (Max) battle v1.ogg",
	BattleMusicID.BGM_RAID_MAX_BATTLE_2: "res://sfx/bgm/Raid (Max) battle v2.ogg",
	BattleMusicID.BGM_RAID_MAX_BATTLE_3: "res://sfx/bgm/Raid (Max) battle v3.ogg",
	BattleMusicID.BGM_RAID_MAX_CAPTURE: "res://sfx/bgm/Raid (Max) capture.ogg",

	BattleMusicID.BGM_RAID_TERA_ADVENTURE: "res://sfx/bgm/Raid (Tera) adventure.ogg",
	BattleMusicID.BGM_RAID_TERA_BATTLE_1: "res://sfx/bgm/Raid (Tera) battle v1.ogg",
	BattleMusicID.BGM_RAID_TERA_BATTLE_2: "res://sfx/bgm/Raid (Tera) battle v2.ogg",
	BattleMusicID.BGM_RAID_TERA_BATTLE_3: "res://sfx/bgm/Raid (Tera) battle v3.ogg",
	BattleMusicID.BGM_RAID_TERA_CAPTURE: "res://sfx/bgm/Raid (Tera) capture.ogg",

	BattleMusicID.BGM_RAID_ULTRA_ADVENTURE: "res://sfx/bgm/Raid (Ultra) adventure.ogg",
	BattleMusicID.BGM_RAID_ULTRA_BATTLE_1: "res://sfx/bgm/Raid (Ultra) battle v1.ogg",
	BattleMusicID.BGM_RAID_ULTRA_BATTLE_2: "res://sfx/bgm/Raid (Ultra) battle v2.ogg",
	BattleMusicID.BGM_RAID_ULTRA_BATTLE_3: "res://sfx/bgm/Raid (Ultra) battle v3.ogg",
	BattleMusicID.BGM_RAID_ULTRA_CAPTURE: "res://sfx/bgm/Raid (Ultra) capture.ogg",

	BattleMusicID.BGM_TRIPLE_TRIAD: "res://sfx/bgm/Triple Triad.ogg",
}


# ============================================================
# MUSIC EFFECTS
# ============================================================

enum MusicEffectID {
	ME_BERRY_GET = 0,
	ME_BUG_CATCHING_3RD = 1,
	ME_EVOLUTION_START = 2,
	ME_FORGET_MOVE = 3,
	ME_GUI_SAVE_GAME = 4,
	ME_ITEM_GET = 5,
	ME_KEY_ITEM_GET = 6,
	ME_PKMN_HEALING = 7,
	ME_SLOTS_BIG_WIN = 8,
	ME_SLOTS_WIN = 9,
	ME_VOLTORB_FLIP_WIN = 10,
	ME_BATTLE_CAPTURE_SUCCESS = 11,
}

const MUSIC_EFFECT_PATH: Dictionary = {
	MusicEffectID.ME_BERRY_GET: "res://sfx/me/Berry get.ogg",
	MusicEffectID.ME_BUG_CATCHING_3RD: "res://sfx/me/Bug catching 3rd.ogg",
	MusicEffectID.ME_EVOLUTION_START: "res://sfx/me/Evolution start.ogg",
	MusicEffectID.ME_FORGET_MOVE: "res://sfx/me/Forget move.ogg",
	MusicEffectID.ME_GUI_SAVE_GAME: "res://sfx/me/GUI save game.ogg",
	MusicEffectID.ME_ITEM_GET: "res://sfx/me/Item get.ogg",
	MusicEffectID.ME_KEY_ITEM_GET: "res://sfx/me/Key item get.ogg",
	MusicEffectID.ME_PKMN_HEALING: "res://sfx/me/Pkmn healing.ogg",
	MusicEffectID.ME_SLOTS_BIG_WIN: "res://sfx/me/Slots big win.ogg",
	MusicEffectID.ME_SLOTS_WIN: "res://sfx/me/Slots win.ogg",
	MusicEffectID.ME_VOLTORB_FLIP_WIN: "res://sfx/me/Voltorb Flip win.ogg",
	MusicEffectID.ME_BATTLE_CAPTURE_SUCCESS: "res://sfx/me/Battle capture success.ogg",
}


# ============================================================
# SOUND EFFECTS
# ============================================================

enum SoundEffectID {
	SE_BATTLE_ABILITY = 0,
	SE_BATTLE_BALL_DROP = 1,
	SE_BATTLE_BALL_HIT = 2,
	SE_BATTLE_BALL_SHAKE = 3,
	SE_BATTLE_CATCH_CLICK = 4,
	SE_BATTLE_CRITICAL_CATCH_THROW = 5,
	SE_BATTLE_DAMAGE_NORMAL = 6,
	SE_BATTLE_DAMAGE_SUPER = 7,
	SE_BATTLE_DAMAGE_WEAK = 8,
	SE_BATTLE_FLEE = 9,
	SE_BATTLE_ITEM = 10,
	SE_BATTLE_JUMP_TO_BALL = 11,
	SE_BATTLE_RECALL = 12,
	SE_BATTLE_THROW = 13,

	SE_BICYCLE = 14,
	SE_CUT = 15,
	SE_DOOR_ENTER = 16,
	SE_DOOR_EXIT = 17,
	SE_DOOR_SLIDE = 18,
	SE_ELEVATOR_END = 19,
	SE_EXCLAIM = 20,
	SE_FLY = 21,
	SE_HEADBUTT = 22,
	SE_ITEMFINDER = 23,
	SE_PLAYER_BUMP = 24,
	SE_PLAYER_FALL = 25,
	SE_PLAYER_JUMP = 26,
	SE_POISON_STEP = 27,
	SE_REPEL = 28,
	SE_ROCK_SMASH = 29,
	SE_STRENGTH_PUSH = 30,
	SE_SWEET_SCENT = 31,
	SE_SHOUT = 32,

	SE_DX_ACTION = 33,
	SE_DX_ACTION_BUTTON = 34,
	SE_GUI_BAG_CURSOR = 35,
	SE_GUI_BAG_POCKET = 36,
	SE_GUI_MENU_CLOSE = 37,
	SE_GUI_MENU_OPEN = 38,
	SE_GUI_NAMING_CONFIRM = 39,
	SE_GUI_NAMING_TAB_SWAP_END = 40,
	SE_GUI_NAMING_TAB_SWAP_START = 41,
	SE_GUI_PARTY_SWITCH = 42,
	SE_GUI_POKEDEX_OPEN = 43,
	SE_GUI_SAVE_CHOICE = 44,
	SE_GUI_SEL_BUZZER = 45,
	SE_GUI_SEL_CANCEL = 46,
	SE_GUI_SEL_CURSOR = 47,
	SE_GUI_SEL_DECISION = 48,
	SE_GUI_STORAGE_HIDE_PARTY_PANEL = 49,
	SE_GUI_STORAGE_PICK_UP = 50,
	SE_GUI_STORAGE_PUT_DOWN = 51,
	SE_GUI_STORAGE_SHOW_PARTY_PANEL = 52,
	SE_GUI_SUMMARY_CHANGE_PAGE = 53,
	SE_GUI_TRAINER_CARD_OPEN = 54,

	SE_PKMN_EXP_FULL = 55,
	SE_PKMN_EXP_GAIN = 56,
	SE_PKMN_FAINT = 57,
	SE_PKMN_LEVEL_UP = 58,
	SE_PKMN_MOVE_LEARNT = 59,
	SE_USE_ITEM_IN_PARTY = 60,

	SE_PC_ACCESS = 61,
	SE_PC_CLOSE = 62,
	SE_PC_OPEN = 63,
	SE_MART_BUY_ITEM = 64,
	SE_VENDING_MACHINE_DISPENSE = 65,
	SE_WATER_BERRY_PLANT = 66,
	SE_SAFARI_ZONE_END = 67,
	SE_VS_FLASH = 68,
	SE_VS_SWORD = 69,
	SE_Z_MOVE_TITLE = 70,

	SE_MINING_COLLAPSE = 71,
	SE_MINING_CURSOR = 72,
	SE_MINING_FOUND_ALL = 73,
	SE_MINING_HAMMER = 74,
	SE_MINING_IRON = 75,
	SE_MINING_ITEM_GET = 76,
	SE_MINING_PICK = 77,
	SE_MINING_PING = 78,
	SE_MINING_REVEAL = 79,
	SE_MINING_REVEAL_FULL = 80,
	SE_MINING_TOOL_CHANGE = 81,

	SE_SLOTS_COIN = 82,
	SE_SLOTS_STOP = 83,
	SE_TILE_GAME_CURSOR = 84,
	SE_VOLTORB_FLIP_EXPLOSION = 85,
	SE_VOLTORB_FLIP_GAIN_COINS = 86,
	SE_VOLTORB_FLIP_LEVEL_DOWN = 87,
	SE_VOLTORB_FLIP_LEVEL_UP = 88,
	SE_VOLTORB_FLIP_MARK = 89,
	SE_VOLTORB_FLIP_POINT = 90,
	SE_VOLTORB_FLIP_TILE = 91,
}

const SOUND_EFFECT_PATH: Dictionary = {
	SoundEffectID.SE_BATTLE_ABILITY: "res://sfx/se/Battle ability.ogg",
	SoundEffectID.SE_BATTLE_BALL_DROP: "res://sfx/se/Battle ball drop.ogg",
	SoundEffectID.SE_BATTLE_BALL_HIT: "res://sfx/se/Battle ball hit.ogg",
	SoundEffectID.SE_BATTLE_BALL_SHAKE: "res://sfx/se/Battle ball shake.ogg",
	SoundEffectID.SE_BATTLE_CATCH_CLICK: "res://sfx/se/Battle catch click.ogg",
	SoundEffectID.SE_BATTLE_CRITICAL_CATCH_THROW: "res://sfx/se/Battle critical catch throw.ogg",
	SoundEffectID.SE_BATTLE_DAMAGE_NORMAL: "res://sfx/se/Battle damage normal.ogg",
	SoundEffectID.SE_BATTLE_DAMAGE_SUPER: "res://sfx/se/Battle damage super.ogg",
	SoundEffectID.SE_BATTLE_DAMAGE_WEAK: "res://sfx/se/Battle damage weak.ogg",
	SoundEffectID.SE_BATTLE_FLEE: "res://sfx/se/Battle flee.ogg",
	SoundEffectID.SE_BATTLE_ITEM: "res://sfx/se/Battle item.ogg",
	SoundEffectID.SE_BATTLE_JUMP_TO_BALL: "res://sfx/se/Battle jump to ball.ogg",
	SoundEffectID.SE_BATTLE_RECALL: "res://sfx/se/Battle recall.ogg",
	SoundEffectID.SE_BATTLE_THROW: "res://sfx/se/Battle throw.ogg",

	SoundEffectID.SE_BICYCLE: "res://sfx/se/Bicycle.ogg",
	SoundEffectID.SE_CUT: "res://sfx/se/Cut.ogg",
	SoundEffectID.SE_DOOR_ENTER: "res://sfx/se/Door enter.ogg",
	SoundEffectID.SE_DOOR_EXIT: "res://sfx/se/Door exit.ogg",
	SoundEffectID.SE_DOOR_SLIDE: "res://sfx/se/Door slide.ogg",
	SoundEffectID.SE_ELEVATOR_END: "res://sfx/se/Elevator end.ogg",
	SoundEffectID.SE_EXCLAIM: "res://sfx/se/Exclaim.ogg",
	SoundEffectID.SE_FLY: "res://sfx/se/Fly.ogg",
	SoundEffectID.SE_HEADBUTT: "res://sfx/se/Headbutt.ogg",
	SoundEffectID.SE_ITEMFINDER: "res://sfx/se/Itemfinder.ogg",
	SoundEffectID.SE_PLAYER_BUMP: "res://sfx/se/Player bump.ogg",
	SoundEffectID.SE_PLAYER_FALL: "res://sfx/se/Player fall.ogg",
	SoundEffectID.SE_PLAYER_JUMP: "res://sfx/se/Player jump.ogg",
	SoundEffectID.SE_POISON_STEP: "res://sfx/se/Poison step.ogg",
	SoundEffectID.SE_REPEL: "res://sfx/se/Repel.ogg",
	SoundEffectID.SE_ROCK_SMASH: "res://sfx/se/Rock Smash.ogg",
	SoundEffectID.SE_STRENGTH_PUSH: "res://sfx/se/Strength push.ogg",
	SoundEffectID.SE_SWEET_SCENT: "res://sfx/se/Sweet Scent.ogg",
	SoundEffectID.SE_SHOUT: "res://sfx/se/shout.ogg",

	SoundEffectID.SE_DX_ACTION: "res://sfx/se/DX Action.ogg",
	SoundEffectID.SE_DX_ACTION_BUTTON: "res://sfx/se/DX Action Button.ogg",
	SoundEffectID.SE_GUI_BAG_CURSOR: "res://sfx/se/GUI bag cursor.ogg",
	SoundEffectID.SE_GUI_BAG_POCKET: "res://sfx/se/GUI bag pocket.ogg",
	SoundEffectID.SE_GUI_MENU_CLOSE: "res://sfx/se/GUI menu close.ogg",
	SoundEffectID.SE_GUI_MENU_OPEN: "res://sfx/se/GUI menu open.ogg",
	SoundEffectID.SE_GUI_NAMING_CONFIRM: "res://sfx/se/GUI naming confirm.ogg",
	SoundEffectID.SE_GUI_NAMING_TAB_SWAP_END: "res://sfx/se/GUI naming tab swap end.ogg",
	SoundEffectID.SE_GUI_NAMING_TAB_SWAP_START: "res://sfx/se/GUI naming tab swap start.ogg",
	SoundEffectID.SE_GUI_PARTY_SWITCH: "res://sfx/se/GUI party switch.ogg",
	SoundEffectID.SE_GUI_POKEDEX_OPEN: "res://sfx/se/GUI pokedex open.ogg",
	SoundEffectID.SE_GUI_SAVE_CHOICE: "res://sfx/se/GUI save choice.ogg",
	SoundEffectID.SE_GUI_SEL_BUZZER: "res://sfx/se/GUI sel buzzer.ogg",
	SoundEffectID.SE_GUI_SEL_CANCEL: "res://sfx/se/GUI sel cancel.ogg",
	SoundEffectID.SE_GUI_SEL_CURSOR: "res://sfx/se/GUI sel cursor.ogg",
	SoundEffectID.SE_GUI_SEL_DECISION: "res://sfx/se/GUI sel decision.ogg",
	SoundEffectID.SE_GUI_STORAGE_HIDE_PARTY_PANEL: "res://sfx/se/GUI storage hide party panel.ogg",
	SoundEffectID.SE_GUI_STORAGE_PICK_UP: "res://sfx/se/GUI storage pick up.ogg",
	SoundEffectID.SE_GUI_STORAGE_PUT_DOWN: "res://sfx/se/GUI storage put down.ogg",
	SoundEffectID.SE_GUI_STORAGE_SHOW_PARTY_PANEL: "res://sfx/se/GUI storage show party panel.ogg",
	SoundEffectID.SE_GUI_SUMMARY_CHANGE_PAGE: "res://sfx/se/GUI summary change page.ogg",
	SoundEffectID.SE_GUI_TRAINER_CARD_OPEN: "res://sfx/se/GUI trainer card open.ogg",

	SoundEffectID.SE_PKMN_EXP_FULL: "res://sfx/se/Pkmn exp full.ogg",
	SoundEffectID.SE_PKMN_EXP_GAIN: "res://sfx/se/Pkmn exp gain.ogg",
	SoundEffectID.SE_PKMN_FAINT: "res://sfx/se/Pkmn faint.ogg",
	SoundEffectID.SE_PKMN_LEVEL_UP: "res://sfx/se/Pkmn level up.ogg",
	SoundEffectID.SE_PKMN_MOVE_LEARNT: "res://sfx/se/Pkmn move learnt.ogg",
	SoundEffectID.SE_USE_ITEM_IN_PARTY: "res://sfx/se/Use item in party.ogg",

	SoundEffectID.SE_PC_ACCESS: "res://sfx/se/PC access.ogg",
	SoundEffectID.SE_PC_CLOSE: "res://sfx/se/PC close.ogg",
	SoundEffectID.SE_PC_OPEN: "res://sfx/se/PC open.ogg",
	SoundEffectID.SE_MART_BUY_ITEM: "res://sfx/se/Mart buy item.ogg",
	SoundEffectID.SE_VENDING_MACHINE_DISPENSE: "res://sfx/se/Vending machine dispense.ogg",
	SoundEffectID.SE_WATER_BERRY_PLANT: "res://sfx/se/Water berry plant.ogg",
	SoundEffectID.SE_SAFARI_ZONE_END: "res://sfx/se/Safari Zone end.ogg",
	SoundEffectID.SE_VS_FLASH: "res://sfx/se/Vs flash.ogg",
	SoundEffectID.SE_VS_SWORD: "res://sfx/se/Vs sword.ogg",
	SoundEffectID.SE_Z_MOVE_TITLE: "res://sfx/se/Z-Move Title.ogg",

	SoundEffectID.SE_MINING_COLLAPSE: "res://sfx/se/Mining collapse.ogg",
	SoundEffectID.SE_MINING_CURSOR: "res://sfx/se/Mining cursor.ogg",
	SoundEffectID.SE_MINING_FOUND_ALL: "res://sfx/se/Mining found all.ogg",
	SoundEffectID.SE_MINING_HAMMER: "res://sfx/se/Mining hammer.ogg",
	SoundEffectID.SE_MINING_IRON: "res://sfx/se/Mining iron.ogg",
	SoundEffectID.SE_MINING_ITEM_GET: "res://sfx/se/Mining item get.ogg",
	SoundEffectID.SE_MINING_PICK: "res://sfx/se/Mining pick.ogg",
	SoundEffectID.SE_MINING_PING: "res://sfx/se/Mining ping.ogg",
	SoundEffectID.SE_MINING_REVEAL: "res://sfx/se/Mining reveal.ogg",
	SoundEffectID.SE_MINING_REVEAL_FULL: "res://sfx/se/Mining reveal full.ogg",
	SoundEffectID.SE_MINING_TOOL_CHANGE: "res://sfx/se/Mining tool change.ogg",
	SoundEffectID.SE_SLOTS_COIN: "res://sfx/se/Slots coin.ogg",
	SoundEffectID.SE_SLOTS_STOP: "res://sfx/se/Slots stop.ogg",
	SoundEffectID.SE_TILE_GAME_CURSOR: "res://sfx/se/Tile Game cursor.ogg",
	SoundEffectID.SE_VOLTORB_FLIP_EXPLOSION: "res://sfx/se/Voltorb Flip explosion.ogg",
	SoundEffectID.SE_VOLTORB_FLIP_GAIN_COINS: "res://sfx/se/Voltorb Flip gain coins.ogg",
	SoundEffectID.SE_VOLTORB_FLIP_LEVEL_DOWN: "res://sfx/se/Voltorb Flip level down.ogg",
	SoundEffectID.SE_VOLTORB_FLIP_LEVEL_UP: "res://sfx/se/Voltorb Flip level up.ogg",
	SoundEffectID.SE_VOLTORB_FLIP_MARK: "res://sfx/se/Voltorb Flip mark.ogg",
	SoundEffectID.SE_VOLTORB_FLIP_POINT: "res://sfx/se/Voltorb Flip point.ogg",
	SoundEffectID.SE_VOLTORB_FLIP_TILE: "res://sfx/se/Voltorb Flip tile.ogg",
}


# ============================================================
# MAP / FIELD BGM
# ============================================================

enum MapMusicID {
	BGM_NONE = 0,

	BGM_CEDOLAN_CITY = 1,
	BGM_LAPPET_TOWN = 2,
	BGM_LERUCEAN_TOWN = 3,
	BGM_TIALL = 4,

	BGM_ROUTE_1 = 5,
	BGM_ROUTE_2 = 6,
	BGM_ROUTE_3 = 7,

	BGM_POKE_CENTER = 8,
	BGM_POKE_MART = 9,
	BGM_GYM = 10,
	BGM_LAB = 11,
	BGM_GAME_CORNER = 12,
	BGM_HALL_OF_FAME = 13,
	BGM_INDIGO_PLATEAU = 14,

	BGM_CAVE = 15,
	BGM_ISLANDS = 16,
	BGM_NATURAL_PARK = 17,
	BGM_SAFARI_ZONE = 18,
	BGM_SAFARI_ZONE_EXTERIOR = 19,
	BGM_SURFING = 20,
	BGM_UNDERWATER = 21,
	BGM_BICYCLE = 22,
	BGM_BICYCLE_NIGHT = 23,

	BGM_TITLE = 24,
	BGM_NEW_START = 25,
	BGM_CREDITS = 26,
	BGM_EVOLUTION = 27,
	BGM_MYSTERY_GIFT = 28,

	BGM_RADIO_LULLABY = 29,
	BGM_RADIO_MARCH = 30,
	BGM_RADIO_OAK = 31,
}

const MAP_MUSIC_PATH: Dictionary = {
	MapMusicID.BGM_NONE: "",

	MapMusicID.BGM_CEDOLAN_CITY: "res://sfx/bgm/Cedolan City.ogg",
	MapMusicID.BGM_LAPPET_TOWN: "res://sfx/bgm/Lappet Town.ogg",
	MapMusicID.BGM_LERUCEAN_TOWN: "res://sfx/bgm/Lerucean Town.ogg",
	MapMusicID.BGM_TIALL: "res://sfx/bgm/Tiall.ogg",

	MapMusicID.BGM_ROUTE_1: "res://sfx/bgm/Route 1.ogg",
	MapMusicID.BGM_ROUTE_2: "res://sfx/bgm/Route 2.ogg",
	MapMusicID.BGM_ROUTE_3: "res://sfx/bgm/Route 3.ogg",

	MapMusicID.BGM_POKE_CENTER: "res://sfx/bgm/Poke Center.ogg",
	MapMusicID.BGM_POKE_MART: "res://sfx/bgm/Poke Mart.ogg",
	MapMusicID.BGM_GYM: "res://sfx/bgm/Gym.ogg",
	MapMusicID.BGM_LAB: "res://sfx/bgm/Lab.ogg",
	MapMusicID.BGM_GAME_CORNER: "res://sfx/bgm/Game Corner.ogg",
	MapMusicID.BGM_HALL_OF_FAME: "res://sfx/bgm/Hall of Fame.ogg",
	MapMusicID.BGM_INDIGO_PLATEAU: "res://sfx/bgm/Ingido Plateau.ogg",

	MapMusicID.BGM_CAVE: "res://sfx/bgm/Cave.ogg",
	MapMusicID.BGM_ISLANDS: "res://sfx/bgm/Islands.ogg",
	MapMusicID.BGM_NATURAL_PARK: "res://sfx/bgm/Natural Park.ogg",
	MapMusicID.BGM_SAFARI_ZONE: "res://sfx/bgm/Safari Zone.ogg",
	MapMusicID.BGM_SAFARI_ZONE_EXTERIOR: "res://sfx/bgm/Safari Zone exterior.ogg",
	MapMusicID.BGM_SURFING: "res://sfx/bgm/Surfing.ogg",
	MapMusicID.BGM_UNDERWATER: "res://sfx/bgm/Underwater.ogg",
	MapMusicID.BGM_BICYCLE: "res://sfx/bgm/Bicycle.ogg",
	MapMusicID.BGM_BICYCLE_NIGHT: "res://sfx/bgm/Bicycle_n.ogg",

	MapMusicID.BGM_TITLE: "res://sfx/bgm/Title.ogg",
	MapMusicID.BGM_NEW_START: "res://sfx/bgm/New Start.ogg",
	MapMusicID.BGM_CREDITS: "res://sfx/bgm/Credits.ogg",
	MapMusicID.BGM_EVOLUTION: "res://sfx/bgm/Evolution.ogg",
	MapMusicID.BGM_MYSTERY_GIFT: "res://sfx/bgm/Regalo Misterioso.ogg",

	MapMusicID.BGM_RADIO_LULLABY: "res://sfx/bgm/Radio - Lullaby.ogg",
	MapMusicID.BGM_RADIO_MARCH: "res://sfx/bgm/Radio - March.ogg",
	MapMusicID.BGM_RADIO_OAK: "res://sfx/bgm/Radio - Oak.ogg",
}


# ============================================================
# RESOLVERS
# ============================================================
static func BattleMusicPath(id: BattleMusicID) -> String:
	return str(BATTLE_MUSIC_PATH.get(id, ""))

static func MapMusicPath(id: MapMusicID) -> String:
	return str(MAP_MUSIC_PATH.get(id, ""))

static func MusicEffectPath(id: MusicEffectID) -> String:
	return str(MUSIC_EFFECT_PATH.get(id, ""))

static func SoundEffectPath(id: SoundEffectID) -> String:
	return str(SOUND_EFFECT_PATH.get(id, ""))

static func PathExists(path: String) -> bool:
	return not path.is_empty() and ResourceLoader.exists(path)



