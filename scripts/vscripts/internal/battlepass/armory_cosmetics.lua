sAbilityNameToIcon = {
	-- Axe
	["npc_dota_hero_axe"] = {
		["axe_horde_battle_rage"] = {
			["default"] = "axe_horde_battle_rage",
			["Mantle of the Cinder Baron"] = "axe_horde_battle_rage_cinder"
		},
		["axe_horde_counter_helix"] = {
			["default"] = "axe_counter_helix",
			["Axe Unleashed"] = "axe_counter_helix_unleashed"
		},
		["axe_horde_culling_blade"] = {
			["default"] = "axe_culling_blade",
			["Axe Unleashed"] = "axe_culling_blade_unleashed"
		}
	},

	-- Centaur
	["npc_dota_hero_centaur"] = {
		["centaur_horde_double_edge"] = {
			["default"] = "centaur_double_edge",
			["Infernal Menace"] = "centaur_double_edge_ti9"
		}
	},

	-- Drow Ranger
	["npc_dota_hero_drow_ranger"] = {
		["drow_ranger_horde_marksmanship"] = {
			["default"] = "drow_ranger_marksmanship",
			["Reaper's Wreath"] = "drow_ranger_marksmanship_ti9"
		}
	},

	-- Huskar
	["npc_dota_hero_huskar"] = {
		["huskar_life_break_lua"] = {
			["default"] = "huskar_life_break",
			["Searing Dominator"] = "huskar_life_break_alt"
		}
	},

	-- Outworld Destroyer
	["npc_dota_hero_obsidian_destroyer"] = {
		["obsidian_destroyer_horde_astral_imprisonment"] = {
			["default"] = "obsidian_destroyer_astral_imprisonment",
			["Shards of Exile"] = "obsidian_destroyer/shards_of_exile/obsidian_destroyer_astral_imprisonment",
			["Golden Shards of Exile"] = "obsidian_destroyer/shards_of_exile/obsidian_destroyer_gold_astral_imprisonment"
		},
		["obsidian_destroyer_horde_sanity_eclipse"] = {
			["default"] = "obsidian_destroyer_sanity_eclipse",
			["Astral Drift"] = "obsidian_destroyer/ti8_immortal_wings/obsidian_destroyer_sanity_eclipse_immortal"
		}
	},

	-- Legion Commander
	["npc_dota_hero_legion_commander"] = {
		["legion_commander_horde_duel"] = {
			["default"] = "legion_commander_duel",
			["Blades of Voth Domosh"] = "legion_commander_duel_alt1"
		}
	},

	-- Mars
	["npc_dota_hero_mars"] = {
		["mars_horde_spear"] = {
			["default"] = "mars_spear",
			["Progenitor's Bane"] = "mars/ti9_immortal_weapon/mars_spear_immortal",
			["Crimson Progenitor's Bane"] = "mars/ti9_immortal_weapon/mars_spear_immortal_crimson"
		}
	},

	-- Night Stalker
	["npc_dota_hero_night_stalker"] = {
		["night_stalker_horde_void"] = {
			["default"] = "night_stalker_void",
			["Span of Black Nihility"] = "night_stalker_void_alt",
		}
	},

	-- Sand King
	["npc_dota_hero_sand_king"] = {
		["sandking_horde_burrowstrike"] = {
			["default"] = "sandking_burrowstrike",
			["The Barren Crown"] = "sandking_burrowstrike_alt",
		}
	},

	-- Snapfire
	["npc_dota_hero_snapfire"] = {
		["snapfire_horde_lil_shredder"] = {
			["default"] = "snapfire_lil_shredder",
			["Desert Burn"] = "snapfire/snapfire_fall20_immortal_ability_icon/snapfire_fall20_immortal_lil_shredder",
		}
	},

	-- Undying
	["npc_dota_hero_undying"] = {
		["undying_horde_decay"] = {
			["default"] = "undying_decay",
			["Pale Augur"] = "undying/pale_augur/undying_decay",
		}
	},

	-- Wraith King
	["npc_dota_hero_skeleton_king"] = {
		["wraith_king_wraithfire_blast_lua"] = {
			["default"] = "skeleton_king_hellfire_blast",
			["Blistering Shade"] = "skeleton_king/blistering_shade/skeleton_king_hellfire_blast",
			["Blistering Shade of the Crimson Witness"] = "skeleton_king/blistering_shade/skeleton_king_hellfire_blast",
		}
	},

	-- Bounty Hunter
	["npc_dota_hero_bounty_hunter"] = {
		["bounty_hunter_horde_track"] = {
			["default"] = "bounty_hunter_track",
			["Hunter's Hoard"] = "bounty_hunter/hunters_hoard/bounty_hunter_track",
			["Hunter's Hoard of the Crimson Witness"] = "bounty_hunter/hunters_hoard/bounty_hunter_track",
		},

		["bounty_hunter_horde_jinada"] = {
			["default"] = "bounty_hunter_jinada",
			["Tines of Tybara"] = "bounty_hunter_jinada_ti9",
		}
	},

	-- Lina
	["npc_dota_hero_lina"] = {
		["lina_horde_laguna_blade"] = {
			["default"] = "lina_laguna_blade",
			["Disciple of the Wyrmwrought Flame"] = "lina/lina_ti6_immortal/lina_laguna_blade",
		},
	},

	-- Skywrath Mage
	["npc_dota_hero_skywrath_mage"] = {
		["skywrath_mage_mystic_flare_lua"] = {
			["default"] = "skywrath_mage_mystic_flare",
			["Empyrean"] = "skywrath_mage_mystic_flare_alt"
		},

		["skywrath_mage_horde_arcane_bolt"] = {
			["default"] = "skywrath_mage_arcane_bolt",
			["Flight of Epiphany"] = "skywrath_mage_arcane_bolt_ti9",
			["Golden Flight of Epiphany"] = "skywrath_mage_arcane_bolt_ti9_gold",
			["Crimson Flight of Epiphany"] = "skywrath_mage_arcane_bolt_ti9_crimson"
		},
	},

	-- Tinker
	["npc_dota_hero_tinker"] = {
		["tinker_horde_laser"] = {
			["default"] = "tinker_laser",
			["Arcanic Resonance Beam"] = "tinker/tinker_ti10_immortal_ability_icons/tinker_laser_ti10",
		},
	},
}

