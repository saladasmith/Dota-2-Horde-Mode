color_table = {
	["4294931763"] = "#3375FF",
    ["4290772838"] = "#66FFBF",
    ["4290707647"] = "#BF00BF",
    ["4278972659"] = "#F3F00B",
    ["4278217727"] = "#FF6B00",
}

savedRewards = {
	"highfive",
	"fountain",
	"teleport",
	"blink",
	"levelup",
	"mekansm",
	"phaseboots",
	"dagon",
	"maelstrom",
	"shivas",
	"radiance",
	"attackmodifier",
}

RewardToFunctionName = {
	["High Five"] = "EquipHighFiveEffect",
	["Fountain"] = "EquipFountainHealEffect",
	["Teleport"] = "EquipTeleportEffect",
	["Blink"] = "EquipBlinkEffect",
	["Level Up"] = "EquipLevelUpEffect",
	["Mekansm"] = "EquipMekansmEffect",
	["Phase Boots"] = "EquipPhaseBootsEffect",
	["Dagon"] = "EquipDagonEffect",
	["Maelstrom"] = "EquipMaelstromEffect",
	["Shiva's"] = "EquipShivasEffect",
	["Radiance"] = "EquipRadianceEffect",
	["Attack Modifier"] = "EquipAttackModifierEffect",
}


HighFiveOverheadList = {
	["High Five 1"] = "particles/battlepass/high_five/high_five_1_overhead.vpcf",
	["High Five 2"] = "particles/battlepass/high_five/high_five_2_overhead.vpcf",
	["High Five 3"] = "particles/battlepass/high_five/high_five_3_overhead.vpcf",
	["High Five 4"] = "particles/battlepass/high_five/high_five_4_overhead.vpcf",
	["High Five 5"] = "particles/battlepass/high_five/high_five_5_overhead.vpcf",
	["High Five 6"] = "particles/battlepass/high_five/high_five_dt_overhead.vpcf",
	["High Five 7"] = "particles/battlepass/high_five/high_five_nemestice_overhead.vpcf",
	["High Five 8"] = "particles/battlepass/high_five/high_five_lava_overhead.vpcf"
}

HighFiveTravelList = {
	["High Five 1"] = "particles/battlepass/high_five/high_five_1_travel.vpcf",
	["High Five 2"] = "particles/battlepass/high_five/high_five_2_travel.vpcf",
	["High Five 3"] = "particles/battlepass/high_five/high_five_3_travel.vpcf",
	["High Five 4"] = "particles/battlepass/high_five/high_five_4_travel.vpcf",
	["High Five 5"] = "particles/battlepass/high_five/high_five_5_travel.vpcf",
	["High Five 6"] = "particles/battlepass/high_five/high_five_dt_travel.vpcf",
	["High Five 7"] = "particles/battlepass/high_five/high_five_nemestice_travel.vpcf",
	["High Five 8"] = "particles/battlepass/high_five/high_five_lava_travel.vpcf"
}

SpecialHighFiveOverheadList = {
	["High Five 1"] = "particles/battlepass/high_five/high_five_6_overhead.vpcf",
	["High Five 2"] = "particles/battlepass/high_five/high_five_7_overhead.vpcf",
	["High Five 3"] = "battlepass/high_five/high_five_8_overhead.vpcf",
	["High Five 4"] = "particles/battlepass/high_five/high_five_agh_2021_overhead.vpcf",
	["High Five 5"] = "particles/battlepass/high_five/high_five_radiant_tower_overhead.vpcf",
}

SpecialHighFiveTravelList = {
	["High Five 1"] = "particles/battlepass/high_five/high_five_6_travel.vpcf",
	["High Five 2"] = "particles/battlepass/high_five/high_five_7_travel.vpcf",
	["High Five 3"] = "particles/battlepass/high_five/high_five_8_travel.vpcf",
	["High Five 4"] = "particles/battlepass/high_five/high_five_agh_2021_travel.vpcf",
	["High Five 5"] = "particles/battlepass/high_five/high_five_radiant_tower_travel.vpcf",
}

function GetHighfiveOverheadEffect(name)
	if HighFiveOverheadList[name] ~= nil then
		return HighFiveOverheadList[name]
	end
	return nil
end

function GetHighfiveTravelEffect(name)
	if HighFiveTravelList[name] ~= nil then
		return HighFiveTravelList[name]
	end
	return nil
end

function GetSpecialHighfiveOverheadEffect(name)
	if SpecialHighFiveOverheadList[name] ~= nil then
		return SpecialHighFiveOverheadList[name]
	end
	return nil
end

