hPlayerNames = hPlayerNames or {
	[0] = "Bot 1",
	[1] = "Bot 2",
	[2] = "Bot 3",
	[3] = "Bot 4",
	[4] = "Bot 5"
}

HeroSlotColor = HeroSlotColor or {
    [0] = "#3375FF",
    [1] = "#66FFBF",
    [2] = "#BF00BF",
    [3] = "#F3F00B",
    [4] = "#FF6B00",
}

DiffColor = {}
DiffColor["Easy"] = "#5ebd51"
DiffColor["Medium"] = "#dbde54"
DiffColor["Hard"] = "#ff7e22"
DiffColor["Ultra"] = "#ff2222"

itemColor = {
    ["Mysterious Orb"] = "#bf009a",
    ["Arcane Matter"] = "#9486d9"
}

tierColors = {
	["Exalted"] = "#bf009a",
	["Arcane"] = "#9486d9",
	["Hallowed"] = "#a74abd"
}

npcToHeroName = {
	["npc_dota_hero_queenofpain"]			=		"Queen of Pain",
	["npc_dota_hero_antimage"]				=		"Anti-Mage",
	["npc_dota_hero_antimage_persona1"]		=		"Anti-Mage (Wei)",
	["npc_dota_hero_kunkka"]				=		"Kunkka",
	["npc_dota_hero_lina"]					=		"Lina",
	["npc_dota_hero_mirana"]				=		"Mirana",
	["npc_dota_hero_slardar"]				=		"Slardar",
	["npc_dota_hero_lion"]					=		"Lion",
	["npc_dota_hero_phantom_assassin"]		=		"Phantom Assassin",
	["npc_dota_hero_tidehunter"]			=		"Tidehunter",
	["npc_dota_hero_witch_doctor"]			=		"Witch Doctor",
	["npc_dota_hero_vengefulspirit"]		=		"Vengeful Spirit",
	["npc_dota_hero_juggernaut"]			=		"Juggernaut",
	["npc_dota_hero_earthshaker"]			=		"Earthshaker",
	["npc_dota_hero_pudge"]					=		"Pudge",
	["npc_dota_hero_bane"]					=		"Bane",
	["npc_dota_hero_crystal_maiden"]		=		"Crystal Maiden",
	["npc_dota_hero_sven"]					=		"Sven",
	["npc_dota_hero_skeleton_king"]			=		"Wraith King",
	["npc_dota_hero_storm_spirit"]			=		"Storm Spirit",
	["npc_dota_hero_sand_king"]				=		"Sand King",
	["npc_dota_hero_nevermore"]				=		"Shadow Fiend",
	["npc_dota_hero_drow_ranger"]			=		"Drow Ranger",
	["npc_dota_hero_axe"]					=		"Axe",
	["npc_dota_hero_bloodseeker"]			=		"Bloodseeker",
	["npc_dota_hero_phantom_lancer"]		=		"Phantom Lancer",
	["npc_dota_hero_razor"]					=		"Razor",
	["npc_dota_hero_morphling"]				=		"Morphling",
	["npc_dota_hero_zuus"]					=		"Zeus",
	["npc_dota_hero_tiny"]					=		"Tiny",
	["npc_dota_hero_puck"]					=		"Puck",
	["npc_dota_hero_windrunner"]			=		"Windranger",
	["npc_dota_hero_lich"]					=		"Lich",
	["npc_dota_hero_shadow_shaman"]			=		"Shadow Shaman",
	["npc_dota_hero_riki"]					=		"Riki",
	["npc_dota_hero_enigma"]				=		"Enigma",
	["npc_dota_hero_tinker"]				=		"Tinker",
	["npc_dota_hero_sniper"]				=		"Sniper",
	["npc_dota_hero_necrolyte"]				=		"Necrophos",
	["npc_dota_hero_warlock"]				=		"Warlock",
	["npc_dota_hero_beastmaster"]			=		"Beastmaster",
	["npc_dota_hero_venomancer"]			=		"Venomancer",
	["npc_dota_hero_faceless_void"]			=		"Faceless Void",
	["npc_dota_hero_death_prophet"]			=		"Death Prophet",
	["npc_dota_hero_pugna"]					=		"Pugna",
	["npc_dota_hero_templar_assassin"]		=		"Templar Assassin",
	["npc_dota_hero_viper"]					=		"Viper",
	["npc_dota_hero_luna"]					=		"Luna",
	["npc_dota_hero_dragon_knight"]			=		"Dragon Knight",
	["npc_dota_hero_dazzle"]				=		"Dazzle",
	["npc_dota_hero_rattletrap"]			=		"Clockwerk",
	["npc_dota_hero_leshrac"]				=		"Leshrac",
	["npc_dota_hero_furion"]				=		"Nature's Prophet",
	["npc_dota_hero_life_stealer"]			=		"Lifestealer",
	["npc_dota_hero_dark_seer"]				=		"Dark Seer",
	["npc_dota_hero_clinkz"]				=		"Clinkz",
	["npc_dota_hero_omniknight"]			=		"Omniknight",
	["npc_dota_hero_enchantress"]			=		"Enchantress",
	["npc_dota_hero_huskar"]				=		"Huskar",
	["npc_dota_hero_night_stalker"]			=		"Night Stalker",
	["npc_dota_hero_broodmother"]			=		"Broodmother",
	["npc_dota_hero_bounty_hunter"]			=		"Bounty Hunter",
	["npc_dota_hero_weaver"]				=		"Weaver",
	["npc_dota_hero_jakiro"]				=		"Jakiro",
	["npc_dota_hero_batrider"]				=		"Batrider",
	["npc_dota_hero_chen"]					=		"Chen",
	["npc_dota_hero_spectre"]				=		"Spectre",
	["npc_dota_hero_doom_bringer"]			=		"Doom",
	["npc_dota_hero_ancient_apparition"]	=		"Ancient Apparition",
	["npc_dota_hero_ursa"]					=		"Ursa",
	["npc_dota_hero_spirit_breaker"]		=		"Spirit Breaker",
	["npc_dota_hero_gyrocopter"]			=		"Gyrocopter",
	["npc_dota_hero_alchemist"]				=		"Alchemist",
	["npc_dota_hero_invoker"]				=		"Invoker",
	["npc_dota_hero_invoker_persona1"]		=		"Invoker (Kid)",
	["npc_dota_hero_silencer"]				=		"Silencer",
	["npc_dota_hero_obsidian_destroyer"]	=		"Outworld Devourer",
	["npc_dota_hero_lycan"]					=		"Lycan",
	["npc_dota_hero_brewmaster"]			=		"Brewmaster",
	["npc_dota_hero_shadow_demon"]			=		"Shadow Demon",
	["npc_dota_hero_lone_druid"]			=		"Lone Druid",
	["npc_dota_hero_chaos_knight"]			=		"Chaos Knight",
	["npc_dota_hero_treant"]				=		"Treant Protector",
	["npc_dota_hero_meepo"]					=		"Meepo",
	["npc_dota_hero_ogre_magi"]				=		"Ogre Magi",
	["npc_dota_hero_undying"]				=		"Undying",
	["npc_dota_hero_rubick"]				=		"Rubick",
	["npc_dota_hero_disruptor"]				=		"Disruptor",
	["npc_dota_hero_nyx_assassin"]			=		"Nyx Assassin",
	["npc_dota_hero_naga_siren"]			=		"Naga Siren",
	["npc_dota_hero_keeper_of_the_light"]	=		"Keeper of the Light",
	["npc_dota_hero_kez"]					=		"Kez",
	["npc_dota_hero_visage"]				=		"Visage",
	["npc_dota_hero_wisp"]					=		"Io",
	["npc_dota_hero_slark"]					=		"Slark",
	["npc_dota_hero_medusa"]				=		"Medusa",
	["npc_dota_hero_troll_warlord"]			=		"Troll Warlord",
	["npc_dota_hero_centaur"]				=		"Centaur Warrunner",
	["npc_dota_hero_magnataur"]				=		"Magnus",
	["npc_dota_hero_shredder"]				=		"Timbersaw",
	["npc_dota_hero_bristleback"]			=		"Bristleback",
	["npc_dota_hero_tusk"]					=		"Tusk",
	["npc_dota_hero_skywrath_mage"]			=		"Skywrath Mage",
	["npc_dota_hero_abaddon"]				=		"Abaddon",
	["npc_dota_hero_elder_titan"]			=		"Elder Titan",
	["npc_dota_hero_legion_commander"]		=		"Legion Commander",
	["npc_dota_hero_ember_spirit"]			=		"Ember Spirit",
	["npc_dota_hero_earth_spirit"]			=		"Earth Spirit",
	["npc_dota_hero_abyssal_underlord"]		=		"Underlord",
	["npc_dota_hero_phoenix"]				=		"Phoenix",
	["npc_dota_hero_terrorblade"]			=		"Terrorblade",
	["npc_dota_hero_oracle"]				=		"Oracle",
	["npc_dota_hero_techies"]				=		"Techies",
	["npc_dota_hero_winter_wyvern"]			=		"Winter Wyvern",
	["npc_dota_hero_arc_warden"]			=		"Arc Warden",
	["npc_dota_hero_monkey_king"]			=		"Monkey King",
	["npc_dota_hero_pangolier"]				=		"Pangolier",
	["npc_dota_hero_dark_willow"]			=		"Dark Willow",
	["npc_dota_hero_grimstroke"]			=		"Grimstroke",
	["npc_dota_hero_mars"]					=		"Mars",
	["npc_dota_hero_hoodwink"]				=		"Hoodwink",
	["npc_dota_hero_void_spirit"]			=		"Void Spirit",
	["npc_dota_hero_snapfire"]				=		"Snapfire",
	["npc_dota_hero_dawnbreaker"]			=		"Dawnbreaker",
	["npc_dota_hero_marci"]					=		"Marci",
	["npc_dota_hero_muerta"]				=		"Muerta",
	["npc_dota_hero_largo"]					=		"Largo",
}

