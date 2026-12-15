LinkLuaModifier( "modifier_item_horde_infernal_desolator", "items/item_horde_infernal_desolator.lua.lua", LUA_MODIFIER_MOTION_NONE )
--Abilities
if item_horde_infernal_desolator == nil then
	item_horde_infernal_desolator = class({})
end
function item_horde_infernal_desolator:GetIntrinsicModifierName()
	return "modifier_item_horde_infernal_desolator"
end
---------------------------------------------------------------------
--Modifiers
if modifier_item_horde_infernal_desolator == nil then
	modifier_item_horde_infernal_desolator = class({})
end
function modifier_item_horde_infernal_desolator:OnCreated(params)
	if IsServer() then
	end
end
function modifier_item_horde_infernal_desolator:OnRefresh(params)
	if IsServer() then
	end
end
function modifier_item_horde_infernal_desolator:OnDestroy()
	if IsServer() then
	end
end
function modifier_item_horde_infernal_desolator:DeclareFunctions()
	return {
	}
end