function GetSpecialHighfiveTravelEffect(name)
	if SpecialHighFiveTravelList[name] ~= nil then
		return SpecialHighFiveTravelList[name]
	end
	return nil
end



TeleportStartList = {
	["T1 Teleport Effect 1"] = "particles/econ/events/ti6/teleport_start_ti6.vpcf",
	["T1 Teleport Effect 2"] = "particles/econ/events/winter_major_2017/teleport_start_wm07_lvl1.vpcf",
	["T1 Teleport Effect 3"] = "particles/econ/events/fall_major_2016/teleport_start_fm06_lvl1.vpcf",
	["T1 Teleport Effect 4"] = "particles/econ/events/ti7/teleport_start_ti7.vpcf",
	["T1 Teleport Effect 5"] = "particles/econ/events/ti8/teleport_start_ti8.vpcf",
	["T1 Teleport Effect 6"] = "particles/econ/events/ti9/teleport_start_ti9.vpcf",
	["T1 Teleport Effect 7"] = "particles/econ/events/ti10/teleport/teleport_start_ti10.vpcf",
	["T1 Teleport Effect 8"] = "particles/econ/events/spring_2021/teleport_start_spring_2021.vpcf",
	["T1 Teleport Effect 9"] = "particles/econ/events/fall_2021/teleport_start_fall_2021_lvl1.vpcf",
	["T1 Teleport Effect 10"] = "particles/econ/events/fall_2022/teleport/teleport_fall2022_lvl1.vpcf",

	["T2 Teleport Effect 1"] = "particles/econ/events/ti6/teleport_start_ti6_lvl2.vpcf",
	["T2 Teleport Effect 2"] = "particles/econ/events/winter_major_2017/teleport_start_wm07_lvl2.vpcf",
	["T2 Teleport Effect 3"] = "particles/econ/events/fall_major_2016/teleport_start_fm06_lvl2.vpcf",
	["T2 Teleport Effect 4"] = "particles/econ/events/ti7/teleport_start_ti7_lvl2.vpcf",
	["T2 Teleport Effect 5"] = "particles/econ/events/ti8/teleport_start_ti8_lvl2.vpcf",
	["T2 Teleport Effect 6"] = "particles/econ/events/ti9/teleport_start_ti9_lvl2.vpcf",
	["T2 Teleport Effect 7"] = "particles/econ/events/ti10/teleport/teleport_start_ti10_lvl2.vpcf",
	["T2 Teleport Effect 8"] = "particles/econ/events/spring_2021/teleport_start_spring_2021_lvl2.vpcf",
	["T2 Teleport Effect 9"] = "particles/econ/events/fall_2021/teleport_start_fall_2021_lvl2.vpcf",
	["T2 Teleport Effect 10"] = "particles/econ/events/fall_2022/teleport/teleport_fall2022_lvl2.vpcf",

	["T3 Teleport Effect 1"] = "particles/econ/events/ti6/teleport_start_ti6_lvl3.vpcf",
	["T3 Teleport Effect 2"] = "particles/econ/events/winter_major_2017/teleport_start_wm07_lvl3.vpcf",
	["T3 Teleport Effect 3"] = "particles/econ/events/fall_major_2016/teleport_start_fm06_lvl3.vpcf",
	["T3 Teleport Effect 4"] = "particles/econ/events/ti7/teleport_start_ti7_lvl3.vpcf",
	["T3 Teleport Effect 5"] = "particles/econ/events/ti8/teleport_start_ti8_lvl3.vpcf",
	["T3 Teleport Effect 6"] = "particles/econ/events/ti9/teleport_start_ti9_lvl3.vpcf",
	["T3 Teleport Effect 7"] = "particles/econ/events/ti10/teleport/teleport_start_ti10_lvl3.vpcf",
	["T3 Teleport Effect 8"] = "particles/econ/events/spring_2021/teleport_start_spring_2021_lvl3.vpcf",
	["T3 Teleport Effect 9"] = "particles/econ/events/fall_2021/teleport_start_fall_2021_lvl3.vpcf",
	["T3 Teleport Effect 10"] = "particles/econ/events/fall_2022/teleport/teleport_fall2022_lvl3.vpcf",
}