----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------

sIconToEffectPath = {
	-- Marksmanship
	["drow_ranger_marksmanship"] = 
	{
		"particles/units/heroes/hero_drow/drow_marksmanship_attack.vpcf",
		"particles/units/heroes/hero_drow/drow_marksmanship_frost_arrow.vpcf"
	},

	["drow_ranger_marksmanship_ti9"] = {
		"particles/econ/items/drow/drow_ti9_immortal/drow_ti9_marksman.vpcf",
		"particles/econ/items/drow/drow_ti9_immortal/drow_ti9_marksman_frost.vpcf"
	},

	-- Life Break
	["huskar_life_break"] = 
	{
		"particles/units/heroes/hero_huskar/huskar_life_break_cast.vpcf",
		"particles/units/heroes/hero_huskar/huskar_life_break_spellstart.vpcf",
		"particles/units/heroes/hero_huskar/huskar_life_break.vpcf"
	},

	["huskar_life_break_alt"] = 
	{
		"particles/econ/items/huskar/huskar_searing_dominator/huskar_searing_lifebreak_cast.vpcf",
		"particles/econ/items/huskar/huskar_searing_dominator/huskar_searing_lifebreak_spellstart.vpcf",
		"particles/econ/items/huskar/huskar_searing_dominator/huskar_searing_life_break.vpcf"
	},

	-- Astral Imprisonment
	["obsidian_destroyer_astral_imprisonment"] = 
	{
		"particles/units/heroes/hero_obsidian_destroyer/obsidian_destroyer_prison_start.vpcf",
		"particles/units/heroes/hero_obsidian_destroyer/obsidian_destroyer_prison.vpcf",
		"particles/units/heroes/hero_obsidian_destroyer/obsidian_destroyer_prison_ring.vpcf"
	},

	["obsidian_destroyer/shards_of_exile/obsidian_destroyer_astral_imprisonment"] = 
	{
		"particles/econ/items/outworld_devourer/od_shards_exile/od_shards_exile_prison_start.vpcf", 
		"particles/econ/items/outworld_devourer/od_shards_exile/od_shards_exile_prison.vpcf", 
		"particles/econ/items/outworld_devourer/od_shards_exile/od_shards_exile_prison_ring.vpcf"
	},

	["obsidian_destroyer/shards_of_exile/obsidian_destroyer_gold_astral_imprisonment"] =
	{
		"particles/econ/items/outworld_devourer/od_shards_exile_gold/od_shards_exile_prison_start_gold.vpcf",
		"particles/econ/items/outworld_devourer/od_shards_exile_gold/od_shards_exile_prison_gold.vpcf",
		"particles/econ/items/outworld_devourer/od_shards_exile_gold/od_shards_exile_prison_ring.vpcf"
	},

	-- Sanity's Eclipse
	["obsidian_destroyer_sanity_eclipse"] = {
		"particles/units/heroes/hero_obsidian_destroyer/obsidian_destroyer_sanity_eclipse_area.vpcf",
		"particles/units/heroes/hero_obsidian_destroyer/obsidian_destroyer_sanity_eclipse_damage.vpcf",
		"Hero_ObsidianDestroyer.SanityEclipse.Cast"
	},

	["obsidian_destroyer/ti8_immortal_wings/obsidian_destroyer_sanity_eclipse_immortal"] =
	{
		"particles/econ/items/outworld_devourer/od_ti8/od_ti8_santies_eclipse_area.vpcf",
		"particles/econ/items/outworld_devourer/od_ti8/od_ti8_sanity_eclipse_damage.vpcf",
		"Hero_ObsidianDestroyer.SanityEclipse.TI8"
	},

	-- Battle Rage
	["axe_horde_battle_rage"] = 
	{
		"particles/units/heroes/hero_axe/axe_battle_rage_cast.vpcf",
		"particles/units/heroes/hero_axe/axe_battle_rage.vpcf"
	},

	["axe_horde_battle_rage_cinder"] = 
	{
		"particles/econ/items/axe/axe_cinder/axe_cinder_battle_rage_cast.vpcf",
		"particles/econ/items/axe/axe_cinder/axe_cinder_battle_rage.vpcf"
	},

	-- Double Edge
	["centaur_double_edge"] = 
	{
		"particles/units/heroes/hero_centaur/centaur_double_edge_phase.vpcf",
		"particles/units/heroes/hero_centaur/centaur_double_edge.vpcf",
		"particles/units/heroes/hero_centaur/centaur_double_edge_body.vpcf",
		"Hero_Centaur.DoubleEdge.Precast",
		"Hero_Centaur.DoubleEdge",
	},

	["centaur_double_edge_ti9"] = 
	{
		"particles/econ/items/centaur/centaur_ti9/centaur_double_edge_phase_ti9.vpcf",
		"particles/econ/items/centaur/centaur_ti9/centaur_double_edge_ti9.vpcf",
		"particles/econ/items/centaur/centaur_ti9/centaur_double_edge_body_ti9.vpcf",
		"Hero_Centaur.DoubleEdge.Precast.TI9",
		"Hero_Centaur.DoubleEdge.TI9"
	},

	-- Legion's Duel
	["legion_commander_duel"] = 
	{
		"particles/units/heroes/hero_legion_commander/legion_duel_ring.vpcf",
		"Hero_LegionCommander.Duel.Cast",
		"HordeLegionCommander.DuelCast",
		"HordeLegionCommander.DuelFailure"

	},

	["legion_commander_duel_alt1"] = 
	{
		"particles/econ/items/legion/legion_weapon_voth_domosh/legion_duel_ring_arcana.vpcf",
		"Hero_LegionCommander.Duel.Cast.Arcana",
		"HordeLegionCommander.DuelCast_Arcana",
		"HordeLegionCommander.DuelFailure_Arcana"
	},


	-- Mars Spear
	["mars_spear"] = 
	{
		"particles/units/heroes/hero_mars/mars_spear.vpcf",
		"particles/units/heroes/hero_mars/mars_spear_impact.vpcf"
	},

	["mars/ti9_immortal_weapon/mars_spear_immortal"] = 
	{
		"particles/econ/items/mars/mars_ti9_immortal/mars_ti9_immortal_spear.vpcf",
		"particles/econ/items/mars/mars_ti9_immortal/mars_ti9_immortal_spear_impact.vpcf"
	},

	["mars/ti9_immortal_weapon/mars_spear_immortal_crimson"] = 
	{
		"particles/econ/items/mars/mars_ti9_immortal/mars_ti9_immortal_crimson_spear.vpcf",
		"particles/econ/items/mars/mars_ti9_immortal/mars_ti9_immortal_crimson_spear_impact.vpcf"
	},

	-- NS Void
	["night_stalker_void"] = 
	{
		"particles/units/heroes/hero_night_stalker/nightstalker_void_hit.vpcf",
		"particles/units/heroes/hero_night_stalker/nightstalker_void.vpcf",
		"Hero_Nightstalker.Void"
	},

	["night_stalker_void_alt"] = 
	{
		"particles/econ/items/nightstalker/nightstalker_black_nihility/nightstalker_black_nihility_void_hit.vpcf",
		"particles/econ/items/nightstalker/nightstalker_black_nihility/nightstalker_black_nihility_void.vpcf",
		"Hero_Nightstalker.Void.Nihility"
	},

	-- SK Burrow
	["sandking_burrowstrike"] = 
	{
		"particles/units/heroes/hero_sandking/sandking_burrowstrike.vpcf"
	},

	["sandking_burrowstrike_alt"] = 
	{
		"particles/econ/items/sand_king/sandking_barren_crown/sandking_rubyspire_burrowstrike.vpcf"
	},

	-- Snap lil shredder
	["snapfire_lil_shredder"] = 
	{
		"particles/units/heroes/hero_snapfire/hero_snapfire_shells_buff.vpcf",
		"particles/units/heroes/hero_snapfire/hero_snapfire_shells_projectile.vpcf",
		"particles/units/heroes/hero_sniper/sniper_headshot_slow.vpcf"
	},

	["snapfire/snapfire_fall20_immortal_ability_icon/snapfire_fall20_immortal_lil_shredder"] = 
	{
		"particles/econ/items/snapfire/snapfire_fall20_immortal/snapfire_fall20_immortal_lil_buff.vpcf",
		"particles/econ/items/snapfire/snapfire_fall20_immortal/snapfire_fall20_immortal_lil_projectile.vpcf",
		"particles/econ/items/snapfire/snapfire_fall20_immortal/snapfire_fall20_immortal_lil_debuff.vpcf"
	},

	-- Undying decay
	["undying_decay"] = 
	{
		"particles/units/heroes/hero_undying/undying_decay.vpcf",
        "particles/units/heroes/hero_undying/undying_decay_strength_xfer.vpcf",
        "particles/units/heroes/hero_undying/undying_decay_strength_buff.vpcf",
        "Hero_Undying.Decay.Cast",
        "Hero_Undying.Decay.Target",
        "Hero_Undying.Decay.Transfer"
	},

	["undying/pale_augur/undying_decay"] = 
	{
		"particles/econ/items/undying/undying_pale_augur/undying_pale_augur_decay.vpcf",
		"particles/econ/items/undying/undying_pale_augur/undying_pale_augur_decay_strength_xfer.vpcf",
		"particles/econ/items/undying/undying_pale_augur/undying_pale_augur_decay_strength_buff.vpcf",
		"Hero_Undying.Decay.Cast.PaleAugur",
		"Hero_Undying.Decay.Target.PaleAugur",
		"Hero_Undying.Decay.Transfer.PaleAugur"
	},

	-- WK's Blast
	["skeleton_king_hellfire_blast"] = 
	{
		"particles/units/heroes/hero_skeletonking/skeletonking_hellfireblast_warmup.vpcf",
        "particles/units/heroes/hero_skeletonking/skeletonking_hellfireblast.vpcf",
        "particles/units/heroes/hero_skeletonking/skeletonking_hellfireblast_debuff.vpcf"
	},

	["skeleton_king/blistering_shade/skeleton_king_hellfire_blast"] = 
	{
		"particles/econ/items/wraith_king/wraith_king_ti6_bracer/wraith_king_ti6_hellfireblast_warmup.vpcf",
		"particles/econ/items/wraith_king/wraith_king_ti6_bracer/wraith_king_ti6_hellfireblast.vpcf",
		"particles/econ/items/wraith_king/wraith_king_ti6_bracer/wraith_king_ti6_hellfireblast_debuff.vpcf"
	},

	-- Bounty's Track
	["bounty_hunter_track"] = 
	{
		"particles/units/heroes/hero_bounty_hunter/bounty_hunter_track_cast.vpcf",
		"particles/units/heroes/hero_bounty_hunter/bounty_hunter_track_shield.vpcf",
		"particles/units/heroes/hero_bounty_hunter/bounty_hunter_track_trail.vpcf",
		"particles/units/heroes/hero_bounty_hunter/bounty_hunter_track_haste.vpcf"

	},

	["bounty_hunter/hunters_hoard/bounty_hunter_track"] = 
	{
		"particles/econ/items/bounty_hunter/bounty_hunter_hunters_hoard/bounty_hunter_hoard.vpcf",
		"particles/econ/items/bounty_hunter/bounty_hunter_hunters_hoard/bounty_hunter_hoard_shield.vpcf",
		"particles/econ/items/bounty_hunter/bounty_hunter_hunters_hoard/bounty_hunter_hoard_track_trail.vpcf",
		"particles/econ/items/bounty_hunter/bounty_hunter_hunters_hoard/bounty_hunter_hoard_track_haste.vpcf"
	},


	-- Bounty's Track
	["bounty_hunter_jinada"] = 
	{
		"particles/units/heroes/hero_bounty_hunter/bounty_hunter_hand_r.vpcf",
		"particles/units/heroes/hero_bounty_hunter/bounty_hunter_jinada.vpcf"

	},

	["bounty_hunter_jinada_ti9"] = 
	{
		"particles/econ/items/bounty_hunter/bounty_hunter_ti9_immortal/bh_ti9_immortal_jinada_active_r.vpcf",
		"particles/econ/items/bounty_hunter/bounty_hunter_ti9_immortal/bh_ti9_immortal_jinada.vpcf"
	},

	-- Axe's Helix
	["axe_counter_helix"] = 
	{
		"particles/units/heroes/hero_axe/axe_attack_blur_counterhelix.vpcf",
		"Hero_Axe.Attack",
		"npc_dota_hero_axe"

	},

	["axe_counter_helix_unleashed"] = 
	{
		"particles/econ/items/axe/ti9_jungle_axe/ti9_jungle_axe_attack_blur_counterhelix.vpcf",
		"Hero_Axe.Attack.Jungle",
		"npc_dota_hero_axe_alt"
	},

	-- Axe's Culling Blade
	["axe_culling_blade"] = 
	{
		"particles/units/heroes/hero_axe/axe_culling_blade_kill.vpcf",
		"particles/units/heroes/hero_axe/axe_cullingblade_sprint.vpcf",
		"particles/units/heroes/hero_axe/axe_cullingblade_sprint_creep.vpcf",
		"particles/units/heroes/hero_axe/axe_culling_blade_boost.vpcf",
		"particles/units/heroes/hero_axe/axe_culling_blade_hero_effect.vpcf",
		"particles/units/heroes/hero_axe/axe_cullingblade_sprint_axe.vpcf",
		""

	},

	["axe_culling_blade_unleashed"] = 
	{
		"particles/econ/items/axe/ti9_jungle_axe/ti9_jungle_axe_culling_blade_kill.vpcf",
		"particles/econ/items/axe/ti9_jungle_axe/ti9_jungle_axe_culling_blade_sprint.vpcf",
		"particles/econ/items/axe/ti9_jungle_axe/ti9_jungle_axe_culling_blade_sprint_creep.vpcf",
		"particles/econ/items/axe/ti9_jungle_axe/ti9_jungle_axe_culling_blade_boost.vpcf",
		"particles/econ/items/axe/ti9_jungle_axe/ti9_jungle_axe_culling_blade_hero_effect.vpcf",
		"particles/econ/items/axe/ti9_jungle_axe/ti9_jungle_axe_cullingblade_sprint_axe_modified.vpcf",
		"Hero_Axe.JungleWeapon.Dunk"

	},

	-- Lina's Laguna
	["lina_laguna_blade"] = 
	{
		"particles/units/heroes/hero_lina/lina_spell_laguna_blade.vpcf",
		"Ability.LagunaBlade",
		"Ability.LagunaBladeImpact"

	},

	["lina/lina_ti6_immortal/lina_laguna_blade"] = 
	{
		"particles/econ/items/lina/lina_ti6/lina_ti6_laguna_blade.vpcf",
		"Hero_Lina.LagunaBlade.Immortal",
		"Hero_Lina.LagunaBladeImpact.Immortal"
	},

	-- Skywrath's Mystic Flare
	["skywrath_mage_mystic_flare"] = 
	{
		"particles/units/heroes/hero_skywrath_mage/skywrath_mage_mystic_flare_ambient.vpcf",
		"Hero_SkywrathMage.MysticFlare"

	},

	["skywrath_mage_mystic_flare_alt"] = 
	{
		"particles/econ/items/skywrath_mage/skywrath_mage_weapon_empyrean/skywrath_mage_mystic_flare_ambient_empyrean.vpcf",
		"Hero_SkywrathMage.MysticFlare.Empyrean"
	},

	--Skywrath's Arcane Bolt
	["skywrath_mage_arcane_bolt"] = 
	{
		"particles/units/heroes/hero_skywrath_mage/skywrath_mage_arcane_bolt.vpcf"
	},

	["skywrath_mage_arcane_bolt_ti9"] = 
	{
		"particles/econ/items/skywrath_mage/skywrath_ti9_immortal_back/skywrath_mage_ti9_arcane_bolt.vpcf"
	},

	["skywrath_mage_arcane_bolt_ti9_gold"] = 
	{
		"particles/econ/items/skywrath_mage/skywrath_ti9_immortal_back/skywrath_mage_ti9_arcane_bolt_golden.vpcf"
	},

	["skywrath_mage_arcane_bolt_ti9_crimson"] = 
	{
		"particles/econ/items/skywrath_mage/skywrath_ti9_immortal_back/skywrath_mage_ti9_arcane_bolt_crimson.vpcf"
	},

	--Tinker's Laser Beam
	["tinker_laser"] = 
	{
		"particles/units/heroes/hero_tinker/tinker_laser.vpcf",
		"particles/units/heroes/hero_tinker/tinker_laser_aghs.vpcf"
	},

	["tinker/tinker_ti10_immortal_ability_icons/tinker_laser_ti10"] = 
	{
		"particles/econ/items/tinker/tinker_ti10_immortal_laser/tinker_ti10_immortal_laser.vpcf",
		"particles/econ/items/tinker/tinker_ti10_immortal_laser/tinker_ti10_immortal_laser_aghs.vpcf"
	},
}