BadgeColors = {
	[1] = "UnlockHeroBadgeTier BronzeTier",
	[2] = "UnlockHeroBadgeTier BronzeTier",
	[3] = "UnlockHeroBadgeTier SilverTier",
	[4] = "UnlockHeroBadgeTier SilverTier",
	[5] = "UnlockHeroBadgeTier GoldTier",
	[6] = "UnlockHeroBadgeTier GoldTier",
	[7] = "UnlockHeroBadgeTier PlatinumTier",
	[8] = "UnlockHeroBadgeTier MasterTier",
	[9] = "UnlockHeroBadgeTier GrandmasterTier",
}

EscalatingSounds = {
	[1] = "Escalating1",
	[2] = "Escalating2",
	[3] = "Escalating3",
	[4] = "Escalating4",
	[5] = "Escalating5",
	[6] = "Escalating6",
	[7] = "Escalating7",
	[8] = "Escalating8",
	[9] = "Escalating9",
}



sBossNameList = {
    ["npc_dota_creature_beast"] = true,
    ["npc_dota_creature_king_golem"] = true,
    ["npc_dota_creature_king_zombie"] = true,
    ["npc_dota_creature_king_spider"] = true,
    ["npc_dota_creature_roshan_boss"] = true,
    ["npc_dota_creature_big_nyx"] = true,
    ["npc_dota_creature_big_bear"] = true,
    ["npc_dota_creature_big_satyr"] = true,
    ["npc_dota_creature_ogre_boss"] = true,
    ["npc_dota_creature_stump"] = true,
    ["npc_dota_creature_king_treant"] = true,
    ["npc_dota_creature_great_hound"] = true,
    ["npc_dota_creature_disco_pony"] = true,
    ["npc_dota_creature_tiny_boss"] = true,
    ["npc_dota_creature_big_ghost"] = true,
    ["npc_dota_centaur_boss"] = true,
    ["npc_dota_creature_troll_warlord_boss"] = true,
    ["npc_dota_creature_fuck_you"] = true,
    ["npc_dota_creature_primordial_lifeform"] = true,
    ["npc_dota_creature_map_boss"] = true,
    ["npc_dota_creature_map_boss_2"] = true,
    ["npc_dota_creature_map_boss_legion"] = true
}