TeleportEndList = {
	["T1 Teleport Effect 1"] = "particles/econ/events/ti6/teleport_end_ti6.vpcf",
	["T1 Teleport Effect 2"] = "particles/econ/events/winter_major_2017/teleport_end_wm07_lvl1.vpcf",
	["T1 Teleport Effect 3"] = "particles/econ/events/fall_major_2016/teleport_end_fm06.vpcf",
	["T1 Teleport Effect 4"] = "particles/econ/events/ti7/teleport_end_ti7.vpcf",
	["T1 Teleport Effect 5"] = "particles/econ/events/ti8/teleport_end_ti8.vpcf",
	["T1 Teleport Effect 6"] = "particles/econ/events/ti9/teleport_end_ti9.vpcf",
	["T1 Teleport Effect 7"] = "particles/econ/events/ti10/teleport/teleport_end_ti10.vpcf",
	["T1 Teleport Effect 8"] = "particles/econ/events/spring_2021/teleport_end_spring_2021.vpcf",
	["T1 Teleport Effect 9"] = "particles/econ/events/fall_2021/teleport_end_fall_2021_lvl1.vpcf",
	["T1 Teleport Effect 10"] = "particles/econ/events/fall_2022/teleport/teleport_fall2022_end_lvl1.vpcf",

	["T2 Teleport Effect 1"] = "particles/econ/events/ti6/teleport_end_ti6_lvl2.vpcf",
	["T2 Teleport Effect 2"] = "particles/econ/events/winter_major_2017/teleport_end_wm07_lvl2.vpcf",
	["T2 Teleport Effect 3"] = "particles/econ/events/fall_major_2016/teleport_end_fm06_lvl2.vpcf",
	["T2 Teleport Effect 4"] = "particles/econ/events/ti7/teleport_end_ti7_lvl2.vpcf",
	["T2 Teleport Effect 5"] = "particles/econ/events/ti8/teleport_end_ti8_lvl2.vpcf",
	["T2 Teleport Effect 6"] = "particles/econ/events/ti9/teleport_end_ti9_lvl2.vpcf",
	["T2 Teleport Effect 7"] = "particles/econ/events/ti10/teleport/teleport_end_ti10_lvl2.vpcf",
	["T2 Teleport Effect 8"] = "particles/econ/events/spring_2021/teleport_end_spring_2021_lvl2.vpcf",
	["T2 Teleport Effect 9"] = "particles/econ/events/fall_2021/teleport_end_fall_2021_lvl2.vpcf",
	["T2 Teleport Effect 10"] = "particles/econ/events/fall_2022/teleport/teleport_fall2022_end_lvl2.vpcf",

	["T3 Teleport Effect 1"] = "particles/econ/events/ti6/teleport_end_ti6_lvl3.vpcf",
	["T3 Teleport Effect 2"] = "particles/econ/events/winter_major_2017/teleport_end_wm07_lvl3.vpcf",
	["T3 Teleport Effect 3"] = "particles/econ/events/fall_major_2016/teleport_end_fm06_lvl3.vpcf",
	["T3 Teleport Effect 4"] = "particles/econ/events/ti7/teleport_end_ti7_lvl3.vpcf",
	["T3 Teleport Effect 5"] = "particles/econ/events/ti8/teleport_end_ti8_lvl3.vpcf",
	["T3 Teleport Effect 6"] = "particles/econ/events/ti9/teleport_end_ti9_lvl3.vpcf",
	["T3 Teleport Effect 7"] = "particles/econ/events/ti10/teleport/teleport_end_ti10_lvl3.vpcf",
	["T3 Teleport Effect 8"] = "particles/econ/events/spring_2021/teleport_end_spring_2021_lvl3.vpcf",
	["T3 Teleport Effect 9"] = "particles/econ/events/fall_2021/teleport_end_fall_2021_lvl3.vpcf",
	["T3 Teleport Effect 10"] = "particles/econ/events/fall_2022/teleport/teleport_fall2022_end_lvl3.vpcf",
}

function GetTeleportStartEffect(name)
	if TeleportStartList[name] ~= nil then
		return TeleportStartList[name]
	end
	return nil
end

function GetTeleportEndEffect(name)
	if TeleportEndList[name] ~= nil then
		return TeleportEndList[name]
	end
	return nil
end



