LinkLuaModifier("modifier_puck_horde_phase_shift_talent", 			"heroes/hero_puck/puck_horde_phase_shift_talent", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_puck_horde_phase_shift_talent_active",	"heroes/hero_puck/puck_horde_phase_shift_talent", LUA_MODIFIER_MOTION_NONE)
-----------------------------------------------------------------------------------------------------

puck_horde_phase_shift_talent = puck_horde_phase_shift_talent or class({})

-----------------------------------------------------------------------------------------------------

function puck_horde_phase_shift_talent:Spawn()
    if IsServer() then
        self:SetLevel(1)
    end
end

-----------------------------------------------------------------------------------------------------

modifier_puck_horde_phase_shift_talent = modifier_puck_horde_phase_shift_talent or class({})

-----------------------------------------------------------------------------------------------------

function puck_horde_phase_shift_talent:GetIntrinsicModifierName()
	return "modifier_puck_horde_phase_shift_talent"
end

-----------------------------------------------------------------------------------------------------

function modifier_puck_horde_phase_shift_talent:IsHidden()	
	return true 
end

-----------------------------------------------------------------------------------------------------

function modifier_puck_horde_phase_shift_talent:DeclareFunctions()
	return {MODIFIER_EVENT_ON_ABILITY_FULLY_CAST}
end

-----------------------------------------------------------------------------------------------------

function modifier_puck_horde_phase_shift_talent:OnAbilityFullyCast(keys)
	if keys.unit == self:GetParent() and keys.ability:GetName() == "puck_phase_shift" then
		local hParent = self:GetParent()

		if hParent:HasShard() then
			local hAbility = hParent:FindAbilityByName("puck_phase_shift")
			local flDuration = hAbility:GetSpecialValueFor("duration")

			hParent:AddNewModifier(hParent, hAbility, "modifier_puck_horde_phase_shift_talent_active", {duration = flDuration})
		end
	end
end

-----------------------------------------------------------------------------------------------------

modifier_puck_horde_phase_shift_talent_active = modifier_puck_horde_phase_shift_talent_active or class ({})

-----------------------------------------------------------------------------------------------------

function modifier_puck_horde_phase_shift_talent_active:IsHidden() 		return true end
function modifier_puck_horde_phase_shift_talent_active:IsPurgable() 	return false end

-----------------------------------------------------------------------------------------------------

function modifier_puck_horde_phase_shift_talent_active:OnCreated(kv)
	if IsServer() then
		local hParent = self:GetParent()

		local flRate = (1 / hParent:GetAttacksPerSecond(false)) * ((100 - self:GetAbility():GetSpecialValueFor("attack_rate")) / 100)
		flRate = flRate + 1 / hParent:GetAttacksPerSecond(false)

		self:StartIntervalThink(flRate)
	end
end

-----------------------------------------------------------------------------------------------------

function modifier_puck_horde_phase_shift_talent_active:OnIntervalThink()
	local hParent = self:GetParent()
	local nRadius = hParent:Script_GetAttackRange() + self:GetAbility():GetSpecialValueFor("shard_attack_range_bonus")

	if not hParent:HasModifier("modifier_puck_phase_shift") then
		self:Destroy()
		return
	end

	local hEnemies = FindUnitsInRadius(hParent:GetTeamNumber(), hParent:GetAbsOrigin(), nil, nRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false)
	for _, hEnemy in pairs (hEnemies) do
		hParent:PerformAttack(hEnemy, false, true, true, false, true, false, false)
	end
end