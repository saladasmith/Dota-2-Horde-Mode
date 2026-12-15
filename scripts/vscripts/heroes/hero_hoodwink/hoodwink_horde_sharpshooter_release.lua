hoodwink_horde_sharpshooter_release = class({})

--------------------------------------------------------------------------------

function hoodwink_horde_sharpshooter_release:GetAssociatedPrimaryAbilities()
	return "hoodwink_horde_sharpshooter"
end

--------------------------------------------------------------------------------

function hoodwink_horde_sharpshooter_release:IsHiddenWhenStolen()
	return true
end

--------------------------------------------------------------------------------

function hoodwink_horde_sharpshooter_release:OnSpellStart()
	local mod = self:GetCaster():FindModifierByName( "modifier_hoodwink_horde_sharpshooter" )
	if not mod then return end

	mod:Destroy()
end