----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------

CustomTextureAbility = {
	["mars_horde_spear"] = {
		["model"] = "models/items/mars/mars_ti9_immortal_weapon/mars_ti9_immortal_weapon.vmdl",
		["custom"] = "mars/ti9_immortal_weapon/mars_spear_immortal",
		["default"] = "mars_spear"
	},

	["enchantress_horde_impetus"] = {
		["model"] = "models/items/enchantress/rainbow_spear/mesh/rainbow_spear_model.vmdl",
		["custom"] = "enchantress/virgas_arc/enchantress_impetus",
		["default"] = "enchantress_impetus"
	},

	["drow_ranger_horde_marksmanship"] = {
		["model"] = "models/items/drow/drow_ti9_immortal_weapon/drow_ti9_immortal_weapon.vmdl",
		["custom"] = "drow_ranger_marksmanship_ti9",
		["default"] = "drow_ranger_marksmanship"
	},

	["huskar_life_break_lua"] = {
		["model"] = "models/items/huskar/searing_dominator/searing_dominator.vmdl",
		["custom"] = "huskar_life_break_alt",
		["default"] = "huskar_life_break"
	},

	["obsidian_destroyer_horde_astral_imprisonment"] = {
		["model"] = "models/items/obsidian_destroyer/immortal_weapon_1/immortal_weapon_1.vmdl",
		["custom"] = "obsidian_destroyer/shards_of_exile/obsidian_destroyer_astral_imprisonment",
		["default"] = "obsidian_destroyer_astral_imprisonment"
	},

	["obsidian_destroyer_horde_sanity_eclipse"] = {
		["model"] = "models/items/obsidian_destroyer/od_ti8_immortal_wings/od_ti8_immortal_wings.vmdl",
		["custom"] = "obsidian_destroyer/ti8_immortal_wings/obsidian_destroyer_sanity_eclipse_immortal",
		["default"] = "obsidian_destroyer_sanity_eclipse"
	},

	["axe_horde_battle_rage"] = {
		["model"] = "models/items/axe/axe_cape/axe_cape.vmdl",
		["custom"] = "axe_horde_battle_rage_cinder",
		["default"] = "axe_horde_battle_rage"
	},

	["centaur_horde_double_edge"] = {
		["model"] = "models/items/centaur/centaur_ti9_immortal_weapon/centaur_ti9_immortal_weapon.vmdl",
		["custom"] = "centaur_double_edge_ti9",
		["default"] = "centaur_double_edge"
	},

	["legion_commander_horde_duel"] = {
		["model"] = "models/items/legion_commander/demon_sword.vmdl",
		["custom"] = "legion_commander_duel_alt1",
		["default"] = "legion_commander_duel"
	},

	["night_stalker_horde_void"] = {
		["model"] = "models/items/nightstalker/black_nihility/black_nihility_back.vmdl",
		["custom"] = "night_stalker_void_alt",
		["default"] = "night_stalker_void"
	},

	["sandking_horde_burrowstrike"] = {
		["model"] = "models/items/sand_king/the_barren_crown/the_barren_crown.vmdl",
		["custom"] = "sandking_burrowstrike_alt",
		["default"] = "sandking_burrowstrike"
	},

	["snapfire_horde_lil_shredder"] = {
		["model"] = "models/items/snapfire/snapfire_fall20_immortal/snapfire_fall20_immortal_armor.vmdl",
		["custom"] = "snapfire/snapfire_fall20_immortal_ability_icon/snapfire_fall20_immortal_lil_shredder",
		["default"] = "snapfire_lil_shredder"
	},

	["undying_horde_decay"] = {
		["model"] = "models/items/undying/ti6_immortal_arm/mesh/ti6_immortal_arm_model.vmdl",
		["custom"] = "undying/pale_augur/undying_decay",
		["default"] = "undying_decay"
	},

	["wraith_king_wraithfire_blast_lua"] = {
		["model"] = "models/items/wraith_king/blistering_shade/mesh/blistering_shade.vmdl",
		["custom"] = "skeleton_king/blistering_shade/skeleton_king_hellfire_blast",
		["default"] = "skeleton_king_hellfire_blast"
	},

	["bounty_hunter_horde_track"] = {
		["model"] = "models/items/bounty_hunter/ti6_hunters_hoard/mesh/ti6_hunters_hoard_model.vmdl",
		["custom"] = "bounty_hunter/hunters_hoard/bounty_hunter_track",
		["default"] = "bounty_hunter_track"
	},

	["bounty_hunter_horde_jinada"] = {
		["model"] = "models/items/bounty_hunter/bh_ti9_immortal_weapon/bh_ti9_immortal_weapon.vmdl",
		["custom"] = "bounty_hunter_jinada_ti9",
		["default"] = "bounty_hunter_jinada"
	},

	["axe_horde_counter_helix"] = {
		["model"] = "models/development/invisiblebox.vmdl",
		["custom"] = "axe_counter_helix_unleashed",
		["default"] = "axe_counter_helix"
	},

	["axe_horde_culling_blade"] = {
		["model"] = "models/development/invisiblebox.vmdl",
		["custom"] = "axe_culling_blade_unleashed",
		["default"] = "axe_culling_blade"
	},

	["lina_horde_laguna_blade"] = {
		["model"] = "models/items/lina/lina_immortal_ii/mesh/lina_immortal_ii.vmdl",
		["custom"] = "lina/lina_ti6_immortal/lina_laguna_blade",
		["default"] = "lina_laguna_blade"
	},

	["skywrath_mage_mystic_flare_lua"] = {
		["model"] = "models/items/skywrath_mage/empyrean.vmdl",
		["custom"] = "skywrath_mage_mystic_flare_alt",
		["default"] = "skywrath_mage_mystic_flare"
	},

	["skywrath_mage_horde_arcane_bolt"] = {
		["model"] = "models/items/skywrath_mage/skywrath_ti9_immortal_back/skywrath_ti9_immortal_back.vmdl",
		["custom"] = "skywrath_mage_arcane_bolt_ti9",
		["default"] = "skywrath_mage_arcane_bolt"
	},

	["tinker_horde_laser"] = {
		["model"] = "models/items/tinker/tinker_ti10_immortal_laser/tinker_ti10_immortal_laser.vmdl",
		["custom"] = "tinker/tinker_ti10_immortal_ability_icons/tinker_laser_ti10",
		["default"] = "tinker_laser"
	},
}