if ancient_apparition_horde_ice_blast_release == nil then
	ancient_apparition_horde_ice_blast_release = class({})
end

--------------------------------------------------------------------------------

function ancient_apparition_horde_ice_blast_release:Spawn()
	if IsClient() then return end
	self:SetLevel(1)
end

--------------------------------------------------------------------------------

function ancient_apparition_horde_ice_blast_release:GetAssociatedPrimaryAbilities()
	return "ancient_apparition_horde_ice_blast"
end

--------------------------------------------------------------------------------

function ancient_apparition_horde_ice_blast_release:IsHiddenWhenStolen()
	return true
end

--------------------------------------------------------------------------------

function ancient_apparition_horde_ice_blast_release:OnSpellStart()
	self:GetCaster():SwapAbilities("ancient_apparition_horde_ice_blast_release", "ancient_apparition_horde_ice_blast", false, true)

	local hIceBlast = self:GetCaster():FindAbilityByName("ancient_apparition_horde_ice_blast")

	if not hIceBlast then return end

	hIceBlast:Release()
end