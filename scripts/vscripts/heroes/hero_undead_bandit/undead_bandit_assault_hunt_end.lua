undead_bandit_assault_hunt_end = class({})

--------------------------------------------------------------------------------

function undead_bandit_assault_hunt_end:GetAssociatedPrimaryAbilities()
	return "undead_bandit_assault_hunt"
end

--------------------------------------------------------------------------------

function undead_bandit_assault_hunt_end:IsHiddenWhenStolen()
	return true
end

--------------------------------------------------------------------------------

function undead_bandit_assault_hunt_end:OnUpgrade()
	local hPrimary = self:GetCaster():FindAbilityByName(self:GetAssociatedPrimaryAbilities())
	
	if hPrimary then
		hPrimary:SetLevel(self:GetLevel())
	end
end

--------------------------------------------------------------------------------

function undead_bandit_assault_hunt_end:OnSpellStart()
	self:GetCaster():RemoveModifierByName("modifier_undead_bandit_assault_hunt")
end