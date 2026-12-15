LinkLuaModifier("modifier_spirit_breaker_horde_bulldoze_talent", 			"heroes/hero_spirit_breaker/spirit_breaker_horde_bulldoze_talent", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_spirit_breaker_horde_bulldoze_talent_active",		"heroes/hero_spirit_breaker/spirit_breaker_horde_bulldoze_talent", LUA_MODIFIER_MOTION_NONE)
-----------------------------------------------------------------------------------------------------

spirit_breaker_horde_bulldoze_talent = spirit_breaker_horde_bulldoze_talent or class({})

-----------------------------------------------------------------------------------------------------

function spirit_breaker_horde_bulldoze_talent:Spawn()
    if IsServer() then
        self:SetLevel(1)
    end
end

-----------------------------------------------------------------------------------------------------

modifier_spirit_breaker_horde_bulldoze_talent = modifier_spirit_breaker_horde_bulldoze_talent or class({})

-----------------------------------------------------------------------------------------------------

function spirit_breaker_horde_bulldoze_talent:GetIntrinsicModifierName()
	return "modifier_spirit_breaker_horde_bulldoze_talent"
end

-----------------------------------------------------------------------------------------------------

function modifier_spirit_breaker_horde_bulldoze_talent:IsHidden()	
	return true 
end

-----------------------------------------------------------------------------------------------------

function modifier_spirit_breaker_horde_bulldoze_talent:DeclareFunctions()
	return {MODIFIER_EVENT_ON_ABILITY_FULLY_CAST}
end

-----------------------------------------------------------------------------------------------------

function modifier_spirit_breaker_horde_bulldoze_talent:OnAbilityFullyCast(keys)
	if IsServer() then
		local hUnit = keys.unit
		local hSourceAbility = keys.ability

		if not hUnit or not hSourceAbility or hUnit ~= self:GetParent() or hSourceAbility:GetName() ~= "spirit_breaker_bulldoze" then
			return 0
		end


		local hParent = self:GetParent()

		if hParent:HasTalent("special_bonus_unique_spirit_breaker_bulldoze_ms_unlock") then
			local hAbility = hParent:FindAbilityByName("spirit_breaker_bulldoze")

			if not hAbility then
				return 0
			end
			
			local flDuration = hAbility:GetSpecialValueFor("duration")

			hParent:AddNewModifier(hParent, hAbility, "modifier_spirit_breaker_horde_bulldoze_talent_active", {duration = flDuration})
		end
	end
end

-----------------------------------------------------------------------------------------------------

modifier_spirit_breaker_horde_bulldoze_talent_active = modifier_spirit_breaker_horde_bulldoze_talent_active or class ({})

-----------------------------------------------------------------------------------------------------

function modifier_spirit_breaker_horde_bulldoze_talent_active:IsHidden() 	return true end
function modifier_spirit_breaker_horde_bulldoze_talent_active:IsPurgable() 	return false end

-----------------------------------------------------------------------------------------------------

function modifier_spirit_breaker_horde_bulldoze_talent_active:OnCreated(kv)
	if IsServer() then
		self:StartIntervalThink(0.5)
	end
end

-----------------------------------------------------------------------------------------------------

function modifier_spirit_breaker_horde_bulldoze_talent_active:OnIntervalThink()
	if not self:GetParent():HasModifier("modifier_spirit_breaker_bulldoze") then
		self:Destroy()
	end
end

--------------------------------------------------------------------------------

function modifier_spirit_breaker_horde_bulldoze_talent_active:DeclareFunctions()
	return {MODIFIER_PROPERTY_IGNORE_MOVESPEED_LIMIT}
end

--------------------------------------------------------------------------------

function modifier_spirit_breaker_horde_bulldoze_talent_active:GetModifierIgnoreMovespeedLimit()
	return 1
end