sBossMidLaneTowers = {
	["dota_goodguys_tower3_mid"] = true,
    ["dota_goodguys_tower4_top"] = true,
    ["dota_goodguys_tower4_bot"] = true,
}


nUpgradesCost = {
	["item_upgrade_tower_attribute"] = 400,
	["item_upgrade_multishot"] = 650,
	["item_upgrade_creep_count"] = 350,
	["item_upgrade_creep_attribute"] = 600,
	["item_upgrade_blessing"] = 325,
	["item_horde_repair_kit"] = 500,
}

nHUDUpgradesCost = {
	["tower_enhancer"] = 400,
	["tower_radiant_multi_shot"] = 650,
	["barracks_creep_number"] = 350,
	["barracks_creep_attributes"] = 600,
	["tower_aura"] = 325,
}

allowed_TP_orders = {
    [DOTA_UNIT_ORDER_STOP] = true,
    [DOTA_UNIT_ORDER_HOLD_POSITION] = true,
    [DOTA_UNIT_ORDER_TRAIN_ABILITY] = true,
    [DOTA_UNIT_ORDER_PURCHASE_ITEM] = true,
    [DOTA_UNIT_ORDER_SELL_ITEM] = true,
    [DOTA_UNIT_ORDER_MOVE_ITEM] = true,
    [DOTA_UNIT_ORDER_TRAIN_ABILITY] = true,
    [DOTA_UNIT_ORDER_EJECT_ITEM_FROM_STASH] = true,
    [DOTA_UNIT_ORDER_SET_ITEM_COMBINE_LOCK] = true,
    [DOTA_UNIT_ORDER_TAKE_ITEM_FROM_NEUTRAL_ITEM_STASH] = true,
    [DOTA_UNIT_ORDER_DISASSEMBLE_ITEM] = true,
    [DOTA_UNIT_ORDER_CAST_TOGGLE_AUTO] = true,
    [DOTA_UNIT_ORDER_GLYPH] = true,
    [DOTA_UNIT_ORDER_RADAR] = true,
    [DOTA_UNIT_ORDER_DROP_ITEM_AT_FOUNTAIN] = true
}