FountainList = {
	["T1 Fountain Heal 1"] = "particles/econ/events/ti5/radiant_fountain_regen_ti5.vpcf",
	["T1 Fountain Heal 2"] = "particles/econ/events/ti6/radiant_fountain_regen_ti6.vpcf",
	["T1 Fountain Heal 3"] = "particles/econ/events/winter_major_2016/radiant_fountain_regen_wm.vpcf",
	["T1 Fountain Heal 4"] = "particles/econ/events/fall_major_2016/radiant_fountain_regen_fm06_lvl1.vpcf",
	["T1 Fountain Heal 5"] = "particles/econ/events/ti7/fountain_regen_ti7.vpcf",
	["T1 Fountain Heal 6"] = "particles/econ/events/ti8/fountain_regen_ti8.vpcf",
	["T1 Fountain Heal 7"] = "particles/econ/events/ti9/fountain_regen_ti9.vpcf",
	["T1 Fountain Heal 8"] = "particles/econ/events/ti10/fountain_regen_ti10.vpcf",
	["T1 Fountain Heal 9"] = "particles/econ/events/spring_2021/fountain_regen_spring_2021.vpcf",
	["T1 Fountain Heal 10"] = "particles/econ/events/fall_2021/fountain_regen_fall_2021.vpcf",
	["T1 Fountain Heal 11"] = "particles/econ/events/fall_2022/regen/fountain_regen_fall2022_lvl1.vpcf",

	["T2 Fountain Heal 1"] = "particles/econ/events/ti5/radiant_fountain_regen_lvl2_ti5.vpcf",
	["T2 Fountain Heal 2"] = "particles/econ/events/ti6/radiant_fountain_regen_ti6_lvl2.vpcf",
	["T2 Fountain Heal 3"] = "particles/econ/events/winter_major_2016/radiant_fountain_regen_wm_lvl2.vpcf",
	["T2 Fountain Heal 4"] = "particles/econ/events/fall_major_2016/radiant_fountain_regen_fm06_lvl2.vpcf",
	["T2 Fountain Heal 5"] = "particles/econ/events/ti7/fountain_regen_ti7_lvl2.vpcf",
	["T2 Fountain Heal 6"] = "particles/econ/events/ti8/fountain_regen_ti8_lvl2.vpcf",
	["T2 Fountain Heal 7"] = "particles/econ/events/ti9/fountain_regen_ti9_lvl2.vpcf",
	["T2 Fountain Heal 8"] = "particles/econ/events/ti10/fountain_regen_ti10_lvl2.vpcf",
	["T2 Fountain Heal 9"] = "particles/econ/events/spring_2021/fountain_regen_spring_2021_lvl2.vpcf",
	["T2 Fountain Heal 10"] = "particles/econ/events/fall_2021/fountain_regen_fall_2021_lvl2.vpcf",
	["T2 Fountain Heal 11"] = "particles/econ/events/fall_2022/regen/fountain_regen_fall2022_lvl2.vpcf",

	["T3 Fountain Heal 1"] = "particles/battlepass/fountain_regen/radiant_fountain_regen_lvl3_ti5_imitation.vpcf",
	["T3 Fountain Heal 2"] = "particles/battlepass/fountain_regen/radiant_fountain_regen_ti6_lvl3_improved.vpcf",
	["T3 Fountain Heal 3"] = "particles/econ/events/winter_major_2016/radiant_fountain_regen_wm_lvl3.vpcf",
	["T3 Fountain Heal 4"] = "particles/econ/events/fall_major_2016/radiant_fountain_regen_fm06_lvl3.vpcf",
	["T3 Fountain Heal 5"] = "particles/econ/events/ti7/fountain_regen_ti7_lvl3.vpcf",
	["T3 Fountain Heal 6"] = "particles/econ/events/ti8/fountain_regen_ti8_lvl3.vpcf",
	["T3 Fountain Heal 7"] = "particles/econ/events/ti9/fountain_regen_ti9_lvl3.vpcf",
	["T3 Fountain Heal 8"] = "particles/econ/events/ti10/fountain_regen_ti10_lvl3.vpcf",
	["T3 Fountain Heal 9"] = "particles/econ/events/spring_2021/fountain_regen_spring_2021_lvl3.vpcf",
	["T3 Fountain Heal 10"] = "particles/econ/events/fall_2021/fountain_regen_fall_2021_lvl3.vpcf",
	["T3 Fountain Heal 11"] = "particles/econ/events/fall_2022/regen/fountain_regen_fall2022_lvl3.vpcf",
}

function GetFountainEffect(name)
	if FountainList[name] ~= nil then
		return FountainList[name]
	end
	return nil
end



