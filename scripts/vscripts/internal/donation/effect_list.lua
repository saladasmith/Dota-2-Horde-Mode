HeroEffectToPathList = {
	["Ice HUD Effect"] = {"particles/killstreak/killstreak_glow_hpbar_lv2.vpcf"},
	["Fire HUD Effect"] = {"particles/killstreak/killstreak_fire_hpbar_lv2.vpcf"},
	["Lava HUD Effect"] = {"particles/killstreak/killstreak_lava_hpbar.vpcf"},
	["Pink HUD Effect"] = {"particles/hud_effects/hud_pink_hpbar.vpcf"},
	["Gold HUD Effect"] = {"particles/killstreak/killstreak_ti10_hpbar_lv2.vpcf"},
	["Diretide HUD Effect"] = {"particles/killstreak/killstreak_dt20_hpbar_lv2.vpcf"},
	["Electric HUD Effect"] = {"particles/killstreak/killstreak_electric_hpbar.vpcf"},

	["Sunken Emblem"] = {"particles/econ/events/ti7/ti7_hero_effect.vpcf"},
	["Overgrown Emblem"] = {"particles/econ/events/ti9/ti9_emblem_effect.vpcf"},
	["Crystal Emblem"] = {"particles/econ/events/ti8/ti8_hero_effect.vpcf"},
	["Divine Emblem"] = {"particles/econ/events/ti10/emblem/ti10_emblem_effect.vpcf"},
	["Enigmatic Emblem - Yellow"] = {"particles/econ/events/diretide_2020/emblem/fall20_emblem_effect.vpcf"},
	["Enigmatic Emblem - Red"] = {"particles/econ/events/diretide_2020/emblem/fall20_emblem_v2_effect.vpcf"},
	["Enigmatic Emblem - Blue"] = {"particles/econ/events/diretide_2020/emblem/fall20_emblem_v3_effect.vpcf"},
	["Enigmatic Emblem - Green"] = {"particles/econ/events/diretide_2020/emblem/fall20_emblem_v1_effect.vpcf"},
	["Nemestice Emblem"] = {"particles/econ/events/summer_2021/summer_2021_emblem_effect.vpcf"},
	["Lava Emblem"] = {"particles/econ/events/fall_2022/player/fall_2022_emblem_effect_player_base.vpcf"},

	["Affliction of Vermin"] = {"particles/patreon/ambient/affliction_of_vermin.vpcf"},
	["Felicity's Blessing"] = {"particles/patreon/ambient/felicias_blessing.vpcf"},
	["Trail of the Lotus Blossom"] = {"particles/patreon/ambient/trail_of_the_lotus_blossom.vpcf"},
	["Diretide Eruption"] = {"particles/patreon/ambient/diretide_eruption.vpcf"},
	["Divine Essence"] = {"particles/patreon/ambient/divine_essence.vpcf"},
	["Trail of the Amanita"] = {"particles/patreon/ambient/trail_of_the_amanita.vpcf"},
	["Orbital Decay"] = {"particles/patreon/ambient/orbital_decay.vpcf"},
	["Spirit of Ember"] = {"particles/patreon/ambient/spirit_of_ember.vpcf"},

	["Trail of Burning Doom"] = {"particles/econ/courier/courier_trail_lava/courier_trail_lava.vpcf"},
	["Cursed Essence"] = {"particles/patreon/ambient/cursed_essence.vpcf"},
	["Frostivus Frost"] = {"particles/patreon/ambient/frostivus_frost.vpcf"},
	["Ethereal Flame"] = {"particles/patreon/ambient/ethereal_flame.vpcf"},
	["Bleak Hallucination"] = {"particles/patreon/ambient/bleak_hallucination.vpcf"},
	["Champion's Aura (2012)"] = {"particles/patreon/ambient/champions_aura_2012.vpcf"},
	["Champion's Aura (2014)"] = {"particles/patreon/ambient/champions_aura_2014.vpcf"},

}

HeroEffectAttachList = {
	["Ice HUD Effect"] = {nil},
	["Fire HUD Effect"] = {nil},
	["Lava HUD Effect"] = {nil},
	["Gold HUD Effect"] = {nil},
	["Pink HUD Effect"] = {nil},
	["Diretide HUD Effect"] = {nil},
	["Electric HUD Effect"] = {nil},

	["Sunken Emblem"] = {nil},
	["Overgrown Emblem"] = {nil},
	["Crystal Emblem"] = {nil},
	["Divine Emblem"] = {nil},
	["Enigmatic Emblem - Yellow"] = {nil},
	["Enigmatic Emblem - Red"] = {nil},
	["Enigmatic Emblem - Blue"] = {nil},
	["Enigmatic Emblem - Green"] = {nil},
	["Nemestice Emblem"] = {nil},
	["Lava Emblem"] = {nil},

	["Trail of the Lotus Blossom"] = {"attach_hitloc"},
}


function GetHeroEffect(name)
	if HeroEffectToPathList[name] ~= nil then
		return HeroEffectToPathList[name]
	end
	return nil
end

function GetHeroEffectAttach(name)
	if HeroEffectAttachList[name] ~= nil then
		return HeroEffectAttachList[name]
	end
	return nil
end