vDifficultyRewardModifier = {
	["Easy"] = 1.20,
	["Medium"] = 1.10,
	["Hard"] = 0.95,
	["Ultra"] = 0.9,
}

vEndingMusic = {
	[0] = {"DefendersWin", 255},
	[1] = {"DefendersWin_2", 170},
}

vCustomHeroes = {
	["npc_dota_hero_ceres"] = {
		["slots"] = {
			[0] = "head",
            [1] = "back",
            [2] = "weapon",
            [3] = "ability_ultimate",
		},
		["icon"] = "npc_dota_hero_muerta",
		["fullset"] = 807,
		["fullname"] = "Muerta's Mask",
		["weapon"] = 804
	},

	["npc_dota_hero_accursed_demon"] = {
		["slots"] = {
			[0] = "weapon",
            [1] = "head",
            [2] = "arms",
            [3] = "back",
            [4] = "legs",
		},
		["icon"] = "npc_dota_hero_accursed_demon",
		["fullset"] = 21397,
		["fullname"] = "Jagged Honor",
	},

	["npc_dota_hero_merlin"] = {
		["slots"] = {
			[0] = "head", -- the scarlet flare//queen of misrule
            [1] = "neck", -- glory of the elderflame//queen of misrule//
            [2] = "arms", -- glory of the elderflame
            [3] = "belt", --queen of misrule belt
		},
		["icon"] = "npc_dota_hero_merlin",
		["fullset"] = 21507,
		["fullname"] = "Queen of Misrule",
	},

	["npc_dota_hero_undead_bandit"] = {
		["slots"] = {
			[0] = "weapon",
            [1] = "head", 
            [2] = "back", 
            [3] = "arms", 
			[4] = "legs",
			[5] = "tail",
		},
		["icon"] = "npc_dota_hero_undead_bandit",
		["fullset"] = 21486,
		["fullname"] = "Origin of the Dark Oath",
	},
}

vCustomHeroWearableInit = {
    ["npc_dota_hero_sniper"] = "npc_dota_hero_ceres",
    ["npc_dota_hero_juggernaut"] = "npc_dota_hero_accursed_demon",
	["npc_dota_hero_lina"] = "npc_dota_hero_merlin",
	["npc_dota_hero_night_stalker"] = "npc_dota_hero_undead_bandit",
}

VOTEKICK_FAILED_NOT_ENOUGH_VOTES = 0
VOTEKICK_FAILED_DISAGREEMENT = 1
VOTEKICK_FAILED_SAME_PARTY = 2

VoteKickFailedMessage = {
	[VOTEKICK_FAILED_NOT_ENOUGH_VOTES] = "#votekick_fail_not_enough_votes",
	[VOTEKICK_FAILED_DISAGREEMENT] = "#votekick_fail_disagreement",
	[VOTEKICK_FAILED_SAME_PARTY] = "#votekick_fail_same_party",
}

AttributeFuncWrap = {
	[DOTA_ATTRIBUTE_STRENGTH] = 		function(hHero) return hHero:GetStrength() 		end,
	[DOTA_ATTRIBUTE_AGILITY] = 			function(hHero) return hHero:GetAgility() 		end,
	[DOTA_ATTRIBUTE_INTELLECT] = 		function(hHero) return hHero:GetIntellect(true) 	end,
}

ALLOWED_RUNES = {
	[0] = DOTA_RUNE_DOUBLEDAMAGE,
	[1] = DOTA_RUNE_ILLUSION,
	[2] = DOTA_RUNE_REGENERATION,
	[3] = DOTA_RUNE_ARCANE,
	[4] = DOTA_RUNE_SHIELD,
}