BlinkStartList = {
	["T1 Blink Effect 1"] = "particles/econ/events/ti6/blink_dagger_start_ti6.vpcf",
	["T1 Blink Effect 2"] = "particles/econ/events/winter_major_2017/blink_dagger_start_wm07.vpcf",
	["T1 Blink Effect 3"] = "particles/econ/events/fall_major_2016/blink_dagger_start_fm06.vpcf",
	["T1 Blink Effect 4"] = "particles/econ/events/ti7/blink_dagger_start_ti7.vpcf",
	["T1 Blink Effect 5"] = "particles/econ/events/ti8/blink_dagger_ti8_start.vpcf",
	["T1 Blink Effect 6"] = "particles/econ/events/ti9/blink_dagger_ti9_start.vpcf",
	["T1 Blink Effect 7"] = "particles/econ/events/ti10/blink_dagger_start_ti10.vpcf",
	["T1 Blink Effect 8"] = "particles/econ/events/spring_2021/blink_dagger_spring_2021_start.vpcf",
	["T1 Blink Effect 9"] = "particles/econ/events/fall_2021/blink_dagger_fall_2021_start.vpcf",
	["T1 Blink Effect 10"] = "particles/econ/events/fall_2022/blink/blink_dagger_start_fall2022.vpcf",

	["T2 Blink Effect 1"] = "particles/econ/events/ti6/blink_dagger_start_ti6_lvl2.vpcf",
	["T2 Blink Effect 2"] = "particles/battlepass/blink/blink_dagger_start_wm07_lvl2_imitation.vpcf",
	["T2 Blink Effect 3"] = "particles/battlepass/blink/blink_dagger_start_fm06_lvl2_imitation.vpcf",
	["T2 Blink Effect 4"] = "particles/econ/events/ti7/blink_dagger_start_ti7_lvl2.vpcf",
	["T2 Blink Effect 5"] = "particles/econ/events/ti8/blink_dagger_ti8_start_lvl2.vpcf",
	["T2 Blink Effect 6"] = "particles/econ/events/ti9/blink_dagger_ti9_start_lvl2.vpcf",
	["T2 Blink Effect 7"] = "particles/econ/events/ti10/blink_dagger_start_ti10_lvl2.vpcf",
	["T2 Blink Effect 8"] = "particles/econ/events/spring_2021/blink_dagger_spring_2021_start_lvl2.vpcf",
	["T2 Blink Effect 9"] = "particles/econ/events/fall_2021/blink_dagger_fall_2021_start_lvl2.vpcf",
	["T2 Blink Effect 10"] = "particles/econ/events/fall_2022/blink/blink_dagger_fall_2022_start.vpcf",
}

BlinkEndList = {
	["T1 Blink Effect 1"] = "particles/econ/events/ti6/blink_dagger_end_ti6.vpcf",
	["T1 Blink Effect 2"] = "particles/econ/events/winter_major_2017/blink_dagger_end_wm07.vpcf",
	["T1 Blink Effect 3"] = "particles/econ/events/fall_major_2016/blink_dagger_end_fm06.vpcf",
	["T1 Blink Effect 4"] = "particles/econ/events/ti7/blink_dagger_end_ti7.vpcf",
	["T1 Blink Effect 5"] = "particles/econ/events/ti8/blink_dagger_ti8_end.vpcf",
	["T1 Blink Effect 6"] = "particles/econ/events/ti9/blink_dagger_ti9_end.vpcf",
	["T1 Blink Effect 7"] = "particles/econ/events/ti10/blink_dagger_end_ti10.vpcf",
	["T1 Blink Effect 8"] = "particles/econ/events/spring_2021/blink_dagger_spring_2021_end.vpcf",
	["T1 Blink Effect 9"] = "particles/econ/events/fall_2021/blink_dagger_fall_2021_end.vpcf",
	["T1 Blink Effect 10"] = "particles/econ/events/fall_2022/blink/blink_dagger_end_fall2022_lv0.vpcf",

	["T2 Blink Effect 1"] = "particles/econ/events/ti6/blink_dagger_end_ti6_lvl2.vpcf",
	["T2 Blink Effect 2"] = "particles/battlepass/blink/blink_dagger_end_wm07_lvl2_imitation.vpcf",
	["T2 Blink Effect 3"] = "particles/battlepass/blink/blink_dagger_end_fm06_lvl2_imitation.vpcf",
	["T2 Blink Effect 4"] = "particles/econ/events/ti7/blink_dagger_end_ti7_lvl2.vpcf",
	["T2 Blink Effect 5"] = "particles/econ/events/ti8/blink_dagger_ti8_end_lvl2.vpcf",
	["T2 Blink Effect 6"] = "particles/econ/events/ti9/blink_dagger_ti9_lvl2_end.vpcf",
	["T2 Blink Effect 7"] = "particles/econ/events/ti10/blink_dagger_end_ti10_lvl2.vpcf",
	["T2 Blink Effect 8"] = "particles/econ/events/spring_2021/blink_dagger_spring_2021_end_lvl2.vpcf",
	["T2 Blink Effect 9"] = "particles/econ/events/fall_2021/blink_dagger_fall_2021_end_lvl2.vpcf",
	["T2 Blink Effect 10"] = "particles/econ/events/fall_2022/blink/blink_dagger_end_fall2022.vpcf",
}

