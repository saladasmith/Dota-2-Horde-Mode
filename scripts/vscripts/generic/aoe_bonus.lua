LinkLuaModifier("modifier_aoe_bonus", "generic/aoe_bonus", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------

if aoe_bonus == nil then aoe_bonus = class({}) end

--------------------------------------------------------------------------------

function aoe_bonus:Spawn()
	if IsClient() then return end
	self:SetLevel(1)
end

--------------------------------------------------------------------------------

function aoe_bonus:GetIntrinsicModifierName()
	return "modifier_aoe_bonus"
end

--------------------------------------------------------------------------------

modifier_aoe_bonus = class({})

--------------------------------------------------------------------------------

function modifier_aoe_bonus:IsHidden() 		    return true end
function modifier_aoe_bonus:IsPurgable()		return false end
function modifier_aoe_bonus:RemoveOnDeath() 	return false end
function modifier_aoe_bonus:IsPermanent() 		return true end

--------------------------------------------------------------------------------

function modifier_aoe_bonus:OnCreated()
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()

	self.nCurrentBonus = 0

	if IsClient() then return end

	if hParent:HasModifier("modifier_item_shivas_guard") then
		hParent:RemoveModifierByName("modifier_item_shivas_guard")
	end

	hParent:AddNewModifier(hParent, hAbility, "modifier_item_shivas_guard", {})

	self:SetHasCustomTransmitterData(true)

	self:SendBuffRefreshToClients()
end

--------------------------------------------------------------------------------

function modifier_aoe_bonus:OnDestroy()
	if IsClient() then return end
	local hParent = self:GetParent()
	if hParent:HasModifier("modifier_item_shivas_guard") then
		hParent:RemoveModifierByName("modifier_item_shivas_guard")
	end
end

--------------------------------------------------------------------------------

function modifier_aoe_bonus:AddCustomTransmitterData( )
	return {nCurrentBonus = self.nCurrentBonus}
end

--------------------------------------------------------------------------------

function modifier_aoe_bonus:HandleCustomTransmitterData(tData)
	self.nCurrentBonus = tData.nCurrentBonus
end

--------------------------------------------------------------------------------

function modifier_aoe_bonus:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_OVERRIDE_ABILITY_SPECIAL,
		MODIFIER_PROPERTY_OVERRIDE_ABILITY_SPECIAL_VALUE
	}
end

--------------------------------------------------------------------------------

function modifier_aoe_bonus:GetModifierOverrideAbilitySpecial(event)
	if not self:GetParent() or not event.ability then return end

	local szAbilityName = event.ability:GetAbilityName()
	local szSpecialValueName = event.ability_special_value

	if szAbilityName ~= "aoe_bonus" or szSpecialValueName ~= "bonus_aoe" then
		return 0
	end

	if szSpecialValueName == "bonus_aoe" then
		--print( 'modifier_aoe_bonus:GetModifierOverrideAbilitySpecial - looking for bonus_aoe!' )
		return 1
	end

	return 0
end

-----------------------------------------------------------------------

function modifier_aoe_bonus:GetModifierOverrideAbilitySpecialValue(event)
	local szAbilityName = event.ability:GetAbilityName() 
	if szAbilityName ~= "aoe_bonus" then
		return 0
	end

	local szSpecialValueName = event.ability_special_value
	if szSpecialValueName == "bonus_aoe" then
		local flBaseValue = event.ability:GetLevelSpecialValueNoOverride( szSpecialValueName, 1 )
		--print( 'modifier_aoe_bonus:GetModifierOverrideAbilitySpecialValue - bonus_aoe is ' .. flBaseValue .. '. Adding on an additional ' .. self.nCurrentBonus )

		return flBaseValue + self.nCurrentBonus
	end

	return 0
end

-----------------------------------------------------------------------

function modifier_aoe_bonus:AddAoE(nValue, nDuration)
	self.nCurrentBonus = self.nCurrentBonus + nValue
	self:SendBuffRefreshToClients()

	self:RefreshMod()

	if not nDuration then return end

	return Timers:CreateTimer(nDuration, function()
		if self and not self:IsNull() then
			self.nCurrentBonus = self.nCurrentBonus - nValue
			self:RefreshMod()
		end
	end)
end

-----------------------------------------------------------------------

function modifier_aoe_bonus:RemoveAoE(nValue)
	self.nCurrentBonus = self.nCurrentBonus - nValue
	self:SendBuffRefreshToClients()

	self:RefreshMod()
end

-----------------------------------------------------------------------

function modifier_aoe_bonus:RefreshMod()
	local hParent = self:GetParent()

	if hParent:HasModifier("modifier_item_shivas_guard") then
		hParent:RemoveModifierByName("modifier_item_shivas_guard")
	end

	hParent:AddNewModifier(hParent, self:GetAbility(), "modifier_item_shivas_guard", {})
end