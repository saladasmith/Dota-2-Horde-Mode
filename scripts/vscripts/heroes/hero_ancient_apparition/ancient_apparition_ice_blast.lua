LinkLuaModifier( "modifier_ancient_apparition_ice_blast", "heroes/hero_ancient_apparition/ancient_apparition_ice_blast.lua", LUA_MODIFIER_MOTION_NONE )
--Abilities
if ancient_apparition_ice_blast == nil then
	ancient_apparition_ice_blast = class({})
end
function ancient_apparition_ice_blast:GetIntrinsicModifierName()
	return "modifier_ancient_apparition_ice_blast"
end
---------------------------------------------------------------------
--Modifiers
if modifier_ancient_apparition_ice_blast == nil then
	modifier_ancient_apparition_ice_blast = class({})
end
function modifier_ancient_apparition_ice_blast:OnCreated(params)
	if IsServer() then
	end
end
function modifier_ancient_apparition_ice_blast:OnRefresh(params)
	if IsServer() then
	end
end
function modifier_ancient_apparition_ice_blast:OnDestroy()
	if IsServer() then
	end
end
function modifier_ancient_apparition_ice_blast:DeclareFunctions()
	return {
	}
end