function GetBlinkStartEffect(name)
	if BlinkStartList[name] ~= nil then
		return BlinkStartList[name]
	end
	return nil
end

function GetBlinkEndEffect(name)
	if BlinkEndList[name] ~= nil then
		return BlinkEndList[name]
	end
	return nil
end



LevelUpList = {
	["Level Up Effect 1"] = "particles/econ/events/ti6/hero_levelup_ti6.vpcf",
	["Level Up Effect 2"] = "particles/battlepass/level_up/hero_levelup_snow_imitation.vpcf",
	["Level Up Effect 3"] = "particles/battlepass/level_up/hero_levelup_leaves_imitation.vpcf",
	["Level Up Effect 4"] = "particles/econ/events/ti7/hero_levelup_ti7.vpcf",
	["Level Up Effect 5"] = "particles/econ/events/ti8/hero_levelup_ti8.vpcf",
	["Level Up Effect 6"] = "particles/econ/events/ti9/hero_levelup_ti9.vpcf",
	["Level Up Effect 7"] = "particles/econ/events/ti10/hero_levelup_ti10.vpcf",
	["Level Up Effect 8"] = "particles/econ/events/spring_2021/hero_levelup_spring_2021.vpcf",
	["Level Up Effect 9"] = "particles/econ/events/fall_2021/hero_levelup_fall_2021.vpcf",
	["Level Up Effect 10"] = "particles/econ/events/fall_2022/level_up/hero_levelup_fall2022.vpcf",
}

function GetLevelUpEffect(name)
	if LevelUpList[name] ~= nil then
		return LevelUpList[name]
	end
	return nil
end



MekansmOwnerList = {
	["Mekansm Effect 1"] = "particles/econ/events/ti6/mekanism_ti6.vpcf",
	["Mekansm Effect 2"] = "particles/econ/events/ti7/mekanism_ti7.vpcf",
	["Mekansm Effect 3"] = "particles/econ/events/ti8/mekanism_ti8.vpcf",
	["Mekansm Effect 4"] = "particles/econ/events/ti9/mekanism_ti9.vpcf",
	["Mekansm Effect 5"] = "particles/econ/events/ti10/mekanism_ti10.vpcf",
	["Mekansm Effect 6"] = "particles/econ/events/fall_2022/mekanism/mekanism_fall2022.vpcf",
}

MekansmRecipientList = {
	["Mekansm Effect 1"] = "particles/econ/events/ti6/mekanism_recipient_ti6.vpcf",
	["Mekansm Effect 2"] = "particles/econ/events/ti7/mekanism_recipient_ti7.vpcf",
	["Mekansm Effect 3"] = "particles/econ/events/ti8/mekanism_recipient_ti8.vpcf",
	["Mekansm Effect 4"] = "particles/econ/events/ti9/mekanism_recipient_ti9.vpcf",
	["Mekansm Effect 5"] = "particles/econ/events/ti10/mekanism_recipient_ti10.vpcf",
	["Mekansm Effect 6"] = "particles/econ/events/fall_2022/mekanism/mekanism_recipient_fall2022.vpcf",
}

function GetMekansmOwnerEffect(name)
	if MekansmOwnerList[name] ~= nil then
		return MekansmOwnerList[name]
	end
	return nil
end

function GetMekansmRecipientEffect(name)
	if MekansmRecipientList[name] ~= nil then
		return MekansmRecipientList[name]
	end
	return nil
end



PhaseBootsList = {
	["Phase Boots 1"] = "particles/econ/events/ti6/phase_boots_ti6.vpcf",
	["Phase Boots 2"] = "particles/econ/events/ti7/phase_boots_ti7.vpcf",
	["Phase Boots 3"] = "particles/econ/events/ti8/phase_boots_ti8.vpcf",
	["Phase Boots 4"] = "particles/econ/events/ti9/phase_boots_ti9.vpcf",
	["Phase Boots 5"] = "particles/econ/events/ti10/phase_boots_ti10.vpcf",
	["Phase Boots 6"] = "particles/econ/events/spring_2021/phase_boots_spring_2021.vpcf",
	["Phase Boots 7"] = "particles/econ/events/fall_2021/phase_boots_fall_2021.vpcf",
	["Phase Boots 8"] = "particles/econ/events/fall_2022/phase_boots/phase_boots_fall_2022.vpcf",
}

function GetPhaseBootsEffect(name)
	if PhaseBootsList[name] ~= nil then
		return PhaseBootsList[name]
	end
	return nil
end



