LinkLuaModifier( "modifier_item_horde_bloodstone", "items/item_horde_bloodstone.lua.lua", LUA_MODIFIER_MOTION_NONE )
--Abilities
if item_horde_bloodstone == nil then
	item_horde_bloodstone = class({})
end
function item_horde_bloodstone:GetIntrinsicModifierName()
	return "modifier_item_horde_bloodstone"
end
---------------------------------------------------------------------
--Modifiers
if modifier_item_horde_bloodstone == nil then
	modifier_item_horde_bloodstone = class({})
end
function modifier_item_horde_bloodstone:OnCreated(params)
	if IsServer() then
	end
end
function modifier_item_horde_bloodstone:OnRefresh(params)
	if IsServer() then
	end
end
function modifier_item_horde_bloodstone:OnDestroy()
	if IsServer() then
	end
end
function modifier_item_horde_bloodstone:DeclareFunctions()
	return {
	}
end