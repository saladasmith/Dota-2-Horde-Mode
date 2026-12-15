modifier_accursed_demon_cosmetic = class({})

--------------------------------------------------------------------------------

function modifier_accursed_demon_cosmetic:IsHidden() 		return true end
function modifier_accursed_demon_cosmetic:IsPurgable()		return false end
function modifier_accursed_demon_cosmetic:RemoveOnDeath() 	return true end

--------------------------------------------------------------------------------
function modifier_accursed_demon_cosmetic:OnCreated( kv )
	if IsServer() then
		local hParent = self:GetParent()

		if hParent and not hParent:IsNull() then
			Wearable:Wear(hParent, 21397, nil)
		end
	end
end

function modifier_accursed_demon_cosmetic:OnDestroy( kv )
	if IsServer() then
		local hParent = self:GetParent()

		if hParent and not hParent:IsNull() then
			for _, sCurrentSlot in pairs(vCustomHeroes["npc_dota_hero_accursed_demon"]["slots"]) do
		        Wearable:TakeOffSlot(hParent, sCurrentSlot)
		    end
		end
	end
end