DagonList = {
	["Dagon Effect 1"] = "particles/econ/events/winter_major_2017/dagon_wm07.vpcf",
	["Dagon Effect 2"] = "particles/econ/events/ti7/dagon_ti7.vpcf",
	["Dagon Effect 3"] = "particles/econ/events/ti4/dagon_ti4.vpcf",
	["Dagon Effect 4"] = "particles/battlepass/dagon/dagon_4.vpcf",
	["Dagon Effect 5"] = "particles/econ/events/fall_2021/dagon_fall_2021.vpcf",
}

function GetDagonEffect(name)
	if DagonList[name] ~= nil then
		return DagonList[name]
	end
	return nil
end



MaelstromList = {
	["Maelstrom Effect 1"] = "particles/econ/events/ti6/maelstorm_ti6.vpcf",
	["Maelstrom Effect 2"] = "particles/econ/events/ti7/maelstorm_ti7.vpcf",
	["Maelstrom Effect 3"] = "particles/econ/events/ti8/maelstorm_ti8.vpcf",
	["Maelstrom Effect 4"] = "particles/econ/events/ti9/maelstorm_ti9.vpcf",
	["Maelstrom Effect 5"] = "particles/econ/events/ti10/maelstrom_ti10.vpcf",
	["Maelstrom Effect 6"] = "particles/econ/events/spring_2021/maelstrom_nemestice.vpcf",
	["Maelstrom Effect 7"] = "particles/econ/events/fall_2022/maelstrom/maelstrom_fall2022.vpcf",
}

MjollnirShieldList = {
	["Maelstrom Effect 1"] = "particles/econ/events/ti6/mjollnir_shield_ti6.vpcf",
	["Maelstrom Effect 2"] = "particles/econ/events/ti7/mjollnir_shield_ti7.vpcf",
	["Maelstrom Effect 3"] = "particles/econ/events/ti8/mjollnir_shield_ti8.vpcf",
	["Maelstrom Effect 4"] = "particles/econ/events/ti9/mjollnir_shield_ti9.vpcf",
	["Maelstrom Effect 5"] = "particles/econ/events/ti10/mjollnir_shield_ti10.vpcf",
	["Maelstrom Effect 6"] = "particles/econ/events/spring_2021/mjollnir_shield_nemestice.vpcf",
	["Maelstrom Effect 7"] = "particles/econ/events/fall_2022/mjollnir/mjollnir_shield_fall2022.vpcf",
}

function GetMaelstromEffect(name)
	if MaelstromList[name] ~= nil then
		return MaelstromList[name]
	end
	return nil
end

function GetMjollnirShieldEffect(name)
	if MjollnirShieldList[name] ~= nil then
		return MjollnirShieldList[name]
	end
	return nil
end



ShivasList = {
	["Shiva's Guard 1"] = "particles/econ/events/newbloom_2015/shivas_guard_active_nian2015.vpcf",
	["Shiva's Guard 2"] = "particles/econ/events/ti7/shivas_guard_active_ti7.vpcf",
	["Shiva's Guard 3"] = "particles/econ/events/ti8/shivas_guard_ti8_active.vpcf",
	["Shiva's Guard 4"] = "particles/econ/events/ti9/shivas_guard_ti9_active.vpcf",
	["Shiva's Guard 5"] = "particles/econ/events/ti10/shivas_guard_ti10_active.vpcf",
	["Shiva's Guard 6"] = "particles/econ/events/fall_2022/shivas/shivas_guard_fall2022_active.vpcf",
}

ShivasImpactList = {
	["Shiva's Guard 1"] = "particles/econ/events/newbloom_2015/shivas_guard_impact_nian2015.vpcf",
	["Shiva's Guard 2"] = "particles/econ/events/ti7/shivas_guard_impact_ti7.vpcf",
	["Shiva's Guard 3"] = "particles/econ/events/ti8/shivas_guard_ti8_impact.vpcf",
	["Shiva's Guard 4"] = "particles/econ/events/ti9/shivas_guard_ti9_impact.vpcf",
	["Shiva's Guard 5"] = "particles/econ/events/ti10/shivas_guard_ti10_impact.vpcf",
	["Shiva's Guard 6"] = "particles/econ/events/fall_2022/shivas/shivas_guard_fall2022_impact.vpcf",
}

function GetShivasEffect(name)
	if ShivasList[name] ~= nil then
		return ShivasList[name]
	end
	return nil
end

function GetShivasImpactEffect(name)
	if ShivasImpactList[name] ~= nil then
		return ShivasImpactList[name]
	end
	return nil
end



