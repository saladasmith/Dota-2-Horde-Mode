----------------------------------------------------------------------------------------------------

sNormalBosses = {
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
}

----------------------------------------------------------------------------------------------------

sNeutralBosses = {
	["npc_dota_creature_map_boss"] = true,
    ["npc_dota_creature_map_boss_2"] = true,
    ["npc_dota_creature_map_boss_legion"] = true
}

----------------------------------------------------------------------------------------------------

function DealDamage(params)
	local hCaster = params.caster
	local hTarget = params.target
	local hAbility = params.ability

	if not hCaster or not hTarget or not hAbility or hCaster:IsNull() or hTarget:IsNull() or hAbility:IsNull() or not hCaster.GetUnitName or not hTarget.GetUnitName then
		return
	end

	----------------------------------------------------------------------------------------------------

	local flDamage = (hTarget:GetMaxHealth() * hAbility:GetSpecialValueFor("health_drain") * hAbility:GetSpecialValueFor("tick_rate")) / 100

	----------------------------------------------------------------------------------------------------

	if sNormalBosses[hTarget:GetUnitName()] then
		flDamage = flDamage * 0.66
	elseif sNeutralBosses[hTarget:GetUnitName()] then
		flDamage = flDamage * 0.4
	end

	----------------------------------------------------------------------------------------------------

	local hDamageTable = {
		attacker = hCaster,
		victim = hTarget,
		damage = flDamage,
		damage_type = DAMAGE_TYPE_PURE,
		damage_flags = DOTA_DAMAGE_FLAG_HPLOSS + DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION,
		ability = hAbility
	}

	ApplyDamage(hDamageTable)
end