RadianceOwnerList = {
	["Radiance Effect 1"] = "particles/econ/events/ti6/radiance_owner_ti6.vpcf",
	["Radiance Effect 2"] = "particles/econ/events/ti7/radiance_owner_ti7.vpcf",
	["Radiance Effect 3"] = "particles/econ/events/ti8/radiance_owner_ti8.vpcf",
	["Radiance Effect 4"] = "particles/econ/events/ti9/radiance_owner_ti9.vpcf",
	["Radiance Effect 5"] = "particles/econ/events/ti10/radiance_owner_ti10.vpcf",
	["Radiance Effect 6"] = "particles/battlepass/radiance/radiance_owner_nemestice.vpcf",
	["Radiance Effect 7"] = "particles/rewards/fall_2021/radiance_owner_aghanim.vpcf",
	["Radiance Effect 8"] = "particles/rewards/fall_2022/radiance/radiance_owner_lava.vpcf",
}

RadianceBurnList = {
	["Radiance Effect 1"] = "particles/econ/events/ti6/radiance_ti6.vpcf",
	["Radiance Effect 2"] = "particles/econ/events/ti7/radiance_ti7.vpcf",
	["Radiance Effect 3"] = "particles/econ/events/ti8/radiance_ti8.vpcf",
	["Radiance Effect 4"] = "particles/econ/events/ti9/radiance_ti9.vpcf",
	["Radiance Effect 5"] = "particles/econ/events/ti10/radiance_ti10.vpcf",
	["Radiance Effect 6"] = "particles/econ/events/spring_2021/radiance_spring_2021.vpcf",
	["Radiance Effect 7"] = "particles/econ/events/fall_2021/radiance_fall_2021.vpcf",
	["Radiance Effect 8"] = "particles/econ/events/fall_2022/radiance_target_fall2022.vpcf",
}

function GetRadianceOwnerEffect(name)
	if RadianceOwnerList[name] ~= nil then
		return RadianceOwnerList[name]
	end
	return nil
end

function GetRadianceBurnEffect(name)
	if RadianceBurnList[name] ~= nil then
		return RadianceBurnList[name]
	end
	return nil
end



RewardFuncsWrap = {
   EquipHighFiveEffect = 		function(arg) return Battlepass:EquipHighFiveEffect(arg) 		end,
   EquipFountainHealEffect = 	function(arg) return Battlepass:EquipFountainHealEffect(arg) 	end,
   EquipTeleportEffect = 		function(arg) return Battlepass:EquipTeleportEffect(arg) 		end,
   EquipBlinkEffect = 			function(arg) return Battlepass:EquipBlinkEffect(arg) 			end,
   EquipLevelUpEffect = 		function(arg) return Battlepass:EquipLevelUpEffect(arg) 		end,
   EquipMekansmEffect = 		function(arg) return Battlepass:EquipMekansmEffect(arg) 		end,
   EquipPhaseBootsEffect =	 	function(arg) return Battlepass:EquipPhaseBootsEffect(arg) 		end,
   EquipDagonEffect =	 		function(arg) return Battlepass:EquipDagonEffect(arg)	 		end,
   EquipMaelstromEffect = 		function(arg) return Battlepass:EquipMaelstromEffect(arg) 		end,
   EquipShivasEffect = 			function(arg) return Battlepass:EquipShivasEffect(arg) 			end,
   EquipRadianceEffect = 		function(arg) return Battlepass:EquipRadianceEffect(arg) 		end,
   EquipAttackModifierEffect = 	function(arg) return Battlepass:EquipAttackModifierEffect(arg) 	end,
   LoadTpRequiresStop = 		function(arg) return Battlepass:LoadTpRequiresStop(arg) 		end
}


DemiheroToFunctionName = {
	["npc_donator_pet_hero_nevermore"] = "CreateNevermorePet",
	["npc_donator_pet_hero_demon_marauder"] = "CreateDemonMarauderPet",
	["npc_donator_pet_hero_rylai"] = "CreateRylaiPet",
	["npc_donator_pet_hero_wisp"] = "CreateWispPet",
	["npc_donator_pet_hero_lina"] = "CreateLinaPet",
	["npc_donator_pet_hero_butcher"] = "CreateButcherPet",
}

DemiheroFuncsWrap = {
   CreateNevermorePet = 		function(arg) return Donation:CreateNevermorePet(arg) 		end,
   CreateDemonMarauderPet = 	function(arg) return Donation:CreateDemonMarauderPet(arg) 	end,
   CreateRylaiPet = 			function(arg) return Donation:CreateRylaiPet(arg) 			end,
   CreateWispPet = 				function(arg) return Donation:CreateWispPet(arg) 			end,
   CreateLinaPet = 				function(arg) return Donation:CreateLinaPet(arg) 			end,
   CreateButcherPet = 			function(arg) return Donation:CreateButcherPet(arg) 		end,
}